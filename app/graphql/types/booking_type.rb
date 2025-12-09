# frozen_string_literal: true

module Types
  class BookingType < Types::BaseObject
    description "A booking for a hotel room"

    field :id, ID, null: false
    field :room, Types::RoomType, null: false
    field :guest, Types::GuestType, null: false
    field :check_in, GraphQL::Types::ISO8601Date, null: false
    field :check_out, GraphQL::Types::ISO8601Date, null: false
    field :status, String, null: false, description: "Status: pending, confirmed, cancelled, checked_in, checked_out"
    field :total_price, Float, null: false
    field :nights, Integer, null: false, description: "Number of nights"
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false

    def nights
      return 0 unless object.check_in && object.check_out
      (object.check_out - object.check_in).to_i
    end
  end
end

