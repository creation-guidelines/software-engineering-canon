-- A source and the principle, practice or architecture it backs, written together: neither row passes the checks alone (a source of that id is replaced).
-- --concept string    the id of what it backs
-- --id      string    a-short-name
-- --title   string    its title
-- --url     string    https://...
-- --author  string?   who wrote it
-- --year    integer?  when
-- --by      string?   who made what it describes
-- --takes   string?   what is taken from it
DELETE FROM sources
WHERE
  id = $id;

DELETE FROM concept_sources
WHERE
  concept_id = $concept
  AND source_id = $id;

INSERT INTO
  sources (id, title, url, author, year, "by", takes)
VALUES
  ($id, $title, $url, $author, $year, $by, $takes);

INSERT INTO
  concept_sources (concept_id, source_id)
VALUES
  ($concept, $id);
