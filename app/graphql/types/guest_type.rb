# frozen_string_literal: true

module Types
  class GuestType < Types::BaseObject
    description "A guest who can make bookings"

    field :id, ID, null: false
    field :first_name, String, null: false
    field :last_name, String, null: false
    field :full_name, String, null: false
    field :email, String, null: false
    field :phone, String, null: false
    field :bookings, [Types::BookingType], null: true, description: "Bookings made by this guest"
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
  end
end

