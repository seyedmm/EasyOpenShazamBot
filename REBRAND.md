# 🎨 Rebranding Plan — EasyOpenShazamBot

Status: **researched, not started.** No rebranding work has been done.
Research date: 2026-12-04. Everything below was verified against the codebase, the upstream repo, public forks, and the aiogram 3.19 API at that date.

## 1. Research findings

**Upstream context.** `Enalite/OpenShazamBot` is small (23★, 9 forks, MIT, created March 2025). Its brand is "EnaFinder" (`@EnaFinderBot`). Of the 9 public forks, only a handful rebranded, all shallowly:

- `MrArvand/ArvandMusicFinder` → own name + own one-line description (dropped upstream copy)
- `scilentwacher/Shazaam-SRMMODZ` → `<bot>-<artist-name>` pattern
- `Javis1225/Musicfinder` → "muscFinder" (sic), renamed only
- `aso2017/AsoMusicBot` → renamed repo, kept upstream's description verbatim

**Nobody among the forks touched the README, in-bot texts, or bot-account identity** — a proper rebrand would make this the best-presented fork in the space.

**Favorable facts about this codebase (verified):**

1. **The bot self-references dynamically.** All in-bot texts use `<bot_name>`/`<bot_username>` placeholders resolved from `get_me()` (`app/utils/bot_data.py`). Rename the bot in BotFather → the whole in-bot brand follows automatically, zero code changes.
2. **Zero upstream branding inside the bot experience.** The `powered: 🚀 Powered by @EnaLite` text key is *dead* — never rendered anywhere (grep-verified). All upstream leakage is in the **README**, **repo metadata**, and the **bot account** (name/avatar/description).
3. **The bot registers no Telegram command menu** (no `set_my_commands` call exists) — an empty command menu today. A branding + UX gap. aiogram 3.19 supports the full modern API: `set_my_commands` (per-language), `set_my_description`, `set_my_short_description`, `set_my_name`, `set_chat_menu_button`.

## 2. Branding surface map

| # | Surface | Current state | Who changes it | Effort |
|---|---------|--------------|----------------|--------|
| 1 | **Bot name** (BotFather, 2–32 chars) | "EasyOpenShazamBot" or EnaFinder | User, in BotFather | trivial |
| 2 | **@username** (must end in `bot`) | — | User; must be available on Telegram | trivial |
| 3 | **Profile photo** (512×512) | upstream's avatar | User (candidates can be generated) | trivial |
| 4 | **Profile description / about text** | upstream's, or empty | User (text can be prepared; code-side `set_my_description` also exists, per-language) | trivial |
| 5 | **Command menu** (`/start`, `/lang`, …) | **empty** | Code: `set_my_commands` at startup, localized | small |
| 6 | **In-bot voice**: welcome, group welcome, results, loading texts (20 languages) | upstream's emoji-heavy copy, no brand names (placeholders) | Code: rewrite `en`+`fa`, keep the rest (independent per-language) | small |
| 7 | **README** | upstream's title, hero image & demo GIF on *Enalite's* i.ibb.co, "Try it now → t.me/EnaFinderBot", Enalite's donate wallets & contact links, license badge → `enalite/openshazambot` | Code | medium |
| 8 | **Repo name/description/topics** | `EasyOpenShazamBot` — "A fork from Enalite/OpenShazamBot with docker and proxy support" | Code (prep) + user (GitHub settings) | small |
| 9 | **LICENSE** | MIT © Alireza Jahani | Keep as-is (MIT legally requires preserving the original notice); optional own copyright line for modifications | none |

## 3. Naming — four directions

⚖️ **Legal note:** "Shazam" is a registered trademark. Upstream's "OpenShazamBot" / "…like ShazamBot" already walks this line. A rebrand is the chance to **drop "Shazam" from the user-facing name** (the `shazamio` dependency stays in code — that's fine, it's just a library). This materially lowers takedown risk for the repo, bot, and username.

- **A. Keep the "Easy" thread** (least disorienting, still derivative): *EasySongBot*, *EasyTrackBot* — safe, but "Easy X" is a weak, crowded pattern.
- **B. Functional English** (clean, international, no trademark): *SongScout*, *TuneHunt*, *TrackFinder*, *NowPlayingBot*, *Wavelength*. Short beats descriptive — **SongScout** / **TuneHunt** recommended here.
- **C. Persian-rooted** (culturally resonant for the likely audience, near-guaranteed unique on Telegram, works in Latin script):
  - **Ava** (آوا — "sound, melody") → `@AvaMusicBot` — *top pick*: 3 letters, pretty in both scripts, zero collision risk
  - **Naghma** (نغمه — "melody/tune") → `@NaghmaBot`
  - **Seda** (صدا — "voice/sound") → `@SedaBot`
  - **Goush** (گوش — "ear"; colloquially "to listen") → `@GoushBot` — the cheekiest, most memorable
- **D. Personal brand** (`@MahdiMusicBot`, `@SeyedTune`) — strongest for building the developer brand across multiple bots; weakest as a product name.

## 4. Concrete ideas per surface

**In-bot experience**

- **Register a command menu at startup** — `/start` ("Find any song"), `/lang` ("Change language"), `/admin` ("Bot settings"). Descriptions pulled from `app/data/default_texts.json` so they localize per user language (aiogram supports per-locale `set_my_commands`). Biggest perceived-quality jump on the list. Note: `/search` is currently a text-prefix flow in groups, not a real command — registering it globally could mislead; add it only if a proper handler is added.
- **`set_my_description`** — text shown when users tap the bot's name, per-language, e.g.: *"Identify any song from a voice note, video, or link — or just search by name and lyrics."*
- **Rewrite the welcome voice** — current copy is emoji-saturated (💎✨🎶🔍📲🚀💖 in one message). Rebrand voice: consistent 2–3 emoji set, shorter lines. Rewrite `en` + `fa` only; the other 18 languages are independent per-language and safe to leave untouched.
- Delete the dead `powered` key, or repurpose it for own credit (e.g. a subtle "made by @yourusername" button in the welcome keyboard).
- **Stretch goal:** `set_chat_menu_button` → small web-app landing page. Real feature, needs a hosted page — defer to a later phase.

**Visual identity**

- **Avatar** (512×512), once a name is picked — e.g. *Ava*: abstract waveform shaped like "آ" on a deep-navy→violet gradient; *SongScout*: radar-sweep with a note. 2–3 candidates can be generated on request.
- **Palette:** lock in 2 colors (e.g. ink `#0F1220` + electric cyan `#22D3EE`, or warm amber) used in avatar, README hero, and any web assets.
- **Rehost everything** — the current hero image and demo GIF live on Enalite's i.ibb.co account (could vanish any time). New ones on own hosting. Re-record the demo GIF of the own bot — a fresh demo is the single best README asset.

**README / repo storefront**

- New title + one-liner, new badge set (license badge → own repo, keep stack badges), feature table (keep — it's good), a **"Based on OpenShazamBot by Enalite" attribution line** (MIT requires preserving the license; a credit line is also the right thing), own donate/contact sections, keep the existing Docker section.
- Repo: rename (GitHub auto-redirects the old name), description like *"Self-hostable Telegram music finder & identifier — Shazam-style recognition, lyrics, streaming links. Docker-ready."*, topics: `telegram-bot aiogram music shazam docker`.

## 5. Execution plan (each phase independently shippable)

1. **Phase 0 — decisions (user):** name + @username + visual direction + keep/drop "Shazam" in display name. ⬅️ **BLOCKED HERE**
2. **Phase 1 — code:** command menu + `set_my_description` at startup, rewritten `en`/`fa` welcome voice, delete/replace `powered` key, README rewrite, repo meta.
3. **Phase 2 — account (user, ~15 min in BotFather):** rename bot, take the @username, set description/about, new avatar. **Keep the same bot account** (renaming preserves users, webhook, and DB — the DB stores user IDs, not the bot's username; create a *new* bot only for a truly blank slate).
4. **Phase 3 — polish:** avatar candidates, rehosted demo GIF, palette pass over the texts.

## 6. Risks & gotchas

- **Username availability** — check the @username in BotFather before committing to a name; short ones are gone.
- **"Shazam" trademark** — avoid in display name/username (see §3).
- **LICENSE** — keep the original MIT notice; optional own copyright line for modifications.
- **20-language texts** — only `en`+`fa` need immediate rewrites; the rest are safe untouched.
- **Enalite's hosted images** — rehost before they disappear; not urgent (currently up).

## 7. Open decisions (user to answer)

- [ ] Naming direction (A/B/C/D) and, if B/C, the specific name
- [ ] Keep or drop "Shazam" from the user-facing name (recommendation: drop)
- [ ] Same bot account (recommended) or a fresh bot
- [ ] Visual direction + palette (recommendation: ink + electric cyan)
- [ ] Generate avatar candidates? (only after the name is picked)
