-- =====================================================================
-- Domain 5: LOGISTICS / PARCEL DELIVERY (10 tables)
-- PostgreSQL-compatible DDL.
-- =====================================================================

CREATE TABLE depots (
    depot_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    depot_code      VARCHAR(32) NOT NULL UNIQUE,
    city            VARCHAR(80) NOT NULL,
    postal_code     VARCHAR(16) NOT NULL
);

CREATE TABLE vehicles (
    vehicle_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    depot_id        BIGINT NOT NULL REFERENCES depots(depot_id),
    registration    VARCHAR(32) NOT NULL UNIQUE,
    capacity_kg     INT NOT NULL CHECK (capacity_kg > 0)
);

CREATE TABLE drivers (
    driver_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    depot_id        BIGINT NOT NULL REFERENCES depots(depot_id),
    full_name       VARCHAR(120) NOT NULL,
    license_number  VARCHAR(32) NOT NULL UNIQUE
);

CREATE TABLE routes (
    route_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    driver_id       BIGINT NOT NULL REFERENCES drivers(driver_id),
    vehicle_id      BIGINT NOT NULL REFERENCES vehicles(vehicle_id),
    service_date    DATE NOT NULL
);

CREATE TABLE route_stops (
    stop_id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    route_id        BIGINT NOT NULL REFERENCES routes(route_id),
    stop_order      INT NOT NULL CHECK (stop_order > 0),
    street_address  VARCHAR(200) NOT NULL,
    city            VARCHAR(80) NOT NULL,
    UNIQUE (route_id, stop_order)
);

CREATE TABLE shippers (
    shipper_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_name    VARCHAR(120) NOT NULL,
    email           VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE shipments (
    shipment_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shipper_id      BIGINT NOT NULL REFERENCES shippers(shipper_id),
    stop_id         BIGINT NOT NULL REFERENCES route_stops(stop_id),
    tracking_number VARCHAR(40) NOT NULL UNIQUE,
    service_level   VARCHAR(16) NOT NULL CHECK (service_level IN ('STANDARD','EXPRESS','OVERNIGHT'))
);

CREATE TABLE parcels (
    parcel_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shipment_id     BIGINT NOT NULL REFERENCES shipments(shipment_id),
    weight_grams    INT NOT NULL CHECK (weight_grams > 0),
    fragile         BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE shipment_events (
    event_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shipment_id     BIGINT NOT NULL REFERENCES shipments(shipment_id),
    status          VARCHAR(20) NOT NULL CHECK (status IN ('COLLECTED','IN_TRANSIT','OUT_FOR_DELIVERY','DELIVERED','RETURNED')),
    recorded_at     TIMESTAMP NOT NULL
);

CREATE TABLE delivery_proofs (
    shipment_id     BIGINT PRIMARY KEY REFERENCES shipments(shipment_id),
    received_by     VARCHAR(120) NOT NULL,
    delivered_at    TIMESTAMP NOT NULL
);
