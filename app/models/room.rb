class Room < ApplicationRecord
  belongs_to :hotel
  has_many :bookings, dependent: :destroy

  validates :room_number, presence: true, uniqueness: { scope: :hotel_id }
  validates :room_type, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :capacity, presence: true, numericality: { greater_than: 0 }

  scope :available, ->(check_in, check_out) {
    where.not(id: 
      Booking.where(room_id: Room.select(:id))
             .where(status: ['confirmed', 'checked_in'])
             .where('(check_in <= ? AND check_out > ?) OR (check_in < ? AND check_out >= ?) OR (check_in >= ? AND check_out <= ?)',
                    check_in, check_in, check_out, check_out, check_in, check_out)
             .select(:room_id)
    )
  }
end
