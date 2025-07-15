class Api::AddressesController < ApplicationController
  def show
    address = params[:address]
    unless Address.valid_format?(address)
      render json: { error: "Invalid address format" }, status: :not_found
      return
    end

    address_data = Address.find_by(address: address)

    if address_data
      render json: {
        address: address_data.address,
        incoming_transactions: address_data.incoming_transactions,
        outcoming_transactions: address_data.outcoming_transactions,
        balance: address_data.balance.to_f
      }
    else
      render json: {
        address: address,
        incoming_transactions: 0,
        outcoming_transactions: 0,
        balance: 0
      }, status: :ok
    end
  end
end
