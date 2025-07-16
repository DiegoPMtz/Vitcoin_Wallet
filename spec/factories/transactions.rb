FactoryBot.define do
  factory :transaction do
    from_address { "cb4f7bed8de053c5f8879b76833879af6be260d73aed53437121c78894779974" }
    to_address { "79bdef77f82fd8ef65cca1141dcd8d34d9f9f0eab9da299eb0eb6476ca9481af" }
    amount { 0.00024 }
    nonce { 0 }
    signature { "string_signature_example" }
    signed_data { "string_signed_data_example" }
  end
end
