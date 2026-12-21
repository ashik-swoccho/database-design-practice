# EventHive Event Booking System

## Project Overview
EventHive is a PostgreSQL database project for an event booking platform.  
Organizers create events with a fixed number of seats and a ticket price, and users book tickets for those events. The database answers practical questions for an organizer, such as the full booking history, which events have never been booked, which tech events still have seats, and how much each popular event has earned.

The project shows relational design (primary keys, foreign keys, constraints) together with four core SQL query types: joins, existence checks, filtering and grouped reports.

---

## Design Considerations
- The database has three tables: users, events and bookings.
- A user can be an `attendee` (the default) or an `organizer`. Both roles can book tickets, but an organizer can only book events run by someone else.
- One booking can cover several tickets, and a user can book the same event more than once.
- A booking's `total_price` is calculated at booking time (tickets × ticket price) and stored. If the event's price changes later, old bookings keep their original total.
- A confirmed booking reduces the event's `available_seats`. A booking is rejected if there are not enough seats.
- Cancelling a booking restores its seats but keeps the row, so the booking history is never lost. Cancelled bookings are excluded from ticket sales and revenue.
- `available_seats` always stays between zero and `total_seats`, and starts equal to `total_seats` when an event is created.
- Roles and booking statuses use VARCHAR columns with CHECK constraints, so the allowed values are clear and easy to change.
- Money is stored as DECIMAL(10,2), and the event date is TIMESTAMPTZ so that time zones (such as Dhaka, +06) are handled correctly.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically. `updated_at` is refreshed whenever a row changes.

---

## Database Tables

### Users Table
Stores everyone who uses EventHive, both attendees and organizers.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table
Stores the events that organizers create.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because different events can share a title)
- description (required)
- category (required, for example tech, music or workshop)
- date (required, date and time with time zone)
- location (required)
- total_seats (required, greater than 0)
- available_seats (required, between 0 and total_seats, starts equal to total_seats)
- price (required, 0 or more, two decimal places, price per ticket)
- organizer_id (Foreign Key referencing Users)
- created_at, updated_at

---

### Bookings Table
Stores every booking a user makes for an event. It links users and events.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (required, at least 1)
- total_price (required, 0 or more, fixed at booking time)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events (organizes) | 1:N | N:1 | An organizer can run zero or more events. Each event has exactly one organizer (`events.organizer_id`). |
| User → Bookings (makes) | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user (`bookings.attendee_id`). |
| Event → Bookings (receives) | 1:N | N:1 | An event can receive zero or more bookings. Each booking is for one event (`bookings.event_id`). |
| Users ↔ Events (attendance) | M:N | M:N | A user can attend many events and an event can have many attendees. The bookings table sits in the middle and holds the extra data: tickets, total price and status. |

The organizer relationship is separate from attendance. It links an event to the user who runs it, not to the people who book it.

---

## ERD
[EventHive ERD](https://drawsql.app/teams/ashik-workspace/diagrams/event-hive#)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment (`-- Query 1` to `-- Query 4`).

---

### Query 1: INNER JOIN
Requirement:  
Show every booking with the attendee's name, the event's ID and title, the number of tickets, the original total and the status, ordered by booking ID.

Explanation:  
The bookings table is joined to users through attendee_id and to events through event_id, both with INNER JOIN.  
Because of the foreign keys, every booking has a valid user and a valid event, so no booking is lost in the join.  
Cancelled bookings are included because there is no filter on status. ORDER BY booking ID gives the required order.

---

### Query 2: NOT EXISTS
Requirement:  
Find events that have never received a booking.

Explanation:  
For each event, the inner SELECT looks for any row in bookings with that event's ID.  
NOT EXISTS keeps the event only when that search finds nothing.  
The inner query does not filter on status, so an event whose only bookings were cancelled still has booking history and is not listed. The result is sorted by event ID.

---

### Query 3: WHERE
Requirement:  
List tech events that still have at least one seat and start on or after 1 February 2027 at 09:00 in Dhaka (`2027-02-01 09:00:00+06`).

Explanation:  
Three conditions are joined with AND: the category is tech, available_seats is at least 1, and the date is on or after the fixed cutoff (the cutoff itself is included).  
The cutoff includes the +06 time zone offset, so the comparison is correct no matter what time zone the database uses.  
A future tech event with no seats left is filtered out. The result is sorted by start time, then by event ID.

---

### Query 4: GROUP BY and HAVING
Requirement:  
Report events with more than two confirmed bookings, showing the number of confirmed bookings, tickets sold and revenue.

Explanation:  
WHERE removes cancelled bookings before grouping happens, because WHERE filters individual rows.  
GROUP BY event ID makes one group per event, which keeps two events with the same title separate.  
COUNT gives the number of confirmed bookings, and SUM adds up the tickets and the stored total prices.  
HAVING then removes groups with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated.  
The result is sorted by revenue (highest first). Events with the same revenue are sorted by event ID (smallest first).

---

## Key Features
- Three-table design with primary keys, foreign keys, and UNIQUE, NOT NULL, DEFAULT and CHECK constraints
- Ticket price stored at booking time, so price changes never alter past bookings
- Seat availability kept between zero and capacity, with cancellations restoring seats
- Booking history kept even after cancellation
- Uses INNER JOIN, NOT EXISTS, WHERE, AND, ORDER BY, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against the sample dataset (5 users, 7 events, 15 bookings), matching the expected results

---

## Viva Video
Viva video link: ( https://drive.google.com/drive/u/0/folders/13QfkcCe0f6PJQuFgUWjqQkSW9ObTTB-u )

---

## Conclusion
EventHive shows how an event booking platform can be modelled with three related tables, and how joins, existence checks, filters and grouped reports turn that data into useful information for organizers.
