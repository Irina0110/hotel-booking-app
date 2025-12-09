# frozen_string_literal: true

module Types
  class HotelType < Types::BaseObject
    description "A hotel in the system"

    field :id, ID, null: false
    field :name, String, null: false
    field :address, String, null: false
    field :city, String, null: false
    field :country, String, null: false
    field :rating, Integer, null: false
    field :rooms, [Types::RoomType], null: true, description: "Rooms in this hotel"
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
  end
end

