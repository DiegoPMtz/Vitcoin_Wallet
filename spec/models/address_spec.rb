require 'rails_helper'

RSpec.describe Address, type: :model do
  describe "validates address format" do
    it "return true for valid format" do
      expect(Address.valid_format?("79bdef77f82fd8ef65cca1141dcd8d34d9f9f0eab9da299eb0eb6476ca9481af")).to be true
    end

    it "return false for invalid format (too short)" do
      expect(Address.valid_format?("79bdef77ff82fd8ef65cca1141dcd8d34d9f9")).to be false
    end

    it "return false for invalid format (too long)" do
      expect(Address.valid_format?("79bdef77ff82fd8ef65cca1141dcd8d34d9f9f0eab9da299eb0eb6476ca9481agisdbiwbdw")).to be false
    end

    it "return false for invalid format (contains symbols)" do
      expect(Address.valid_format?("79bde/77ff82fd8ef65cca1141$cd8d34d9f9f0eab/da299eb0eb64#6ca9481af")).to be false
    end
  end

  describe "master wallet validations" do
    let(:master_wallet_address) { Rails.application.config.vitcoin[:master_wallet_address] }
    let(:normal_address) { "79bdef77ff82fd8ef65cca1141dcd8d34d9f9f0eab9da299eb0eb6476ca9481af" }

    context "for incoming_transactions" do
      it "is valid with a non-negative count" do
        address = build(:address, incoming_transactions: 0)
        expect(address).to be_valid
      end

      it "is invalid with a negative count" do
        address = build(:address, incoming_transactions: -1)
        expect(address).not_to be_valid
        expect(address.errors[:incoming_transactions]).to include("must be greater than or equal to 0")
      end
    end

    context "for outcoming_transactions" do
      it "is valid with a non-negative count" do
        address = build(:address, outcoming_transactions: 0)
        expect(address).to be_valid
      end

      it "is invalid with a negative count" do
        address = build(:address, outcoming_transactions: -1)
        expect(address).not_to be_valid
        expect(address.errors[:outcoming_transactions]).to include("must be greater than or equal to 0")
      end
    end

    context "for balance" do
      it "is valid with a non-negative balance" do
        address = build(:address, address: normal_address, balance: 0.0)
        expect(address).to be_valid
      end

      it "is invalid with a negative balance for a non-master wallet" do
        address = build(:address, address: normal_address, balance: -5.0)
        expect(address).not_to be_valid
        expect(address.errors[:balance]).to include("must be greater than or equal to 0")
      end

      it "is valid with a negative balance for the master wallet" do
        address = build(:address, address: master_wallet_address, balance: -5.0)
        expect(address).to be_valid
      end
    end
  end
end
