class ChangeTransactionSignatureAndSignedDataToBinary < ActiveRecord::Migration[8.0]
  def change
    change_column :transactions, :signature, :binary, using: 'signature::bytea'
    change_column :transactions, :signed_data, :binary, using: 'signed_data::bytea'
  end
end
