FactoryBot.define do
  factory :transaction do
    from_address { "MyString" }
    to_address { "MyString" }
    amount { "9.99" }
    nonce { 1 }
    signature { "MyText" }
    signed_data { "MyText" }
  end
end
