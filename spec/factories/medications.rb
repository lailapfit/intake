FactoryBot.define do
  factory :medication do
    code { "0093-1048-01" }
    medication { "Metformin" }
    member_id { "AB000001" }
    upload
  end
end
