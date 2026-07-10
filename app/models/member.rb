class Member < ApplicationRecord
  GENDERS   = %w[F M U].freeze
  LANGUAGES = %w[English Other Spanish].freeze

  # Single source of truth for field formats — the ingest schema (Ingest::FileSchema)
  # references these same constants, so model and ingestion can never drift apart.
  GENDER_FORMAT    = /\A(#{GENDERS.join("|")})\z/
  LANGUAGE_FORMAT  = /\A(#{LANGUAGES.join("|")})\z/
  MEMBER_ID_FORMAT = /\A[A-Za-z0-9]{8}\z/
  PHONE_FORMAT     = /\A\d{3}-\d{3}-\d{4}\z/
  STATE_FORMAT     = /\A[A-Z]{2}\z/
  # USPS: 50 states + DC + inhabited territories (AS, GU, MP, PR, VI)
  US_STATES = %w[AK AL AR AS AZ CA CO CT DC DE FL GA GU HI IA ID IL IN KS KY LA MA MD ME MI
                 MN MO MP MS MT NC ND NE NH NJ NM NV NY OH OK OR PA PR RI SC SD TN TX UT VA
                 VI VT WA WI WV WY].freeze
  ZIP_FORMAT       = /\A\d{5}\z/

  belongs_to :upload
  # loose references — conditions/medications key on the business member_id, not the PK,
  # so files can be loaded in any order
  has_many :conditions, foreign_key: :member_id, primary_key: :member_id
  has_many :medications, foreign_key: :member_id, primary_key: :member_id

  # the edit form accepts what CSV ingest accepts (UpcasedStringType upcases state there)
  normalizes :state, with: ->(state) { state.strip.upcase }

  validates :address1, :city, :dob, :first_name, :last_name, presence: true
  validates :email, allow_blank: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :gender, inclusion: { in: GENDERS }
  validates :language, allow_blank: true, inclusion: { in: LANGUAGES }
  validates :member_id, format: { message: "must be 8 alphanumeric characters", with: MEMBER_ID_FORMAT },
                        presence: true, uniqueness: true
  validates :phone, format: { message: "must be xxx-xxx-xxxx", with: PHONE_FORMAT }
  validates :state, format: { message: "must be a 2-letter abbreviation", with: STATE_FORMAT }
  validates :zip, format: { message: "must be 5 digits", with: ZIP_FORMAT }

  scope :born_on, ->(date) { date.present? ? where(dob: date) : all }
  # everyone reachable by either dedup key: ID directly, or identity tuple (needs equal DOB)
  scope :dedup_candidates, ->(dobs:, member_ids:) {
    where(member_id: member_ids).or(where(dob: dobs))
  }
  scope :in_state, ->(state) { state.present? ? where(state: state) : all }
  scope :loaded_since, ->(raw) {
    # accepts datetime-local ("2026-07-09T21:15") or bare dates; garbage → no filter
    (time = Time.zone.parse(raw.to_s) rescue nil) ? where(updated_at: time..) : all
  }
  searches_by :first_name, :last_name, :member_id
  scope :with_gender, ->(gender) { gender.present? ? where(gender: gender) : all }

  # Identity tuple used for the second dedup key (case-insensitive on names).
  # @return [Array] hash-key-safe tuple; equal tuples ⇒ same person per the assignment
  def self.identity_key(dob:, first_name:, gender:, last_name:)
    [dob, first_name.to_s.downcase.strip, gender, last_name.to_s.downcase.strip]
  end
end
