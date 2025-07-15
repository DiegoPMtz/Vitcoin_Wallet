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
end
