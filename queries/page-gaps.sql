-- The page of the canon's known gaps: the backlog, open first, each with an anchor by its id. The page is the md column (`ikb compose`).
WITH
  part (seq, status, heading) AS (
    VALUES
      (1, 'open', 'Open'),
      (2, 'in-progress', 'In progress'),
      (3, 'done', 'Done'),
      (4, 'dropped', 'Dropped')
  )
SELECT
  md
FROM
  (
    SELECT
      0 AS part,
      NULL AS opened,
      -1 AS place,
      '<!-- Written by `ikb compose` from the rows: change those, not this page. -->'
      || chr(10)
      || chr(10)
      || '# Backlog'
      || chr(10)
      || chr(10)
      || 'Known gaps in this canon, tracked the same way as its content.' AS md
    UNION ALL
    SELECT
      seq,
      NULL,
      -1,
      chr(10)
      || '## '
      || heading
    FROM
      part
    WHERE
      status IN (
        SELECT
          status
        FROM
          backlog
      )
    UNION ALL
    SELECT
      p.seq,
      b.opened,
      b.rowid,
      chr(10)
      || '<a id="'
      || b.id
      || '"></a>'
      || chr(10)
      || '### '
      || b.title
      || coalesce(
        chr(10)
        || chr(10)
        || b.note, ''
      )
    FROM
      backlog b
      JOIN part p USING (status)
  )
ORDER BY
  part,
  opened NULLS FIRST,
  place;
