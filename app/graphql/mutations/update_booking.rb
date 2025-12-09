# frozen_string_literal: true

module Mutations
  class UpdateBooking < BaseMutation
    description "Update a booking (mainly for status changes)"

    argument :id, ID, required: true
    argument :status, String, required: false
    argument :check_in, GraphQL::Types::ISO8601Date, required: false
    argument :check_out, GraphQL::Types::ISO8601Date, required: false

    field :booking, Types::BookingType, null: true
    field :errors, [String], null: false

    def resolve(id:, status: nil, check_in: nil, check_out: nil)
      booking = Booking.find_by(id: id)
      unless booking
        return {
          booking: nil,
          errors: ["Booking not found"]
        }
      end

      booking.status = status if status.present?
      booking.check_in = check_in if check_in.present?
      booking.check_out = check_out if check_out.present?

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

