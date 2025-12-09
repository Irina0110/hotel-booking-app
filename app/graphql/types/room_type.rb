# frozen_string_literal: true

module Types
  class RoomType < Types::BaseObject
    description "A room in a hotel"

    field :id, ID, null: false
    field :hotel, Types::HotelType, null: false
    field :room_number, String, null: false
    field :room_type, String, null: false
    field :price, Float, null: false, description: "Price per night"
    field :capacity, Integer, null: false
    field :description, String, null: true
    field :bookings, [Types::BookingType], null: true, description: "Bookings for this room"
    field :available, Boolean, null: false, description: "Check if room is available for given dates" do
      argument :check_in, GraphQL::Types::ISO8601Date, required: false
      argument :check_out, GraphQL::Types::ISO8601Date, required: false
    end
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false

    def available(check_in: nil, check_out: nil)
      return true unless check_in && check_out
      
      object.bookings
            .where(status: ['confirmed', 'checked_in'])
            .where('(check_in <= ? AND check_out > ?) OR (check_in < ? AND check_out >= ?) OR (check_in >= ? AND check_out <= ?)',
                   check_in, check_in, check_out, check_out, check_in, check_out)
            .empty?
    end
  end
end

