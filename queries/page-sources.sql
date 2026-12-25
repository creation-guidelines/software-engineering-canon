-- The page of every source the canon cites, each with who cites it. The page is the md column (`ikb compose`).
WITH
  concept AS (
    SELECT
      'principles' AS page,
      id,
      name
    FROM
      principles
    UNION ALL
    SELECT
      'architectures',
      id,
      name
    FROM
      architectures
    UNION ALL
    SELECT
      'practices',
      id,
      name
    FROM
      practices
  ),
  cited AS (
    SELECT
      c.source_id,
      string_agg(
        '['
        || o.name
        || ']('
        || o.page
        || '.md#'
        || o.id
        || ')',
        ', '
        ORDER BY
          c.rowid
      ) AS says
    FROM
      concept_sources c
      JOIN concept o ON o.id = c.concept_id
    GROUP BY
      c.source_id
  )
SELECT
  '<!-- Written by `ikb compose` from the rows: change those, not this page. -->'
  || chr(10)
  || chr(10)
  || '# Sources'
  || chr(10)
  || chr(10)
  || string_agg(
    '- ['
    || s.title
    || ']('
    || s.url
    || ')'
    || coalesce(
      ', '
      || s.author, ''
    )
    || coalesce(
      ', '
      || s.year, ''
    )
    || '.'
    || coalesce(
      ' Cited by: '
      || c.says, ''
    ),
    chr(10)
    ORDER BY
      s.rowid
  ) AS md
FROM
  sources s
  LEFT JOIN cited c ON c.source_id = s.id;
