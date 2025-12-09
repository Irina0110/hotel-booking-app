class Booking < ApplicationRecord
  belongs_to :room
  belongs_to :guest

  validates :check_in, presence: true
  validates :check_out, presence: true
  validates :status, inclusion: { in: %w[pending confirmed cancelled checked_in checked_out] }
  validate :check_out_after_check_in
  validate :room_availability

  before_save :calculate_total_price

  private

  def check_out_after_check_in
    return unless check_in && check_out

    errors.add(:check_out, 'must be after check-in date') if check_out <= check_in
  end

  def room_availability
    return unless check_in && check_out && room_id

    conflicting_bookings = Booking.where(room_id: room_id)
                                  .where.not(id: id || 0)
                                  .where(status: ['confirmed', 'checked_in'])
                                  .where('(check_in <= ? AND check_out > ?) OR (check_in < ? AND check_out >= ?) OR (check_in >= ? AND check_out <= ?)',
                                         check_in, check_in, check_out, check_out, check_in, check_out)

    errors.add(:room, 'is not available for the selected dates') if conflicting_bookings.exists?
  end

  def calculate_total_price
    return unless check_in && check_out && room

    nights = (check_out - check_in).to_i
    self.total_price = room.price * nights
  end
end
