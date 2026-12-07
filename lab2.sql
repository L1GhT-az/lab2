-- Вывести информацию обо всех депо, имеющих свободные электрифицированные пути.
SELECT
d.*,
t.track_number,
t.purpose,
t.track_length,
t.is_free,
t.is_electrified
FROM depots d
JOIN tracks t ON d.depot_id = t.depot_id
WHERE t.is_free = TRUE
AND t.is_electrified = TRUE;


-- Вывести информацию обо всех свободных путях длиной более 100 м, находящихся в Краснопресненском трамвайном депо.
SELECT
d.depot_name,
t.*
FROM depots d
JOIN tracks t ON d.depot_id = t.depot_id
WHERE d.depot_name ILIKE '%Краснопреснен%'
AND t.is_free = TRUE
AND t.track_length > 100;


-- Создать таблицу, содержащую данные 1 запроса с указанием информации о путях в этих депо.
CREATE TABLE depots_tracks AS
SELECT
d.depot_id,
d.depot_name,
d.parking_places,
d.repair_places,
d.address,
d.contact_phone,
t.track_number,
t.purpose,
t.track_length,
t.is_free,
t.is_electrified
FROM depots d
JOIN tracks t ON d.depot_id = t.depot_id
WHERE t.is_free = TRUE
AND t.is_electrified = TRUE;


-- Добавить в созданную таблицу депо, в которых нет ни одного пути для ремонта трамваев.
INSERT INTO depots_tracks (
depot_id, depot_name, parking_places, repair_places,
address, contact_phone, track_number, purpose,
track_length, is_free, is_electrified
)
SELECT
d.depot_id,
d.depot_name,
d.parking_places,
d.repair_places,
d.address,
d.contact_phone,
t.track_number,
t.purpose,
t.track_length,
t.is_free,
t.is_electrified
FROM depots d
LEFT JOIN tracks t ON d.depot_id = t.depot_id
WHERE NOT EXISTS (
SELECT 1
FROM tracks r
WHERE r.depot_id = d.depot_id
AND r.purpose ILIKE '%ремонт%'
)
AND NOT EXISTS (
SELECT 1
FROM depots_tracks old
WHERE old.depot_id = d.depot_id
AND old.track_number IS NOT DISTINCT FROM t.track_number
);


-- В созданной таблице поменять местами количества парковочных и ремонтных мест во всех депо.
UPDATE depots_tracks
SET parking_places = repair_places,
repair_places = parking_places;


-- Удалить из созданной таблицы все депо, имеющие свободные пути.
DELETE FROM depots_tracks
WHERE EXISTS (
SELECT 1
FROM tracks
WHERE tracks.depot_id = depots_tracks.depot_id
AND tracks.is_free = TRUE
);


-- Посчитать количество путей и среднюю длину пути для каждого депо.
SELECT
d.depot_id,
d.depot_name,
COUNT(t.track_number) AS track_count,
ROUND(AVG(t.track_length), 2) AS average_track_length
FROM depots d
LEFT JOIN tracks t ON d.depot_id = t.depot_id
GROUP BY d.depot_id, d.depot_name
ORDER BY d.depot_id;