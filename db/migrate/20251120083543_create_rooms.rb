class CreateRooms < ActiveRecord::Migration[8.0]
  def change
    create_table :rooms do |t|
      t.references :hotel, null: false, foreign_key: true
      t.string :room_number
      t.string :room_type
      t.decimal :price, precision: 10, scale: 2
      t.integer :capacity
      t.text :description

      t.timestamps
    end
  end
end
