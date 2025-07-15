class Address < ApplicationRecord
  def self.valid_format?(address)
    !!(address =~ /\A[0-9a-f]{64}\z/)
  end
end
