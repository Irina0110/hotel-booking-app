# frozen_string_literal: true

module Mutations
  class CreateGuest < BaseMutation
    description "Create a new guest"

    argument :first_name, String, required: true
    argument :last_name, String, required: true
    argument :email, String, required: true
    argument :phone, String, required: true

    field :guest, Types::GuestType, null: true
    field :errors, [String], null: false

    def resolve(first_name:, last_name:, email:, phone:)
      guest = Guest.new(
        first_name: first_name,
        last_name: last_name,
        email: email,
        phone: phone
      )

      if guest.save
        {
          guest: guest,
          errors: []
        }
      else
        {
          guest: nil,
          errors: guest.errors.full_messages
        }
      end
    end
  end
end

