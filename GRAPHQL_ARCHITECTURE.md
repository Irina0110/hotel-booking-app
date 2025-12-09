# Архитектура GraphQL в проекте

## Схема взаимодействия

```
┌─────────────────────────────────────────────────────────────┐
│                    Клиент (Postman/GraphiQL)                 │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       │ HTTP POST /graphql
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│              config/routes.rb                                │
│  POST /graphql → graphql#execute                             │
│  GET /graphiql → GraphiQL::Rails::Engine (dev only)         │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│          app/controllers/graphql_controller.rb               │
│  • Получает query и variables                                │
│  • Вызывает GraphQlSchema.execute()                          │
│  • Возвращает JSON результат                                 │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│          app/graphql/graph_ql_schema.rb                      │
│  • Главная схема GraphQL                                     │
│  • Связывает QueryType и MutationType                        │
│  • Настройки валидации и ограничений                         │
└──────────────────────┬──────────────────────────────────────┘
                       │
          ┌────────────┴────────────┐
          │                         │
          ▼                         ▼
┌──────────────────────┐  ┌──────────────────────┐
│  QueryType           │  │  MutationType        │
│  (Чтение данных)     │  │  (Изменение данных)  │
│                      │  │                      │
│  • hotels            │  │  • createGuest       │
│  • rooms             │  │  • createBooking     │
│  • guests            │  │  • updateBooking     │
│  • bookings          │  │  • cancelBooking     │
└──────────┬───────────┘  └──────────┬───────────┘
           │                         │
           │                         │
           ▼                         ▼
┌─────────────────────────────────────────────────────────────┐
│                    GraphQL Types                             │
│  • HotelType                                                 │
│  • RoomType                                                  │
│  • GuestType                                                 │
│  • BookingType                                               │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       │ Resolves to
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                    ActiveRecord Models                       │
│  • Hotel                                                    │
│  • Room                                                     │
│  • Guest                                                    │
│  • Booking                                                  │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       │ SQL Queries
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│              PostgreSQL Database                             │
│  Schema: public                                             │
│  Database: graph_ql                                         │
└─────────────────────────────────────────────────────────────┘
```

## Файловая структура GraphQL

```
app/graphql/
│
├── graph_ql_schema.rb          # Главная схема
│
├── types/                       # GraphQL типы данных
│   ├── base_object.rb          # Базовый класс для типов
│   ├── query_type.rb           # Все запросы (Queries)
│   ├── mutation_type.rb        # Все мутации (Mutations)
│   ├── hotel_type.rb           # Тип: Отель
│   ├── room_type.rb            # Тип: Номер
│   ├── guest_type.rb           # Тип: Гость
│   └── booking_type.rb         # Тип: Бронирование
│
├── mutations/                   # GraphQL мутации
│   ├── base_mutation.rb        # Базовый класс для мутаций
│   ├── create_guest.rb         # Создание гостя
│   ├── create_booking.rb       # Создание бронирования
│   ├── update_booking.rb       # Обновление бронирования
│   └── cancel_booking.rb       # Отмена бронирования
│
└── resolvers/                   # Резолверы (не используются в текущей версии)
    └── base_resolver.rb
```

## Поток выполнения запроса

### 1. Query (чтение данных)

```
1. Клиент → POST /graphql
   {
     "query": "query { hotels { id name } }"
   }

2. GraphqlController#execute
   - Получает query из params
   - Подготавливает variables
   - Создает context

3. GraphQlSchema.execute(query, ...)
   - Парсит GraphQL query
   - Определяет операцию (QueryType)

4. QueryType.hotels
   - Выполняет метод hotels()
   - Делает SQL запрос: Hotel.all

5. HotelType
   - Преобразует ActiveRecord объекты в GraphQL формат
   - Возвращает только запрошенные поля

6. Ответ JSON
   {
     "data": {
       "hotels": [
         { "id": "1", "name": "Grand Hotel" }
       ]
     }
   }
```

### 2. Mutation (изменение данных)

```
1. Клиент → POST /graphql
   {
     "query": "mutation { createBooking(...) { booking { id } } }"
   }

2. GraphqlController#execute
   - Аналогично Query

3. GraphQlSchema.execute(query, ...)
   - Определяет операцию (MutationType)

4. MutationType.createBooking
   - Находит мутацию Mutations::CreateBooking

5. CreateBooking#resolve
   - Валидирует входные данные
   - Создает/находит Guest
   - Создает Booking
   - Сохраняет в БД

6. BookingType
   - Возвращает созданный объект

7. Ответ JSON
   {
     "data": {
       "createBooking": {
         "booking": { "id": "1" },
         "errors": []
       }
     }
   }
```

## Ключевые места интеграции

### 1. Routes (config/routes.rb)
```ruby
# GraphQL endpoint
post "/graphql", to: "graphql#execute"

# GraphiQL интерфейс (только development)
mount GraphiQL::Rails::Engine, at: "/graphiql"
```

### 2. Controller (app/controllers/graphql_controller.rb)
```ruby
def execute
  result = GraphQlSchema.execute(
    query, 
    variables: variables, 
    context: context
  )
  render json: result
end
```

### 3. Schema (app/graphql/graph_ql_schema.rb)
```ruby
class GraphQlSchema < GraphQL::Schema
  mutation(Types::MutationType)
  query(Types::QueryType)
end
```

### 4. Query Type (app/graphql/types/query_type.rb)
```ruby
# Определение запроса
field :hotels, [Types::HotelType], null: true

# Резолвер (связь с БД)
def hotels
  Hotel.all  # ← ActiveRecord запрос к PostgreSQL
end
```

### 5. Types (app/graphql/types/*_type.rb)
```ruby
# Определение структуры данных
class HotelType < Types::BaseObject
  field :id, ID, null: false
  field :name, String, null: false
  # Автоматически маппится на модель Hotel
end
```

### 6. Mutations (app/graphql/mutations/*.rb)
```ruby
class CreateBooking < BaseMutation
  # Аргументы мутации
  argument :room_id, ID, required: true
  argument :check_in, GraphQL::Types::ISO8601Date, required: true
  
  # Что возвращает
  field :booking, Types::BookingType, null: true
  field :errors, [String], null: false
  
  # Логика выполнения
  def resolve(room_id:, check_in:, ...)
    booking = Booking.create(...)  # ← Сохранение в БД
    { booking: booking, errors: [] }
  end
end
```

## Связь с базой данных

Все GraphQL запросы в конечном итоге выполняют SQL запросы через ActiveRecord:

```ruby
# QueryType → ActiveRecord → PostgreSQL

def hotels(city: nil)
  hotels = Hotel.all                    # SELECT * FROM hotels
  hotels = hotels.where(city: city)     # WHERE city = ?
  hotels                                 # ← Возвращает ActiveRecord::Relation
end
```

GraphQL Type автоматически преобразует ActiveRecord объекты:

```ruby
# HotelType автоматически получает данные из Hotel model
field :name, String, null: false
# → hotel.name из объекта Hotel
```

## Особенности реализации

1. **Автоматический маппинг**: GraphQL типы автоматически маппятся на ActiveRecord модели
2. **Ленивая загрузка**: Связанные данные загружаются только если запрошены
3. **Валидация**: GraphQL валидирует запросы, ActiveRecord валидирует данные
4. **Обработка ошибок**: Ошибки возвращаются в структурированном формате

