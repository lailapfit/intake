FactoryBot.define do
  factory :upload do
    file_name { "members.csv" }
    file_type { "members" }
    status { "loaded" }
    total_rows { 1 }
    valid_count { 1 }
  end
end
