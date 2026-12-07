---
name: cinematic-portfolio
description: Gathers context from the user's social media accounts and CV, interviews them (name, photo, logo, brand colours, career story, projects, services, socials), then builds a cinematic, Apple-style, scroll-driven personal portfolio website as a single index.html plus an assets folder. Its signature is a hover reveal on a black-and-white hero portrait that shows a colour version, a HUD in the glasses and a hidden logo. It also has pinned story chapters with scroll-scrubbed 3D visuals (design-tool scene, founders, spinning 3D logo with a galaxy, growth curve, globe with flags, AI prompt), video case studies, liquid-glass icons and responsive, reduced-motion support. Use it whenever someone wants a personal website, portfolio, "about me" page, designer or creator site, landing page about themselves, or says "make a site like Jan Mráz's" or "build my portfolio", even if they don't say "cinematic" or name this skill.
---

# Cinematic portfolio

You will interview the user, prepare their assets, then adapt a proven template into their own portfolio and check it in a browser. The template (`assets/template/index.html`) is a finished, polished site. Reusing its systems instead of starting from scratch is what makes the result look premium on the first try, so change content and colours freely but keep the engineering.

Read `references/architecture.md` before editing the template. It maps every system, explains what to change, and lists bugs that were already hit once.

## 1. Interview

Follow `references/interview.md`.

Start by asking for **their social media accounts and their CV**. Read the CV and fetch the public profiles to build a draft brief: role, bio, career milestones, projects, skills and numbers. Each later round then becomes "here's what I found, confirm or correct", which is faster and more accurate than asking cold.

Then run the short rounds (identity, assets, story chapters, work, services/numbers/contact, delivery). Ask in rounds so the user isn't buried, and propose defaults and drafts at each step: people find it much easier to react to a suggestion than to write from nothing. Finally, play back the brief in a compact summary and confirm before building.

Ground rules:
- **Never invent facts** about the person: dates, employers, clients, follower counts. If you research their public profiles, say which ones you could read and which were behind a login. Mark anything uncertain and ask.
- Treat their photos and contact details as personal. Don't send them to outside services, and only publish an email address if they say so.
- If they lack an asset, offer a fallback: a monogram logo, a still image instead of a video, a portrait without glasses (no glasses HUD).

## 2. Prepare assets (into `<site>/assets/`)

- **Portrait cutout**: `swift scripts/cutout.swift <photo> assets/me.png 1600` (macOS Vision). On other systems use `rembg`, or ask for a transparent PNG. Check the result by previewing it on a dark background.
- **Logo**: one SVG `<path>` (merge subpaths into one `d`) placed in the sprite as `#logo`.
- **Videos**: `swift scripts/encode_video.swift <in.mp4> assets/work-1.mp4 900 3500000 [posterSec]`. This writes a ~2–6 MB square H.264 file plus a `.jpg` poster next to it. An ffmpeg fallback is in the script header.
- **Team photos**: crop square around each face (`sips -c H W --cropOffset Y X`). Signatures are optional.
- **Glasses HUD**: if they wear glasses, crop the eye region and measure the lens centres, radii and tilt in the source image's pixel space. See architecture §2.

## 3. Build

1. Copy `assets/template/index.html` into the site folder.
2. Rebrand the design tokens and hard-coded hex colours (architecture §1).
3. Replace all hero content: wordmark, nav, clock time zone, headline, carousel, socials, glasses HUD or none, tagline, hidden logo.
4. Build the chapters: pick one visual from the catalogue for each (architecture §4). Delete the unused visuals completely: CSS, HTML and JS.
5. Fill in Work, Services (choose glyphs to match), Numbers, the callout, socials and the CTA. Delete sections the user doesn't want.
6. Search for leftovers of the original owner (`Jan`, `Mráz`, `Atheros`, `Prague`, `janm_ux`, `Matchday`, `STORS`) and remove every one. A stray name from the template is the most embarrassing possible bug.

Keep `alt` text truthful, keep `prefers-reduced-motion` support, and keep images lazy.

## 4. Verify in a browser

Serve the folder (`python3 -m http.server <port>`, or the session's preview tooling) and check at **1440×900 and 375×812**:
- **Hero:** the reveal blob works on hover, the glasses HUD sits on the lenses, the hidden logo shows only inside the blob, and no shoulder edges show.
- **Chapters:** scroll each one at several `--p` values (0.15 / 0.5 / 0.85) and look at screenshots. Nothing overlaps or spills off-screen.
- **Rest of the page:** no horizontal scroll (`scrollWidth === innerWidth`), no console errors, and videos play when scrolled into view.

Tips (more in architecture §8): add `?v=N` to bypass the cache, and use `scrollTo({behavior:'instant'})`. In a background tab, dispatch `resize` after scrolling, because `requestAnimationFrame` is paused there.

Fix what you find, then look again. Show the user the result in their browser preview.

## 5. Deliver

- The site folder (`index.html` + `assets/`) is the version to upload. Any static host works: Bluehost File Manager → `public_html`, Netlify, Vercel or GitHub Pages. Site builders like the Bluehost AI Builder or Wix can't import it.
- Optional single file: `python3 scripts/inline_assets.py <site> <site>/<name>-portfolio.html` packs every asset into one HTML file. Warn that it's heavier, and loads slower than the folder version.
- Optional Retina screenshots: `node scripts/screenshots.mjs http://localhost:<port>/ <out-dir>` captures the hero (with the reveal), About, and every chapter and case at 2×. Needs Chrome and Node 22+.
- Finish with a short summary of what's where and anything left to confirm, such as facts you weren't sure of.
