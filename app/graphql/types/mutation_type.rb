# frozen_string_literal: true

module Types
  class MutationType < Types::BaseObject
    description "Mutations for hotel booking system"

    field :create_guest, mutation: Mutations::CreateGuest
    field :create_booking, mutation: Mutations::CreateBooking
    field :update_booking, mutation: Mutations::UpdateBooking
    field :cancel_booking, mutation: Mutations::CancelBooking
  end
end
