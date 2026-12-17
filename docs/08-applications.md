# Applications

## What's installed

| App | For | Open with |
| --- | --- | --- |
| Firefox | the web | `Super + B` |
| Betterbird | email, also university and Gmail accounts (a fine-tuned Thunderbird) | launcher; email links |
| NeoMutt | the same email in the terminal, [set up once](#neomutt) | launcher; `neomutt` |
| renCal | calendar (Google, Microsoft, CalDAV) | launcher; events also in `Super + C` |
| Spotify | music, in the system's colours | `Super + Shift + M` |
| Telegram | chat, [in the system's colours](#telegram) | launcher; `Telegram` |
| Discord | chat and calls, in the system's colours (through Vencord, whose options are in Discord's settings) | launcher; `discord` |
| mpv | video and audio files | opening a file |
| imv | images | opening a file |
| zathura | PDFs, with dark pages (`Ctrl + R`: original colours; `J/K` scroll, `/` search) | opening a file |
| Thunar | files: tabs, split view (`F3`), trash, USB drives, thumbnails; right click to extract or compress archives, or open a terminal or lf there | `Super + E`; opening a folder |
| lf | files, in the terminal ([its keys](07-terminal.md#lf)) | `Super + Alt + E`; `lf` |
| volume mixer | per-app volume, speakers and microphones | `Super + P` |
| bluetui | Bluetooth: pair and connect devices | *Super + Space > Setup > Bluetooth* |

Files open in the right app by themselves: PDFs in zathura, images in imv,
videos in mpv, web links in Firefox, email links and `.eml` files in
Betterbird, folders in Thunar.

Betterbird keeps your mail and settings in `~/.config/thunderbird` (back
that folder up to keep them) and comes with the system's updates, not its
own. A Google account (your university one included) needs only its
address: Betterbird recognises it and opens Google's own sign-in window.

## NeoMutt

NeoMutt is the same university mailbox in the terminal (*Super + Space >
NeoMutt*, or `neomutt`), read straight from the server: nothing to sync.
It signs in to Google as Thunderbird does, and keeps the login tokens in a
file encrypted with your own GPG key. Once:

1. Make a GPG key for your address, choosing a passphrase:
   `gpg --quick-gen-key 'you@unitn.it' default default never`.
2. Run `mail-oauth --authorize` and open the link it prints (in foot,
   `Ctrl + Shift + O` picks links). Sign in with the university account;
   the page then says it's done.

From then on NeoMutt asks for the GPG passphrase, in a small dialog, at most
once an hour. If Google ever logs you out, run `mail-oauth --authorize`
again.

The keys are vim's (`j`/`k`, `gg`/`G`, `/` to search); `B` shows or
hides the folders, `Ctrl + J`/`Ctrl + K` move in them, `Ctrl + O` opens
one; `m` writes, `r` replies, `?` lists every key. Gmail's folder names
follow the account's language: if yours is in Italian, drafts and trash are
`[Gmail]/Bozze` and `[Gmail]/Cestino`; change `postponed` and `trash` in
`modules/mail.nix`.

## Telegram

Telegram ignores the desktop's theme and keeps its own choice in its
encrypted data, so a theme in the system's colours is ready for it but has to
be picked once: *Settings > Chat Settings*, the `⋮` menu, *Load from file*,
then `~/.config/telegram/system.tdesktop-theme` (in the file picker,
`Ctrl + L` lets you paste the path). After changing the palette and
`rebuild`ing, load it again.

## Optional apps

Bigger apps are switched off by default, so nobody pays for what they don't
use. To add one, put its name in the list in `modules/hosts/nixos/default.nix`
(the comment there lists them) and `rebuild`.

| Name | What | Size |
| --- | --- | --- |
| `office` | OnlyOffice: the closest to Microsoft Office; .docx, .xlsx, .pptx keep their layout, tracked changes and comments work | +1.3 GiB |
| `libreoffice` | LibreOffice, instead of `office`, if you want Zotero's citations inside your documents | +1.7 GiB |
| `igv` | IGV, the genome browser | +640 MiB |
| `pymol` | PyMOL, protein structures | +300 MiB |
| `inkscape` | Inkscape, to finish figures and posters (SVG, PDF) | +500 MiB |
| `containers` | Podman (Docker images; `docker` and `docker compose` work) and Apptainer (your cluster's images), on your computer (this one goes in the first list, `nixos`) | +580 MiB |
| `backup` | nightly encrypted backups of your documents and projects (see [Research tools](09-research.md#backups)) | small |
| `syncthing` | keep folders in sync between your computers, no cloud | +30 MiB |
| `sioyek` | a PDF viewer made for papers, which becomes the default for PDFs (see [Research tools](09-research.md#reading-papers)) | +300 MiB |
| `accessibility` | the Orca screen reader, a magnifier (`Super + Alt + Z`), larger text and cursor (this one goes in both lists) | +760 MiB |

Something else? See [Making it yours](11-making-it-yours.md#adding-software),
or run it once with `, name` (see [Projects](10-projects.md)).

## Gaming

Steam and Lutris are installed. Both download what they need to run Windows
games (Proton, Wine) the first time.

- **Steam:** install and play. For a Windows-only game: *Properties >
  Compatibility*, force a Proton version. Add `gamemoderun %command%` to a
  game's launch options for a performance boost.
- **EA, GOG, Battle.net games** go through Lutris: press `+` > *Search the
  Lutris website for installers*, pick the store (e.g. **EA App**), log in,
  and install your games from inside it.
- **Keep games in your home folder** (or on another Linux-formatted drive),
  not on a Windows (NTFS) drive: Wine needs Linux file permissions.
- **Games that use the Super key:** `Super + F11` sends every key to the
  game; press it again to get your keys back.

Next: [Research tools](09-research.md).
