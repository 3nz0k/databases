-- 1
CREATE OR REPLACE FUNCTION format_date(date date, separator varchar) -- On créer une fonction qui s'appelle format_date avec comme paramètres : la date et un séparateur
RETURNS text -- La fonction retournera du texte
LANGUAGE plpgsql -- On utilise le language PL/pgSQL
AS $$
begin
-- en plpgsql, l'opérateur de concaténation est ||
return to_char(date, 'DD' || separator || 'MM' || separator || 'YYYY'); -- On retourne la date avec le jour, le séparateur, le mois, le séparateur et l'année
END;
$$ -- Les deux $ correspondent à des guillemets

-- 2
select format_date("date", '-') from "order";

-- 3 l'affectation de la variable se fait avec le mot into

-- 4
CREATE OR REPLACE FUNCTION count_items_to_order()
RETURNS integer
LANGUAGE plpgsql
AS $$
declare
items_stock integer;
begin
    select count(*)
    into items_stock
    from item
    where stock < stock_alert;
    raise notice '% articles sont en dessous du stock alert', items_stock;
    return items_stock;
END;$$

-- 5
CREATE OR REPLACE FUNCTION count_items_to_order()
RETURNS integer
LANGUAGE plpgsql
AS $$
declare
    sup_id integer;
begin
    select supplier_id
    into sup_id
    from "order"
    group by supplier_id
    order by count(supplier_id) desc limit 1;
    raise notice '% est le meilleur fournisseur', sup_id;
    return sup_id;
END;
$$

-- 6
-- Fonction avec le if
CREATE OR REPLACE FUNCTION satisfaction_string_if(satisfaction_index integer)
RETURNS varchar
LANGUAGE plpgsql
AS $$
begin
    if satisfaction_index IS null then
        return 'Sans commentaire';
    elseif satisfaction_index = 1 OR satisfaction_index = 2 then
        return 'Mauvais';
    elseif satisfaction_index = 3 OR satisfaction_index = 4 then
        return 'Passable';
    elseif satisfaction_index = 5 OR satisfaction_index = 6 then
        return 'Moyen';
    elseif satisfaction_index = 7 OR satisfaction_index = 8 then
        return 'Bon';
    elseif satisfaction_index = 9 OR satisfaction_index = 10 then
        return 'Excellent';
    end if;
END;$$

-- Fonction avec le switch case
CREATE OR REPLACE FUNCTION satisfaction_string_case(satisfaction_index integer)
RETURNS varchar
LANGUAGE plpgsql
AS $$
begin
case satisfaction_index
	when 1, 2 THEN
		return 'Mauvais';
	when 3, 4 THEN
		return 'Passable';
	when 5, 6 THEN
		return 'Moyen';
	when 7, 8 THEN
		return 'Bon';
	when 9, 10 THEN
		return 'Excellent';
	else
		return 'Sans commentaire';
end case;
END;
$$


-- 7
-- Requête avec la fonction if
select id, name, satisfaction_string_if(satisfaction_index) from supplier;

-- Requête avec la fonction case
select id, name, satisfaction_string_case(satisfaction_index) from supplier;

-- 8
create or replace function add_days(date date, days_to_add integer)
returns date
language plpgsql
as $$
declare
new_date date;
begin
    select date + days_to_add
	into new_date;
	return new_date;
end;
$$

SELECT add_days('2023-10-10'::date, 5);

-- 9
-- 9.1
create or replace function count_items_by_supplier(supp_id integer)
returns integer
language plpgsql
as $$
declare
	count_items integer;
begin
    select count(supplier_id)
	into count_items
	from sale_offer
	where supplier_id = supp_id;
	return count_items;
end;
$$

-- 9.5
create or replace function count_items_by_supplier(supp_id integer)
returns integer
language plpgsql
as $$
declare
	count_items integer;
	supplier_exists boolean;
begin
	supplier_exists = exists(select * from supplier s where s.id = supp_id);
	if supplier_exists = true then
	    select count(supplier_id)
		into count_items
		from sale_offer
		where supplier_id = supp_id;
		return count_items;
	else
		raise exception 'L identifiant du fournisseur % n existe pas', supp_id;
		return null;
	end if;
end;
$$

-- 9.6
create or replace function count_items_by_supplier(supp_id integer)
returns integer
language plpgsql
as $$
declare
	count_items integer;
	supplier_exists boolean;
begin
	supplier_exists = exists(select * from supplier s where s.id = supp_id);
	if supplier_exists = true then
	    select count(supplier_id)
		into count_items
		from sale_offer
		where supplier_id = supp_id;
		return count_items;
	else
		raise exception 'L''identifiant du fournisseur % n''existe pas', supp_id USING HINT = 'Vérifiez l''identifiant du fournisseur.';
	end if;
end;
$$

-- 10
create or replace function sales_revenue(supp_id integer, iyear integer)
returns float
language plpgsql
as $$
declare
	total_price float;
	supplier_exists boolean;
begin
	supplier_exists = exists(select * from supplier s where s.id = supp_id);
	if supplier_exists = true then
	    select ((ol.ordered_quantity * ol.unit_price) + (ol.ordered_quantity * ol.unit_price) * 0.2)
		into total_price
		from order_line ol
		join "order" o on ol.order_id = o.id
		where date_part('year', o."date") = iyear AND o.supplier_id = supp_id;
		return total_price;
	else
		raise exception 'L''identifiant du fournisseur % n''existe pas', supp_id USING HINT = 'Vérifiez l''identifiant du fournisseur.';
	end if;
end;
$$

-- 11
create or replace function get_items_stock_alert()
    returns table (
        id int,
        item_code character(4),
        "name" varchar,
        stock_difference integer
    )
    language plpgsql
as $$
begin
    return query
    select i.id, i.item_code, i."name", (i.stock_alert - i.stock)
    from
    item i
    where
    stock < stock_alert;
end;
$$

-- 12
-- 0
CREATE TABLE "user" (
    id SERIAL PRIMARY KEY,
    email VARCHAR NOT NULL,
    last_login TIMESTAMP,
    password VARCHAR NOT NULL,
    role VARCHAR NOT NULL,
    connexion_attempt INTEGER DEFAULT 0,
    blocked_account BOOLEAN DEFAULT FALSE
);

-- 1
create or replace function create_user(email varchar, password varchar, role varchar)
returns void
language plpgsql
as $$
declare
	password_hashed varchar;
begin
	if email ~ '^[A-Za-z0-9._%-]+@[A-Za-z0-9.-]+[.][A-Za-z]+$' THEN
		if length(password) >= 8 then
			if role = 'MAIN_ADMIN' OR role = 'ADMIN' OR role = 'COMMON' then
				insert into "user" (email, password, role) VALUES (email, encode(digest(password, 'sha1'), 'hex'), role);
			else
				raise exception 'Le role n''existe pas';
			end if;
		else
			raise exception 'Mdp trop court';
		end if;
	else
		raise exception 'Email incorrecte';
	end if;
end;
$$

-- 2
CREATE OR REPLACE function user_connection(user_email text, user_password text)
	RETURNS boolean
	LANGUAGE plpgsql
as $function$
	declare
	user_id_reference int; -- l'identifiant de l'utilisateur récupéré en base de données
	user_password_reference text; -- le mot de passe de l'utilisateur récupéré en base de données
	user_exists boolean; -- un indicateur d'existence de l'utilisateur
	hashed_password text; -- va contenir le mot de passe haché
begin
	-- vérification de l'existence de l'utilisateur
	user_exists = exists(select *
		from "user" u
		where u.email like user_email);

	-- si l'utilisateur existe, on vérifie son mot de passe
	if user_exists then
		-- récupération du mot de passe stocké en BDD
		select "password"
		into user_password_reference
		from "user" u
		where u.email like user_email;

		-- calcul du hash du mot de passe passé en paramètre et vérification avec le hash en BDD
		hashed_password = encode(digest(user_password, 'sha1'), 'hex');
		if hashed_password like user_password_reference then
			update "user" set last_login = (cast(now() as timestamp)) where email like user_email;
			return true;
		end if;
	end if;
	-- alert pour l'utilisateur
	raise notice 'L''utilisateur ayant pour email % n''existe pas en base de données.', user_email;
	return false;
END $function$;

-- 3.2.2 Message après un « UPDATE »
CREATE OR REPLACE FUNCTION display_message_on_supplier_insert()
	RETURNS trigger
	LANGUAGE plpgsql
AS $$
BEGIN
	raise notice '«Mise à jour de la table des fournisseurs.';
	raise notice 'Les données de l''ancien fournisseur sont : id : %, name : %, address : %, postal_code : %, city : %, contact_name : %, satisfaction_index : %', old.id, old.name, old.address, old.postal_code, old.city, old.contact_name, old.satisfaction_index;
	raise notice '«Les données du nouveau fournisseur sont : id : %, name : %, address : %, postal_code : %, city : %, contact_name : %, satisfaction_index : %', new.id, new.name, new.address, new.postal_code, new.city, new.contact_name, new.satisfaction_index;
	return null;
END;
$

-- 13
-- Créez un déclencheur de type « before delete » appelant cette nouvelle fonction
CREATE OR REPLACE function check_user_delete()
	RETURNS trigger
	LANGUAGE plpgsql
AS $function$
begin
	if old.role = 'MAIN_ADMIN' then
		raise exception 'Impossible de supprimer l`''utilisateur %. Il s''agit de l''administrateur principal.', old.id;
	end if;
	return null;
END;
$function$

create trigger before_delete_user -- "before_insert_supplier" est le nom du déclencheur
before delete -- indication sur le type d'évènement du déclencheur
on public.user -- nom de la table concernée
for each row -- quand se déclencher ? ROW ou statement (explication ci-dessous)
execute function check_user_delete();

-- 14
-- Implémentez une fonction ainsi que son déclencheur permettant d’empêcher ce type de suppression.
CREATE OR REPLACE function check_orderline_delete()
	RETURNS trigger
	LANGUAGE plpgsql
AS $function$
begin
	if old.delivered_quantity < old.ordered_quantity then
		raise exception 'Impossible de supprimer %. La commande n''a pas été livrée complètement', old.order_id;
	end if;
	return null;
END;
$function$

create trigger before_delete_orderline
before delete
on public.order_line
for each row
execute function check_orderline_delete();

-- 3.4.1
-- 1
CREATE TABLE items_to_order (id SERIAL PRIMARY KEY, item_id INT, quantity INT, date_update DATE, FOREIGN KEY (item_id) REFERENCES item(id));

-- 2
CREATE OR REPLACE function update_items_to_order()
	RETURNS trigger
	LANGUAGE plpgsql
AS $function$
begin
	if old.stock < old.stock_alert then
		update items_to_order set item_id = old.id, quantity = old.stock, date_update = now() where item_id = old.id;
		if not found then
			insert into items_to_order(item_id, quantity, date_update) values (old.id, old.stock, now());
			raise notice 'Ajout d''un item dans la table items_to_order.';
		else
			raise notice 'Mise à jour de la table items_to_order.';
			end if;
		return null;
	end if;
END;
$function$

-- 3
create trigger after_update_items
after update
on public.item
for each row
execute function update_items_to_order();

-- 4
CREATE OR REPLACE function negative_stock_items()
	RETURNS trigger
	LANGUAGE plpgsql
AS $function$
begin
	if new.stock < 0 then
		raise exception 'Impossible de mettre un stock en négatif.';
		return null;
	else
		return new;
	end if;
END;
$function$

create trigger before_update_items
before update
on public.item
for each row
execute function negative_stock_items();

-- 3.4.2
-- Création de la table
CREATE TABLE item_audit (id SERIAL PRIMARY KEY, operation char(1) not null, "date" DATE not null, request text not null);

-- Création de la fonction
CREATE OR REPLACE function process_item_audit()
	RETURNS trigger
	LANGUAGE plpgsql
AS $function$
BEGIN
    IF (TG_OP = 'DELETE') THEN
		raise notice 'Ajout de la requete DELETE';
        INSERT INTO item_audit(operation, "date", request) VALUES ('D', now(), to_jsonb(OLD));
    ELSIF (TG_OP = 'UPDATE') THEN
		raise notice 'Ajout de la requete UPDATE';
        INSERT INTO item_audit(operation, "date", request) VALUES ('U', now(), to_jsonb(NEW));
    ELSIF (TG_OP = 'INSERT') THEN
		raise notice 'Ajout de la requete INSERT';
        INSERT INTO item_audit(operation, "date", request) VALUES ('I', now(), to_jsonb(NEW));
    END IF;
    RETURN NULL;
END;
$function$

-- Création du trigger
CREATE TRIGGER item_audit
AFTER INSERT OR UPDATE OR DELETE
ON item_audit
FOR EACH ROW
EXECUTE FUNCTION process_item_audit();