# Design — `loop` on `<bed>`

Date: 2026-12-10 · Status: approved in conversation · Additive to v1

## Intent

A bed is the only timed element whose length comes from outside itself: its
own `end`, otherwise the enclosing `<par>`'s `endsync`. Today a renderer
therefore has to pad a too-short bed with silence (`apad` in the renderer), so
a room tone or a four-bar music loop longer than the asset degrades into
silence partway through. The feature makes a short asset usable for any bed
length without looping in some audio editor first.

## Why the timeline always has an answer

`endsync` may not name a `<bed>`, so a bed's end never depends on the bed.
Both `endsync` and an explicit `end` resolve before the bed is placed, which
means `loop` needs no repeat count: the bed's resolved length is the target.

## Goals

- A bed repeats without a gap until its resolved end, cut exactly there.
- Seam is crossfaded (20 ms, fixed) so a click-free ambience is possible
  without a second attribute.
- The bed's own `begin`/`end`, fades, gain, and ducking keep their meaning.
- A document without `loop` renders exactly as before.

Anti-goals: a loop count, a per-bed seam length, `loop` on `<audio>`,
`<separator>`, or pool items, gapless beat-exact musical looping.

## Decision

`loop="true|false"`, default `false`, on `<bed>` only. Schema attribute plus
§4.7 default row; semantics in §8.4; new rule S29 "the asset of a looped bed
has a duration greater than zero" (XSD cannot see inside the file). New
example `examples/14-loop-bed.xml`; changelog entry.

## Renderer (talkmaster)

`Bed::loop_` and `Clip::loop_`; `parse.rs` accepts the attribute;
`validate.rs` enforces S29 via the existing duration probe. In `mix.rs` a
looped bed's asset is prepared once per bed into the parts directory: the
file is crossfaded against itself with an offset of 20 ms, so the period ends
where the crossfade begins, and the prepared file is then read with
`-stream_loop -1`. Duration is still cut by the existing `atrim`; `place()`
slice-per-window is unchanged. Assets shorter than 40 ms loop without the
crossfade.

## Left to the builder

Exact prose wording in §5.13 and §8.4, and the example's content.
