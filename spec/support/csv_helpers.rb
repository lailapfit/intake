module CsvHelpers
  MEMBER_HEADERS = "Member ID,First Name,Last Name,Date of Birth,Gender,Language," \
                   "Phone,Address 1,Address 2,City,State,Zip,Email".freeze

  def csv_upload(content, name: "test.csv")
    Rack::Test::UploadedFile.new(StringIO.new(content), "text/csv", original_filename: name)
  end

  def members_csv(rows:)
    ([MEMBER_HEADERS] + rows).join("\n")
  end

  def valid_member_row(dob: "1980-01-02", first: "Jane", gender: "F", id: "A1B2C3D4",
                       last: "Doe", phone: "512-555-0100")
    "#{id},#{first},#{last},#{dob},#{gender},English,#{phone},1 Main St,,Austin,TX,78701,jane@example.com"
  end
end

RSpec.configure { |config| config.include CsvHelpers }
