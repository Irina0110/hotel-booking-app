# Примеры GraphQL запросов для тестирования API

## Настройка

1. Убедитесь, что PostgreSQL запущен и настроен
2. Выполните миграции: `rails db:migrate`
3. Загрузите seed данные: `rails db:seed`
4. Запустите сервер: `rails server`

## Использование GraphiQL

Откройте в браузере: `http://localhost:3000/graphiql`

---

## Запросы (Queries)

### 1. Получить все отели

```graphql
query {
  hotels {
    id
    name
    address
    city
    country
    rating
  }
}
```

### 2. Получить отель по ID с номерами

```graphql
query {
  hotel(id: "1") {
    id
    name
    city
    rating
    rooms {
      id
      roomNumber
      roomType
      price
      capacity
    }
  }
}
```

### 3. Получить все номера

```graphql
query {
  rooms {
    id
    roomNumber
    roomType
    price
    capacity
    hotel {
      name
      city
    }
  }
}
```

### 4. Получить номера конкретного отеля

```graphql
query {
  rooms(hotelId: "1") {
    id
    roomNumber
    roomType
    price
    capacity
  }
}
```

### 5. Получить доступные номера на даты

```graphql
query {
  rooms(
    checkIn: "2024-12-10"
    checkOut: "2024-12-15"
    availableOnly: true
  ) {
    id
    roomNumber
    roomType
    price
    capacity
    hotel {
      name
      city
    }
    available(checkIn: "2024-12-10", checkOut: "2024-12-15")
  }
}
```

### 6. Получить все бронирования

```graphql
query {
  bookings {
    id
    checkIn
    checkOut
    status
    totalPrice
    nights
    room {
      roomNumber
      roomType
      hotel {
        name
      }
    }
    guest {
      fullName
      email
    }
  }
}
```

### 7. Получить бронирования гостя

```graphql
query {
  bookings(guestId: "1") {
    id
    checkIn
    checkOut
    status
    totalPrice
    room {
      roomNumber
      hotel {
        name
      }
    }
  }
}
```

### 8. Получить гостя по email

```graphql
query {
  guestByEmail(email: "ivan@example.com") {
    id
    fullName
    email
    phone
    bookings {
      id
      checkIn
      checkOut
      status
    }
  }
}
```

### 9. Комплексный запрос - отели с доступными номерами

```graphql
query {
  hotels {
    id
    name
    city
    rating
    rooms {
      id
      roomNumber
      roomType
      price
      available(checkIn: "2024-12-20", checkOut: "2024-12-25")
    }
  }
}
```

---

## Мутации (Mutations)

### 1. Создать нового гостя

```graphql
mutation {
  createGuest(
    firstName: "Петр"
    lastName: "Петров"
    email: "petr@example.com"
    phone: "+7-900-555-1234"
  ) {
    guest {
      id
      fullName
      email
      phone
    }
    errors
  }
}
```

### 2. Создать бронирование (с существующим гостем)

```graphql
mutation {
  createBooking(
    roomId: "1"
    guestId: "1"
    checkIn: "2024-12-20"
    checkOut: "2024-12-25"
    status: "confirmed"
  ) {
    booking {
      id
      checkIn
      checkOut
      status
      totalPrice
      nights
      room {
        roomNumber
        hotel {
          name
        }
      }
      guest {
        fullName
      }
    }
    errors
  }
}
```

### 3. Создать бронирование (с новым гостем по email)

```graphql
mutation {
  createBooking(
    roomId: "2"
    guestEmail: "newguest@example.com"
    firstName: "Анна"
    lastName: "Смирнова"
    phone: "+7-900-666-7890"
    checkIn: "2024-12-20"
    checkOut: "2024-12-22"
    status: "confirmed"
  ) {
    booking {
      id
      checkIn
      checkOut
      status
      totalPrice
      nights
      guest {
        id
        fullName
        email
      }
    }
    errors
  }
}
```

### 4. Обновить статус бронирования

```graphql
mutation {
  updateBooking(
    id: "1"
    status: "checked_in"
  ) {
    booking {
      id
      status
      checkIn
      checkOut
    }
    errors
  }
}
```

### 5. Отменить бронирование

```graphql
mutation {
  cancelBooking(id: "1") {
    booking {
      id
      status
    }
    errors
  }
}
```

### 6. Обновить даты бронирования

```graphql
mutation {
  updateBooking(
    id: "1"
    checkIn: "2024-12-22"
    checkOut: "2024-12-27"
  ) {
    booking {
      id
      checkIn
      checkOut
      totalPrice
      nights
    }
    errors
  }
}
```

---

## Примеры для Postman

### Query в Postman

```json
{
  "query": "query { hotels { id name city rating rooms { id roomNumber roomType price } } }"
}
```

### Mutation в Postman

```json
{
  "query": "mutation { createBooking(roomId: \"1\", guestId: \"1\", checkIn: \"2024-12-20\", checkOut: \"2024-12-25\", status: \"confirmed\") { booking { id status totalPrice } errors } }"
}
```

### С переменными в Postman

```json
{
  "query": "query($hotelId: ID!) { hotel(id: $hotelId) { id name rooms { id roomNumber price } } }",
  "variables": {
    "hotelId": "1"
  }
}
```

---

## Тестовые сценарии

### Сценарий 1: Полный цикл бронирования

1. Найти доступные номера:
```graphql
query {
  rooms(checkIn: "2024-12-20", checkOut: "2024-12-25", availableOnly: true) {
    id
    roomNumber
    price
    hotel { name }
  }
}
```

2. Создать гостя:
```graphql
mutation {
  createGuest(firstName: "Иван", lastName: "Иванов", email: "test@example.com", phone: "+7-900-111-2233") {
    guest { id fullName }
    errors
  }
}
```

3. Создать бронирование:
```graphql
mutation {
  createBooking(roomId: "1", guestId: "1", checkIn: "2024-12-20", checkOut: "2024-12-25", status: "confirmed") {
    booking { id totalPrice }
    errors
  }
}
```

4. Проверить статус:
```graphql
query {
  booking(id: "1") {
    id
    status
    room { roomNumber }
    guest { fullName }
  }
}
```

5. Обновить статус на checked_in:
```graphql
mutation {
  updateBooking(id: "1", status: "checked_in") {
    booking { id status }
    errors
  }
}
```

### Сценарий 2: Проверка доступности

1. Создать первое бронирование
2. Попытаться создать второе бронирование на те же даты - должно вернуть ошибку
3. Проверить доступность номера через query

### Сценарий 3: Фильтрация

1. Получить отели с фильтром по городу
2. Получить номера с фильтром по типу
3. Получить бронирования с фильтром по статусу

---

## Обработка ошибок

Все мутации возвращают поле `errors`, которое содержит массив сообщений об ошибках.

Пример ответа с ошибкой:
```json
{
  "data": {
    "createBooking": {
      "booking": null,
      "errors": [
        "Room is not available for the selected dates"
      ]
    }
  }
}
```

## Примечания

- Все даты должны быть в формате ISO 8601: `YYYY-MM-DD`
- ID передаются как строки
- Статусы бронирования: `pending`, `confirmed`, `cancelled`, `checked_in`, `checked_out`
- При создании бронирования автоматически рассчитывается общая стоимость на основе количества ночей

