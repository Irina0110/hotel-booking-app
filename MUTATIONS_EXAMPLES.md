# Примеры мутаций для GraphQL панели

Готовые примеры запросов для использования в GraphiQL или другой GraphQL панели.

---

## 1. Создать нового гостя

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
      firstName
      lastName
      fullName
      email
      phone
      createdAt
    }
    errors
  }
}
```

**Минимальный вариант:**
```graphql
mutation {
  createGuest(
    firstName: "Иван"
    lastName: "Иванов"
    email: "ivan@example.com"
    phone: "+7-900-123-4567"
  ) {
    guest {
      id
      fullName
      email
    }
    errors
  }
}
```

---

## 2. Создать бронирование (с существующим гостем по ID)

```graphql
mutation {
  createBooking(
    roomId: "8"
    guestId: "1"
    checkIn: "2025-12-20"
    checkOut: "2025-12-25"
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
        id
        roomNumber
        roomType
        price
        hotel {
          id
          name
          city
        }
      }
      guest {
        id
        fullName
        email
        phone
      }
    }
    errors
  }
}
```

**Минимальный вариант:**
```graphql
mutation {
  createBooking(
    roomId: "1"
    guestId: "1"
    checkIn: "2024-12-20"
    checkOut: "2024-12-25"
  ) {
    booking {
      id
      checkIn
      checkOut
      status
      totalPrice
      nights
    }
    errors
  }
}
```

---

## 3. Создать бронирование (с новым гостем по email)

```graphql
mutation {
  createBooking(
    roomId: "2"
    guestEmail: "anna@example.com"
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
      room {
        roomNumber
        roomType
        hotel {
          name
          city
        }
      }
      guest {
        id
        fullName
        email
        phone
      }
    }
    errors
  }
}
```

**Минимальный вариант (гость будет создан автоматически):**
```graphql
mutation {
  createBooking(
    roomId: "2"
    guestEmail: "newguest@example.com"
    checkIn: "2024-12-20"
    checkOut: "2024-12-22"
  ) {
    booking {
      id
      status
      totalPrice
    }
    errors
  }
}
```

---

## 4. Обновить статус бронирования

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
      totalPrice
      guest {
        fullName
      }
      room {
        roomNumber
        hotel {
          name
        }
      }
    }
    errors
  }
}
```

**Обновить даты бронирования:**
```graphql
mutation {
  updateBooking(
    id: "1"
    checkIn: "2024-12-21"
    checkOut: "2024-12-26"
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

**Обновить статус и даты:**
```graphql
mutation {
  updateBooking(
    id: "1"
    status: "checked_out"
    checkOut: "2024-12-24"
  ) {
    booking {
      id
      status
      checkIn
      checkOut
      totalPrice
    }
    errors
  }
}
```

---

## 5. Отменить бронирование

```graphql
mutation {
  cancelBooking(id: "1") {
    booking {
      id
      status
      checkIn
      checkOut
      guest {
        fullName
        email
      }
      room {
        roomNumber
        hotel {
          name
        }
      }
    }
    errors
  }
}
```

**Минимальный вариант:**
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

---

## Примеры с переменными (для GraphiQL)

### Создать гостя с переменными

**Query Variables:**
```json
{
  "firstName": "Мария",
  "lastName": "Козлова",
  "email": "maria@example.com",
  "phone": "+7-900-777-8888"
}
```

**Query:**
```graphql
mutation CreateGuest($firstName: String!, $lastName: String!, $email: String!, $phone: String!) {
  createGuest(
    firstName: $firstName
    lastName: $lastName
    email: $email
    phone: $phone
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

---

### Создать бронирование с переменными

**Query Variables:**
```json
{
  "roomId": "1",
  "guestId": "1",
  "checkIn": "2024-12-20",
  "checkOut": "2024-12-25",
  "status": "confirmed"
}
```

**Query:**
```graphql
mutation CreateBooking(
  $roomId: ID!
  $guestId: ID
  $checkIn: ISO8601Date!
  $checkOut: ISO8601Date!
  $status: String
) {
  createBooking(
    roomId: $roomId
    guestId: $guestId
    checkIn: $checkIn
    checkOut: $checkOut
    status: $status
  ) {
    booking {
      id
      checkIn
      checkOut
      status
      totalPrice
      nights
    }
    errors
  }
}
```

---

## Статусы бронирования

Доступные значения для поля `status`:
- `"pending"` - ожидает подтверждения (по умолчанию)
- `"confirmed"` - подтверждено
- `"checked_in"` - заселен
- `"checked_out"` - выселен
- `"cancelled"` - отменено

---

## Примечания

1. **Формат дат**: Используйте формат ISO8601: `"YYYY-MM-DD"` (например, `"2024-12-20"`)

2. **ID**: Все ID передаются как строки (например, `"1"`, а не `1`)

3. **Обязательные поля**:
   - `createGuest`: все поля обязательны
   - `createBooking`: обязательны `roomId`, `checkIn`, `checkOut`; требуется либо `guestId`, либо `guestEmail`
   - `updateBooking`: обязателен `id`, остальные поля опциональны
   - `cancelBooking`: обязателен `id`

4. **Обработка ошибок**: Все мутации возвращают поле `errors` - массив строк с описанием ошибок, если они возникли

5. **Автоматическое создание гостя**: При использовании `guestEmail` в `createBooking`, если гость с таким email не существует, он будет создан автоматически
