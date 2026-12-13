# Changelog

All notable changes to PODML are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). The namespace and
the root `version` attribute track the major version.

## [1.0-draft] — 2026-12-10

### Added

- Normative specification `spec/v1/index.md` covering document structure,
  timing, speech, pronunciation, priming, mixing, chapters, and outputs.
- XSD 1.0 schema `schema/v1/podml.xsd`.
- Optional `credit`, `copyright`, and `source` attributes on `<artwork>`,
  `<audio>`, `<bed>`, and chapter images, plus pool-level defaults inherited by
  their items.
- `<shownotes>` episode metadata with a `type` of `text`, `html`, or `markdown`.
- `<postproduction>` mastering chain: high-pass, low-pass, equalizer, compressor,
  limiter, applied in document order before loudness normalization.
- `<ad>` timeline blocks for advertising. Empty marks a spot the publisher may
  fill; filled carries the advertisement itself as speech, audio, or both.
- `video` and `image` on an `<output>`: a still image over the whole programme
  behind the unchanged mix, for feeds that take no bare audio. Rules S27–S28.
- The quick start now shows a video output: the complex example carries a
  vertical 1080x1920 MP4 next to its audio encodings, and §10.4 names social
  platforms and several frame sizes fed from one mix.
- `loop` on `<bed>`: a short ambience or music file repeats until the bed's
  resolved end and is cut there, the seam crossfaded by 20 ms. Rule S29.
- Optional generated artwork on `<artwork src>`: `card` for a locally drawn
  cover and `auto` for one made by an image model, with `prompt`, `provider`, and
  `model` required for `auto`, and optional `color` on `card`. Renderers MAY support
  the feature; one that does not MUST reject the document with the value named.
  Rules S30–S31.
- `llms.txt` and `llms-full.txt`, plus the specification Markdown and schema as
  plain files, for language models that generate or validate documents.
- Fourteen validating example documents in `examples/`.
- `tools/validate.sh` to check all examples.
- Static site build (`tools/build-site.sh`) and a GitHub Pages workflow for
  <https://podml.org>.
- A `Renderer` link in the site navigation, pointing at the GitHub mirror of
  `talkmaster`.
- Semantic rules S1–S31 for everything the schema cannot express.

### Fixed

- The timeline content group declared its children as untyped local elements,
  so nested `seq`, `par`, `speech`, and the other blocks were not actually
  validated. They now reference the global element declarations.
- The README layout said twelve examples; there are fourteen.

### Design decisions

- `version="1"` on the root and the major version in the namespace must agree.
- Speech is synthesized one unit per `<speech>`, split only at `<isolate/>`
  or at a declared priming conflict.
- Priming conflicts are declared data (`<priming>`), not renderer heuristics.
- Pronunciation is layered by language and scoped to speech only.
- Chapters are marks in the timeline, not a separate timed list.
- Ad blocks are part of the timeline: empty ones are positions, filled ones are
  content. The publisher inserts, replaces, and shifts chapters.
- All asset paths are relative and confined to the document directory.
