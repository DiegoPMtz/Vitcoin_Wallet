require "base64"
require "bigdecimal"

class TransactionProcessor
  def initialize(signed_transaction_b64:)
    @signed_transaction_b64 = signed_transaction_b64
    @transaction_data = nil
    @error = nil
    @transaction_record = nil
  end

  def process
    return self unless decode_and_parse_transaction
    return self unless validate_balance
    return self unless validate_nonce
    return self unless validate_destination_address_format

    ActiveRecord::Base.transaction do
      @transaction_record = Transaction.create!(
        from_address: @transaction_data[:sender_address_vitcoin],
        to_address: @transaction_data[:recipient_address_vitcoin],
        amount: @transaction_data[:amount],
        nonce: @transaction_data[:nonce],
        signature: @transaction_data[:signature],
        signed_data: @transaction_data[:raw_transaction]
      )

      update_address_balance(@transaction_data[:sender_address_vitcoin], -@transaction_data[:amount], :outcoming)
      update_address_balance(@transaction_data[:recipient_address_vitcoin], @transaction_data[:amount], :incoming)
    end

    self
  rescue ActiveRecord::RecordInvalid => e
    @error = { message: "Transaction processing failed: #{e.message}", details: e.record.errors.full_messages }
    self
  rescue StandardError => e
    @error = { message: "An unexpected error occurred during transaction processing: #{e.message}" }
    self
  end

  def transaction
    @transaction_record
  end

  def success?
    @error.nil? && @transaction_record.present?
  end

  def errors
    @error
  end

  private

  def decode_and_parse_transaction
    encoded_message, encoded_signature = @signed_transaction_b64.split("_")
    return add_error("Invalid signed_transaction format.") unless encoded_message && encoded_signature

    raw_transaction = Base64.decode64(encoded_message)
    raw_signature = Base64.decode64(encoded_signature)

    parts = raw_transaction.split(";")

    return add_error("Invalid raw_transaction parts count. #{parts}") unless parts.length == 4

    sender_public_key_hex = parts[0]
    recipient_address_vitcoin = parts[1]
    amount_base_units_str = parts[2]
    nonce_str = parts[3]

    amount_base_units = Integer(amount_base_units_str)
    nonce = Integer(nonce_str)

    amount_decimal = BigDecimal(amount_base_units) / 1_000_000

    @transaction_data = {
      sender_public_key_hex: sender_public_key_hex,
      sender_address_vitcoin: Address.from_public_key_hex(sender_public_key_hex),
      recipient_address_vitcoin: recipient_address_vitcoin,
      amount_base_units: amount_base_units,
      amount: amount_decimal,
      nonce: nonce,
      raw_transaction: raw_transaction,
      signature: raw_signature
    }
    return add_error("Invalid sender address derived from public key.") unless @transaction_data[:sender_address_vitcoin]

    true
  rescue ArgumentError, TypeError => e
    add_error("Data parsing error: #{e.message}")
  rescue => e
    add_error("Unexpected parsing error: #{e.message}")
  end

  def update_address_balance(address_str, amount_change, transaction_type)
    address_record = Address.find_or_initialize_by(address: address_str)

    address_record.balance ||= BigDecimal("0.0", 6)
    address_record.incoming_transactions ||= 0
    address_record.outcoming_transactions ||= 0

    address_record.balance += amount_change

    if transaction_type == :incoming
      address_record.incoming_transactions += 1
    elsif transaction_type == :outcoming
      address_record.outcoming_transactions += 1
    end

    address_record.save!
  end

  def add_error(message)
    @error = { message: message }
    false
  end

  def validate_balance
    master_address = Rails.application.config.vitcoin[:master_wallet_address]
    if @transaction_data[:sender_address_vitcoin] == master_address
      Rails.logger.info "Master wallet detected. Bypassing balance validation."
      return true
    end
    sender_address_record = Address.find_by(address: @transaction_data[:sender_address_vitcoin])

    unless sender_address_record
      return add_error("Sender address does not exist or has no balance record.")
    end

    current_balance = sender_address_record.balance
    amount_to_send = @transaction_data[:amount]

    if current_balance < amount_to_send
      return add_error("Insufficient balance.")
    end

    true
  end

  def validate_nonce
    master_address = Rails.application.config.vitcoin[:master_wallet_address]
    if @transaction_data[:sender_address_vitcoin] == master_address
      Rails.logger.info "Master wallet detected. Bypassing nonce validation."
      return true
    end
    last_transaction = Transaction.where(from_address: @transaction_data[:sender_address_vitcoin])
                                  .order(nonce: :desc)
                                  .limit(1)
                                  .first

    expected_nonce = last_transaction ? last_transaction.nonce + 1 : 0

    if @transaction_data[:nonce] != expected_nonce
      return add_error("Invalid nonce. Expected #{expected_nonce}, but got #{@transaction_data[:nonce]}.")
    end

    true
  end

  def validate_destination_address_format
    master_address = Rails.application.config.vitcoin[:master_wallet_address]
    if @transaction_data[:sender_address_vitcoin] == master_address
      Rails.logger.info "Master wallet detected. Bypassing format validation."
      return true
    end
    unless Address.valid_format?(@transaction_data[:recipient_address_vitcoin])
      return add_error("Invalid destination address format.")
    end

    true
  end
end
