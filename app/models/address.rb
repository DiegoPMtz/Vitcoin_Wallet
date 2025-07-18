require "openssl"
class Address < ApplicationRecord
  validates :address, presence: true, uniqueness: true
  validates :incoming_transactions, numericality: { greater_than_or_equal_to: 0 }
  validates :outcoming_transactions, numericality: { greater_than_or_equal_to: 0 }

  validate :balance_must_be_non_negative_unless_master

  MASTER_WALLET = Rails.application.config.vitcoin[:master_wallet_address].freeze


  def self.valid_format?(address)
    !!(address =~ /\A[0-9a-f]{64}\z/)
  end

  def self.from_public_key_hex(public_key_hex)
    public_key_bytes = [ public_key_hex ].pack("H*")
    sha3_digest = OpenSSL::Digest.new("SHA3-256")
    sha3_digest.hexdigest(public_key_bytes)
  rescue ArgumentError, TypeError => e
    Rails.logger.error "Error generating address from public key hex: #{e.message}"
    nil
  end

  private

  def balance_must_be_non_negative_unless_master
    master_address = Rails.application.config.vitcoin[:master_wallet_address]

    if self.address == master_address
      return
    end

    if balance.present? && balance < 0
      errors.add(:balance, "must be greater than or equal to 0")
    end
  end
end
