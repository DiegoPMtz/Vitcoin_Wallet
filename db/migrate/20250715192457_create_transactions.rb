class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions, id: :uuid do |t|
      t.string :from_address, null: false
      t.string :to_address, null: false
      t.decimal :amount, precision: 20, scale: 6, null: false
      t.integer :nonce, null: false
      t.text :signature, null: false
      t.text :signed_data, null: false

      t.timestamps
    end
  end
end
