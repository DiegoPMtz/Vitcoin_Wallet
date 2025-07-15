FactoryBot.define do
  factory :address do
    address { "79bdef77f82fd8ef65cca1141dcd8d34d9f9f0eab9da299eb0eb6476ca9481af" }
    incoming_transactions { 1 }
    outcoming_transactions { 2 }
    balance { 0.124512 }
  end
end
