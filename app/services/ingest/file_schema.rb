module Ingest
  # One column of a file type: CSV header ↔ model attribute, plus its coercion type,
  # validation rules, and the human hint echoed in error messages.
  Column = Data.define(:attr, :format, :header, :hint, :required, :type) do
    def initialize(attr:, header:, format: nil, hint: nil, required: false, type: FileSchema::STRING) = super
  end

  # The single source of truth for what each file type looks like. Everything downstream
  # reads it: header checks (Validator), row classes (Rows::Base.apply_schema), and error
  # messages. New file type = one entry here + a row class + a loader line.
  module FileSchema
    BOOL    = StrictBoolType.new
    DATE    = FlexibleDateType.new
    STRING  = StrippedStringType.new
    UPCASED = UpcasedStringType.new

    SCHEMAS = {
      "conditions" => [
        Column.new(attr: :active, header: "Active", hint: "true/false, blank = false", type: BOOL),
        Column.new(attr: :code, format: Condition::ICD10, header: "Code", hint: "ICD-10", required: true,
                   type: UPCASED),
        Column.new(attr: :diagnosis, header: "Diagnosis", required: true),
        Column.new(attr: :member_id, format: /\A[A-Za-z0-9]+\z/, header: "Member ID", required: true)
      ],
      "medications" => [
        Column.new(attr: :code, format: Medication::NDC, header: "Code", hint: "NDC (5-4-2)", required: true),
        Column.new(attr: :dosage, header: "Dosage"),
        Column.new(attr: :frequency, header: "Frequency"),
        Column.new(attr: :medication, header: "Medication", required: true),
        Column.new(attr: :member_id, format: /\A[A-Za-z0-9]+\z/, header: "Member ID", required: true),
        Column.new(attr: :route, header: "Route")
      ],
      "members" => [
        Column.new(attr: :address1, header: "Address 1", required: true),
        Column.new(attr: :address2, header: "Address 2"),
        Column.new(attr: :city, header: "City", required: true),
        Column.new(attr: :dob, header: "Date of Birth", hint: "YYYY-MM-DD or MM/DD/YYYY", required: true,
                   type: DATE),
        Column.new(attr: :email, format: URI::MailTo::EMAIL_REGEXP, header: "Email"),
        Column.new(attr: :first_name, header: "First Name", required: true),
        Column.new(attr: :gender, format: Member::GENDER_FORMAT, header: "Gender",
                   hint: Member::GENDERS.join(", "), required: true, type: UPCASED),
        Column.new(attr: :language, format: Member::LANGUAGE_FORMAT, header: "Language",
                   hint: Member::LANGUAGES.join(", ")),
        Column.new(attr: :last_name, header: "Last Name", required: true),
        Column.new(attr: :member_id, format: Member::MEMBER_ID_FORMAT, header: "Member ID",
                   hint: "8 alphanumeric characters", required: true),
        Column.new(attr: :phone, format: Member::PHONE_FORMAT, header: "Phone", hint: "xxx-xxx-xxxx",
                   required: true),
        Column.new(attr: :state, format: Member::STATE_FORMAT, header: "State",
                   hint: "2-letter abbreviation", required: true, type: UPCASED),
        Column.new(attr: :zip, format: Member::ZIP_FORMAT, header: "Zip", hint: "5 digits", required: true)
      ]
    }.freeze

    # @param file_type [String] one of Upload::FILE_TYPES
    # @return [Array<Column>]
    # @raise [KeyError] on an unknown file type
    def self.for(file_type) = SCHEMAS.fetch(file_type)
  end
end
