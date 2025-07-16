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
  end
end
