-- Script à compléter
-- Plusieurs tables sont à ajouter, vous pouvez vous servir du modèle logique de données pour les retrouver

-- Attention : 
-- Pour les noms de table ou de colonne vous ne pourrez pas utiliser les mots-clefs utilisé par le langage SQL
-- Voici un liste des mots clefs interdits : https://www.postgresql.org/docs/current/sql-keywords-appendix.html
-- si toutefois vous souhaitez utiliser un mot clef considéré interdit vous pouvez utiliser des guillemets.

-- Ne pas oublier les contraintes d'intégrités suivantes :
-- * contraintes de clefs étrangères 
-- * contraintes de clefs primaires
-- * contraintes de domaine (ou type)


CREATE TABLE station (
	id SERIAL PRIMARY KEY,
	"name" VARCHAR(50) NOT NULL,
	altitude INT
);

CREATE TABLE hotel (
	id 			SERIAL primary KEY,
	station_id 		INT NOT NULL,
	"name" 		VARCHAR(50) NOT NULL,
	category 	INT NOT NULL,
	address		VARCHAR(50) NOT NULL,
	city 		VARCHAR(50) NOT NULL, 
	FOREIGN KEY (station_id) REFERENCES station(id)
);

-- Tables à insérer ici
create table room (
id SERIAL primary key,
hotel_id int,
number varchar(50) not null,
capacity int,
type int,
foreign key (hotel_id) references hotel(id));

create table client (
id SERIAL primary key,
first_name varchar(50),
last_name varchar(50),
address varchar(50),
city varchar(50)
);

create table booking (
id SERIAL primary key,
room_id int,
client_id int,
booking_date date,
stay_start_date date,
stay_end_date date,
price int,
deposit int,
foreign key (room_id) references room(id),
foreign key (client_id) references client(id));
