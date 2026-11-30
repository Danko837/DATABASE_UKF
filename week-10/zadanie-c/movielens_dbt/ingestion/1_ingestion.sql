-- =====================================================================
-- 1_ingestion.sql - nacitanie CSV suborov MovieLens do BRONZE vrstvy
--
-- Databazu vytvorte raz, samostatne mimo skriptu:
--   CREATE DATABASE movielens_dbt;
--
-- Spustenie z korenoveho priecinka projektu movielens_dbt (cesty k CSV su
-- relativne voci aktualnemu pracovnemu priecinku terminalu):
--   psql -h localhost -U postgres -d movielens_dbt -f ingestion/1_ingestion.sql
--
-- Bronze = surove data presne ako v CSV, vsetky stlpce ako TEXT.
-- Pretypovanie, cistenie a premenovanie robime az v silver vrstve (models/staging).
-- =====================================================================

\set ON_ERROR_STOP on

-- CSV subory su v UTF-8 (napr. nazvy filmov s diakritikou)
SET client_encoding TO 'UTF8';

CREATE SCHEMA IF NOT EXISTS bronze;

-- ---------------------------------------------------------------------
-- Ciselniky
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bronze.age_group (
    id   TEXT,
    name TEXT
);

CREATE TABLE IF NOT EXISTS bronze.occupations (
    id   TEXT,
    name TEXT
);

CREATE TABLE IF NOT EXISTS bronze.genres (
    id   TEXT,
    name TEXT
);

-- ---------------------------------------------------------------------
-- Pouzivatelia a filmy
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bronze.users (
    id            TEXT,
    age           TEXT,
    gender        TEXT,
    occupation_id TEXT,
    zip_code      TEXT
);

CREATE TABLE IF NOT EXISTS bronze.movies (
    id           TEXT,
    title        TEXT,
    release_year TEXT
);

CREATE TABLE IF NOT EXISTS bronze.genres_movies (
    id       TEXT,
    movie_id TEXT,
    genre_id TEXT
);

-- ---------------------------------------------------------------------
-- Hodnotenia (~1 milion riadkov)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bronze.ratings (
    id       TEXT,
    user_id  TEXT,
    movie_id TEXT,
    rating   TEXT,
    rated_at TEXT
);

-- ---------------------------------------------------------------------
-- Naplnenie v jednej transakcii. Tabulky nemazeme cez DROP (zavisia od
-- nich pohlady silver vrstvy), ale vyprazdnime ich cez TRUNCATE, takze
-- skript mozno spustit opakovane bez duplicit.
-- ---------------------------------------------------------------------
BEGIN;

TRUNCATE bronze.age_group, bronze.occupations, bronze.genres, bronze.users,
         bronze.movies, bronze.genres_movies, bronze.ratings;

\COPY bronze.age_group FROM 'ingestion/data/age_group.csv' WITH (FORMAT csv, HEADER true)
\COPY bronze.occupations FROM 'ingestion/data/occupations.csv' WITH (FORMAT csv, HEADER true)
\COPY bronze.genres FROM 'ingestion/data/genres.csv' WITH (FORMAT csv, HEADER true)
\COPY bronze.users FROM 'ingestion/data/users.csv' WITH (FORMAT csv, HEADER true)
\COPY bronze.movies FROM 'ingestion/data/movies.csv' WITH (FORMAT csv, HEADER true)
\COPY bronze.genres_movies FROM 'ingestion/data/genres_movies.csv' WITH (FORMAT csv, HEADER true)
\COPY bronze.ratings FROM 'ingestion/data/ratings.csv' WITH (FORMAT csv, HEADER true)

COMMIT;

-- ---------------------------------------------------------------------
-- Kontrola poctu nacitanych riadkov
-- ---------------------------------------------------------------------
SELECT 'age_group'     AS tabulka, COUNT(*) AS pocet FROM bronze.age_group
UNION ALL SELECT 'occupations',   COUNT(*) FROM bronze.occupations
UNION ALL SELECT 'genres',        COUNT(*) FROM bronze.genres
UNION ALL SELECT 'users',         COUNT(*) FROM bronze.users
UNION ALL SELECT 'movies',        COUNT(*) FROM bronze.movies
UNION ALL SELECT 'genres_movies', COUNT(*) FROM bronze.genres_movies
UNION ALL SELECT 'ratings',       COUNT(*) FROM bronze.ratings;
