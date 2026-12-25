-- The front page of the canon's site: what it is, and each page with how much it holds. The page is the md column (`ikb compose`).
WITH
  line (seq, md) AS (
    SELECT
      1,
      '- [Principles](principles.md): '
      || count(*)
    FROM
      principles
    UNION ALL
    SELECT
      2,
      '- [Architectures](architectures.md): '
      || count(*)
    FROM
      architectures
    UNION ALL
    SELECT
      3,
      '- [Practices](practices.md): '
      || count(*)
    FROM
      practices
    UNION ALL
    SELECT
      4,
      '- [Sources](sources.md): '
      || count(*)
    FROM
      sources
    UNION ALL
    SELECT
      5,
      '- [Backlog](backlog.md): '
      || count(*) FILTER(status NOT IN ('done', 'dropped'))
      || ' open of '
      || count(*)
    FROM
      backlog
    UNION ALL
    SELECT
      6,
      '- [Session Log](session_log.md): '
      || count(*)
    FROM
      session_log
  )
SELECT
  '<!-- Written by `ikb compose` from the rows: change those, not this page. -->'
  || chr(10)
  || chr(10)
  || '# Software engineering canon'
  || chr(10)
  || chr(10)
  || 'A curated canon of battle-tested software design principles, type-driven techniques and architectures.'
  || chr(10)
  || 'Guiding idea: make the right thing easy and the wrong thing unrepresentable, and prefer structure the compiler and the module boundaries enforce over conventions people must remember.'
  || chr(10)
  || chr(10)
  || string_agg(
    md,
    chr(10)
    ORDER BY
      seq
  ) AS md
FROM
  line;
