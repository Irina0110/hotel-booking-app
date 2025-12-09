# frozen_string_literal: true

module Mutations
  class CreateBooking < BaseMutation
    description "Create a new booking"

    argument :room_id, ID, required: true
    argument :guest_id, ID, required: false
    argument :guest_email, String, required: false
    argument :first_name, String, required: false
    argument :last_name, String, required: false
    argument :phone, String, required: false
    argument :check_in, GraphQL::Types::ISO8601Date, required: true
    argument :check_out, GraphQL::Types::ISO8601Date, required: true
    argument :status, String, required: false, default_value: "pending"

    field :booking, Types::BookingType, null: true
    field :errors, [String], null: false

    def resolve(room_id:, check_in:, check_out:, status: "pending", guest_id: nil, guest_email: nil, first_name: nil, last_name: nil, phone: nil)
      room = Room.find_by(id: room_id)
      unless room
        return {
          booking: nil,
          errors: ["Room not found"]
        }
      end

      # Find or create guest
      guest = if guest_id.present?
                Guest.find_by(id: guest_id)
              elsif guest_email.present?
                Guest.find_or_initialize_by(email: guest_email) do |g|
                  g.first_name = first_name || "Guest"
                  g.last_name = last_name || ""
                  g.phone = phone || ""
                end
              else
                return {
                  booking: nil,
                  errors: ["Guest information is required"]
                }
              end

      if guest.new_record? && !guest.save
        return {
          booking: nil,
          errors: guest.errors.full_messages
        }
      end

      booking = Booking.new(
        room: room,
        guest: guest,
        check_in: check_in,
        check_out: check_out,
        status: status
      )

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

