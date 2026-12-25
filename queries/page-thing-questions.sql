-- The page of the questions every thing answers, each with an anchor by its id. The page is the md column (`ikb compose`).
SELECT
  md
FROM
  (
    SELECT
      -1 AS place,
      '<!-- Written by `ikb compose` from the rows: change those, not this page. -->'
      || chr(10)
      || chr(10)
      || '# Thing Questions' AS md
    UNION ALL
    SELECT
      rowid,
      chr(10)
      || '<a id="'
      || id
      || '"></a>'
      || chr(10)
      || '### '
      || id
      || chr(10)
      || chr(10)
      || 'Seq'
      || chr(10)
      || ': '
      || seq
      || chr(10)
      || chr(10)
      || 'Ask'
      || chr(10)
      || ': '
      || ask
      || chr(10)
      || chr(10)
      || 'Means'
      || chr(10)
      || ': '
      || means
      || coalesce(
        chr(10)
        || chr(10)
        || 'Answered by'
        || chr(10)
        || ': '
        || answered_by,
        ''
      )
    FROM
      thing_questions
  )
ORDER BY
  place;
