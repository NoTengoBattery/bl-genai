# frozen_string_literal: true

FactoryBot.define do
  factory :task do
    title { Faker::Lorem.sentence(word_count: 3) }
    description { Faker::Lorem.paragraph }
    start_time { 1.hour.from_now }
    end_time { 2.hours.from_now }
    status { :pending }
    association :user, :employee

    trait :pending do
      status { :pending }
    end

    trait :completed do
      status { :completed }
    end

    trait :expired do
      start_time { 2.hours.ago }
      end_time { 1.hour.ago }
      status { :pending }
    end

    trait :upcoming do
      start_time { 1.hour.from_now }
      end_time { 2.hours.from_now }
    end

    trait :in_progress do
      start_time { 30.minutes.ago }
      end_time { 30.minutes.from_now }
    end
  end
end
