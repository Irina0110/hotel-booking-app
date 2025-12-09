# frozen_string_literal: true

module Mutations
  class CancelBooking < BaseMutation
    description "Cancel a booking"

    argument :id, ID, required: true

    field :booking, Types::BookingType, null: true
    field :errors, [String], null: false

    def resolve(id:)
      booking = Booking.find_by(id: id)
      unless booking
        return {
          booking: nil,
          errors: ["Booking not found"]
        }
      end

      booking.status = "cancelled"

      if booking.save
        {
          booking: booking,
          errors: []
        }
      else
        {
          booking: nil,
          errors: booking.errors.full_messages
        }
      end
    end
  end
end

