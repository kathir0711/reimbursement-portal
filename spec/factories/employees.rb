FactoryBot.define do
  factory :employee do
    first_name { "MyString" }
    last_name { "MyString" }
    email { "MyString" }
    designation { "MyString" }
    department { nil }
    user { nil }
  end
end
