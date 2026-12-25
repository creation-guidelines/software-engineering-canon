<!-- Written by `ikb compose` from the rows: change those, not this page. -->

# Backlog

Known gaps in this canon, tracked the same way as its content.

## Open

<a id="source-remaining-concepts"></a>
### Source the remaining unsourced principles/architectures/practices

21 of 29 concepts have no entry in sources/concept_sources yet; see AGENTS.md for the backlog query.

<a id="grow-the-canon"></a>
### Grow the canon past its initial seed

20 principles, 10 architectures and 13 practices after the small-languages additions. Still a seed and not a comprehensive canon, which was the original goal.

<a id="small-languages-automate-cold-read"></a>
### Automate the cold read

The cold read is a procedure today: someone or an agent given only the generated outline and the entry points should be able to say what the program does and what happens on an important action. Open: run it in CI with fixed questions.

<a id="small-languages-bounds-are-smells"></a>
### Find out which size bounds really signal two languages in one module

The limits used in the source project (function 60, file 300, entry file 120, branching 4, closures 2) are alarms and were chosen to bite without blocking. Measure over more than one codebase which of them correlate with a module speaking two languages, and drop the ones that do not.

<a id="small-languages-foreign-layer"></a>
### Apply the discipline to the foreign layer

How the language, libraries and system calls are documented by the same discipline: executable facts per adapter, and how far generation can go without prose. Deferred by the author.

<a id="small-languages-doc-comments"></a>
### Decide whether doc comments beyond a one-line purpose can go

Whether the only prose in the code can be the one sentence per module that the outline is generated from, and what tooling then generates from names alone.

<a id="small-languages-second-language"></a>
### Test the rules in a second language

The rules were developed in one Rust codebase. Apply them to a project in another language to separate what is general from what is Rust.

<a id="small-languages-independent-evidence"></a>
### Find independent evidence for the project-specific rules

Prose may name and only code may claim, derive do not verify, story grammar and the cold read are supported by one project's experience and its own text. Look for independent sources or run a second experiment.

<a id="asked-of-ties"></a>
### What asking the principles of real ties showed about the principles

From grenudi/one-overview, research principles-as-code: its web asks a-tool-needs-no-bundle, every-layer-is-a-top and dry of the ties between our things. Three things showed. 1: that nothing may need itself in a circle is only implied, by every-layer-is-a-top; it is the best known rule of this kind and has no entry one can name. 2: that a tool is built with another or runs it by its command, not both, stands in no entry; the judgement there leans on dry. 3: whether a principle can be asked of ties, of code, or only of a person would be a useful field. A proposal, not a verdict: whoever keeps the canon decides.

## Done

<a id="choose-a-license"></a>
### Choose a license

LICENSE: 0BSD.

<a id="render-is-gone-from-tad"></a>
### make verify says the pages are fresh, but tad 0.19.1 has no render

The pages are composed since 2026-12-24: a query for each (queries/page-*.sql), written by ikb compose at their old addresses, and verify fails when one is not what the data says.
