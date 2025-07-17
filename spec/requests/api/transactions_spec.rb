require 'rails_helper'

RSpec.describe "Api::Transactions", type: :request do
  describe "POST /api/transactions" do
    context "with a valid transaction" do
      let(:private_key) { "sC7+xXAuO21sEnpRrI4rT4znCe/8rcAadmET5et/cIg=" }
      let(:address) { "d49ad86b66d891a9d088f92b1b2f27d14ee54074df8d982e4b11cd4e9272ccc8" }
      let(:destination_address) { "76b2bcae3867027daf4dc1c9cc9ff2bb9a4ae39107eebab4678f9ddaac40a218" }
      let(:amount) { 100_000_000 }
      let(:nonce) { 0 }

      let(:signed_transaction) { "M2M3YWI0YjI1MjAzYTgxNzNlZTcyYjE1YTA4NTM2OTAwNzk4ZjhkZjNjOTQ2ZTJiZmEwYWNmYmRjN2NlMzVjNzhmYmY2ZmI2NTU2Mjg0MjExMzJmOGRiZmVhNWMxNzY2NzhiMDg5OTgwMzZmMDhkMDdlNGVlZjlkNDM2MWJlYjE7NzZiMmJjYWUzODY3MDI3ZGFmNGRjMWM5Y2M5ZmYyYmI5YTRhZTM5MTA3ZWViYWI0Njc4ZjlkZGFhYzQwYTIxODsxMDAwMDAwMDA7MA==_pNqvKDiYn+UlAKsU1qWVsg2ATAOOQYGqmLpfWeh5zQtkdNY018MdtL0E0lcypQa1FQLsTxlbbgfOK6P/kPQZ7Q==" }
      before do
        Address.create!(address: address, incoming_transactions: 0, outcoming_transactions: 0, balance: 100_000_000_000)
      end

      it "creates a transaction and updates balances and transaction counts" do
        expect {
          post "/api/transactions", params: { signed_transaction: signed_transaction }
        }.to change(Transaction, :count).by(1)

        expect(response).to have_http_status(:created)
        expect(json_response).to include("uuid")
        expect(json_response["uuid"]).to be_a(String)

        sender_address_record = Address.find_by(address: address)
        recipient_address_record = Address.find_by(address: destination_address)

        expected_sender_balance = 100_000_000_000 - (amount.to_d / 1_000_000)
        expected_recipient_balance = (amount.to_d / 1_000_000)

        expect(sender_address_record.balance.to_f).to eq(expected_sender_balance.to_f)
        expect(sender_address_record.outcoming_transactions).to eq(1)
        expect(sender_address_record.incoming_transactions).to eq(0)

        expect(recipient_address_record.balance.to_f).to eq(expected_recipient_balance.to_f)
        expect(recipient_address_record.incoming_transactions).to eq(1)
        expect(recipient_address_record.outcoming_transactions).to eq(0)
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

    context "with invalid nonce" do
      let(:private_key) { "sC7+xXAuO21sEnpRrI4rT4znCe/8rcAadmET5et/cIg=" }
      let(:address) { "d49ad86b66d891a9d088f92b1b2f27d14ee54074df8d982e4b11cd4e9272ccc8" }
      let(:destination_address) { "76b2bcae3867027daf4dc1c9cc9ff2bb9a4ae39107eebab4678f9ddaac40a218" }
      let(:amount) { 100000000 }
      let(:nonce) { 0 }

      let(:signed_transaction) { "M2M3YWI0YjI1MjAzYTgxNzNlZTcyYjE1YTA4NTM2OTAwNzk4ZjhkZjNjOTQ2ZTJiZmEwYWNmYmRjN2NlMzVjNzhmYmY2ZmI2NTU2Mjg0MjExMzJmOGRiZmVhNWMxNzY2NzhiMDg5OTgwMzZmMDhkMDdlNGVlZjlkNDM2MWJlYjE7NzZiMmJjYWUzODY3MDI3ZGFmNGRjMWM5Y2M5ZmYyYmI5YTRhZTM5MTA3ZWViYWI0Njc4ZjlkZGFhYzQwYTIxODsxMDAwMDAwMDA7MA==_pNqvKDiYn+UlAKsU1qWVsg2ATAOOQYGqmLpfWeh5zQtkdNY018MdtL0E0lcypQa1FQLsTxlbbgfOK6P/kPQZ7Q==" }
      Rails.logger.info "Test: POST - Nonce Inválido"

      before do
        Address.create!(
          address: address,
          incoming_transactions: 0,
          outcoming_transactions: 0,
          balance: amount + 10.0
        )
        Transaction.create!(
          from_address: address,
          to_address: destination_address,
          amount: amount,
          nonce: nonce,
          signature: "dummy_signature",
          signed_data: "dummy_data"
        )
      end

      it "does not create the transaction and returns 400 Bad Request" do
        invalid_nonce_value = nonce

        message_parts = [
          "d49ad86b66d891a9d088f92b1b2f27d14ee54074df8d982e4b11cd4e9272ccc8",
          destination_address,
          amount,
          invalid_nonce_value
        ]

        expect {
          post "/api/transactions", params: { signed_transaction: signed_transaction }
        }.not_to change(Transaction, :count)

        expect(response).to have_http_status(:bad_request)
        expect(json_response).to include("error")
        expect(json_response["error"]).to eq("Invalid nonce. Expected #{nonce + 1}, but got #{invalid_nonce_value}.")
      end
    end

    context "with invalid destination address format" do
      Rails.logger.info "Test: POST - Formato Dirección Destino Inválido"

      let(:private_key) { "WyUuFgOTo90vF0MLfFByXOZURl4hV0iqyLek13wp2dk=" }
      let(:address) { "76b2bcae3867027daf4dc1c9cc9ff2bb9a4ae39107eebab4678f9ddaac40a218" }
      let(:destination_address) { "adasdsadasdasdasdsa" }
      let(:amount) { 1 }
      let(:nonce) { 0 }

      let(:signed_transaction) { "NjdjOTcwZGVlZjM0OTgwM2M2Y2I2NzFiZWJmYmNjNTRlOTA5MWExZDhhM2Q3YWFjMTQwMDcxMTk0NTFmZDIxZWQwZTQ3NTM3NTZjNzhlN2I3NjM3MzBkODhkNDAzYTRjM2EyNzU0ODI0NWFjODdjNjFhZThhZmFkMGY4NWJmNTg7YWRhc2RzYWRhc2Rhc2Rhc2RzYTsxOzA=_8n+VpSi/rbmTqSjLzG2IIRTtVqWXQI5dcAKlKkryJsZWChGVzAxcTH5BURST8irvjOxKmFgfPQiUvf9GM6Mleg==" }

      before do
        Address.create!(
          address: address,
          incoming_transactions: 0,
          outcoming_transactions: 0,
          balance: 10
        )
      end
      it "does not create the transaction and returns 400 Bad Request" do
        expect {
          post "/api/transactions", params: { signed_transaction: signed_transaction }
        }.not_to change(Transaction, :count)

        expect(response).to have_http_status(:bad_request)
        expect(json_response).to include("error")
        expect(json_response["error"]).to eq("Invalid destination address format.")
      end
    end

    context "with master wallet" do
      Rails.logger.info "Test: POST - Billetera Master"

      let(:master_wallet_address) { "486266f9c68f68f1b260322a7ca030ecd346a501987ea5135bdf1bbb5e86eac9" }
      let(:destination_address) { "76b2bcae3867027daf4dc1c9cc9ff2bb9a4ae39107eebab4678f9ddaac40a218" }


      let(:amount_to_send_master) { 1_000_000_000_000 }
      let(:nonce_master) { 5 }

      let(:signed_transaction_master) { "MDFmOTk1Mjg5MmZlNGIzMjhiMjMxM2NlYTFlZjZiMTU5OTZkYjYxYTlhYTgwYTRmYTdmZDYwNTU5ZWJmYjIxZmQ0MDY4ZjRkYTJjNmYxNjllYjY4N2IyMGY5YWI2ODBjY2Q1ODM0YWQxMDlhM2QzYTNiMDk1MTlmNGQ0OWI3YzY7NzZiMmJjYWUzODY3MDI3ZGFmNGRjMWM5Y2M5ZmYyYmI5YTRhZTM5MTA3ZWViYWI0Njc4ZjlkZGFhYzQwYTIxODsxMDAwMDAwMDAwMDAwOzU=_v85mCSGhiZL4amE6DeXtmgIv8VZz3AI5+SMwQfMnWzK+GVK0J40s2cQB4K0/nB28tZPvooSxkSlpGn/0oalnHg==" }

      before do
        Address.create!(
          address: master_wallet_address,
          incoming_transactions: 0,
          outcoming_transactions: 0,
          balance: -100.0
        )

        Address.create!(address: destination_address, balance: 0.0)


        Transaction.create!(
          from_address: master_wallet_address,
          to_address: destination_address,
          amount: 1.0,
          nonce: 0,
          signature: "dummy_master_sig_0",
          signed_data: "dummy_master_data_0"
        )
      end

      it "creates the transaction even with insufficient balance or incorrect nonce" do
        initial_master_balance = Address.find_by(address: master_wallet_address).balance

        expect {
          post "/api/transactions", params: { signed_transaction: signed_transaction_master }
        }.to change(Transaction, :count).by(1)

        expect(response).to have_http_status(:created)
        expect(json_response).to include("uuid")


        updated_master_wallet = Address.find_by(address: master_wallet_address)
        expect(updated_master_wallet.balance.to_f).to eq(initial_master_balance.to_f - (amount_to_send_master.to_d / 1_000_000).to_f)

        expect(updated_master_wallet.outcoming_transactions).to eq(1)
      end
    end
  end

  describe "GET /api/transactions/:uuid" do
    let(:transaction) { FactoryBot.create(:transaction) }

    it "returns the transaction details" do
      get "/api/transactions/#{transaction.id}"

      expect(response).to have_http_status(:ok)
      expect(json_response).to include(
        "uuid" => transaction.id,
        "from" => "d49ad86b66d891a9d088f92b1b2f27d14ee54074df8d982e4b11cd4e9272ccc8",
        "to" => "76b2bcae3867027daf4dc1c9cc9ff2bb9a4ae39107eebab4678f9ddaac40a218",
        "amount" => transaction.amount.to_s,
        "nonce" => transaction.nonce
      )
    end
  end
end
