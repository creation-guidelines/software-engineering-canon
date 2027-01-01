# AGENTS.md - how to work in this repository

This repo is a small versioned "database" of software-engineering knowledge (principles, architectures, practices, sources and the relations between them). The data lives as plain JSON lines, its tables declared in `tables.toml`; [tad](https://github.com/creation-guidelines/tad-engine), a released Rust tool, checks it and keeps it canonical, and CI enforces that it stays valid and canonical and that the pages say what it says. **Work on the content.**

## Setup (once per session)
```
make setup    # installs tad from its pinned release (its checksum checked)
make verify   # exactly what CI runs
```

## Layout
| Path | What | Who writes it |
|---|---|---|
| `tables.toml` | every table declared as data - fields, types, allowed values, patterns - and the rules across tables | you, by hand (see below) |
| `data/<table>.json` | one JSON object per line (JSONL despite the extension) | `tad` only |
| `queries/page-*.sql` | how each page reads: one query writes one page whole | you, by hand |
| `docs/*.md` | the pages, served by GitHub Pages | `make pages` only (`ikb compose`) |

## Rules
1. **Never hand-edit `data/*.json` or `docs/*.md`.** Change a row with `tad set`: it checks the whole repository and keeps nothing that breaks a rule. Then `make pages`. **An address stays**: people link to a page and to a concept in it (`docs/principles.md#newtypes`), so an id, a page's name and a heading are changed only with every link to them, and a page is never moved.
2. **Always finish with `make verify`**: tad must write the final bytes (`tad canon`), or CI fails on a non-canonical diff, and every page must be what its query writes.
3. **Integrity lives in `tables.toml`**: ids unique across `principles`, `architectures`, `practices`, `backlog` and `session_log` (`unique_ids`), both ends of every relation existing (`references`), every source cited (`appears_in`), no symmetric relation recorded both ways (`no_mirror`). `tad check` runs every rule; add one whenever you add a relationship.
4. Ids are kebab-case (a pattern in `tables.toml`) and share one namespace across the content tables.
5. **New or changed factual claims need a source.** Add a row to `sources` (a real URL you actually opened) and link it in `concept_sources`. Do not invent attributions or dates; leave `origin_*` empty when unsure. A source nobody cites fails `tad check`.
6. One logical change per commit, prefixed `data:`, `schema:`, `tools:` or `docs:`.
7. **Keep `backlog` and `session_log` current.** Every known gap goes in `backlog` (status:
   open/in-progress/done), not a separate tracker or a prose TODO. Every significant decision -
   what was done, what was considered, what was rejected and why - gets a `session_log` row, so
   the reasoning survives past the conversation that produced it. Both have their own page, the
   same as any other content: [`docs/backlog.md`](docs/backlog.md), [`docs/session_log.md`](docs/session_log.md).

## Recipes
Add or change content:
```
tad set principles --key id --set "name=Name" --set category=core --set "statement=One-line statement."
tad set principles --key dry --set "caveat=..."
make verify
```
Find concepts still missing a source (backlog):
```
jq -r .id data/principles.json data/architectures.json data/practices.json | sort > /tmp/concepts
jq -r .concept_id data/concept_sources.json | sort -u > /tmp/cited
comm -23 /tmp/concepts /tmp/cited
```
A new field: declare it in `tables.toml` (a `[[tables.<table>.fields]]` entry with its `name` and `type`, and `required`, `enum` or `pattern` if it has them), then `make canon`: every line gains the field, empty. A required field is then given a value on every row with `tad set` before `make verify` passes.

Rename a field: `mlr -I --ijsonl --ojsonl rename old,new data/<table>.json`, make the same change in `tables.toml` (and in the page's query, if a page shows the field), then `make canon` (forgetting the declaration is caught by `make check`).

Ask the data anything in SQL - joins, counts, what is missing - and change it the same way; a change through SQL is checked exactly as `tad set` is, and kept only if every rule still holds:
```
tad sql "SELECT status, count(*) FROM backlog GROUP BY status"
tad sql "UPDATE backlog SET status = 'done' WHERE id = 'an-id'"
tad sql --file a-query.sql --format csv
```

## Why it is built this way
- The data is plain text in git: one JSON object per line, so a change to one row is a one-line diff, readable without any tool.
- `tables.toml` declares the tables as data (after Frictionless Data's Table Schema): a person reads it, and tad checks every row and every rule across tables against it.
- How the pages read is a query for each page (`queries/page-*.sql`), its row in `composed_pages` naming where it goes; `ikb compose` writes it and CI compares. They took over from tad's own renderer, which ended on 2026-12-11, with the same bytes but for the notice line.
- tad replaced a vendored Python engine (DuckDB) on 2026-11-11, after giving the same verdicts and the same canonical bytes on this repository and three others; this repository's pages were required to stay byte-identical through the switch, and again when its own renderer retired for declared presentation (only the notice line changed).
- Findings and measurements behind the original rules are in the design spike: https://github.com/grenudi/design-canon/pull/1

<!-- idealkb:begin - kept by grenudi/ideal-knowledge-base at the release idealkb.toml names: change it there -->
## Finding what is known
Ask a query; never read `data/` or `docs/` to answer - they are the database's files and the pages for people.

| To know | Ask |
|---|---|
| how a subject stands, then all that is known of it | `tad q about --subject S` (`--whole true` for every record in full; `tad q about` lists the subjects, and where a summary is due) |
| the work ahead (an item closed without doing is `--status dropped`, with its note: why, and whose word) | `tad q next` (`--about S` for one subject) |
| what you may take now, and why the rest may not | `tad q ready --for keeper\|builder\|research` (`--show ready` for the picks only) - the one picking query; a brief names it and carries no picking SQL. An item `--witness person` is skipped ("needs a witness") until a person's go is open: `ikb backlog-go --id ID --until "$(date -Is -d +1hour)" --outcomes "if X then it proves Y"` (a go lists its outcomes; they go into the item's note; `--image-sha256` names the image the go covers, exactly 64 lowercase hex, kept as the item's own field `image_sha256` for a gate to read). An item with no rank shows `finding: unranked` and comes first, not last |
| the author's turn as said, with the moment, tied to what it led to | `ikb turn --at "$(date -Is)" --text "his words verbatim" --about ID [--after TURN_ID]` - the base of the question's owner keeps it; `tad q about ID` and `tad q recent` show it |
| a thing, its kind, and its answers to the eleven questions (which are left) | `ikb thing --title T --kind K [--level kind\|variant\|one]`, `ikb answer --thing ID --question q-which --says "..."` (or `--to ROW`; not known yet is said: `--says "not known yet"`), then `tad q unanswered [--thing ID]`; the kinds and the questions are rows (`tad q row --id q-why`), never copied into a skill |
| how far what we send has got, per target and stage | `tad q upstreaming` (`--upstream U`); `tad q upstreaming-counts` for the totals |
| where something is said | `tad q find --text WORDS` |
| one record whole | `tad q row --id ID` |
| what was recorded lately | `tad q recent` (`--days N`) |
| anything else | `tad statements`: every query and record, with its parameters |

At a task's start ask only about its subject (`about --subject S`, or `next --about S`) and act. Every
answer gives each record by its brief, its one line. Read deeper - `row --id`, `--whole true`, a file past
its first paragraph, another subject, `tad statements` - only when a step needs more. Long answers read best
with `--format csv`.

## Recording
Record with `ikb` (`sh bin/install-ikb.sh` once installs it): `ikb --help` lists the records of this base, one line each; `ikb help RECORD` gives the one you need, its options written from `records/*.sql`. Then `ikb RECORD --option value`: long text from a file or stdin (`--found @-`), the id made from the brief, canon done after - never SQL, never by hand. A .sql file of queries/ or records/ is laid out by `tad fmt` (sql-formatter under the folder's `.sql-formatter.json`, the same every time); the ones ikb lays are laid out already, so a base's `tad fmt` leaves them as they are. Each record names what it is about (`--about`) and, for a decision or a research, its brief (the record in one line; the title is the brief of the rest), then land. A change to a row no record covers (a status, a wait, a field of a decision, a source taken away): `ikb set TABLE --key K --field NAME=VALUE`, `ikb remove TABLE --key K` - checked, never `tad sql`. Where `tad q about` says a summary is due for a subject you recorded into, renew it: `ikb summary --about S --says ...` - how it stands now, naming the records that carry it.
A purpose's name is its record's id: made without a date it is cut at 24 characters and said on a line `name ID`; an agent working on it is called ABBR--ROLE--DOMAIN--PURPOSE, which `ikb name --role R --purpose ID [--domain D]` prints (DOMAIN is this repository, or a lane by `--domain`; ABBR is one part per name part: initials, a thing's `--abbr` kept whole - ideal-knowledge-base is ikb).
A thing there are many of with one shape is a row; prose read once in order is a file (README, this entry,
a brief), and a file opens with its own brief: its first paragraph says what it holds. Research is both: its finding a row, its own material - notes, excerpts, measurements - a dated
folder the row names (`--material auto` makes `research/ABOUT/DATE/`); redone, a new row `--supersedes` the old.
Work headed to others (a patch, finding, correction or question for a project, list, wiki, standard, person or another base) is an upstream item: `tad q upstream` shows where each stands; record with `ikb upstream-item --from-work ID`. A prepared series, its cover letter and send notes go in `upstream/DESTINATION/ITEM/` (`--file auto` makes it), or the base's own place for them - any path in the repository, a file or a folder (a contributing base keeps a round's drafts in `actions-taken/N-NAME.md`); never `research/`, which keeps only the material behind it. A patch carried in a fork until its upstream has it names the fork (`--carried-in FORK-ID/BRANCH`; the fork is an upstream of its own: `ikb upstream --fork-of ORIGINAL`); `tad q carried` says which to keep and which to drop at the next rebase. Its tag column - UPSTREAM, FROMGIT, FROMLIST, OURS - is how far the patch has travelled, read off the item's state; the fork's commit subjects carry it as `FROMLIST(item-id): subject` (`bin/check-fork-tags.sh BASE REPO RANGE` finds one that disagrees). A workaround standing in for an upstream fault is marked `WORKAROUND(item-id)` in place and its place goes in the item's `--local-ref`; it ends when the item lands. Move an item on as the replies come (`ikb upstream-state --state accepted --reviewed-by "Name"`), never leave it as it was sent.
A page for people written whole by one query (its `md` column) is a composed page: `ikb composed-page --page docs/composed/NAME.md --query Q --about S --brief "..." [--param V]` records it, `ikb compose` writes every page from its query, and `ikb compose --check` (run it in CI after `tad engine` and `tad canon`; it needs tad's engine installed) fails when a page is not what its query writes or a page under docs/composed/ or one the base's `.composed-pages` lists (every page compose wrote, a path a line; commit it) is named by no row (compose takes that one out, whether it stands in docs/composed/ or in docs/) - never a hand-kept loop; a base lists its pages in docs/composed/README.md, itself a composed page (query page-index); `ikb record`, `ikb set` and `ikb remove` rewrite the pages after canon, so none stands behind its rows. A base that keeps its own tables.toml declares the composed_pages table itself (the release lays none of it). A conflict in a composed page is never merged by hand (a base marks the pages it generates in its own `.gitattributes` lines: `docs/composed/** merge=binary linguist-generated=true`, only where it has such pages): where the base declares `make land-regen`, land takes main's side and writes the page again, so that target runs `ikb compose`.
What docs/ holds: pages for people and never an answer for an agent, which asks a query. They are composed pages only (`docs/composed/`), written by `ikb compose`; tad has had no render since 2026-12-11, so a page headed "Generated from data/ by tad" is old and `sh bin/drop-rendered.sh` takes it out (one a README names stays until it is a composed page). A base's docs/README.md says this and no more.
A value that comes from observing something - a version, a count, a state - is a field with the day it was observed and what it was observed from, or it is not stored and the query asks; a row never carries one without its age.
A decision never edited when it changes: a new one `--supersedes` it whole or `--amends` it in part, says who it binds (`--scope`) and the backlog item that carries it out (`--tracked-by`); `tad q decided` reads where each stands - superseded, in work, carried out, untracked - from that work.
<!-- idealkb:end -->
