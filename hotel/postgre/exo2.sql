-- Vues SQL et accès restreint à la BDD
-- 2.1
CREATE OR REPLACE VIEW booking_client
AS
SELECT
b.booking_date,
b.stay_start_date,
b.stay_end_date,
c.last_name,
c.first_name
FROM booking b JOIN client c ON b.client_id = c.id;

select * from booking_client;

-- 2.2
CREATE OR REPLACE VIEW room_hotel_station
AS
SELECT
r.number,
h.name AS "Hotel Name",
s.name AS "Station Name"
FROM room r JOIN hotel h ON r.hotel_id = h.id JOIN station s ON h.station_id = s.id;

select * from room_hotel_station;

-- 2.3
CREATE OR REPLACE VIEW booking_client_hotel
AS
SELECT
b.booking_date,
b.stay_start_date,
b.stay_end_date,
c.last_name,
c.first_name,
h.name
FROM booking b JOIN room r ON b.room_id = r.id JOIN hotel h ON r.hotel_id = h.id JOIN client c ON b.client_id = c.id;

select * from booking_client_hotel;

-- 3
-- 1
CREATE ROLE application_admin WITH LOGIN PASSWORD 'thisismypassword';

-- 2 Voir capture (image.png)

-- 3 Quand on essaye de faire un select sur la table booking, nous avons une erreur avec marqué : Permission denied for table booking.

-- 4 
GRANT SELECT, INSERT, UPDATE, DELETE ON booking, client, hotel, room TO application_admin;

-- 5 Quand on effectue des requêtes, cela fonctionne

-- 6
CREATE ROLE application_client WITH LOGIN PASSWORD 'thisisanotherpassword';

-- 7
GRANT SELECT ON room_hotel_station TO application_client;

-- 8 On peut lire que la table room_hotel_station comme ce qui a été prévu