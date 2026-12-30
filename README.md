# EventHive

> **Batch 8 · Assignment 3 · PostgreSQL**

EventHive is a PostgreSQL database project for event organizers and ticket bookings. It stores users, events, and bookings, and answers practical questions such as which events have never received a booking and how much each popular event has earned.

The project demonstrates relational design, primary and foreign keys, constraints, joins, existence checks, filtering, grouping, and aggregate reports.

---

## Design Considerations

- The database has three tables: `users`, `events`, and `bookings`.
- A user can make many bookings and organize many events. Each booking belongs to one user and one event.
- A user and an event have a many-to-many relationship through the `bookings` table.
- Users are either `attendee` or `organizer`. The default role is `attendee`.
- An organizer cannot book tickets for an event they organize.
- Event titles do not need to be unique.
- Event capacity must be positive. Available seats must stay between zero and the event's total seats.
- Booking prices are stored with two decimal places and are allowed to be zero or greater.
- A confirmed booking reduces available seats. A cancellation keeps the booking history and restores its seats.
- `total_price` stores the booking-time ticket total, so later event price changes do not alter earlier bookings.
- Cancelled bookings are excluded from ticket sales and revenue.
- Every table has an automatically populated `created_at` timestamp and an `updated_at` timestamp that is refreshed when a row changes.

---

## Database Tables

### Users Table

Stores all attendee and organizer accounts.

Attributes:

- `id` - Primary key, automatically generated
- `name` - Required
- `email` - Unique and required
- `password` - Required, stored as a hash
- `role` - `attendee` or `organizer`, default `attendee`
- `created_at` - Required, automatically populated
- `updated_at` - Required, refreshed on changes

### Events Table

Stores event details and seating availability.

Attributes:

- `id` - Primary key, automatically generated
- `title` - Required, not unique
- `description` - Required
- `category` - Required
- `date` - Required event date and time
- `location` - Required
- `total_seats` - Required, greater than zero
- `available_seats` - Required, between zero and `total_seats`
- `price` - Required, zero or greater, with two decimal places
- `organizer_id` - Foreign key referencing `users.id`
- `created_at` - Required, automatically populated
- `updated_at` - Required, refreshed on changes

### Bookings Table

Stores every ticket booking and links users with events.

Attributes:

- `id` - Primary key, automatically generated
- `event_id` - Foreign key referencing `events.id`
- `attendee_id` - Foreign key referencing `users.id`
- `tickets_booked` - Required, greater than zero
- `total_price` - Required booking-time total, with two decimal places
- `status` - `confirmed` or `cancelled`, default `confirmed`
- `created_at` - Required, automatically populated
- `updated_at` - Required, refreshed on changes

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User organizes events | 1:N | N:1 | An organizer can run zero or more events. Each event has exactly one organizer. |
| User makes bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to exactly one user. |
| Event receives bookings | 1:N | N:1 | An event can receive zero or more bookings. Each booking belongs to exactly one event. |
| User attends events | M:N | M:N | A user can attend many events, and an event can have many users. The `bookings` table represents this relationship. |

The organizer relationship is separate from the attendance relationship.

---

## ERD

[View the EventHive ERD](https://drawsql.app/teams/fahad-pramanik/diagrams/eventhive)

---

## Database Schema

The complete PostgreSQL table definitions are in [`schema.sql`](./schema.sql). The schema includes both enum types, primary and foreign keys, uniqueness and range constraints, default values, timestamp columns, and indexes.

---

## SQL Reports

All four required reports are in [`queries.sql`](./queries.sql), in assignment order.

### Query 1: Booking History

Uses `INNER JOIN` across `bookings`, `users`, and `events`. It returns every booking, including cancelled bookings, with the attendee name and event title. Sorting by booking ID gives the required lowest-to-highest order.

### Query 2: Events with No Booking History

Uses `NOT EXISTS` to check whether an event has any booking record. An event with only cancelled bookings still has booking history and is therefore not listed.

### Query 3: Available Tech Events

Uses `WHERE` and `AND` to filter for the `tech` category, at least one available seat, and a start time on or after `2027-02-01 09:00:00+06`. Results are sorted by event start time and then event ID.

### Query 4: Ticket Sales and Revenue

Uses `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, and `SUM` to report only events with more than two confirmed bookings. Grouping by event ID keeps events with the same title separate. Revenue is sorted from highest to lowest, with event ID ascending for ties.

---

## Key Features

- Three-table relational design with proper primary and foreign keys
- Unique user email addresses
- Enum-based user roles and booking statuses
- Event capacity and availability constraints
- Booking-time price snapshot stored in `total_price`
- Cancelled-booking history preserved
- INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT, and SUM reports
- Required output column names and sorting rules

