# PODML examples

Fourteen complete documents. All of them validate against
`schema/v1/podml.xsd`.

| File | Demonstrates |
| --- | --- |
| [`01-minimal.xml`](01-minimal.xml) | The smallest valid document: one voice, one speech, one pause, one output. |
| [`02-two-hosts.xml`](02-two-hosts.xml) | Two hosts, intro and outro beds inside `<par>`, a separator pool, chapters, MP4 and WAV from one mix. |
| [`03-interview-overlap.xml`](03-interview-overlap.xml) | Overlapping speech via anchors, an external recorded voice, ambience under an answer. |
| [`04-audio-drama.xml`](04-audio-drama.xml) | Scenes with sea and effects, `<emphasis>`, `<prosody>`, overlap, anchor placement of a sound effect. |
| [`05-news-magazine.xml`](05-news-magazine.xml) | Many chapters, opening and closing beds, MP4, MP3, and FLAC outputs from one mix. |
| [`06-narrative-pronunciation.xml`](06-narrative-pronunciation.xml) | `sub`, `rule`, `say-as`, `protect`, a priming conflict with `split`, and an explicit `<isolate/>`. |
| [`07-bilingual.xml`](07-bilingual.xml) | Two pronunciation layers, `lang` on a nested `<seq>`, two voices with different languages. |
| [`08-separator-pools.xml`](08-separator-pools.xml) | Pool orders (`cycle`, `random`, `first`), gains, gaps, trims, fades. |
| [`09-panel-crosstalk.xml`](09-panel-crosstalk.xml) | Three-way overlap, laughter as style, a reduced-emphasis aside. |
| [`10-fiction-styles.xml`](10-fiction-styles.xml) | Nested sequences overriding speed, pitch, and style; MP4, WAV, and MP3 outputs. |
| [`11-complex.xml`](11-complex.xml) | Everything at once: four voices, three pools, two language layers, priming split, overlap, external audio, inline synthesis with `<isolate/>`, a Brawndo spot with its own music bed, a mastering chain, hidden chapter, four outputs, one a vertical video. |
| [`12-ads.xml`](12-ads.xml) | Empty `<ad/>` blocks for publisher-placed pre-, mid-, and post-rolls, plus a filled `<ad>` with a host-read line and a produced spot. |
| [`13-video.xml`](13-video.xml) | A vertical 1080x1920 video output with a still image for a feed player, plus the same mix as plain audio. |
| [`14-loop-bed.xml`](14-loop-bed.xml) | A six-second ambience with `loop="true"` under a long passage, an explicit `end` tail, and the crossfaded seam that keeps it click-free. |

## Notes

- The `provider`, `model`, and `name` values (`example-tts`,
  `voice-engine-1`, `Aster`, …) are placeholders. PODML does not define or
  enumerate providers or models.
- Asset paths (`sounds/…`, `extern/…`, `artwork/…`) are placeholders too. They
  are checked structurally by the examples' directory layout only in so far as
  S1 requires them to stay inside the document directory.
- Example 06 shows why `<isolate/>` exists: the show name and a similar term
  must not reach the same synthesis unit, and the author decides where the cut
  goes instead of leaving it to sentence detection.
- Example 10 shows inheritance: the `style`, `speed`, and `pitch` on each
  inner `<seq>` apply to its speech elements until a nearer element overrides
  them.
