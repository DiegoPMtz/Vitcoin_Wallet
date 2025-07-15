class AddTransactionCountersToAddresses < ActiveRecord::Migration[8.0]
  def change
    add_column :addresses, :incoming_transactions, :integer, default: 0, null: false
    add_column :addresses, :outcoming_transactions, :integer, default: 0, null: false
    add_column :addresses, :balance, :decimal, precision: 20, scale: 6, default: 0.0, null: false
  end
end
