# Hotel Booking System - GraphQL API

Проект системы бронирования номеров в отеле с использованием GraphQL и Rails.

## Возможности

- Полноценный GraphQL API для управления отелями, номерами, гостями и бронированиями
- GraphiQL интерфейс для тестирования и отладки запросов
- Интеграция с PostgreSQL базой данных
- Валидация данных на уровне моделей
- Проверка доступности номеров при бронировании

## Требования

- Ruby >= 3.0.0
- Rails >= 8.0
- PostgreSQL
- Bundler

## Установка

1. Установите зависимости:
```bash
bundle install
```

2. Настройте базу данных:
Отредактируйте `config/database.yml` при необходимости для вашей PostgreSQL конфигурации.

3. Создайте базу данных:
```bash
rails db:create
```

4. Выполните миграции:
```bash
rails db:migrate
```

5. Загрузите тестовые данные:
```bash
rails db:seed
```

6. Запустите сервер:
```bash
rails server
```

## Доступ к API

- **GraphQL Endpoint**: `http://localhost:3000/graphql`
- **GraphiQL Interface**: `http://localhost:3000/graphiql` (только в режиме разработки)

## Структура проекта

### Модели

- **Hotel** - отели с информацией о названии, адресе, городе, стране и рейтинге
- **Room** - номера в отелях с типом, ценой, вместимостью
- **Guest** - гости, которые могут делать бронирования
- **Booking** - бронирования номеров с датами заезда/выезда и статусом

### GraphQL Запросы (Queries)

#### Получить список отелей
```graphql
query {
  hotels {
    id
    name
    city
    country
    rating
    rooms {
      id
      roomNumber
      roomType
      price
    }
  }
}
```

#### Получить доступные номера
```graphql
query {
  rooms(
    hotelId: "1"
    checkIn: "2024-12-01"
    checkOut: "2024-12-05"
    availableOnly: true
  ) {
    id
    roomNumber
    roomType
    price
    capacity
    available(checkIn: "2024-12-01", checkOut: "2024-12-05")
  }
}
```

#### Получить бронирования гостя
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

### GraphQL Мутации (Mutations)

#### Создать гостя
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

#### Создать бронирование
```graphql
mutation {
  createBooking(
    roomId: "1"
    guestEmail: "ivan@example.com"
    firstName: "Иван"
    lastName: "Иванов"
    phone: "+7-900-123-4567"
    checkIn: "2024-12-10"
    checkOut: "2024-12-15"
    status: "confirmed"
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

#### Отменить бронирование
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

#### Обновить статус бронирования
```graphql
mutation {
  updateBooking(
    id: "1"
    status: "checked_in"
  ) {
    booking {
      id
      status
    }
    errors
  }
}
```

## Отладка

### Использование GraphiQL

1. Откройте браузер и перейдите на `http://localhost:3000/graphiql`
2. Используйте левую панель для написания запросов
3. Нажмите кнопку "Execute" для выполнения запроса
4. Результаты отобразятся в правой панели

### Использование Postman

1. Создайте новый POST запрос
2. URL: `http://localhost:3000/graphql`
3. Headers:
   - `Content-Type: application/json`
4. Body (raw JSON):
```json
{
  "query": "query { hotels { id name city rating } }"
}
```

Для мутаций:
```json
{
  "query": "mutation { createGuest(firstName: \"Иван\", lastName: \"Иванов\", email: \"ivan@example.com\", phone: \"+7-900-123-4567\") { guest { id fullName } errors } }"
}
```

## Статусы бронирований

- `pending` - ожидает подтверждения
- `confirmed` - подтверждено
- `checked_in` - гость заехал
- `checked_out` - гость выехал
- `cancelled` - отменено

## Особенности реализации

- Автоматический расчет общей стоимости бронирования на основе количества ночей
- Проверка доступности номера перед созданием бронирования
- Валидация дат (дата выезда должна быть после даты заезда)
- Автоматическое создание гостя при бронировании, если его email указан
- Scope для поиска доступных номеров

## Тестирование

После загрузки seed данных вы можете протестировать следующие запросы:

1. Получить все отели с номерами
2. Найти доступные номера для конкретных дат
3. Создать новое бронирование
4. Обновить статус бронирования
5. Отменить бронирование
