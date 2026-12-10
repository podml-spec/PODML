# AGENTS.md — working on PODML

This repository defines a **standard**, not a renderer. The normative
artifacts are the prose specification, the XML Schema, and the examples; any
implementation lives somewhere else and is only a consumer.

Everything committed here is written in English: specification, schema
comments, example text, commit messages. Comments inside examples explain
*why* a construct is there, not what the element name already says.

## Definition of done

A change is finished when all of these are true:

1. Schema, specification, and at least one example describe the same thing.
2. `./tools/validate.sh` is green — every example validates, and the README's
   embedded complex example matches `examples/11-complex.xml`.
3. Any new constraint the schema cannot express appears as a numbered
   semantic rule (S1, S2, …) in §11 of the specification, with a negative test
   if practical.
4. `CHANGELOG.md` mentions the change.
5. The commit is pushed to both remotes: `origin`
   (`https://git.moriz.net/rmoriz/podml.git`) and `github`
   (`https://github.com/podml-spec/PODML.git`).

CI runs the same script: `.github/workflows/validate.yml` and
`.forgejo/workflows/validate.yml` exist for GitHub and Forgejo and do nothing
but call `tools/validate.sh`. Keep the logic in the script, not in YAML.

The website is separate: `.github/workflows/pages.yml` calls
`tools/build-site.sh` and deploys `_site` to GitHub Pages. Changing the README,
the specification, or the example index means that page changes too; check the
rendered output locally with `./tools/build-site.sh` before pushing.

## Layout

```
README.md               entry point, quick start, inline complex example
CHANGELOG.md            one section per release, Keep a Changelog format
spec/v1/index.md        normative prose, one directory per major version
schema/v1/podml.xsd     normative XSD 1.0
examples/NN-name.xml    one complete document per feature area
examples/README.md      what each example demonstrates
tools/validate.sh       the only validation entry point
tools/check-readme.py   guards the README copy against drift
tools/build-site.sh     renders README, spec, and examples into _site
tools/site/             HTML template and stylesheet for the site
```

## Ground rules

1. **The document is data.** No expressions, conditions, loops, or remote
   calls. If a feature needs a decision at render time, it is a rule, not
   syntax.
2. **No vendors in the normative text.** `provider`, `model`, and `name` are
   opaque strings. Do not name a TTS service, a codec vendor, or a host in the
   specification.
3. **v1 is frozen once released.** Every change to v1 must be backward
   compatible. A breaking change becomes `urn:podml:2`, `spec/v2`,
   `schema/v2`; v1 stays valid forever.
4. **Structure in XSD, meaning in §11.** XSD 1.0 covers elements, attributes,
   enumerations, and ID/IDREF. Everything else — file existence, anchor
   resolution, path confinement, priming, nesting bans — is a semantic rule.
5. **One feature, four places.** Schema, specification, example, changelog.
   A feature without an example is not specified.
6. **Examples are documentation.** Keep them realistic, self-consistent, and
   valid under both the schema and the semantic rules.
7. **Paths are relative and confined.** Every `src`, `img`, and `file` stays
   inside the document directory (S1). This is what makes an untrusted
   document harmless.

## Workflow for a change

1. Decide whether the change is additive (v1) or breaking (v2). When in doubt,
   ask before writing.
2. Edit `schema/v1/podml.xsd`: type, element declaration, and membership in
   `TimelineContent` or another group.
3. Edit `spec/v1/index.md`: element reference (§5), semantics in the matching
   section, and a rule in §11 if XSD cannot express it.
4. Add or extend an example. New feature areas get a new `examples/NN-name.xml`
   rather than bloating an existing one; update `examples/README.md`.
5. If the example is the complex one, sync the README copy:
   `python3 tools/check-readme.py` tells you whether it drifted. Copy the file
   content into the fenced block by hand, or with a short script, then rerun.
6. Run `./tools/validate.sh`. Everything must say `ok`.
7. Update `CHANGELOG.md`, commit with an imperative message that explains the
   *why*, and push. Do not add `Co-Authored-By` trailers.

## Adding an element

Checklist:

- [ ] `xs:complexType` (and a group if it contains blocks)
- [ ] global `xs:element` declaration
- [ ] reference from `TimelineContent` (use `ref=`, never a bare `name=`)
- [ ] §5 subsection in document order, with an attribute table
- [ ] semantics paragraph in the matching chapter (§6–§10)
- [ ] semantic rule if XSD cannot express a constraint
- [ ] example that exercises the happy path and the edge case
- [ ] negative test proving invalid documents are rejected (schema or rule)
- [ ] index rows in `README.md`, `examples/README.md`, and §12
- [ ] changelog entry, versioning decision

Section numbers are referenced from other chapters. If you insert a subsection
in the middle, renumber the following ones and search for cross references
(`§5.17`, `§9`, `S23`).

## Conventions

| Thing | Convention |
| --- | --- |
| Element names | lowercase, one word: `episode`, `voices`, `bed`, `ad` |
| Attribute names | kebab-case: `true-peak`, `fade-in`, `text` |
| Enumerated values | lowercase: `voice`, `music`, `sfx`, `error`, `split` |
| IDs | start with a letter or `_`, no periods (anchors use `id.end`) |
| Durations | number plus optional `ms`/`s`, seconds by default |
| Gains | dB, `-96` to `+24`, `0` is unity |
| Loudness | LUFS; true peak in dBTP |
| Defaults | documented in §4.7; XSD defaults are invisible to non-schema parsers |
| Comments in examples | explain intent and consequences, never restate the tag |

## Schema traps

- **`ref=`, not `name=`.** A choice entry `<xs:element name="speech"/>` without
  a type is `xs:anyType` and silently validates anything. This bug existed in
  the timeline group; always reference the global declaration.
- **XSD 1.0 has no conditional content** (no "attribute A or B but not both"),
  no path checks, no "must not contain a descendant". Use semantic rules.
- **`xs:ID`/`xs:IDREF` work** for unique ids and for `speaker`/`pool`. They do
  not cover timing anchors, which are strings — that is S3.
- **Patterns match the whole value.** `A|B` is "whole value is A or B", not a
  substring search. Use `.*` explicitly if you want one.
- **Attribute defaults in XSD are not applied by plain parsers.** Always state
  defaults normatively in the prose as well.
- **Element order is fixed** by the episode sequence. Adding a section means
  editing the schema sequence, every example (if it uses later sections), and
  the structure tree in §3.

## Known scope boundaries

These are deliberately outside the standard and must not creep in:

- rendering, synthesis, mixing, encoding (an implementation's job)
- publishing, feeds, base URLs, chapter images as URLs
- ad insertion, campaign selection, and the chapter shifting it causes
- a semantic validator implementation

If someone asks for these, point at §1.3 (non-goals) and §2.2 (renderer).

## Releases

- While the draft is open, `CHANGELOG.md` keeps a single `1.0-draft` section.
- On release: rename it to `1.0`, tag `v1.0.0`, and push tags.
- A v2 starts with new `spec/v2`, `schema/v2`, and the namespace `urn:podml:2`;
  it does not edit v1.

## Licence

Specification and examples: CC BY 4.0 (`LICENSE-spec`). Schema and tools: MIT
(`LICENSE`). Do not mix them up in new files.
