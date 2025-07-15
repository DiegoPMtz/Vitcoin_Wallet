class CreateAddresses < ActiveRecord::Migration[8.0]
  def change
    create_table :addresses do |t|
      t.string :address

      t.timestamps
    end
    add_index :addresses, :address, unique: true
  end
end
