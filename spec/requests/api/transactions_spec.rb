require 'rails_helper'

RSpec.describe "Api::Transactions", type: :request do
  describe "POST /api/transactions" do
    context "with a valid transaction" do
      let(:private_key) { "WyUuFgOTo90vF0MLfFByXOZURl4hV0iqyLek13wp2dk=" }
      let(:address) { "76b2bcae3867027daf4dc1c9cc9ff2bb9a4ae39107eebab4678f9ddaac40a218" }
      let(:destination_address) { "adasdsadasdasdasdsa" }
      let(:amount) { 1 }
      let(:nonce) { 0 }

      let(:signed_transaction) { "NjdjOTcwZGVlZjM0OTgwM2M2Y2I2NzFiZWJmYmNjNTRlOTA5MWExZDhhM2Q3YWFjMTQwMDcxMTk0NTFmZDIxZWQwZTQ3NTM3NTZjNzhlN2I3NjM3MzBkODhkNDAzYTRjM2EyNzU0ODI0NWFjODdjNjFhZThhZmFkMGY4NWJmNTg7YWRhc2RzYWRhc2Rhc2Rhc2RzYTsxOzA=_8n+VpSi/rbmTqSjLzG2IIRTtVqWXQI5dcAKlKkryJsZWChGVzAxcTH5BURST8irvjOxKmFgfPQiUvf9GM6Mleg==" }
      before do
        Address.create!(address: address, incoming_transactions: 0, outcoming_transactions: 0, balance: 100)
      end

      it "creates a transaction" do
        expect {
          post "/api/transactions", params: { signed_transaction: signed_transaction }
        }.to change(Transaction, :count).by(1)

        expect(response).to have_http_status(:created)
        expect(json_response).to include("uuid")
        expect(json_response["uuid"]).to be_a(String)
      end
    end

    context "with insufficient balance" do
      let(:private_key) { "sC7+xXAuO21sEnpRrI4rT4znCe/8rcAadmET5et/cIg=" }
      let(:address) { "d49ad86b66d891a9d088f92b1b2f27d14ee54074df8d982e4b11cd4e9272ccc8" }
      let(:destination_address) { "76b2bcae3867027daf4dc1c9cc9ff2bb9a4ae39107eebab4678f9ddaac40a218" }
      let(:amount) { 100000000 }
      let(:nonce) { 0 }

      let(:signed_transaction) { "M2M3YWI0YjI1MjAzYTgxNzNlZTcyYjE1YTA4NTM2OTAwNzk4ZjhkZjNjOTQ2ZTJiZmEwYWNmYmRjN2NlMzVjNzhmYmY2ZmI2NTU2Mjg0MjExMzJmOGRiZmVhNWMxNzY2NzhiMDg5OTgwMzZmMDhkMDdlNGVlZjlkNDM2MWJlYjE7NzZiMmJjYWUzODY3MDI3ZGFmNGRjMWM5Y2M5ZmYyYmI5YTRhZTM5MTA3ZWViYWI0Njc4ZjlkZGFhYzQwYTIxODsxMDAwMDAwMDA7MA==_pNqvKDiYn+UlAKsU1qWVsg2ATAOOQYGqmLpfWeh5zQtkdNY018MdtL0E0lcypQa1FQLsTxlbbgfOK6P/kPQZ7Q==" }
      Rails.logger.info "Test: POST - Saldo Insuficiente"

      before do
        Address.create!(
          address: address,
          incoming_transactions: 0,
          outcoming_transactions: 0,
          balance: 10
        )
        Address.create!(address: destination_address, balance: 0.0)
      end

      it "does not create the transaction and returns 400 Bad Request" do
        expect {
          post "/api/transactions", params: { signed_transaction: signed_transaction }
        }.not_to change(Transaction, :count)

        expect(response).to have_http_status(:bad_request)
        expect(json_response).to include("error")
        expect(json_response["error"]).to eq("Insufficient balance.")
      end
    end
  end
end
