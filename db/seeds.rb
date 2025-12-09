# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Clear existing data
Booking.destroy_all
Room.destroy_all
Guest.destroy_all
Hotel.destroy_all

# Create Hotels
hotel1 = Hotel.create!(
  name: "Grand Hotel Moscow",
  address: "Kremlin Square 1",
  city: "Moscow",
  country: "Russia",
  rating: 5
)

hotel2 = Hotel.create!(
  name: "Seaside Resort",
  address: "Beach Road 123",
  city: "Sochi",
  country: "Russia",
  rating: 4
)

hotel3 = Hotel.create!(
  name: "City Center Hotel",
  address: "Main Street 456",
  city: "Saint Petersburg",
  country: "Russia",
  rating: 3
)

# Create Rooms for Hotel 1
room1_1 = Room.create!(
  hotel: hotel1,
  room_number: "101",
  room_type: "Standard",
  price: 5000.00,
  capacity: 2,
  description: "Cozy standard room with city view"
)

room1_2 = Room.create!(
  hotel: hotel1,
  room_number: "201",
  room_type: "Deluxe",
  price: 8000.00,
  capacity: 2,
  description: "Spacious deluxe room with balcony"
)

room1_3 = Room.create!(
  hotel: hotel1,
  room_number: "301",
  room_type: "Suite",
  price: 15000.00,
  capacity: 4,
  description: "Luxurious suite with living room"
)

# Create Rooms for Hotel 2
room2_1 = Room.create!(
  hotel: hotel2,
  room_number: "101",
  room_type: "Standard",
  price: 4000.00,
  capacity: 2,
  description: "Standard room with sea view"
)

room2_2 = Room.create!(
  hotel: hotel2,
  room_number: "201",
  room_type: "Deluxe",
  price: 7000.00,
  capacity: 3,
  description: "Deluxe room with balcony and sea view"
)

# Create Rooms for Hotel 3
room3_1 = Room.create!(
  hotel: hotel3,
  room_number: "101",
  room_type: "Standard",
  price: 3000.00,
  capacity: 2,
  description: "Affordable standard room"
)

room3_2 = Room.create!(
  hotel: hotel3,
  room_number: "202",
  room_type: "Standard",
  price: 3200.00,
  capacity: 2,
  description: "Standard room with better amenities"
)

# Create Guests
guest1 = Guest.create!(
  first_name: "Иван",
  last_name: "Иванов",
  email: "ivan@example.com",
  phone: "+7-900-123-4567"
)

guest2 = Guest.create!(
  first_name: "Мария",
  last_name: "Петрова",
  email: "maria@example.com",
  phone: "+7-900-234-5678"
)

guest3 = Guest.create!(
  first_name: "Алексей",
  last_name: "Сидоров",
  email: "alexey@example.com",
  phone: "+7-900-345-6789"
)

# Create Bookings
Booking.create!(
  room: room1_1,
  guest: guest1,
  check_in: Date.today + 5.days,
  check_out: Date.today + 7.days,
  status: "confirmed",
  total_price: 10000.00
)

Booking.create!(
  room: room1_2,
  guest: guest2,
  check_in: Date.today + 10.days,
  check_out: Date.today + 12.days,
  status: "pending",
  total_price: 16000.00
)

Booking.create!(
  room: room2_1,
  guest: guest3,
  check_in: Date.today - 2.days,
  check_out: Date.today + 1.day,
  status: "checked_in",
  total_price: 12000.00
)

puts "Seed data created successfully!"
puts "- Hotels: #{Hotel.count}"
puts "- Rooms: #{Room.count}"
puts "- Guests: #{Guest.count}"
puts "- Bookings: #{Booking.count}"
