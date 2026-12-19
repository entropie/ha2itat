# Mediacenter

Mediacenter reads a file-based video catalog from `Ha2itat.media_path("media")`.
Administrators can preview, publish, unpublish, and delete episodes at
`/backend/mediacenter`.

## Directory structure

Each series has its own directory. Each episode lives in a numbered
subdirectory such as `silvesterangst/0-intro`. The number before the first
hyphen determines the episode order. Series names and episode slugs may
contain ASCII letters, digits, hyphens, and underscores.

For example, the adapter recognizes these files for the first episode.

```text
silvesterangst/
└── 0-intro/
    ├── intro.mp4
    ├── intro-720p.mp4
    ├── intro.srt
    ├── intro.ass
    ├── intro-portrait.mp4
    ├── intro-portrait-720p.mp4
    ├── intro-portrait.srt
    └── intro-portrait.ass
```

An episode needs at least one MP4 file. Both resolutions share the subtitle
files for their orientation. The adapter ignores symbolic links.

## Read-only file adapter

The adapter represents each episode as a `Chapter` object.

- `all` returns all episodes, including unpublished ones.
- `published` returns only published episodes.
- `find(collection, slug)` looks up an episode regardless of publication
  status. Check `published?` before serving it publicly.

## Publishing and deletion

The management service creates a `.published` file in the episode directory
to publish the entire episode. Replacing media files leaves the marker in
place. Unpublish the episode first if you need to review replacements before
making them public.

Unpublishing removes the marker and keeps the media files. Deleting an
episode permanently removes the marker and all recognized MP4, SRT, and ASS
files. Other files and directories remain on disk. There is no trash folder.

## Public access

The host application serves the public frontend at `/media`. Keep the media
directory outside all static web server roots so that direct file requests
cannot bypass publication checks. Configure reverse proxies to respect the
application's `Cache-Control` headers.
