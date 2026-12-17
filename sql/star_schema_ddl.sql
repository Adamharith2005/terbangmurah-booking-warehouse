CREATE TABLE Dim_Date (
    date_key          INT          PRIMARY KEY,      -- surrogate key, e.g. 20261208
    full_date         DATE         NOT NULL UNIQUE,
    day_of_month      INT          NOT NULL,
    day_name          VARCHAR(10)  NOT NULL,
    month             INT          NOT NULL,
    month_name        VARCHAR(10)  NOT NULL,
    quarter           INT          NOT NULL,
    year              INT          NOT NULL,
    is_weekend        BOOLEAN      NOT NULL,
    is_school_holiday BOOLEAN      NOT NULL
);

CREATE TABLE Dim_Customer (
    customer_key   INT          PRIMARY KEY,         -- surrogate key
    customer_id    VARCHAR(20)  NOT NULL,            -- natural key from CRM
    age_group      VARCHAR(10),
    state          VARCHAR(30),
    loyalty_tier   VARCHAR(10)  NOT NULL,            -- Basic / Silver / Gold
    effective_from DATE         NOT NULL,            -- SCD Type 2
    effective_to   DATE,                             -- NULL for the current row
    is_current     BOOLEAN      NOT NULL
);

CREATE TABLE Dim_Route (
    route_key           INT          PRIMARY KEY,
    route_code          VARCHAR(10)  NOT NULL UNIQUE, -- e.g. KUL-PEN
    origin_airport      CHAR(3)      NOT NULL,
    destination_airport CHAR(3)      NOT NULL,
    distance_km         INT,
    is_domestic         BOOLEAN      NOT NULL
);

CREATE TABLE Dim_Channel (
    channel_key  INT          PRIMARY KEY,
    channel_name VARCHAR(10)  NOT NULL,              -- App / Web / Agent
    device_type  VARCHAR(10)                         -- Mobile / Desktop / N/A
);

CREATE TABLE Dim_FareClass (
    fare_class_key   INT          PRIMARY KEY,
    fare_class       VARCHAR(10)  NOT NULL,          -- Promo / Economy / Flex
    is_refundable    BOOLEAN      NOT NULL,
    baggage_included BOOLEAN      NOT NULL
);

CREATE TABLE Fact_Booking (
    booking_ref               VARCHAR(10)   PRIMARY KEY,  -- degenerate dimension (PNR)
    booking_date_key          INT           NOT NULL REFERENCES Dim_Date(date_key),
    departure_date_key        INT           NOT NULL REFERENCES Dim_Date(date_key),
    customer_key              INT           NOT NULL REFERENCES Dim_Customer(customer_key),
    route_key                 INT           NOT NULL REFERENCES Dim_Route(route_key),
    channel_key               INT           NOT NULL REFERENCES Dim_Channel(channel_key),
    fare_class_key            INT           NOT NULL REFERENCES Dim_FareClass(fare_class_key),
    fare_amount               DECIMAL(10,2) NOT NULL CHECK (fare_amount >= 0),
    ancillary_amount          DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (ancillary_amount >= 0),
    num_passengers            INT           NOT NULL CHECK (num_passengers >= 1),
    cancelled_flag            SMALLINT      NOT NULL CHECK (cancelled_flag IN (0, 1)),
    points_balance_at_booking INT           CHECK (points_balance_at_booking >= 0),
    discount_pct              DECIMAL(5,2)  CHECK (discount_pct BETWEEN 0 AND 100)
);
