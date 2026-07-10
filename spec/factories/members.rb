FactoryBot.define do
  factory :member do
    address1 { "1 Main St" }
    city { "Austin" }
    dob { Date.new(1980, 1, 2) }
    first_name { "Jane" }
    gender { "F" }
    last_name { "Doe" }
    sequence(:member_id) { |n| format("AB%06d", n) }
    phone { "512-555-0100" }
    state { "TX" }
    upload
    zip { "78701" }
  end
end
