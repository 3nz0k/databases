-- 1
select name, city from hotel;

-- 2
select last_name, first_name, city from client where last_name = 'White';

-- 3
select name, altitude from station where altitude < 1000;

-- 4
select number, capacity from room where capacity > 1;

-- 5
select last_name, city from client where not city = 'Londres';

-- 6
select name, city, category from hotel where city = 'Bretou' and category > 3;

-- 7
select s.name, h.name, h.category, h.city from station s join hotel h on s.id = h.station_id

-- 8
select h.name, h.category, h.city, r.number from hotel h join room r on h.id = r.hotel_id;

-- 9
select h.name, h.category, h.city, r.number from hotel h join room r on h.id = r.hotel_id where r.capacity > 1 and h.city = 'Bretou';

-- 10
select c.last_name, h.name, b.booking_date from client c join booking b on c.id = b.client_id join room r on r.id = b.room_id join hotel h on h.id = r.hotel_id;

-- 11
select s.name, h.name, r.number, r.capacity from station s join hotel h on s.id = h.station_id join room r on h.id = r.hotel_id;

-- 12
select c.last_name, h.name, b.stay_start_date, b.stay_end_date from booking b join room r on r.id = b.room_id join hotel h on h.id = r.hotel_id join client c on c.id = b.client_id;

-- 13
select count(h.name), s.name from hotel h join station s on s.id = h.station_id group by s.name;

-- 14
select count(r.number), s.name from hotel h join station s on s.id = h.station_id join room r on h.id = r.hotel_id group by s.name;

-- 15
select count(r.number), s.name from hotel h join station s on s.id = h.station_id join room r on h.id = r.hotel_id where r.capacity > 1 group by s.name;

-- 16
select h.name from hotel h join room r on h.id = r.hotel_id join booking b on r.id = b.room_id join client c on c.id = b.client_id where c.last_name = 'Squire';

-- 17
select avg(b.stay_end_date - b.stay_start_date), s.name from hotel h join room r on h.id = r.hotel_id join booking b on r.id = b.room_id  join station s on s.id = h.station_id group by s.name;