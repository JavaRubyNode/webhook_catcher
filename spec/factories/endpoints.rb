FactoryBot.define do
  factory :endpoint do
    token { SecureRandom.uuid }
  end
end
