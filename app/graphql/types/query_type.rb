# frozen_string_literal: true

module Types
  class QueryType < Types::BaseObject
    field :node, Types::NodeType, null: true, description: "Fetches an object given its ID." do
      argument :id, ID, required: true, description: "ID of the object."
    end

    def node(id:)
      context.schema.object_from_id(id, context)
    end

    field :nodes, [Types::NodeType, null: true], null: true, description: "Fetches a list of objects given a list of IDs." do
      argument :ids, [ID], required: true, description: "IDs of the objects."
    end

    def nodes(ids:)
      ids.map { |id| context.schema.object_from_id(id, context) }
    end

    # Hotels queries
    field :hotels, [Types::HotelType], null: true, description: "List all hotels" do
      argument :city, String, required: false, description: "Filter by city"
      argument :country, String, required: false, description: "Filter by country"
      argument :min_rating, Integer, required: false, description: "Minimum rating"
    end

    field :hotel, Types::HotelType, null: true, description: "Find a hotel by ID" do
      argument :id, ID, required: true
    end

    # Rooms queries
    field :rooms, [Types::RoomType], null: true, description: "List all rooms" do
      argument :hotel_id, ID, required: false, description: "Filter by hotel ID"
      argument :room_type, String, required: false, description: "Filter by room type"
      argument :check_in, GraphQL::Types::ISO8601Date, required: false, description: "Check-in date for availability"
      argument :check_out, GraphQL::Types::ISO8601Date, required: false, description: "Check-out date for availability"
      argument :available_only, Boolean, required: false, default_value: false, description: "Show only available rooms"
    end

    field :room, Types::RoomType, null: true, description: "Find a room by ID" do
      argument :id, ID, required: true
    end

    # Guests queries
    field :guests, [Types::GuestType], null: true, description: "List all guests"
    field :guest, Types::GuestType, null: true, description: "Find a guest by ID" do
      argument :id, ID, required: true
    end

    field :guest_by_email, Types::GuestType, null: true, description: "Find a guest by email" do
      argument :email, String, required: true
    end

    # Bookings queries
    field :bookings, [Types::BookingType], null: true, description: "List all bookings" do
      argument :guest_id, ID, required: false, description: "Filter by guest ID"
      argument :room_id, ID, required: false, description: "Filter by room ID"
      argument :status, String, required: false, description: "Filter by status"
    end

    field :booking, Types::BookingType, null: true, description: "Find a booking by ID" do
      argument :id, ID, required: true
    end

    # Query resolvers
    def hotels(city: nil, country: nil, min_rating: nil)
      hotels = Hotel.all
      hotels = hotels.where(city: city) if city.present?
      hotels = hotels.where(country: country) if country.present?
      hotels = hotels.where('rating >= ?', min_rating) if min_rating.present?
      hotels
    end

    def hotel(id:)
      Hotel.find_by(id: id)
    end

    def rooms(hotel_id: nil, room_type: nil, check_in: nil, check_out: nil, available_only: false)
      rooms = Room.all
      rooms = rooms.where(hotel_id: hotel_id) if hotel_id.present?
      rooms = rooms.where(room_type: room_type) if room_type.present?
      
      if available_only && check_in && check_out
        rooms = Room.available(check_in, check_out)
        rooms = rooms.where(hotel_id: hotel_id) if hotel_id.present?
        rooms = rooms.where(room_type: room_type) if room_type.present?
      end
      
      rooms
    end

    def room(id:)
      Room.find_by(id: id)
    end

    def guests
      Guest.all
    end

    def guest(id:)
      Guest.find_by(id: id)
    end

    def guest_by_email(email:)
      Guest.find_by(email: email)
    end

    def bookings(guest_id: nil, room_id: nil, status: nil)
      bookings = Booking.all
      bookings = bookings.where(guest_id: guest_id) if guest_id.present?
      bookings = bookings.where(room_id: room_id) if room_id.present?
      bookings = bookings.where(status: status) if status.present?
      bookings.order(created_at: :desc)
    end

    def booking(id:)
      Booking.find_by(id: id)
    end
  end
end
