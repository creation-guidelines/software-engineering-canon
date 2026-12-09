<!-- Generated from data/ by tad. Do not edit by hand. -->

# Practices

Habits and tooling that make the principles and architectures stick.

<a id="enforce-boundaries"></a>
### Enforce boundaries with tooling

Use crate or project references, dependency-rule linters and architecture tests; documentation alone is not enough.

Serves
: [Evolutionary architecture with fitness functions](architectures.md#evolutionary-architecture)

Pairs with
: [Prose may name, only code may claim](principles.md#prose-names-code-claims) (A boundary asserted in prose is a wish. Assert it in a test.)

<a id="adr"></a>
### Architecture decision records

Record each significant decision together with its context.

Pairs with
: [The why needs a carrier that cannot drift](principles.md#the-why-needs-a-carrier-that-cannot-drift) (An ADR records a decision at a date and does not claim to describe the present. Claims about the present belong to tests.)

<a id="test-at-the-seams"></a>
### Test at the seams

Fast core tests with in-memory adapters, contract tests per port, and few end-to-end tests.

Pairs with
: [Hexagonal architecture (ports and adapters)](architectures.md#hexagonal) (In-memory adapters make core tests fast.), [Capture the output, refactor, compare](practices.md#capture-refactor-compare) (The same idea from the outside: the program's whole observable surface is the seam.)

Served by
: [Facts about the foreign world as tests](practices.md#executable-facts) (The adapter's tests are the documentation of the foreign world.)

<a id="twelve-factor"></a>
### Twelve-factor discipline

Keep configuration, logging and process handling disciplined and environment-independent.

<a id="observability"></a>
### Observability as a port

Structured logs, traces and metrics are a first-class outbound port, not an afterthought.

<a id="ci-gatekeeper"></a>
### CI as the gatekeeper

Format, lint, type-check and test on every change.

Pairs with
: [Ratchets for debt you cannot pay yet](practices.md#ratchet)

<a id="ratchet"></a>
### Ratchets for debt you cannot pay yet

Write the existing violations of a rule down with their size. Fail if any grows or a new one appears, and also fail when one shrinks until its entry is lowered or removed, so that progress is locked in and the list can only get shorter. The same helper serves every rule: file length (a smell that two levels share a file), printing outside the presenter, tool words in names.

Serves
: [Evolutionary architecture with fitness functions](architectures.md#evolutionary-architecture) (A fitness function you can adopt over code that already breaks it.)

Pairs with
: [CI as the gatekeeper](practices.md#ci-gatekeeper), [Capture the output, refactor, compare](practices.md#capture-refactor-compare) (A ratchet keeps a rule from getting worse. This keeps a change from altering behaviour.)

Sources
: [Ratchets in software development](https://qntm.org/ratchet), [How we evolve code: Notion's ratcheting system using custom ESLint rules](https://www.notion.com/blog/how-we-evolved-our-code-notions-ratcheting-system-using-custom-eslint-rules), [ADR 20: Every module is a small language, and the outline is generated (measured baseline and ratchets)](https://github.com/grenudi/snapall/blob/main/docs/adr/0020-every-module-is-a-small-language.md)

<a id="generated-outline"></a>
### Generate the outline from the code

Produce the table of contents of the program (each module and the sentence it gives for what it is for) from the modules themselves, and fail the build if the committed copy differs. Likewise generate the command list, the completions and the manual from the declared contract. Prose written by no one cannot drift.

Serves
: [Derive, don't verify](principles.md#derive-dont-verify) (The outline is computed, never written.)

Pairs with
: [Prose may name, only code may claim](principles.md#prose-names-code-claims) (The outline is only as true as the sentences it is built from, so they may only name.)

Sources
: [Living Documentation by design, with Domain-Driven Design](https://leanpub.com/livingdocumentation), [OUTLINE.md: the generated outline of a whole program, from what each module says it is for](https://github.com/grenudi/snapall/blob/main/OUTLINE.md)

<a id="story-grammar"></a>
### Write stories in a grammar

A function at a high layer reads as a sequence of verbs on nouns: ask, do, record, say. Hide lifetimes, format strings, Option and Result plumbing, bare booleans and None arguments behind verbs named for what they mean, and cap how often a story branches and how many closures it spells out. Whatever language-level syntax remains marks a concept the layer has not named yet (a Stop, an Approved, a Said): name it. In practice, reading one handler for what it still spelled out found a missing noun, a story ended early by an answer that is not a yes. Naming it (a Stopped) replaced the same three lines in eight stories and let the program end with the right exit code. The next noun found this way was an Approved: a value that only asking can produce, taken by the function that begins a change, so that a change cannot be made unasked.

Serves
: [Stratified design: every layer a small language](architectures.md#stratified-design)

Pairs with
: [Typestate](principles.md#typestate) (The missing noun is often a type: an Approved that only the answer to a question can produce.)

Sources
: [Every module is a small language (the rule, its procedure and its worked example)](https://github.com/grenudi/snapall/blob/main/docs/canon/small-languages.md)

<a id="cold-read"></a>
### The cold read

Give someone, or an agent, only the generated outline and the front files, and ask what the program does and what happens on one important action. Where they cannot say, a name is missing. It is the test of whether the code teaches. It is a procedure today and not yet an automated test.

Enforces
: [Stratified design: every layer a small language](architectures.md#stratified-design) (Tests whether the layers actually teach.)

Sources
: [Every module is a small language (the rule, its procedure and its worked example)](https://github.com/grenudi/snapall/blob/main/docs/canon/small-languages.md)

<a id="executable-facts"></a>
### Facts about the foreign world as tests

Record what is known about tools, systems and libraries as tests named as sentences, such as removing_an_area_deletes_every_snapshot_and_leaves_its_files, that run against the real thing in CI. They document the boundary and cannot drift: if the tool changes, the build says so.

Serves
: [Test at the seams](practices.md#test-at-the-seams) (The adapter's tests are the documentation of the foreign world.)

Pairs with
: [Hexagonal architecture (ports and adapters)](architectures.md#hexagonal)

Sources
: [Every module is a small language (the rule, its procedure and its worked example)](https://github.com/grenudi/snapall/blob/main/docs/canon/small-languages.md)

<a id="every-layer-is-a-top"></a>
### Every layer is the top of the layers beneath it

The same shape repeats at every level. A module says what it is for and offers a vocabulary (nouns and verbs) to the layer above, and its body is written only in the vocabulary of the layers beneath it, each of which is in turn the top of its own. Reading one module alone tells you its purpose and its words, and going down is always optional. Top is relative: the command line and the window are the top of the whole program, and a small adapter is the top of the tool it wraps. Layers form a graph and not a tree, since a lower layer is used by many above it, and the only structural rule is that dependencies point downward. A module that needs two languages, which means two levels, is two modules, whatever its length. Length, such as a file past a screen, is only a smell that a level is hiding. It is never the rule.

Serves
: [Stratified design: every layer a small language](architectures.md#stratified-design)

Pairs with
: [Screaming architecture](architectures.md#screaming-architecture) (Module and directory names that read as the program's purposes.)

Sources
: [Screaming Architecture](https://blog.cleancoder.com/uncle-bob/2011/09/30/Screaming-Architecture.html), [Every module is a small language (the rule, its procedure and its worked example)](https://github.com/grenudi/snapall/blob/main/docs/canon/small-languages.md)

<a id="capture-refactor-compare"></a>
### Capture the output, refactor, compare

Before a wide change that is meant to preserve behaviour, capture what the program actually does for a set of commands that covers everything a user or a script can see: text, machine-readable output, error messages and exit codes, with what varies from run to run (times, ids) made stable. After the change capture again and compare byte for byte. This characterizes what the program does and not what it should do, so it needs no judgement of correctness, and it covers what unit tests of the code cannot: the whole observable surface. Pair it with a change that cannot alter output by construction, such as renaming code identifiers and never string literals, and use the comparison to check that it held.

Pairs with
: [Test at the seams](practices.md#test-at-the-seams) (The same idea from the outside: the program's whole observable surface is the seam.), [Ratchets for debt you cannot pay yet](practices.md#ratchet) (A ratchet keeps a rule from getting worse. This keeps a change from altering behaviour.)

Sources
: [Definition Of Refactoring](https://martinfowler.com/bliki/DefinitionOfRefactoring.html), [How We Work Efficiently with Legacy Code (characterization tests)](https://careers.getyourguide.com/posts/how-we-work-efficiently-with-legacy-code), [snapall pull request 74: the core speaks of areas and locations (output of 24 commands compared byte for byte)](https://github.com/grenudi/snapall/pull/74)

<a id="declared-invocation-surface"></a>
### Declare the invocation surface

Declare a program's arguments and the environment variables it reads once, as a typed, machine-readable contract (argenv); the parser, the accessors, completions for every shell, the man page and lint all come from that one declaration, so the surface cannot drift from the code and a wrong invocation is reported instead of silently ignored.

<a id="schema-from-the-types"></a>
### A data file names the schema generated from its types

A program that writes or reads a data file (TOML, JSON, YAML, EDN) derives the file's JSON Schema from the same types that serialize it (schemars in Rust), as draft-07 with unknown keys refused, commits it beside the types at schema/NAME.schema.json, and keeps it equal to them by a test that regenerates it and compares. Each data file names that schema on its first line (TOML #:schema, JSON a $schema key, YAML the yaml-language-server modeline, EDN ;; #:schema), by a URL at the producer's release tag, so an editor and a check judge the file against the version of the program that reads it. The schema lives only in the project that has the types: never hand-written, never copied into its consumers, never in a repository of its own - each of these drifts from the program. Files a tool owns (Cargo.toml, package.json) keep that tool's schema.

Sources
: [cargo-util-schemas: Cargo's manifest types, the schema generated from them and a test holding it equal](https://github.com/rust-lang/cargo/blob/master/crates/cargo-util-schemas/src/manifest/mod.rs), [Schemars: generate JSON Schema documents from Rust code](https://graham.cool/schemars/), [Taplo: directives (#:schema)](https://taplo.tamasfe.dev/configuration/directives.html)

<a id="licence-said-once"></a>
### A project's licence is 0BSD, said once at its root

Every project of ours is 0BSD, and says so once: the 0BSD text in a LICENSE file at the repository's root, and the licence field of a package manifest where a registry needs one (Cargo.toml license = "0BSD", package.json "license": "0BSD", a PKGBUILD's license=('0BSD')). Nothing else carries a licence: no SPDX-License-Identifier or SPDX-FileCopyrightText line in a file, no licence header, no REUSE.toml, .reuse/ or LICENSES/, no pair of LICENSE-MIT and LICENSE-APACHE, no licence-checking script or CI step, and a README says it in one line. 0BSD asks nothing of whoever takes the work - no notice to keep, no attribution - so there is nothing for a file to carry and nothing for a tool to check; it is the way out of the licensing world, not a position in it. Others' code keeps its own terms where it lives (a fork, a vendored file, a patch headed to an upstream such as Linux's GPL-2.0-only), and is left as it came.

Sources
: [SPDX License List: BSD Zero Clause License (0BSD)](https://spdx.org/licenses/0BSD.html), [REUSE Specification](https://reuse.software/spec-3.3/)
