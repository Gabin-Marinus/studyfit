---
name: StudyFit
description: An AI study coach where your answers become your week, told by a live WebGL particle field in deep violet space.
colors:
  void: "#05040c"
  deep: "#0b0920"
  indigo: "#1a1240"
  surface-solid: "#110d2c"
  raised: "#1c1646"
  line: "rgba(176, 166, 255, 0.16)"
  line-strong: "rgba(176, 166, 255, 0.32)"
  text: "#f3f1ff"
  text-soft: "#aea8d3"
  text-faint: "#8a84b3"
  violet: "#7b6cff"
  violet-soft: "#a79dff"
  cyan: "#38e8ff"
  magenta: "#ff4fd8"
  danger: "#ff7a9a"
  good: "#6ff0c2"
  warm: "#ffc178"
typography:
  display:
    fontFamily: "Bricolage Grotesque, Helvetica Neue, Arial, sans-serif"
    fontSize: "clamp(3.1rem, 8.4vw, 6rem)"
    fontWeight: 800
    lineHeight: 0.92
    letterSpacing: "-0.035em"
  title:
    fontFamily: "Bricolage Grotesque"
    fontSize: "clamp(2.2rem, 4.6vw, 4rem)"
    fontWeight: 800
    lineHeight: 0.98
    letterSpacing: "-0.03em"
  body:
    fontFamily: "Onest, Segoe UI, system-ui, sans-serif"
    fontSize: "1.0625rem"
    fontWeight: 400
    lineHeight: 1.6
  data:
    fontFamily: "Martian Mono, ui-monospace, monospace"
    fontSize: "0.75rem"
    fontWeight: 500
    letterSpacing: "0.04em"
    textTransform: uppercase
rounded:
  panel: 16px
  block: 10px
  control: 999px
motion:
  ease-out: "cubic-bezier(0.23, 1, 0.32, 1)"
  ease-in-out: "cubic-bezier(0.77, 0, 0.175, 1)"
  ease-expo: "cubic-bezier(0.16, 1, 0.3, 1)"
---

# StudyFit design system

## World

Deep violet space with one living element: a particle field. On the home page the field tells the product story as you scroll. On app screens it becomes a huge, slowly turning galaxy behind glass panels, and it stirs while the coach is writing. Everything else stays quiet so the field and the huge type carry the identity.

Thesis: **your answers become your week.** The particles are the answers; the last shape they take is the timetable.

## Colour

- Ground is `void` (#05040C) with radial washes of `indigo`. Never flat grey or pure black.
- Light comes only from `violet`, `cyan` and `magenta` (plus white highlights in the field). Cyan marks "live" and "now" (current star, streaming caret, focus ring, times); violet marks history and structure; magenta appears only in the field and button wash.
- Text is `text` / `text-soft` / `text-faint`, all tinted violet; never neutral grey. All pass WCAG AA on `void` and on panels.
- Status: `good` (went well), `warm` (hard going), `danger` (errors, skipped, stop doing).

## Type

- **Bricolage Grotesque 800**, tight (−0.03 to −0.035em), line-height 0.92–0.98, for headlines. Display tops out at 6rem.
- **Onest** for reading and controls.
- **Martian Mono**, small and uppercase, only for data: times, minutes, counts, versions, day names. Never as a label above a heading.
- No eyebrows/kickers above headings.

## Surfaces

- `.sf-card`: tinted glass panel (gradient fill, 14px backdrop blur) with a hairline edge that is brighter at the top (masked gradient border). Radius 16px. Used for the question panel, auth, plan cards, check-in.
- Blocks (timetable sessions, mini week): 10px radius, violet tint lit from inside, cyan time label.
- Controls are pills. Primary `.sf-btn`: light pill, dark text; on hover a violet→magenta→cyan wash rises from the bottom (clip-path) and text turns white. `.sf-btn--ghost`: outlined pill.
- Wordmark `.sf-mark`: an orbit with a cyan particle that circles every 9s, then "StudyFit".

## Motion

- **Home (journey controller):** Lenis smooth scroll; one fixed WebGL canvas (`lib/particle_field.js`, raw WebGL, 15k particles desktop / 6.5k phone). Shapes are measured from the real DOM, so particles land on what you read:
  0 galaxy (hero) → 1 ten clusters around the topic chips (Ask) → 2 ring around the read-back (Check) → 3 outlines of the example week's blocks (Plan) → 4 dim star field (principles) → 5 ring around the closing call to action.
  The journey section is 440vh with a sticky stage; steps cross-fade with blur and rise (CSS transitions, so they stay interruptible); a rail shows Ask / Check / Plan with a gradient progress line. Scroll speed adds energy to the particles; the mouse pushes them aside.
- Headings split into words that rise out of masks (`lib/split_words.js`; screen readers get the sentence once). Principles wipe in with a scrubbed clip-path.
- **App screens (ambient controller):** 2.2k particles, slow galaxy, brightens on `sf:energy` events from the chat.
- **Cursor (cursor controller):** a trailing ring, mouse only, grows over pressables, narrows over text fields; `[data-magnetic]` elements pull toward the pointer (via `translate`, so `:active` scale still works).
- UI motion uses the custom curves above; presses scale to 0.97; hover effects are gated behind `(hover: hover)`.
- **Reduced motion:** no Lenis, no field, no cursor, no split reveals; the journey unpins into a normal top-to-bottom page with static visuals. No WebGL behaves the same.

## Screens

- **Home:** floating glass nav pill; hero with the galaxy right and the headline bottom-left; pinned journey; principles as large rows with hairlines; closing CTA framed by a particle ring.
- **Interview:** glass question panel (coach presence star, answer number, question in display type, sticky answer field). Side "constellation": ten progress stars plus answer chips hanging on a thread; becomes a tap-to-open bar under the header below 1024px.
- **My plans, plan, auth:** glass panels over the ambient field; the plan's week is seven columns of lit blocks (a list of days on phones); "why it fits" reasons are marked with a cyan point to show they trace back to an answer.

## Dependencies

Vendored in `vendor/javascript`: GSAP 3.13 + ScrollTrigger (UMD builds patched to export onto `globalThis`, because ES modules run in strict mode), Lenis 1.3.4. Fonts self-hosted in `app/assets/fonts`.
