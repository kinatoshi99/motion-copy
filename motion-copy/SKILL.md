---
name: motion-copy
description: Reverse-engineer a short animation video (local file or X/YouTube/etc. link) frame by frame with ffmpeg, then rebuild it in HTML/CSS/JS and iterate by comparing rendered frames against the original until the differences are hard to spot. Use when the user sends/links a motion clip and asks to copy, recreate, decode ("ถอดรูปแบบ"), or analyse its animation, timing or easing.
---

# Video → motion analysis → HTML recreation

Goal: from a 2–10 s clip, report **what moves, how long each move lasts, which easing curve it uses, and in what order elements enter**, then rebuild it as one self-contained HTML page and verify it visually against the source.

Scripts live next to this file in `scripts/`. Work in a scratch directory (not the repo) for downloads and frames; put only the final page and comparison image in the repo.

## 1. Get the video

- Local file: use it directly.
- URL: `bash scripts/fetch.sh <url> <workdir> [extra yt-dlp args]` (installs or upgrades `yt-dlp` with pip if needed, picks the highest resolution up to 1080p and H.264 when there is a choice, downloads to `<workdir>/src.mp4`, prints duration/size/fps). Works for YouTube, TikTok (including `vm.tiktok.com`, `vt.tiktok.com` and `tiktok.com/t/` short links) and X links.
- If the download fails with a proxy 403 (host not allowed), the environment's network blocks it: allow the hosts through the environment tools, or ask the user to upload the file.
  - YouTube: `www.youtube.com`, `youtube.com`, `m.youtube.com`, `youtu.be`, plus `*.googlevideo.com`. The video comes from a different `rrN---sn-….googlevideo.com` host on each request, so exact hosts do not work: the wildcard (set by the user in Settings) or unrestricted access is needed.
  - TikTok: `www.tiktok.com`, `tiktok.com`, `vm.tiktok.com`, `vt.tiktok.com`, plus the video CDN host the error names (e.g. `v19-webapp-prime.us.tiktok.com`).
  - X: `x.com`, `api.x.com`, `twitter.com`, `api.twitter.com`, `video.twimg.com`, `pbs.twimg.com`, `abs.twimg.com`.
- YouTube "Sign in to confirm you're not a bot" or HTTP 429: the IP is rate-limited (common in cloud sandboxes). Wait a few minutes and retry, or ask the user for a cookies file and pass `--cookies <file>` as an extra argument.
- `ffmpeg` is normally present; if not, `apt-get install -y ffmpeg`.

## 2. Extract frames and look at them in order

`bash scripts/frames.sh <workdir>/src.mp4 <workdir>` produces:
- `frames/NNN.png`: every frame at native fps.
- `sheet.png`: contact sheet at 10 fps with a timestamp on each tile, for the overview.

Then:
1. Read `sheet.png` first to get the overall structure (layout, scenes, loop).
2. Use `bash scripts/range.sh <workdir> <startFrame> <count>` to tile a dense run of consecutive frames (with frame numbers) wherever something changes, such as transitions, word reveals or pops. Divide the frame number by fps to get seconds.
3. Look for the **organising principle** before the details. Common ones: one timeline replayed in several cells with a time offset (staggered grid), a shared "hero" element that travels between scenes, a conveyor or loop.

## 3. Write the breakdown (report this to the user)

For each element or scene, give:
- **What** moves (position, scale, opacity, width, colour, rotation).
- **When**: start → end in seconds, read from the frame numbers.
- **Easing**: judge from the frame spacing.
  - Large jumps early, then a long settle: ease-out expo or cubic.
  - Passes its target and comes back: back or spring (overshoot).
  - Even spacing: linear.
  - Slow → fast → slow: ease-in-out.
- **Order and stagger**: the entry order, and the delay between siblings (for example, words about 80–100 ms apart).

## 4. Rebuild in HTML

Copy `template.html` as the starting point. It provides:
- A fixed-size stage scaled to fit the window.
- Easing helpers `E.out`, `E.expo`, `E.back`, `E.inOut`, plus `tw()` (tween), `env()` (fade in/out envelope) and `words()` (word-by-word reveal).
- A deterministic clock. `?t=<sec>` freezes the page at that time, and `window.__render(t)` renders any time; the compare script relies on both.

Rules:
- Drive every element from a single time value `u`, with no CSS-transition state. This keeps frames reproducible for comparison.
- Match the stage size to the source resolution, so the screenshots line up.
- Replace real brand names, logos and people's names with neutral placeholders unless the user owns them.

## 5. Compare and iterate

`node scripts/compare.js <page.html> <workdir> 0 0.5 1 1.5 ...`

This renders the page at each given time and writes `compare.png`: the original frame on the left, the recreation on the right, one row per time. Read it, list the differences (size, position, timing offset, easing, overlap), fix them, and run it again. Usually 2–4 rounds are enough.

A global timing lag is easiest to fix with a single `PHASE` constant.

## 6. Deliver

- Send the final `index.html` and `compare.png` to the user.
- Summarise the breakdown from step 3 in short bullets.
- Say honestly what still differs.
