class CreateBookings < ActiveRecord::Migration[8.0]
  def change
    create_table :bookings do |t|
      t.references :room, null: false, foreign_key: true
      t.references :guest, null: false, foreign_key: true
      t.date :check_in
      t.date :check_out
      t.string :status
      t.decimal :total_price, precision: 10, scale: 2

      t.timestamps
    end
  end
end
