require 'rails_helper'

RSpec.describe Transaction, type: :model do
  it "creates a valid transaction with a UUID" do
    transaction = FactoryBot.create(:transaction)
    expect(transaction).to be_persisted
    expect(transaction.id).to be_a(String)
    expect(Address.valid_format?(transaction.from_address)).to be true
    expect(Address.valid_format?(transaction.to_address)).to be true
  end
end
