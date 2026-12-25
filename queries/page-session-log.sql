-- The page of the session log: an entry for each significant decision, the oldest first, with an anchor by its id. The page is the md column (`ikb compose`).
SELECT
  md
FROM
  (
    SELECT
      NULL AS entry_date,
      -1 AS place,
      '<!-- Written by `ikb compose` from the rows: change those, not this page. -->'
      || chr(10)
      || chr(10)
      || '# Session Log'
      || chr(10)
      || chr(10)
      || 'One entry per significant decision: what was done, what was considered, what was rejected and why.' AS md
    UNION ALL
    SELECT
      entry_date,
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
      || 'Date'
      || chr(10)
      || ': '
      || entry_date
      || coalesce(
        chr(10)
        || chr(10)
        || 'Done'
        || chr(10)
        || ': '
        || done,
        ''
      )
      || coalesce(
        chr(10)
        || chr(10)
        || 'Considered'
        || chr(10)
        || ': '
        || considered,
        ''
      )
      || coalesce(
        chr(10)
        || chr(10)
        || 'Rejected'
        || chr(10)
        || ': '
        || rejected,
        ''
      )
    FROM
      session_log
  )
ORDER BY
  entry_date NULLS FIRST,
  place;
