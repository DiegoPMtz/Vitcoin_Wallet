require "openssl"
class Address < ApplicationRecord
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
end
