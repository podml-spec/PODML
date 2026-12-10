# Changelog

All notable changes to PODML are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). The namespace and
the root `version` attribute track the major version.

## [1.0-draft] — 2026-12-10

### Added

- Normative specification `spec/v1/index.md` covering document structure,
  timing, speech, pronunciation, priming, mixing, chapters, and outputs.
- XSD 1.0 schema `schema/v1/podml.xsd`.
- `<ad-slot>` timeline marker for advertising insertion points. It produces no
  audio; the document describes the clean programme.
- Twelve validating example documents in `examples/`.
- `tools/validate.sh` to check all examples.
- Semantic rules S1–S23 for everything the schema cannot express.

### Fixed

- The timeline content group declared its children as untyped local elements,
  so nested `seq`, `par`, `speech`, and the other blocks were not actually
  validated. They now reference the global element declarations.

### Design decisions

- `version="1"` on the root and the major version in the namespace must agree.
- Speech is synthesized one unit per `<speech>`, split only at `<isolate/>`
  or at a declared priming conflict.
- Priming conflicts are declared data (`<priming>`), not renderer heuristics.
- Pronunciation is layered by language and scoped to speech only.
- Chapters are marks in the timeline, not a separate timed list.
- Ad slots are positions, not audio. Advertising and the chapter shifting it
  causes are the publisher's job.
- All asset paths are relative and confined to the document directory.
