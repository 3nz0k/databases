-- Grand 1
-- 1.1
-- La table order_line correspond à la ligne de la facture

-- 1.2
-- La colonne order_id correspond à la clef étrangère de la table customer_order ce qu'il permet de relier les deux tables

-- Grand 2
-- 1
-- Il faut installer l'extension pgcrypto grâce à cette requête :
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Ensuite voici la requête à faire
select * from client where password = encode(digest('test11', 'sha1'), 'hex');

-- 2
select last_name from order_line group by last_name having count(distinct(order_id)) > 1;

-- 3
update order_line set total_price = (quantity * unit_price);

-- 4
select sum(ol.total_price) as total, co.purchase_date, c.last_name, c.first_name from order_line ol join customer_order co on ol.order_id = co.id join client c on co.client_id=c.id group by co.purchase_date, c.last_name, c.first_name;

-- 5
select sum(o.total_price) from order_line o join customer_order c on o.order_id = c.id group by extract(month from c.purchase_date);

-- 6
select c.last_name, sum(ol.total_price) from client c join customer_order co on c.id = co.client_id join order_line ol on co.id = ol.order_id group by c.id order by sum(ol.total_price) desc limit 10;

-- 7
select sum(ol.total_price) as TotalPerDay from order_line ol join customer_order co on ol.order_id = co.id group by co.purchase_date;

-- 8
alter table customer_order add column category integer;

-- 9
UPDATE customer_order co
SET category = CASE
    WHEN total.total < 200 THEN 1
    WHEN total.total >= 200 and total.total < 500 THEN 2
    WHEN total.total >= 500 and total.total < 1000 THEN 3
    WHEN total.total >= 1000 THEN 4
END
FROM (select order_id, sum(total_price) as total from order_line group by order_id) total where co.id = total.order_id;