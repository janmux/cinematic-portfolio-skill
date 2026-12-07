# Cinematic Portfolio: a Claude skill

Claude interviews you, then builds a cinematic, Apple-style, scroll-driven personal portfolio website, the same kind as [janmux.com](https://janmux.com).

- Gathers context from your **social media accounts and CV**, then asks short rounds of questions: who you are, your photo and logo, brand colours, story chapters, projects, services and contact.
- **Hero:** your black-and-white portrait with a hover reveal: a colour version, a design HUD in your glasses and your logo hidden behind you.
- **Story chapters:** pinned and scroll-driven, each with its own 3D visual: a design-tool scene, founders, a spinning 3D logo with a galaxy, a growth curve, a globe with flags, an AI prompt.
- **The rest:** video case studies, liquid-glass icons, a numbers panel, social links and a call to action. Responsive, with reduced-motion support.
- **Output:** one `index.html` plus an `assets/` folder that you can upload to any static host. Optionally also a single-file HTML version and Retina screenshots.

## Install

**Claude app (claude.ai or desktop):** download [`cinematic-portfolio.skill`](cinematic-portfolio.skill), open it in Claude and click **Save skill**. Or go to *Settings → Capabilities → Skills → Upload skill*.

**Claude Code: plugin marketplace**
```
/plugin marketplace add <your-github-user>/cinematic-portfolio-skill
/plugin install cinematic-portfolio@cinematic-portfolio
```

**Claude Code: manual install**: copy `skills/cinematic-portfolio` into `~/.claude/skills/`.

## Use
Just ask: *"Build my portfolio website"* or *"Make me a personal site like Jan Mráz's"*.

## Requirements
- Works best on macOS: the photo cutout and video encoding use built-in macOS frameworks. Elsewhere it falls back to `rembg` and `ffmpeg`.
- Screenshots need Google Chrome and Node 22+.

## What's inside
```
skills/cinematic-portfolio/
├── SKILL.md                  workflow
├── references/interview.md   the questions
├── references/architecture.md how the template works, chapter visuals, gotchas
├── assets/template/index.html the reference site
└── scripts/                  cutout, video encoding, single-file export, screenshots
```

Made by [Jan Mráz](https://www.linkedin.com/in/jan-mraz/), [@janm_ux](https://www.instagram.com/janm_ux/).
