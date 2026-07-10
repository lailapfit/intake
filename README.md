# Intake

Upload CSVs of member data (Members, Conditions, Medications), validate before anything is written, then browse and search the result.

Rails 8 · Hotwire · Pagy · SQLite · Tailwind · RSpec

## Quick start

Needs Ruby 3.3.4 (pinned in `.tool-versions`).

```sh
bin/setup            # bundle + db:prepare
bin/generate_data    # synthetic CSVs → tmp/sample_data/
bin/dev              # http://localhost:3000
```

```sh
bundle exec rspec                                     # full suite (system specs need Chrome)
bundle exec rspec --exclude-pattern "spec/system/**"  # fast subset
```

Starting over (`bin/setup` alone never purges data; stop the server first):

```sh
bin/rails runner "ActiveStorage::Blob.find_each(&:purge)" && bin/setup --reset
```

## Try it

`bin/generate_data` prints this list too. Upload from `tmp/sample_data/`, in order:

| File | What you'll see |
|---|---|
| `members.csv` | 196 valid rows (The Pitt's staff, generously extended), loads on upload |
| `conditions.csv`, `medications.csv` | load, with an unknown-member-ID notice |
| `members_updates.csv` | 0 inserted, 20 updated: 10 matched by ID, 10 by name/DOB/gender |
| `members_bad_rows.csv` | five row errors listed, load blocked |
| `conditions_bad_rows.csv`, `medications_bad_rows.csv` | bad ICD-10 / NDC / booleans, blocked |
| `members_bad_headers.csv` | missing and unexpected headers named, failed |
| `members_malformed.csv` | not valid CSV, failed |

## Screenshots

**Files tab — upload + history.** Pick a type, drop a CSV; every prior upload keeps its status and record count.

![Files tab with upload form and previously loaded files](docs/upload_file_index.png)

**A blocked upload.** One bad row blocks the file; the report names each row and what's wrong with it, in CSV vocabulary.

![Validation report listing row-by-row errors, upload blocked](docs/upload_file_validation_errors.png)

**Data tab — members.** Debounced search plus gender / DOB / state / loaded-since filters; sortable columns; URLs stay shareable.

![Members table with search and filters](docs/member_index.png)

**Member detail.** Conditions and medications joined on the business member ID, so files can load in any order.

![Member detail page with conditions and medications](docs/member_edit.png)

## How a file flows

```mermaid
flowchart TD
    upload(["CSV upload (Files tab)"]) --> reader["Readers::Csv"]
    reader -->|"not CSV / not UTF-8 / empty"| failed(["Upload 'failed'"])
    reader --> validator["Validator<br>each row cast + validated by a Rows class<br>compiled from FileSchema (see below)"]
    validator -->|"missing / unexpected / duplicate headers"| failed
    validator -->|"any row error"| blocked(["Upload 'validated' — load blocked,<br>row-by-row report shown inline"])
    validator -->|"every row valid"| commit["CommitUpload<br>one transaction, the only writer of member data"]
    commit -->|"members"| members["Loaders::Members<br>dual-key dedup, ID wins;<br>ID rotations re-key clinical rows"]
    commit -->|"conditions / medications"| upsert["Loaders::Upsert<br>upsert on member_id + code"]
    members --> loaded(["Upload 'loaded' — counts in the flash;<br>collision / rotation / ambiguity / unknown-ID<br>notes on the report"])
    upsert --> loaded
```

Validate and commit are separate services:

- validation attaches the raw CSV to the Upload (ActiveStorage) and persists the full
  error report, so every upload keeps a browsable row-level error log
- commit writes the already-validated records in one transaction; the stored CSV stays
  on the Upload as the audit copy

### The pieces

| Piece | Job |
|---|---|
| `Ingest::FileSchema` | one table per file type: header, attribute, type, format, required, hint |
| `Ingest::Rows::*` | the schema compiled into ActiveModel classes: typed casts + validations |
| custom `ActiveModel::Type`s | lenient coercion; unparseable input casts to nil, raw value kept |
| `CastIntegrityValidator` | reads the raw value to say `is invalid: got "banana"` instead of `is required` |
| `MemberQuery` / `UploadQuery` | search, filters, and sorting behind explicit allowlists |

## Decisions

- **All-or-nothing loads.** "Once valid, load into the database" is read as file-level
  validity: one bad row blocks the whole file. Clean files load with no confirm click,
  because the review panel had nothing useful to say about a clean file.
- **Dedup, per the assignment, two ways.**
  - Member ID first, then (first name, last name, DOB, gender), case-insensitive
  - keys point at different members? ID wins, collision recorded on the report
  - an identity match that rotates a member's ID re-keys their conditions/medications
    to the new ID and records the rotation on the report
  - identity tuple shared by several existing members? the newest wins,
    deterministically, and the guess is flagged on the report
  - intra-file duplicates collapse, last row wins
- **Known limit:** name+DOB+gender is not unique at population scale.
  - the tuple match exists because member IDs rotate in real feeds
  - but it can false-merge distinct people — production would send identity-only matches
    to a human review queue
- **Conditions/Medications reference members loosely** (`member_id` string, no FK), so
  file order doesn't matter. Unknown IDs surface as a note, not an error.
- **The loader stays scoped.** It preloads only members reachable by an incoming ID or
  DOB, so memory tracks file size, not table size.
- **Formats live once.** `Member::PHONE_FORMAT` etc. feed both model validations and the
  ingest schema.
- **No search gem.** Two tables didn't justify a separate gem; the query objects allowlist sort columns and sanitize LIKE. State stays out of free-text search ("al" would match Alabama).
- **Hotwire, lightly.** Tables live in turbo frames, URLs stay shareable, and there are exactly three Stimulus controllers:
  1. Debounced auto-submit (search + filters)
  2. Dropzone
  3. Rowlink — click-anywhere table rows, because CSS stretched links can't do this
     (`position: relative` is undefined on `<tr>`)
- **Considered and skipped:**
  - JSON Schema — coercion and header checks would still be on us
  - dry-monads — two fallible steps don't need a railway

## Adding a file type (extra credit writeup)

1. Add an entry to `FileSchema::SCHEMAS`.
2. Add a three-line row class (`class ClaimRow < Rows::Base`).
3. Add a loader line to `CommitUpload::LOADERS` (+ model/migration if it stores new data).

That's the whole list, because:

- upload UI, validation panel, and error reporting are schema-generic
- a registry-consistency spec fails if a type lands in one table but not the others
- column changes are just a schema edit — headers match by name, not position
- non-CSV formats would be new `Ingest::Readers::*` strategies; everything after the
  reader is format-agnostic

## Extra credit included

- Row-level error log per upload, persisted and browsable
- Member editing from the Data view (Member ID locked — clinical rows key on it)
- The extension writeup above

## What I'd do next

- Background ingestion (ActiveJob) with progress via Turbo Streams; direct uploads
- Review queue for identity-only dedup matches
- Postgres (the ingestion layer is DB-agnostic)
- Overwrite-vs-append choice on duplicates; audit trail of overwrites
- Move validation copy to i18n; case-insensitive functional index for the identity lookup
- Improve UX i.e. user selection on file type is preserved, consider wizard workflow

## AI usage

- Planned and pair-built with Claude Code
- The architecture direction is mine — the schema registry / type registration / orchestrator shape mirrors an ingestion system I built in production
- The UI came from mockups I made in Claude Design
