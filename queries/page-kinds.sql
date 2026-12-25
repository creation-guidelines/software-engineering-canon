-- The page of the kinds of things there are, each with an anchor by its id. The page is the md column (`ikb compose`).
SELECT
  md
FROM
  (
    SELECT
      -1 AS place,
      '<!-- Written by `ikb compose` from the rows: change those, not this page. -->'
      || chr(10)
      || chr(10)
      || '# Kinds' AS md
    UNION ALL
    SELECT
      rowid,
      chr(10)
      || '<a id="'
      || id
      || '"></a>'
      || chr(10)
      || '### '
      || title
      || chr(10)
      || chr(10)
      || 'What'
      || chr(10)
      || ': '
      || what
    FROM
      kinds
  )
ORDER BY
  place;
