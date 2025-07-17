class Api::TransactionsController < ApplicationController
  def create
    processor = TransactionProcessor.new(signed_transaction_b64: params[:signed_transaction])

    if processor.process.success?
      render json: { uuid: processor.transaction.id }, status: :created
    else
      render json: { error: processor.errors[:message], details: processor.errors[:details] }, status: :bad_request
    end
  end

  def show
    transaction = Transaction.find_by(id: params[:uuid])
    if transaction
      response = {
        "uuid" => transaction.id,
        "from" => transaction.from_address,
        "to" => transaction.to_address,
        "amount" => transaction.amount,
        "nonce" => transaction.nonce
      }
      render json: response, status: :ok
    else
      render json: { error: "Transaction not found" }, status: :not_found
    end
  end
end
