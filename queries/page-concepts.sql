-- A page of the canon: every principle, architecture or practice in full, with an anchor by its id, what it is related to and its sources. The page is the md column (`ikb compose`).
-- --of  string  principles, architectures or practices
WITH
  concept AS (
    SELECT
      'principles' AS page,
      rowid AS place,
      id,
      name,
      category,
      statement AS says,
      NULL AS best_when,
      aliases,
      caveat,
      origin_author,
      origin_year
    FROM
      principles
    UNION ALL
    BY NAME
    SELECT
      'architectures' AS page,
      rowid AS place,
      id,
      name,
      essence AS says,
      best_when,
      origin_author,
      origin_year
    FROM
      architectures
    UNION ALL
    BY NAME
    SELECT
      'practices' AS page,
      rowid AS place,
      id,
      name,
      description AS says
    FROM
      practices
  ),
  -- each relation is read from both its ends, with a word for each; what a thing says of itself comes before what is said of it
  word (relation, there, back) AS (
    VALUES
      ('serves', 'Serves', 'Served by'),
      ('supplies', 'Supplies', 'Supplied by'),
      ('enforces', 'Enforces', 'Enforced by'),
      ('pairs-with', 'Pairs with', 'Pairs with'),
      (
        'same-family-as',
        'Same family as',
        'Same family as'
      )
  ),
  tie AS (
    SELECT
      r.rowid AS place,
      r.from_id AS id,
      r.to_id AS other,
      w.there AS label,
      r.note
    FROM
      relations r
      JOIN word w USING (relation)
    UNION ALL
    SELECT
      r.rowid + 100000,
      r.to_id,
      r.from_id,
      w.back,
      r.note
    FROM
      relations r
      JOIN word w USING (relation)
  ),
  tied AS (
    SELECT
      t.id,
      10 + min(t.place) AS seq,
      t.label,
      string_agg(
        '['
        || o.name
        || ']('
        || o.page
        || '.md#'
        || o.id
        || ')'
        || coalesce(
          ' ('
          || t.note
          || ')', ''
        ),
        ', '
        ORDER BY
          t.place
      ) AS says
    FROM
      tie t
      JOIN concept o ON o.id = t.other
    GROUP BY
      t.id,
      t.label
  ),
  -- what is said of each after its text, in this order; relations as they were first recorded, sources last
  labelled AS (
    SELECT
      id,
      1 AS seq,
      'Also known as' AS label,
      array_to_string(aliases, ', ') AS says
    FROM
      concept
    WHERE
      len(aliases) > 0
    UNION ALL
    SELECT
      id,
      2,
      'Watch out',
      caveat
    FROM
      concept
    WHERE
      caveat IS NOT NULL
    UNION ALL
    SELECT
      id,
      3,
      'Best when',
      best_when
    FROM
      concept
    WHERE
      best_when IS NOT NULL
    UNION ALL
    SELECT
      id,
      4,
      'Origin',
      concat_ws(', ', origin_author, origin_year)
    FROM
      concept
    WHERE
      origin_author IS NOT NULL
    UNION ALL
    SELECT
      *
    FROM
      tied
    UNION ALL
    SELECT
      c.concept_id,
      1000000,
      'Sources',
      string_agg(
        '['
        || s.title
        || ']('
        || s.url
        || ')',
        ', '
        ORDER BY
          c.rowid
      )
    FROM
      concept_sources c
      JOIN sources s ON s.id = c.source_id
    GROUP BY
      c.concept_id
  ),
  page (id, title, intro) AS (
    VALUES
      (
        'principles',
        'Principles',
        'Small, sharp rules that hold up across languages and eras, followed by the type-driven techniques that let the compiler enforce them.'
      ),
      (
        'architectures',
        'Architectures',
        'Two independent axes: the macro structure of the system (modules and their boundaries) and the micro structure inside a module. Comparing them as rivals is a category error.'
      ),
      (
        'practices',
        'Practices',
        'Habits and tooling that make the principles and architectures stick.'
      )
  ),
  part (seq, category, heading) AS (
    VALUES
      (1, 'core', 'Core principles'),
      (2, 'type-driven', 'Type-driven design')
  ),
  block AS (
    SELECT
      0 AS part,
      -1 AS place,
      '<!-- Written by `ikb compose` from the rows: change those, not this page. -->'
      || chr(10)
      || chr(10)
      || '# '
      || title
      || chr(10)
      || chr(10)
      || intro AS md
    FROM
      page
    WHERE
      id = $of
    UNION ALL
    SELECT
      seq,
      -1,
      chr(10)
      || '## '
      || heading
    FROM
      part
    WHERE
      $of = 'principles'
    UNION ALL
    SELECT
      coalesce(p.seq, 0),
      c.place,
      chr(10)
      || '<a id="'
      || c.id
      || '"></a>'
      || chr(10)
      || '### '
      || c.name
      || chr(10)
      || chr(10)
      || c.says
      || coalesce(
        (
          SELECT
            string_agg(
              chr(10)
              || chr(10)
              || l.label
              || chr(10)
              || ': '
              || l.says,
              ''
              ORDER BY
                l.seq
            )
          FROM
            labelled l
          WHERE
            l.id = c.id
        ),
        ''
      )
    FROM
      concept c
      LEFT JOIN part p ON p.category = c.category
    WHERE
      c.page = $of
  )
SELECT
  md
FROM
  block
ORDER BY
  part,
  place;
