CREATE TYPE user_role AS ENUM (
    'attendee',
    'organizer'
);

CREATE TYPE booking_status AS ENUM (
    'confirmed',
    'cancelled'
);

CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    role user_role NOT NULL DEFAULT 'attendee',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE events (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    category TEXT NOT NULL,
    date TIMESTAMPTZ NOT NULL,
    location TEXT NOT NULL,
    total_seats INTEGER NOT NULL CHECK (total_seats > 0),
    available_seats INTEGER NOT NULL,
    price NUMERIC(12, 2) NOT NULL CHECK (price >= 0),
    organizer_id BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_events_organizer
        FOREIGN KEY (organizer_id)
        REFERENCES users(id),

    CONSTRAINT chk_available_seats
        CHECK (available_seats BETWEEN 0 AND total_seats)
);

CREATE TABLE bookings (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    event_id BIGINT NOT NULL,
    attendee_id BIGINT NOT NULL,
    tickets_booked INTEGER NOT NULL CHECK (tickets_booked > 0),
    total_price NUMERIC(12, 2) NOT NULL CHECK (total_price >= 0),
    status booking_status NOT NULL DEFAULT 'confirmed',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_bookings_event
        FOREIGN KEY (event_id)
        REFERENCES events(id),

    CONSTRAINT fk_bookings_attendee
        FOREIGN KEY (attendee_id)
        REFERENCES users(id)
);

CREATE INDEX idx_events_organizer_id
    ON events(organizer_id);

CREATE INDEX idx_events_date
    ON events(date);

CREATE INDEX idx_events_category
    ON events(category);

CREATE INDEX idx_bookings_event_id
    ON bookings(event_id);

CREATE INDEX idx_bookings_attendee_id
    ON bookings(attendee_id);

CREATE INDEX idx_bookings_status
    ON bookings(status);
