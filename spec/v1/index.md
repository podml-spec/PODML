# PODML 1 — Podcast Markup Language

**Status:** Draft 1.0 · **Namespace:** `urn:podml:1` · **Schema:** `schema/v1/podml.xsd`

## Abstract

PODML is an XML vocabulary for describing a complete audio programme: who
speaks, what they say, how it is synthesized, which sounds are mixed with it,
where advertising may be inserted, how it is timed, and how it is encoded. A
PODML document is a *description*, not a program. It contains no code, no
expressions, and no instructions that a renderer must interpret beyond the
rules in this specification.

PODML is designed for generated programmes as much as for hand-written ones:
a document can be produced by a person, by a template, or by a language model,
and rendered by any conforming implementation.

## 1. Introduction

### 1.1 Purpose

A PODML document answers five questions about one episode:

1. **Identity** — which show is this, what is it called, what is it about?
2. **Voices** — which synthetic voices exist, and what do they sound like?
3. **Content** — what is spoken and what is played, in which order and with
   which overlaps?
4. **Sound** — how are the parts mixed and levelled?
5. **Delivery** — which files are produced, in which containers and codecs?

### 1.2 Design goals

- **Declarative.** Everything is data. There are no conditions, loops, or
  external calls.
- **Deterministic.** Given the same document, the same assets, and the same
  `seed`, a conforming renderer produces the same timeline. Random choices are
  seeded and recorded.
- **Reviewable.** A third party can read a document and predict the episode
  without a renderer.
- **Incremental.** Content is addressed by identity, not by position. Changing
  one line does not force re-synthesis of the rest.
- **Portable.** The vocabulary borrows its shape and its timing syntax from
  established standards (SMIL, SSML, DAPT, Podcasting 2.0) without requiring
  any of their tooling.

### 1.3 Non-goals

- PODML is not a player format. It is not streamed, and it is not rendered in a
  browser.
- PODML does not define a synthesis protocol, a provider, or a model. `provider`
  and `model` are opaque strings chosen by the renderer's environment.
- PODML does not define a feed. Feed generation, upload, and publication are
  outside its scope; the document carries the metadata a feed needs, nothing
  more.
- PODML is not a general-purpose audio editor format. It describes a programme,
  not a multi-hour editing session.

## 2. Conformance

The key words MUST, MUST NOT, SHOULD, SHOULD NOT, and MAY are to be
interpreted as described in RFC 2119.

### 2.1 Conforming document

A document is a **conforming PODML 1 document** if:

1. it is well-formed XML;
2. it validates against `urn:podml:1` as defined by `schema/v1/podml.xsd`;
3. it satisfies every semantic rule in §11 that applies to it;
4. its root element is `<episode>` with `version="1"`.

A document that violates a MUST-level rule is invalid. An invalid document MUST
be rejected as a whole; a renderer MUST NOT render part of it.

A document remains conforming when it uses an optional renderer feature such as
generated artwork (§5.2.1). Whether such a document can be rendered depends on
the renderer's support for that feature.

### 2.2 Conforming renderer

A **conforming renderer** MUST:

- accept every conforming document that uses only the optional features it
  supports;
- resolve the timeline as described in §6;
- synthesize each synthesis unit exactly once per distinct content and voice
  configuration, or reuse an identical earlier result (§7.4);
- apply the pronunciation rules of §7.2 and enforce the priming rules of §7.3;
- mix and level as described in §8;
- produce every declared output in §10.

A renderer MAY add implementation-specific configuration (credentials,
endpoints, cache locations) outside the document. Such configuration MUST NOT
change the meaning of a document.

Generated artwork (§5.2.1) is an optional renderer feature. A renderer that does
not support it MUST reject a document that asks for it, naming the unsupported
`src` value, and MUST NOT treat that value as a file path.

### 2.3 Conforming validator

A **conforming validator** checks §2.1 items 1–4 and reports each violation
with the element's `id` when one exists, or with an XPath to the offending
element otherwise. It MUST distinguish *structural* violations (schema) from
*semantic* violations (§11).

## 3. Document structure

A document has exactly one root and a fixed sequence of sections:

```
episode
├── show                 identity: name, kind, artwork, author, category, link
├── title?               episode title
├── description?         episode description
├── shownotes?           show notes, content left to the publisher
├── voices               one or more voice definitions
├── sounds?              named pools of audio assets
├── pronunciation*       zero or more rule layers, optionally per language
├── priming?             conflict declarations
├── mix?                 mixing and levelling parameters
├── postproduction?      optional mastering chain
├── timeline             the programme itself
└── outputs              one or more output files
```

Section order is fixed so that a document can be read top-down: identity,
voices, rules, then content, then delivery.

## 4. Common conventions

### 4.1 Versions

The root element carries `version="1"` and the namespace carries the major
version (`urn:podml:1`). Both MUST agree. A renderer MUST reject a document
whose major version it does not implement, with a message naming both versions.

### 4.2 Identifiers

`id` attributes are XML IDs: they MUST be unique within the document, MUST
start with a letter or underscore, and MUST NOT contain periods. The last
restriction exists because periods separate the identifier from `.begin` and
`.end` in time references (§6.3).

Identifiers are referenced by:

- `speaker` on `<speech>` → a `<voice id>`;
- `pool` on `<separator>` → a `<pool id>`;
- `begin`/`end` time references → any timed element;
- `endsync` on `<par>` → a child element.

### 4.3 Durations

A duration is a non-negative decimal number with an optional unit:

| Form | Meaning |
| --- | --- |
| `2` | 2 seconds |
| `2.5s` | 2.5 seconds |
| `250ms` | 250 milliseconds |

Negative durations are not allowed. Negative *offsets* are allowed only inside
a time reference (§6.3).

### 4.4 Levels and gains

`gain` and `volume` are decibels relative to full scale: `0` is unity, `-6` is
roughly half the amplitude, `-96` is silence. The valid range is −96 to +24.

### 4.5 Languages

`lang` is a BCP 47 language tag (`en`, `de`, `de-AT`, `zh-Hant`). The episode
language is the default for every element that can contain speech. A `lang` on
`<seq>`, `<par>`, or `<speech>` overrides it for that subtree.

### 4.6 Paths

Every `src`, `img`, and `file` value is a path relative to the directory that
contains the document. Absolute paths and paths that escape the directory
(`..`) are invalid (S1). This keeps a document and its assets self-contained
and makes an untrusted document harmless.

### 4.7 Booleans and defaults

Booleans are `true` or `false`. Defaults are normative and apply even though
XML Schema defaults are only seen by schema-aware parsers:

| Attribute | Default |
| --- | --- |
| `episode/@priming` | `error` |
| `audio/@role` | `sfx` |
| `bed/@duck` | `true` |
| `bed/@loop` | `false` |
| `chapter/@hidden` | `false` |
| `mix/@loudness` | `-16` |
| `mix/@true-peak` | `-1` |
| `mix/@sample-rate` | `48000` |
| `mix/@crossfade` | `0.65s` |
| `mix/@duck` | `-12` |
| `output/@channels` | `2` |
| `output/@chapters` | `true` |
| `output/@artwork` | `true` |
| `pool/@order` | `cycle` |
| `equalizer/@type` | `peak` |
| `compressor/@ratio` | `2` |
| `compressor/@attack` | `20ms` |
| `compressor/@release` | `250ms` |
| `compressor/@makeup` | `0` |
| `limiter/@ceiling` | `-1` |
| `limiter/@attack` | `5ms` |
| `limiter/@release` | `50ms` |
| `shownotes/@type` | `text` |

### 4.8 Seeding

`seed` on `<episode>` is an integer. It seeds every random choice in the
document: pool selection (§8.5) and any implementation-specific randomness.
Without `seed`, a renderer MUST derive a stable seed from `date` and the
document content, so that rerendering an unchanged document reproduces the same
episode.

## 5. Element reference

### 5.1 `<episode>`

The root element.

| Attribute | Required | Meaning |
| --- | --- | --- |
| `version` | yes | Must be `1`. |
| `date` | yes | Publication date, `YYYY-MM-DD`. |
| `lang` | yes | Default language. |
| `priming` | no | Default priming mode (§7.3). |
| `seed` | no | Integer seed for random choices. |

### 5.2 `<show>`

Identity of the programme.

| Attribute | Required | Meaning |
| --- | --- | --- |
| `name` | yes | Show name as spoken and published. |
| `kind` | no | Free-text format label (`podcast`, `audio drama`, …). |

Children, in order: `<artwork src>`, `<author>`, `<category>`, `<link>`.

`<artwork>` names the cover image. It SHOULD be square, at least 1400 × 1400
pixels, and at most 512 KB after encoding. `artwork` on an output embeds it.

Artwork, like every sound, MAY carry `credit` (the attribution to publish),
`copyright` (the rights statement), and `source` (where it came from). These
are metadata: a renderer embeds the image but never speaks the credit.

### 5.2.1 Generated artwork (optional)

`artwork/@src` is either a local path (S1) or one of the reserved values `card`
and `auto`. Generated artwork is an optional renderer feature; §2.2 says what a
renderer that does not support it must do.

| Attribute | Applies to | Meaning |
| --- | --- | --- |
| `prompt` | `auto` | REQUIRED there. Text prompt for the image model. |
| `provider` | `auto` | Optional. Renderer-specific image provider name. |
| `model` | `auto` | REQUIRED there. Renderer-specific model name. |
| `color` | `card` | Optional. Background colour as `#rrggbb`. |

`card` asks the renderer to draw the cover locally, without a network or an
external model. The layout is renderer-defined; it SHOULD carry the show name,
the programme length, and a note that the episode was produced with PODML. The
result SHOULD follow the artwork sizing rule above.

`auto` asks the renderer to produce the cover with an image model. `prompt` and
`model` are required, must not be empty, and describe the image and the model
to use; the standard has no default model, because those names change. `provider`
is optional and opaque; a renderer MAY use it to select a service and MAY
document its own default. Credentials and endpoints stay renderer configuration
(§2.2).

A renderer that supports `card` or `auto` MUST resolve the cover before it
embeds or renders it. It MUST fail the render rather than publish a missing or
empty image. Caching, regeneration, and any command-line switch are
renderer-specific.

`prompt`, `provider`, and `model` MUST NOT appear with a path or with `card`;
`color` MUST NOT appear with a path or with `auto`. Generated values are valid
only on `show/artwork`; `output/@image` and a chapter's `img` remain paths.

### 5.3 `<title>`, `<description>`, and `<shownotes>`

Plain text, no markup. They are episode metadata: they are published and
written into output metadata, but they are never spoken. Speech belongs in the
timeline.

`<shownotes>` is the long-form note that goes with the episode in a feed or on
a website. Its content is deliberately unspecified: the `type` attribute says
how to read it (`text`, `html`, or `markdown`, default `text`) and the element
text is passed through to the publisher. A renderer MUST NOT parse, rewrite, or
speak it.

### 5.4 `<voices>` and `<voice>`

Declares the voices available to the episode. Every `speaker` in the timeline
MUST reference one of these ids (S8).

| Attribute | Required | Meaning |
| --- | --- | --- |
| `id` | yes | Voice identifier. |
| `provider` | yes | Opaque provider name. |
| `model` | yes | Opaque model name. |
| `name` | yes | Voice name within the provider. |
| `style` | no | Speaking style hint (`warm`, `laughing`, …). |
| `speed` | no | Rate multiplier, 0.25–4. |
| `pitch` | no | Pitch shift in semitones, −12 to +12. |
| `lang` | no | Voice language, if it differs from the episode. |

`style`, `speed`, and `pitch` are **inherited**: a `<seq>` or `<par>` may set
them for its subtree, and a nearer element overrides a farther one (§7.5).
`provider`, `model`, and `name` are not inheritable; a voice is always the same
voice.

### 5.5 `<sounds>`, `<pool>`, `<audio>`

Pools are named collections of audio assets from which `<separator>` draws
(§8.5).

| Attribute | Required | Meaning |
| --- | --- | --- |
| `id` | yes | Pool identifier. |
| `order` | no | `cycle` (default), `random`, `first`. |
| `gain` | no | Default gain for all items in the pool. |
| `gap` | no | Silence inserted after each item drawn from this pool. |
| `credit` | no | Default attribution for the pool's items. |
| `copyright` | no | Default rights statement for the pool's items. |
| `source` | no | Default provenance for the pool's items. |

Pool children are `<audio>` elements. They share the `<audio>` definition
below; `role`, `gain`, `trim`, `fade-in`, and `fade-out` apply to the drawn
item. `id`, `begin`, and `end` have no meaning inside a pool and SHOULD be
omitted.

`credit`, `copyright`, and `source` on a pool are defaults for its items. An
item's own value wins; a missing item value falls back to the pool. This keeps
a whole sound library credited once instead of on every file.

### 5.6 `<pronunciation>`

One rule layer. Repeatable; the optional `lang` limits the layer to speech in
that language. Layers without `lang` apply to every language. Within a layer,
rules apply in document order (§7.2).

| Child | Attributes | Effect |
| --- | --- | --- |
| `<sub>` | `match`, `say` | Replace a literal word or phrase. |
| `<rule>` | `match`, `replace`, `flags` | Replace a regular expression match. `flags` may contain `i`. |
| `<say-as>` | `match`, `interpret-as` | Speak the matched text as a category: `year`, `number`, `ordinal`, `date`, `time`, `telephone`, `characters`. |
| `<protect>` | `term` | The term MUST NOT be altered by any rule. |

### 5.7 `<priming>`

Declares pairs of terms that MUST NOT share a synthesis unit (§7.3).

| Attribute | Required | Meaning |
| --- | --- | --- |
| `mode` | no | Default for its conflicts: `error`, `split`, `off`. |

Each `<conflict>` has `a` and `b` (regular expressions) and an optional
`action` that overrides the mode for that pair.

### 5.8 `<mix>`

| Attribute | Default | Meaning |
| --- | --- | --- |
| `loudness` | −16 | Target integrated loudness in LUFS. |
| `true-peak` | −1 | Maximum true peak in dBTP. |
| `sample-rate` | 48000 | Internal mix sample rate in Hz. |
| `crossfade` | 0.65s | Crossfade between adjacent `role="voice"` items. |
| `duck` | −12 | Attenuation applied to a ducking bed while voice is active, in dB. |

### 5.9 `<timeline>`

Contains exactly one `<seq>`, the root sequence.

### 5.10 `<seq>` and `<par>`

`<seq>` places its children one after another. `<par>` starts its children
together. Both may be nested to any depth, and both accept the inherited style
attributes (`style`, `speed`, `pitch`, `lang`) and timing attributes (`id`,
`begin`, `end`).

`<par>` also accepts `endsync`: `first`, `last` (default), or the `id` of a
child. It determines when the parallel group ends.

### 5.11 `<speech>`

One spoken passage.

| Attribute | Required | Meaning |
| --- | --- | --- |
| `speaker` | yes | Reference to a `<voice id>`. |
| `src` | no | Text file to speak instead of inline content. |
| `priming` | no | Overrides the episode priming mode for this element. |
| `id`, `begin`, `end` | no | Timing (§6). |
| `style`, `speed`, `pitch`, `lang` | no | Inherited style overrides. |

The element contains either inline text with optional markup, or the `src`
attribute with empty content. Supplying both, or neither, is invalid (S6).

Inline markup:

| Element | Attributes | Meaning |
| --- | --- | --- |
| `<break time>` | `time` | Insert a pause. A renderer SHOULD realize it as a synthesis-unit boundary. |
| `<emphasis level>` | `level` = `strong`, `moderate`, `reduced` | Emphasis hint. |
| `<prosody>` | `rate`, `pitch`, `volume` | Overrides for the contained span. |
| `<isolate/>` | — | Force a new synthesis unit here (§7.1). |

`<emphasis>` may contain `<break>` and `<isolate/>`. `<prosody>` may contain
`<break>`, `<emphasis>`, and `<isolate/>`. Deeper nesting is not allowed.

### 5.12 `<audio>`

A pre-recorded asset placed on the timeline, or an item in a pool.

| Attribute | Required | Meaning |
| --- | --- | --- |
| `src` | yes | Path to the audio file. |
| `role` | no | `voice`, `music`, or `sfx`. Default `sfx`. |
| `gain` | no | Level in dB relative to the file. |
| `trim` | no | `start-end` range to use from the file. |
| `fade-in`, `fade-out` | no | Fade durations. |
| `credit` | no | Attribution text for the asset. |
| `copyright` | no | Rights statement for the asset. |
| `source` | no | URL or other provenance. |
| `id`, `begin`, `end` | no | Timing. |

`role` decides processing: `voice` items receive voice treatment and
crossfade with adjacent voice items; `music` and `sfx` do not. A recorded
interview or a pre-produced moderation is `voice`; a jingle is `music`.
`loop` exists on `<bed>` only (§5.13).

### 5.13 `<bed>`

Music or ambience that lies *under* the other items of its enclosing `<par>`.

| Attribute | Required | Meaning |
| --- | --- | --- |
| `src` | yes | Path to the audio file. |
| `gain` | no | Level in dB. |
| `duck` | no | Duck under voice. Default `true`. |
| `loop` | no | Repeat the file until the bed's resolved end. Default `false`. |
| `fade-in`, `fade-out` | no | Fade durations. |
| `credit` | no | Attribution text for the asset. |
| `copyright` | no | Rights statement for the asset. |
| `source` | no | URL or other provenance. |
| `id`, `begin`, `end` | no | Timing. An explicit `end` extends the enclosing `<par>`. |

A `<bed>` MUST be a child of a `<par>` (S13). Without an explicit `end` it
follows the par's `endsync`; with one, the par lasts at least until that
end, which is how an outro tail is written. It MUST NOT be a child of
`<sounds>`.

### 5.14 `<pause>`

Silence of a given length: `time` is required. An optional `id` allows time
references to it.

### 5.15 `<separator>`

Draws one item from a pool and places it: `pool` is required, `gain` optionally
overrides the pool gain. A separator behaves like an `<audio>` with the pool
item's role and a trailing `gap` (§8.5).

### 5.16 `<chapter>`

A chapter mark at the position where it appears.

| Attribute | Required | Meaning |
| --- | --- | --- |
| `title` | yes | Chapter name. |
| `img` | no | Chapter image, relative path. |
| `img-credit` | no | Attribution for the chapter image. |
| `img-copyright` | no | Rights statement for the chapter image. |
| `img-source` | no | Provenance of the chapter image. |
| `url` | no | Link associated with the chapter. |
| `hidden` | no | Default `false`. |

Chapters are not timed: their position is derived from the timeline (§9).

### 5.17 `<ad>`

An advertising block. The element has two modes:

- **Empty** — `<ad/>` marks a place where the publisher may insert
  advertising. It produces no audio and has zero duration.
- **Filled** — `<ad>…</ad>` contains the advertisement itself: spoken lines,
  produced spots, music beds, pauses. Its children play in sequence, like the
  children of a `<seq>`, and are part of the mix and of the episode duration.

`<ad>` MUST be a child of a `<seq>` (S23) and MUST NOT contain another `<ad>`
or a `<chapter>` (S24). It has no attributes.

Filled advertising is ordinary content to a renderer: it is synthesized and
mixed like everything else, and its cache keys follow the same rules. What
makes it an `<ad>` is meaning, not processing: a publisher can see that the
audio is advertising, disclose it, account for it, or replace it where the host
supports replacement.

An empty `<ad/>` is the only case in which the document asks someone else to
add audio. Its position resolves like a chapter's (§9.1).

### 5.18 `<outputs>` and `<output>`

One element per file to produce.

| Attribute | Required | Meaning |
| --- | --- | --- |
| `file` | yes | Output path relative to the document. |
| `container` | yes | `mp4`, `wav`, `flac`, `mp3`. |
| `codec` | no | `aac`, `pcm`, `flac`, `mp3`. Defaults per container (§10). |
| `bitrate` | no | Lossy bitrate, e.g. `128k`. |
| `channels` | no | `1` or `2`. Default `2`. |
| `sample-rate` | no | Output sample rate in Hz. Default: the mix rate. |
| `chapters` | no | Write chapter marks. Default `true`. |
| `artwork` | no | Embed cover art. Default `true`. |
| `video` | no | Frame size `WIDTHxHEIGHT`, e.g. `1080x1920`. Turns the output into a video (§10.4). |
| `image` | no | Still image for the video frame. Defaults to the show artwork (S28). |

### 5.19 `<postproduction>`

An optional mastering chain for the mixed programme. Effects apply in
document order (§8.7).

| Element | Attributes | Meaning |
| --- | --- | --- |
| `<high-pass>` | `frequency` | Remove everything below the frequency. |
| `<low-pass>` | `frequency` | Remove everything above the frequency. |
| `<equalizer>` | `type` (`peak`, `low-shelf`, `high-shelf`; default `peak`), `frequency`, `gain`, `q` | Shape a band. `q` applies to peaks; shelves use a gentle slope. A bass boost is a `low-shelf`. |
| `<compressor>` | `threshold`, `ratio` (default 2), `attack` (default 20ms), `release` (default 250ms), `makeup` (default 0) | Reduce dynamics above the threshold; `makeup` raises the result. |
| `<limiter>` | `ceiling` (default −1), `attack` (default 5ms), `release` (default 50ms) | Keep peaks below the ceiling. |

Frequencies are Hz, gains and thresholds are dB, durations use §4.3.
Effects are implementation-independent: a renderer maps them to its own DSP,
but their order and their parameter meaning are fixed.

## 6. Timing model

### 6.1 Two structures

The timeline is built from two constructs:

- **sequence** (`<seq>`): children follow one another;
- **parallel** (`<par>`): children start at the same instant.

These compose arbitrarily: a parallel group can contain sequences, a sequence
can contain parallel groups.

### 6.2 Default placement

- In a `<seq>`, the first child starts at the sequence start; every following
  child starts when its predecessor ends.
- In a `<par>`, every child starts at the parallel group's start, unless it has
  its own `begin`.
- A child's end is its own content end, unless it has an `end` attribute.
- In a `<seq>`, an explicit `begin` *overrides* sequential placement. This is
  how deliberate overlap is written: give the later item a `begin` that lies
  before its predecessor's end.

### 6.3 Time references

`begin` and `end` accept two forms:

1. **Offset** — a duration from the parent's start: `begin="0.5s"`.
2. **Anchor** — another element's edge, optionally shifted:
   `begin="intro.end"`, `begin="intro.end-1.2s"`, `end="closing.begin+250ms"`.

Anchors allow content to be edited without recomputing absolute times, which
matters because synthesized speech changes length when its text changes.

### 6.4 Resolution

A renderer MUST resolve the timeline in this order:

1. Build a directed graph of edges: containment, sequential order, anchors.
2. Reject cycles (S4).
3. Resolve every anchor to an absolute time.
4. Reject any item whose `end` precedes its `begin` (S5).
5. Compute the end of every parallel group from `endsync`.

Because anchors can refer forward, resolution is not a single top-down pass.
A conforming renderer MUST accept forward references.

### 6.5 `endsync`

`endsync="last"` (default) ends a parallel group when its last child ends;
`first` ends it when the first child ends, truncating the rest; an identifier
ends it when that child ends.

A `<bed>` with an explicit `end` can extend the group beyond the `endsync`
result. The `endsync` still decides when the other children stop; the bed
only keeps the group alive for its own tail. An explicit bed end before its
own start is invalid (S26).

### 6.6 Worked example

```xml
<par endsync="opening">
  <bed src="intro.wav"/>
  <speech id="opening" speaker="host">Welcome.</speech>
</par>
<pause time="0.5s"/>
<par>
  <speech id="a" speaker="host">Question?</speech>
  <speech begin="a.end-1.2s" speaker="guest">Interruption.</speech>
</par>
```

If `opening` takes 3.0 s and `a` takes 2.4 s, then:

- the bed spans 0.0–3.0 s;
- the pause spans 3.0–3.5 s;
- `a` spans 3.5–5.9 s;
- the guest starts at 5.9 − 1.2 = 4.7 s and overlaps the host by 1.2 s.

## 7. Speech

### 7.1 Synthesis units

A **synthesis unit** is the smallest text a renderer sends to a speech engine.
Unit boundaries are:

- every `<speech>` element;
- every `<isolate/>` inside it;
- every priming split (§7.3).

A renderer MUST treat each synthesis unit independently: its own request, its
own result, its own cache key. Units are joined without crossfade, with a short
pause (§8.2).

### 7.2 Pronunciation

Rules are applied to the text of a synthesis unit after inline markup has been
flattened, and before it is sent to the engine.

1. Collect all `<pronunciation>` layers whose `lang` is absent or equals the
   effective language of the speech element.
2. Apply their rules in document order.
3. `sub` matches a literal string, case-insensitively, at word boundaries;
   among overlapping matches, the longest wins.
4. `rule` matches a regular expression; `flags` may contain `i`.
5. `say-as` marks a match for category-specific reading; it does not change the
   text.
6. `protect` names a term that no rule may alter (S10).
7. Replacement output is not re-scanned by rules that already ran. A rule MAY
   match text produced by an earlier rule, in document order.

Pronunciation affects speech only. `<title>`, `<description>`, and published
metadata keep the written form.

### 7.3 Priming and conflicts

Some speech engines are sensitive to co-occurring terms: a word can be
pronounced differently when a similar word appears nearby. `<priming>` makes
that a declared, checkable constraint instead of an accident.

For each synthesis unit, after pronunciation:

- if the text matches both sides of any `<conflict>`, the conflict is *active*;
- the effective mode is, in order: the `<conflict>`'s `action`, the
  `<speech>`'s `priming`, the `<priming>`'s `mode`, the episode's `priming`.

Modes:

| Mode | Behaviour |
| --- | --- |
| `error` | The document is invalid; report the element id and both matches (S11). |
| `split` | Split the unit at a sentence boundary so the terms land in different units (S12 if impossible). |
| `off` | No check. |

A split MUST occur at a sentence boundary. If both terms occur in the same
sentence, the document is invalid even in `split` mode: there is no honest
place to cut.

`<isolate/>` is the author's tool for placing the boundary exactly; a renderer
MUST honour it before considering automatic splits.

### 7.4 Caching

A renderer SHOULD reuse a previously synthesized unit when its cache key is
unchanged. The cache key MUST cover:

- the synthesized text after pronunciation;
- the resolved voice (`provider`, `model`, `name`);
- the resolved `style`, `speed`, `pitch`, and `lang`;
- the synthesis-unit text including inline markup that affects speech.

A change to any of these MUST produce a new unit. A change to position,
timing, mixing, or output settings MUST NOT.

### 7.5 Inheritance of style

`style`, `speed`, `pitch`, and `lang` inherit from the nearest ancestor that
sets them; a `<speech>` overrides its enclosing `<seq>` or `<par>`. Inherited
values are part of the speech cache key and of the document's meaning.

## 8. Mixing

### 8.1 Model

Mixing places items on a two-dimensional grid: time and layer. Items in a
`<seq>` occupy successive intervals; items in a `<par>` occupy the same
interval and are mixed. A `<bed>` adds a layer that spans its whole `<par>`.

### 8.2 Joins

- Between adjacent `role="voice"` items that do not overlap: a crossfade of
  `mix/@crossfade`.
- Between synthesis units of one `<speech>`: a splice (no crossfade) and a short
  pause.
- Between any other adjacent items: concatenation, with the item's `gap` if it
  has one.
- Overlapping items: mixed, not crossfaded.

### 8.3 Roles

| Role | Treatment |
| --- | --- |
| `voice` | High-pass filter, voice level policy, voice-to-voice crossfade. |
| `music` | No voice processing. |
| `sfx` | No voice processing; full level unless `gain` is set. |

### 8.4 Bed and ducking

A `<bed>` is mixed under the other items of its `<par>`. With `duck="true"`, it
is attenuated by `mix/@duck` dB while any `role="voice"` item is active, and
returns to its own gain when no voice is active. `fade-in` and `fade-out`
apply at the bed's own edges, not at duck transitions.

A bed that should trail after the last voice needs an explicit `end`: the
par would otherwise end with the speech. Silence for the tail is not needed;
the bed itself keeps the group open (§6.5).

A bed with `loop="true"` repeats its file until its resolved end and is cut
there, mid-file if the end falls inside a repeat; the last repeat stops early
rather than running to its own end. Because a bed's end never depends on the
bed itself, the target length is always known before the bed is placed.

The repeat is gapless in the sense that no silence and no silence-detection
step is involved: the loop point is crossfaded by 20 ms and the total bed
length is unchanged by that crossfade. The crossfade belongs to the seam, not
to the bed's edges: `fade-in` and `fade-out` still apply at the bed's own
edges, and the seam is not a duck transition. The asset of a looped bed MUST
have a duration greater than zero (S29); an asset shorter than 40 ms loops
without the crossfade.

### 8.5 Pools and separators

A `<separator>` draws exactly one item from its pool:

- `order="first"` — always the first item;
- `order="cycle"` — a deterministic shuffle per (seed, pool), walked through in
  order and reshuffled when exhausted;
- `order="random"` — a deterministic random pick per (seed, pool, separator
  position), with replacement.

The draw MUST be stable: rerendering the same document with the same `seed`,
the same pool contents, and the same separator positions selects the same
items. Adding an item to a pool MAY change later draws; it MUST NOT change
earlier ones.

The drawn item is processed like an `<audio>` with the pool's default gain,
the separator's `gain` if present, and the pool's `gap` appended as silence.
Its credit metadata resolves the same way: the item's own value, otherwise the
pool's.

### 8.6 Loudness

After mixing, the programme is normalized to `mix/@loudness` with a true-peak
limit of `mix/@true-peak`. Normalization is the last processing step and MUST
not be applied per item.

### 8.7 Postproduction

After the buses are mixed, the optional `<postproduction>` chain runs on the
whole programme, in document order. Only then does loudness normalization
apply; `true-peak` remains the final ceiling.

The chain is applied once, not per output: every output shares the mastered
mix. A renderer MUST apply every declared effect; silently skipping an
unsupported one is invalid (S25).

## 9. Chapters, ad slots, and artwork

### 9.1 Chapter positions

A `<chapter>` marks the instant at which the *next* timed item in the same
parent starts. If no timed item follows, it marks the parent's end. A chapter
inside a `<par>` marks the par's start.

Chapters MUST be emitted in non-decreasing time order. Two chapters at the same
instant are allowed and keep document order.

### 9.2 Chapter images

`img` is a local path like every other asset (S1), and it is published as an
absolute URL by the publication step, which is outside this specification.
`img-credit`, `img-copyright`, and `img-source` are metadata for that step and
never affect the rendered audio.
A renderer MUST NOT invent a URL. If `img` cannot be resolved to a URL at
publication time, the chapter keeps its title and loses its image.

### 9.3 Artwork

`show/artwork` is the episode cover. Outputs with `artwork="true"` embed it.
Outputs that cannot carry artwork ignore it (S18). When the artwork is
generated (§5.2.1), the renderer resolves it before embedding, and video
outputs use the resolved cover (S28).

### 9.4 Advertising positions

An empty `<ad/>` marks a possible insertion point, not a break in the audio: a
renderer MUST NOT synthesize, insert, or reserve any audio for it. Its position
is derived exactly like a chapter's: the start of the next timed item in the
same sequence, or the end of that sequence.

A filled `<ad>` is content. It occupies its own duration, and the next timed
item starts after it.

A renderer MUST expose every ad block to the publication step: for an empty one
the resolved position and the episode duration; for a filled one its start and
end. That lets a host place markers or replace the advertisement without
re-parsing the document.

Whether a block becomes a pre-roll, a mid-roll, or a post-roll is the
publisher's classification of its position; PODML does not label it.

If a publisher inserts or replaces advertising, everything after it shifts —
chapter marks and their images included. That post-insertion timeline is
outside this specification: the document describes the programme before
insertion.

## 10. Outputs

### 10.1 Defaults and compatibility

| Container | Default codec | Bitrate allowed | Chapters | Artwork |
| --- | --- | --- | --- | --- |
| `mp4` | `aac` | yes | yes | yes |
| `wav` | `pcm` | no | no | no |
| `flac` | `flac` | no | no | no |
| `mp3` | `mp3` | yes | no | no |

A codec that does not belong to the container is invalid (S16). A bitrate on a
lossless output is invalid (S17). `chapters` and `artwork` on a container that
cannot carry them are ignored (S18); authors SHOULD set them to `false` for
clarity. `video` on a container other than `mp4` is invalid (S27).

### 10.2 Multiple outputs

A document MAY declare several outputs. They share one mix; only encoding
differs. Producing an additional output MUST NOT require re-synthesis or
re-mixing.

### 10.3 Files

`file` is relative to the document directory (S1) and MUST be unique within the
document (S19). A renderer MUST NOT overwrite a file it also reads as an asset.

### 10.4 Video

`video` names a frame size and turns the output into a video, for platforms that
take no bare audio — a feed player or a social network — usually vertical. The
programme is unchanged: the mix is the audio track, without re-synthesis or
re-mixing (§10.2). One document MAY carry several sizes at once: a vertical cut
for a feed and a square one for a profile are ordinary multiple outputs, and
they share the mix.

One still image covers the frame for the whole duration: `image`, otherwise the
show artwork (S28). Authors SHOULD give an image that already fits the frame.
A renderer MAY fit a mismatched image by cropping it or by padding it with a
blurred copy, and MUST NOT stretch it. Frame rate, pixel format, and profile are
the renderer's choice; authors SHOULD choose a size the target platform accepts.

Chapter marks carry little meaning in a feed player, so authors SHOULD set
`chapters="false"` on video outputs and rely on `chapters="true"` elsewhere.

## 11. Semantic rules

XSD 1.0 cannot express the following. A conforming validator MUST check them;
a conforming renderer MUST enforce them.

| Rule | Requirement |
| --- | --- |
| S1 | Every `src`, `img`, and `file` that names a path is relative, stays inside the document directory, and exists. |
| S2 | Every `id` is unique. |
| S3 | Every anchor in `begin`/`end` names an existing `id`. |
| S4 | The timing graph has no cycles. |
| S5 | No item resolves to `end < begin`. |
| S6 | `<speech>` has either `src` or inline content, not both and not neither. |
| S7 | A synthesis unit is not empty after pronunciation. |
| S8 | Every `speaker` references a declared `<voice id>`. |
| S9 | Every `separator/@pool` references a declared `<pool id>`. |
| S10 | No rule matches a `protect` term. |
| S11 | Under `error`, no synthesis unit contains both sides of a conflict. |
| S12 | Under `split`, no sentence contains both sides of a conflict. |
| S13 | `<bed>` appears only as a child of `<par>`. |
| S14 | `trim` end is greater than its start. |
| S15 | `endsync` names a child of that `<par>`, or is `first`/`last`. |
| S16 | `codec` belongs to `container`. |
| S17 | `bitrate` appears only with a lossy codec. |
| S18 | `chapters`/`artwork` on containers that cannot carry them are ignored, not errors. |
| S19 | Output files are unique and do not collide with asset paths. |
| S20 | `date` is a real calendar date. |
| S21 | `img` resolves locally when it is not an absolute URL. |
| S22 | Unknown elements or attributes are rejected, not ignored. |
| S23 | `<ad>` is a child of a `<seq>`, never of a `<par>`. |
| S24 | `<ad>` contains no nested `<ad>` and no `<chapter>`. |
| S25 | Every `<postproduction>` effect is applied, in document order, before loudness normalization. |
| S26 | A `<bed>` explicit `end` does not resolve before its start. |
| S27 | `video` appears only on an `mp4` output. |
| S28 | A video output resolves an image: its own `image` or the show artwork. |
| S29 | The asset of a bed with `loop="true"` has a duration greater than zero. |
| S30 | `artwork/@src` is a path or `card`/`auto`; `prompt` and `model` are required and non-empty with `auto` and forbidden otherwise; `provider` appears only with `auto`; `color` appears only with `card`. |
| S31 | Generated artwork values appear only on `show/artwork`; `output/@image` and a chapter's `img` are paths. |

## 12. Examples

| File | Demonstrates |
| --- | --- |
| `01-minimal.xml` | The smallest valid document: one voice, one output. |
| `02-two-hosts.xml` | Two hosts, intro and outro beds, separator pool, chapters. |
| `03-interview-overlap.xml` | Overlapping speech, external recorded voice, ambience. |
| `04-audio-drama.xml` | Scenes, effects, `<emphasis>`, `<prosody>`, anchor placement. |
| `05-news-magazine.xml` | Many chapters, MP4/MP3/FLAC outputs from one mix. |
| `06-narrative-pronunciation.xml` | `sub`, `rule`, `say-as`, `protect`, priming split, `<isolate/>`. |
| `07-bilingual.xml` | Language layers, per-language pronunciation, `lang` on `<seq>`. |
| `08-separator-pools.xml` | Pool orders, gains, gaps, trims, fades. |
| `09-panel-crosstalk.xml` | Three-way overlap, laughter, style overrides. |
| `10-fiction-styles.xml` | Nested sequences overriding speed, pitch, style. |
| `11-complex.xml` | Everything at once: four voices, three pools, two language layers, priming, overlap, external audio, inline markup, a mastering chain, a trailing outro bed, hidden chapter, four outputs, one a vertical video. |
| `12-ads.xml` | Empty advertising blocks (publisher-placed pre-, mid-, and post-rolls) and a filled block with a host-read line and a produced spot. |
| `13-video.xml` | A vertical video output for a feed player, with a still image and the same mix as plain audio. |
| `14-loop-bed.xml` | A short ambience looped under a long monologue: `loop`, an explicit `end` tail, crossfaded seam. |

Run `tools/validate.sh` to check them all.

## Annex A — Versioning

The namespace encodes the major version: `urn:podml:1`. The root element
repeats it in `version`. A future major version becomes `urn:podml:2` and lives
in `spec/v2` and `schema/v2`; v1 documents stay valid forever. Editorial
clarifications that do not change meaning do not change the version.

## Annex B — Relationship to other standards

PODML borrows deliberately:

- **SMIL** — `<seq>`, `<par>`, `begin`/`end`, `endsync`, and anchor arithmetic.
  PODML does not implement SMIL players, layout, or `switch`.
- **SSML** — `<break>`, `<emphasis>`, `<prosody>`, `<say-as>`, `<sub>`,
  `<mark>`-like isolation. PODML documents are not passed to a synthesizer as
  SSML; renderers map the markup to their own controls.
- **TTML2 / DAPT** — the idea of named characters with timed dialogue and
  gain automation for dubbing. PODML is simpler and does not target a master
  video clock.
- **Podcasting 2.0** — chapter metadata, including images.
- **OpenTimelineIO** — the mental model of tracks, gaps, transitions, and
  markers.

PODML is not a profile of any of them. It is a small, closed vocabulary that
shares their names so that the concepts are familiar.

## Annex C — Changelog

| Version | Date | Change |
| --- | --- | --- |
| 1.0-draft | 2026-12-10 | First draft: document structure, timing, speech, mixing, chapters, outputs. |
