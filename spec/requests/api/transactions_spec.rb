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
  end
end
