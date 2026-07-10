FactoryBot.define do
  factory :condition do
    code { "E11.9" }
    diagnosis { "Type 2 diabetes" }
    member_id { "AB000001" }
    upload
  end
end
