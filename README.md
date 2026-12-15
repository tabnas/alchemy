# tabnas-alchemy

<!-- tabnas-badges -->
[![npm](https://tabnas.github.io/status/badges/alchemy-npm.svg)](https://www.npmjs.com/package/@tabnas/alchemy)
[![CI](https://github.com/tabnas/alchemy/actions/workflows/ci.yml/badge.svg)](https://github.com/tabnas/alchemy/actions/workflows/ci.yml)
[![go](https://tabnas.github.io/status/badges/alchemy-go.svg)](https://pkg.go.dev/github.com/tabnas/alchemy/go)
[![crates.io](https://tabnas.github.io/status/badges/alchemy-crate.svg)](https://crates.io/crates/tabnas-alchemy)
[![tabnas standard](https://tabnas.github.io/status/badges/alchemy-standard.svg)](https://tabnas.github.io/status/)
<!-- /tabnas-badges -->

A small, typed, functional streaming language for the
[tabnas](https://github.com/tabnas/parser) engine, in which both
**transducers** (what a source contributes to an output model) and
**renderers** (how that model becomes text) are written. Programs are
layout S-expressions, parsed by a tabnas grammar plugin like every other
grammar in the fleet, and lowered onto the routers and renderers the host
passes in, which [tabnas-transduce](https://github.com/tabnas/transduce)
and [tabnas-render](https://github.com/tabnas/render) implement.

alchemy also holds the types those packages share: the event protocol
(events, sinks, tables, `Fail` and its codes, limits, selectors, datums)
and the `Routers` and `Renderers` interfaces a program is lowered through.
They sit in a unit of their own that depends on nothing, so transduce and
render build on them without taking the language.

```
def api-binding
  record
    entry :columns
      path "response" "metadata" "fields"
    entry :rows
      path "response" "payload" "deep" "records" each-index
    entry :column column-from-meta

def export [input]
  pipe input
    table-from-json api-binding
    csv csv-options
```

Run it with the `dmog` command
([tabnas/dmog](https://github.com/tabnas/dmog)):

```bash
dmog run export.alc response.json        # CSV on standard output
dmog explain export.alc                  # the plan report
```

Rust only for now. See [`docs/language.md`](docs/language.md) for the
language and [`AGENTS.md`](AGENTS.md) for how the repository is worked on.

## Layout

| Path | What it is |
|---|---|
| [`rs/`](rs/) | the `tabnas-alchemy` crate (library `tabnas_alchemy`); with `default-features = false` it is only the shared types, `tabnas_alchemy::shared` |
| [`go/`](go/), [`ts/`](ts/) | the Go module and the npm package; the shared types are `go/shared` and `@tabnas/alchemy/shared` |
| [`alchemy-grammar.jsonic`](alchemy-grammar.jsonic) | the grammar document, options and rules: the one source every runtime embeds (`make embed`) |
| [`test/spec/`](test/spec/) | shared fixtures, run by the fleet's fixture runner: `reader.tsv` (layout to canonical), `pipe.tsv` (desugared), `check.tsv` (the checker's codes and the plan reports) and `run.tsv` (a program over a document: the bytes it writes, or the failure); [`test/AGENTS.md`](test/AGENTS.md) describes them |
| [`docs/language.md`](docs/language.md) | the language reference; every example in it is a fixture row |
| [`docs/handover.md`](docs/handover.md) | the dated working record of the session of 2026-10-25 to 2026-11-02 (dmog, the review of the `whole` formats, the css, ini and toml parts): the rulings, what landed, what is open, and the working method |
| [`stdlib/`](stdlib/) | the standard library's own definitions in alchemy (`table.alc`, `csv.alc`, and `root.alc`, the root adapters `wrap-object` and `wrap-array`), embedded in the crate (as the copies in `rs/stdlib/`, written by `make embed`): the one implementation of each, run as written |
| [`ci/rust/run.sh`](ci/rust/run.sh) | the gate CI runs |

The crate is the whole language: the reader (the grammar plugin, the
syntax tree with spans, the canonical and layout printers, desugaring),
the resolver and the checker (types, affine streams, protocols, strict
mode), the planner (`explain`), the interpreter, which lowers a plan
through the `Routers` and `Renderers` its host passes in, and the
embedded standard library, whose definitions run as written in every
runtime. The `translate` module composes a translation
from the parts each format's package exports (its manifest's `translate`
object, its render, its lift and its embedding): the one-line main a host
links with them, so that any format the tabnas parsers read can be
written as any other (ADR-27 in tabnas/admin). A format whose package
also hands over a transducer part (`translate.transduce`) can be read
from the parser's rule passes instead of its parsed value
(`compose_parsed`): the transducer makes its events, streamed, and
`tree-contract` holds them to a tree's before the render. The `dmog` command, which composes alchemy,
transduce and render, is
[tabnas-dmog](https://github.com/tabnas/dmog), and so are
the tests that run programs: alchemy
depends on neither transduce nor render, and its CI runs dmog's
gates against each change.

## Build and test

The Rust crate takes the engine and the JSON grammar, and for the tests
the fixture runner and the debug plugin, from crates.io, at the versions
`rs/Cargo.lock` records; the TypeScript and Go ports take theirs from npm
and the Go module proxy. No checkout beside this one is needed, and none
is committed.

```bash
make build
make test
```

With the `dmog` command from
[tabnas-dmog](https://github.com/tabnas/dmog):

```bash
dmog canon export.alc            # fully parenthesized, one form per line
dmog format export.alc           # layout form
dmog check export.alc            # parses, desugars, resolves and checks; silent when it does
dmog explain export.alc          # the plan report
dmog run export.alc response.json   # the CSV, streamed to standard output
```

The program above names `column-from-meta` as the spec writes it
(`docs/language.md`, "Programs"); with that definition added it checks,
and `run` over the spec's document prints the spec's CSV bytes.

## License

MIT. Copyright (c) Richard Rodger.
