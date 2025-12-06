# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    name { Faker::Name.name }
    password { "password123" }
    role { :employee }

    trait :manager do
      role { :manager }
      sequence(:email_address) { |n| "manager#{n}@example.com" }
    end

    trait :employee do
      role { :employee }
    end
  end
end
