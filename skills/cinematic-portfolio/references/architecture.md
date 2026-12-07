# Template architecture

`assets/template/index.html` is a complete, working portfolio (built for Jan Mráz, a UX/UI designer). It is one file: CSS in `<style>`, markup, then one IIFE `<script>`. Search the comment banners (`/* ═════════ …`, `<!-- ═════════ …`, `// 0N · …`) to find each part. Reuse its systems and replace every piece of Jan's content.

## Contents
1. Design tokens
2. Hero reveal engine
3. Scroll systems
4. Chapter visual catalogue
5. Work case studies
6. Lower sections
7. Responsive and reduced motion
8. Gotchas learned the hard way

## 1. Design tokens
- `:root` holds `--accent`, `--pink/--violet/--blue/--cyan`, `--grad` (brand gradient), `--gutter`, `--radius`, `--ease`. Swap colours here first, then search for hard-coded hex values (`#8a5cff`, `#3d7bff`, `#ff5fc8`, `#2de0ff`, `#7b5cff`) and replace them with the new palette.
- Font: Inter from Google Fonts, falling back to SF Pro. Headlines use weight 600 and tight negative letter-spacing.
- SVG sprite at the top of `<body>`: `#logo` (the hidden hero logo reads `#logo path`, so keep the logo as **one** `<path>`; merge subpaths into one `d`), arrows, `#ring`, flag symbols `#fl-*`, brand marks `#br-*`, social glyphs `#so-*`, gradients.

## 2. Hero reveal engine (`HERO REVEAL EFFECT` in the script)
- `.portrait img` is a transparent cutout, shown in black and white with CSS `grayscale(1)`. `.portrait{bottom:…}` plus a bottom `mask-image` hide the cut shoulders. Adjust `bottom` so the eyes land about 35–40% down the hero.
- `buildReveal()` paints an offscreen colour version:
  1. A gradient fill, then the photo with the `luminosity` blend mode, then `destination-in` with the photo, which gives a brand-coloured version of the person.
  2. A rim light and a shade.
  3. A bottom fade that matches the CSS mask.
  4. The **glasses HUD**: `lenses` (centre x/y, rx/ry) and `tilt` are in the *source image's pixel space* (`IW`/`IH`, which must equal the dimensions those coordinates were measured on). To measure, crop the eye region with `sips -c` and read the lens centres off the crop. **If the person wears no glasses**, delete the HUD block, or draw a small floating UI card near the cheek instead. Never draw lenses on a bare face.
  5. An engraved tagline above the bridge: change the text to their motto.
- `buildLogo()` renders `#logo` filled with the brand gradient, sized by `LOGO = {h, top, ar}` relative to the portrait (ar = width/height of the logo's viewBox).
- `trailCols` is the colour of the glow trail along the blob (head → tail). Use the brand palette.
- Motion constants: `OMEGA` (spring stiffness, 10.5), `N` (20 trail points) and `OVAL` (1.26). `R = max(165, min(345, W*.1875))` is the blob radius.
- The demo sweep runs 1.5 s after load if the visitor hasn't moved the mouse; it sweeps 30% → 70% across the portrait at 40% height.
- Parallax: `parallax()` moves the portrait, wordmark, copy and feature card on scroll.
- Hero UI: nav links, a clock pill (`tz = 'Europe/Prague'`, so change it to the user's IANA zone), a carousel `slides` array, the "Find me on" list, `.wordmark` text and `.hero-bar` labels.

## 3. Scroll systems
- `.ch` = a chapter: a tall section (`--len`, default 250vh) with a `.stick` sticky stage. `story()` writes `--p` (0 → 1 while pinned) and calls `section._upd(p)` if defined. `.case` sections also get `--e` (an entry value that starts before pinning). Other pinned sections (like `.ath`) are added to `extras`. `data-rail="<chapter id>"` keeps the year rail lit.
- `.step` with `--at` fades or lifts any element in when `--p` passes `--at`.
- `.rv` reveals on scroll (IntersectionObserver); `.stat b[data-to]` counts up.
- The year rail is built from `.ch[data-year]`.
- `#scrub` (About) lights up its words as you scroll.

## 4. Chapter visual catalogue
Each item is self-contained CSS + HTML + an `_upd` hook. Pick one per chapter, change the text and colours, and delete the ones you don't use (CSS, HTML and JS).

| Visual | Template markers | Fits a chapter about | Adapt |
|---|---|---|---|
| **Design tool**: a dark Figma-like window untilts; wireframes become polished UI; named cursors; floating chips; client comment | `.craft`, `// 01 · a design tool` | starting out, freelancing, craft, any design or dev work | the `screens` spec array (screen names and blocks), cursor names, comment text |
| **Founders converge**: round portraits with coloured rings, names, roles and signatures; service tags | `.bros`, `// 02 · three circles` | co-founding, a team, partners | photos (`assets/bro-*.jpg`), names and roles; works for 2–4 people (adjust the `.bro.a/.b/.c` transforms) |
| **3D logo with galaxy**: full-screen; a hexagon extruded into 14 layers spins twice; calm pulse; spiral-galaxy canvas; flowing gradient | `.ath`, `// Atheros ·` | a company, a studio, a product launch | replace `#ath-hex` (the shape that spins) and `#ath-a` (the mark that stays in front) with the company logo split into back and front parts; if the logo is one piece, spin the whole logo and drop `.A` |
| **Compounding curve**: 1.01ⁿ over 365 days with a live Day/× readout and platform chips | `.curve`, `// 03 · the 1% curve` | audience growth, consistency, learning | the formula and labels, chip names |
| **Globe**: a glossy tilted dotted sphere, flag badges, flight paths | `.globe`, `// 04 · glossy globe` | international clients, travel, relocation, NGOs | the `pins` (city, flag id, lat, lon), `routes`, flag symbols `#fl-*` (simple ones are drawn as 30×30 SVGs) |
| **Prompt → UI**: a prompt types itself, tool chips with official logos, then interface blocks assemble | `.prompt-stage`, `// 05 · a prompt` | today, AI, a current focus | the prompt text, tools (`#br-claude`, `#br-figma`, `#br-higgsfield`; take official marks from simple-icons on jsdelivr or the brand's site) |

To make a new visual, follow the same pattern: absolute-positioned layers driven by `var(--p)` in CSS, plus an `_upd` for anything computed. Keep it pinned and scroll-driven.

## 5. Work case studies (`.case`)
- One pinned section per project, each with its own `--bg`, `--fg`, `--halo` and `--shadow`.
- The `.vcard` holds a muted, looping, `playsinline` video with a `poster`. It tilts from `rotateX` into place using `--e`.
- Videos play only while visible (the IntersectionObserver at `work videos`).
- Update the `01 / 0N` counters and the intro text. With no video, use an `<img>` in `.vcard`.

## 6. Lower sections
- Services: `.svc` cards with **liquid-glass icons** (`.ic` with `--c1/--c2`: a `.blob` behind a frosted `.glass`, with a white glyph) and a cursor spotlight.
- Numbers: the `.numbers` dark panel with counters.
- Callout: `.learn` (a course or product).
- Socials: `.srow` rows with **dark liquid-glass icons** (`.sico`) using `#so-*` glyphs.
- CTA and footer.

## 7. Responsive and reduced motion
- Breakpoints are at 900px and 560px. On phones, chapters stack (visual above copy), panels hide, tags hide, and the globe labels flip side.
- `reduce` (prefers-reduced-motion) disables the demo, the spin and autoplay, and shows final states.

## 8. Gotchas learned the hard way
- **A CSS rule like `.x g{transform:…}` overrides the SVG `transform` attribute** on every matching `<g>`, which collapses positioned items into one spot. Scope animation rules to the inner element (`.x > g > g`).
- `filter` on an element inside a `preserve-3d` tree flattens it. Put glows on siblings or on `::before`.
- The browser caches `index.html` from `python -m http.server`. Test with a `?v=N` cache-buster, and tell the user to hard-reload (Cmd+Shift+R).
- `requestAnimationFrame` does not fire in background tabs. When testing in a background tab, dispatch `resize` to run `story()`, and draw canvases once inside `_upd`.
- `html{scroll-behavior:smooth}` makes `scrollTo` asynchronous in tests. Use `scrollTo({top, behavior:'instant'})`.
- Hero reveal: a coloured layer drawn without the bottom fade shows hard shoulder edges inside the blob. Keep the fade in `buildReveal`.
- Photos of real people are personal data. Only use photos the user supplies or points to.
