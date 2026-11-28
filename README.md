# motion-copy

A [Claude Code](https://claude.com/claude-code) skill that reverse-engineers a short animation video
and rebuilds it as a single HTML page.

Give it a clip (file, or a YouTube / TikTok / X link). It will:

1. Download the video and split it into frames with `ffmpeg`.
2. Read the frames in order and work out **what moves, for how long, with which easing, and in what order**.
3. Rebuild the animation in HTML/CSS/JS, driven by one deterministic clock.
4. Render the page at the same timestamps, put it next to the original frames, fix the differences, and repeat.

## Install

Copy the folder into a skills directory:

```bash
# for one project
mkdir -p .claude/skills && cp -r motion-copy .claude/skills/

# or for every project
mkdir -p ~/.claude/skills && cp -r motion-copy ~/.claude/skills/
```

Then start a new Claude Code session. The skill loads automatically when you ask to copy or analyse a motion clip,
or call it with `/motion-copy`.

## Requirements

| Tool | Used for |
|---|---|
| `ffmpeg` / `ffprobe` | frame extraction, contact sheets |
| `node` + `playwright` (with Chromium) | rendering the page for comparison |
| `python3` | small helpers |
| `yt-dlp` | downloading from links (installed or upgraded with pip on first use) |
| `deno`, `node` or `bun` | YouTube links (yt-dlp solves YouTube's JS challenges with it) |

If the sandbox has a network allow-list, add the video hosts:

| Site | Hosts |
|---|---|
| YouTube | `www.youtube.com`, `youtube.com`, `m.youtube.com`, `youtu.be`, `*.googlevideo.com` (the video host changes per request, so it needs the wildcard) |
| TikTok | `www.tiktok.com`, `tiktok.com`, `vm.tiktok.com`, `vt.tiktok.com`, `*.tiktok.com` (video CDN, e.g. `v19-webapp-prime.us.tiktok.com`) |
| X | `x.com`, `twitter.com`, `video.twimg.com` |

If YouTube answers "Sign in to confirm you're not a bot" (common from cloud IPs), pass cookies through to yt-dlp:
`bash scripts/fetch.sh <url> <workdir> --cookies-from-browser chrome` (or `--cookies cookies.txt`).

## Try it

> Take this video `<link or path>`. Use ffmpeg to pull out frames, tell me what moves, how long each move takes,
> which easing curve it uses and the order things enter, then rebuild it in HTML and compare frames until
> I can't see a difference.

## Files

```
motion-copy/
  SKILL.md          the workflow Claude follows
  template.html     starting page: easing helpers, deterministic clock (?t=1.5 freezes a frame)
  scripts/
    fetch.sh        download a video
    frames.sh       all frames + a timestamped contact sheet
    range.sh        tile a run of frames to inspect a transition
    compare.js      render the page at given times, pair with source frames
```

## License

MIT, see [LICENSE](LICENSE).
