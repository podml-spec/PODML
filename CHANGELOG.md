# Changelog

All notable changes to PODML are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). The namespace and
the root `version` attribute track the major version.

## [1.0-draft] — 2026-12-10

### Added

- Normative specification `spec/v1/index.md` covering document structure,
  timing, speech, pronunciation, priming, mixing, chapters, and outputs.
- XSD 1.0 schema `schema/v1/podml.xsd`.
- Eleven validating example documents in `examples/`.
- `tools/validate.sh` to check all examples.
- Semantic rules S1–S22 for everything the schema cannot express.

### Design decisions

- `version="1"` on the root and the major version in the namespace must agree.
- Speech is synthesized one unit per `<speech>`, split only at `<isolate/>`
  or at a declared priming conflict.
- Priming conflicts are declared data (`<priming>`), not renderer heuristics.
- Pronunciation is layered by language and scoped to speech only.
- Chapters are marks in the timeline, not a separate timed list.
- All asset paths are relative and confined to the document directory.
