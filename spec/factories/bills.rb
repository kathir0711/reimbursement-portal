FactoryBot.define do
  factory :bill do
    amount { "9.99" }
    bill_type { 1 }
    status { 1 }
    employee { nil }
    approved_by { nil }
    rejection_reason { "MyText" }
    start_date { Date.today }
    end_date { Date.today + 5.days }
    description { "Test expense description" }
  end
end
