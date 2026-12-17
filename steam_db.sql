-- Steam database project (PostgreSQL)
-- Tables: Games, Players, Discounts, Purchases, Reviews, Library

-- =========================
-- CREATE TABLES AND INSERT DATA
-- =========================

create table Games (
  id int primary key,
  title varchar(100),
  developer varchar(100),
  price decimal(6,2) Not Null,
  rating decimal(3,1) Check (rating between 0 and 10),
  category varchar(50)
);

insert into Games
(id, title, developer, price, rating, category)
values
(1, 'Cyberpunk 2077', 'CD Projekt Red', 59.99, 8.5, 'RPG'),
(2, 'GTA V', 'Rockstar Games', 29.99, 9.5, 'Action'),
(3, 'Call of Duty: Black Ops II', 'Treyarch', 39.99, 8.3, 'Action'),
(4, 'Call of Duty: MWII', 'Activision', 59.99, 8.0, 'Action'),
(5, 'Call of Duty: Ghosts', 'Infinity Ward', 59.99, 7.0, 'Action'),
(6, 'Minecraft', 'Mojang Studios', 29.99, 9.5, 'Sandbox'),
(7, 'Terraria', 'Re-Logic', 9.99, 9.5, 'Sandbox'),
(8, 'The Witcher 3', 'CD Projekt Red', 29.99, 9.7, 'RPG'),
(9, 'Counter-Strike 2', 'Valve', 14.99, 8.2, 'Action'),
(10, 'Stardew Valley', 'ConcernedApe', 14.99, 9.6, 'Sandbox');

create table Players(
  id int primary key,
  username varchar(50) Not Null,
  email varchar(100) Unique,
  registration_date Date Not Null
);

insert into Players(id, username, email, registration_date)
values
(1, 'CoDe', 'Codex12@gmail.com', '2026-11-12'),
(2, 'Alex', 'Alexdesouza1550@gmail.com', '2026-11-01'),
(3, 'ZeNo', 'XZeno14@gmail.com', '2026-11-25'),
(4, 'Elliot', 'mr.robot04@gmail.com', '2026-10-05'),
(5, 'David', 'section777@gmail.com', '2026-10-20'),
(6, 'İskender', 'buyuk44g@gmail.com', '2026-11-03');

create table Discounts (
  discount_id int primary key,
  game_id int Not Null,
  discount_percent int check (discount_percent between 1 and 100),
  start_date date,
  end_date date,

  foreign key (game_id) references Games(id)
);

insert into Discounts (discount_id, game_id, discount_percent, start_date, end_date)
values
(1, 5, 20, '2026-11-20', '2026-11-30'),
(2, 2, 33, '2026-12-01', '2026-12-15'),
(3, 6, 40, '2026-12-26', '2027-01-02');

create table Purchases (
  purchase_id int primary key,
  player_id int Not Null,
  game_id int Not Null,
  purchase_date Date Not Null,
  price_paid decimal(6,2) Not Null,

  unique (player_id, game_id),
  foreign key (player_id) references Players(id),
  foreign key (game_id) references Games(id)
);

insert into Purchases (purchase_id, player_id, game_id, purchase_date, price_paid)
values
(1, 1, 3, '2026-11-15', 24.99),
(2, 1, 7, '2026-11-16', 9.99),
(3, 2, 2, '2026-11-17', 29.99),
(4, 3, 5, '2026-11-25', 47.99),
(5, 3, 1, '2026-11-26', 34.99),
(6, 4, 8, '2026-10-06', 29.99),
(7, 4, 10, '2026-10-10', 14.99),
(8, 5, 9, '2026-10-21', 14.99),
(9, 6, 6, '2026-11-04', 29.99),
(10, 2, 8, '2026-12-02', 29.99);

create table Reviews (
  review_id int primary key,
  player_id int Not Null,
  game_id int Not Null,
  score int check (score between 1 and 10),
  comment varchar(500),
  review_date date default current_date,

  unique (player_id, game_id),
  foreign key (player_id) references Players(id),
  foreign key (game_id) references Games(id)
);

insert into Reviews (review_id, player_id, game_id, score, comment)
values
(1, 1, 3, 10, 'Bu oyunda nah bu kadar!'),
(2, 2, 2, 7, 'Oyunun musiqisi zordu:)'),
(3, 3, 5, 8, 'Simon Riley bir başa üreydi.'),
(4, 6, 6, 7, 'Qaqa T - launcher den yukleyin.'),
(5, 4, 8, 10, 'Zordu.'),
(6, 4, 10, 9, 'Not bad not bad.');

create table Library (
  library_id int primary key,
  player_id int Not Null,
  game_id int Not Null,
  hours_played decimal(6,1) default 0,
  last_played date,
  installed boolean default false,

  unique (player_id, game_id),
  foreign key (player_id) references Players(id),
  foreign key (game_id) references Games(id)
);

insert into Library (library_id, player_id, game_id, hours_played, last_played, installed)
values
(1, 1, 3, 852.6, '2026-12-12', true),
(2, 1, 7, 55.0, '2026-11-25', false),
(3, 2, 2, 69.4, '2026-12-10', true),
(4, 3, 5, 0, null, false),
(5, 3, 1, 115.4, '2026-12-05', true),
(6, 4, 8, 210.0, '2026-12-11', true),
(7, 4, 10, 88.5, '2026-12-01', true),
(8, 5, 9, 340.2, '2026-12-13', true),
(9, 6, 6, 41.0, '2026-11-30', false),
(10, 2, 8, 12.3, '2026-12-08', true);

-- =========================
-- QUERIES
-- =========================

-- 1. Games more expensive than 30, highest price first
select title, price
from Games
where price > 30
order by price desc;

-- 2. Number of games per category
select category, count(*) as total_games
from Games
group by category
order by total_games desc;

-- 3. Games with rating above 8.0
select title, developer, rating
from Games
where rating > 8.0
order by rating desc;

-- 4. All purchases (3 tables joined)
select username, title, price_paid
from Purchases as p
join Players as pl on pl.id = p.player_id
join Games as g on g.id = p.game_id;

-- 5. Total and average amount paid
select sum(price_paid) as total_price, round(avg(price_paid), 2) as average_price
from Purchases;

-- 6. Discounts with game names
select title, price, discount_percent, start_date, end_date
from Discounts as d
join Games as g on g.id = d.game_id;

-- 7. Hours played per player and game
select username, title, hours_played
from Library as l
join Players as p on p.id = l.player_id
join Games as g on g.id = l.game_id;

-- 8. Reviews per game: count and average score
select title, count(*) as total_reviews, round(avg(score), 2) as average_score
from Reviews as r
join Games as g on g.id = r.game_id
group by title;

-- 9. Games bought and total spent per player
select username, count(*) as count_game, sum(price_paid) as total_paid
from Purchases as p
join Players as pl on pl.id = p.player_id
group by username
order by count_game desc;

-- =========================
-- UPDATE EXAMPLE (commented out, changes data)
-- =========================

-- update Library
-- set hours_played = hours_played + 2.5,
--     last_played = current_date
-- where player_id = 4 and game_id = 8;
