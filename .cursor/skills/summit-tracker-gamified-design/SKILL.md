---
name: summit-tracker-gamified-design
description: Use when designing or building any Flutter screen, component, or animation for the Summit Tracking & Joiner App so it follows the gamified "climb" design concept, its editorial outdoor visual system (neutral base + single accent), and its fair-play rules.
---

# Summit Tracking & Joiner App: gamified design skill

Apply this skill to every mobile screen of the Summit Tracking & Joiner App. The client is Flutter (feature-first Clean Architecture, flutter_bloc, GetIt), so build mobile-first.

**Visual style: editorial outdoor / technical editorial.** Neutral warm base, near-black ink, and one bright accent. Restyled on Dec 26, 2026 at Jarren's request from an "OUTSIDE" outdoor-app mockup he supplied. The reference is direction only: don't copy the OUTSIDE brand, wordmark, or its photos.

## 0. Ground rules

- **Source of truth.** The product rules come from the Notion spec "Summit Tracking & Joiner App", its Feature timeline rows, "Suggested improvements (for review)" (approved and merged Dec 25, 2026), and "User Flows & Journeys". Citations below name the page and section, like [Main › Release 1] or [Flows › Flow 8].
- **The game layer is presentation.** It restyles what the server already decides. It never creates points, ranks, verification, or rewards of its own. The spec says: "Animation never decides business outcomes" [Main › Readable timeline] and "Animation never calculates progress, rank, capacity, or rewards" [Rive experience › Objective]. The client never decides verification or points [Offline-first › Target objective].
- **Labels.** **[Spec]** means the spec states it. **[Design]** means this concept proposes how to present a spec feature. **[Optional]** means a suggested addition the spec does not include. Do not build an [Optional] item unless Jarren approves it.
- **The spec defines no XP, levels, badges, streaks, or visual style.** Every palette value, type size, spacing value, font, and shape below is a [Design] proposal.
- **Language.** Launch copy is plain English, and all strings are centralised so an optional Taglish version can be added later [Main › Release 1; Platform foundation].
- **Reference.** Jarren's reference mockup sets the visual direction: neutral base, single accent, organic photo masks, frosted stat cards, monospace field-guide labels, two-tone headlines, faint contour lines. Take the direction only. Don't copy the OUTSIDE brand, wordmark, or its photos.

## 1. Concept

**Metaphor: the climb.** The spec's core loop is "Discover → Organize → Conquer → Compare → repeat" [Main › Outcome]. Present it as one climb: scout the trail (Discover), plan the trip (Organize), reach the summit (Conquer), and see where you stand (Compare). Leaderboard points are the climb's score. The spec already ties them to difficulty: minor 100, major 200, technical 300 [Main › Release 1].

**Three design pillars**

1. **Trust is the trophy.** The spec's positioning is "verified summits you can trust, plus regional rankings" and "the edge is trust" [Suggested improvements › Recommended positioning]. Celebrate only server-verified results. Always show why a climb scored or did not score.
2. **Fair play, never punishment.** Scoring is built to be fair: only verified GPS check-ins score, one climb per mountain per month scores, and awarded points stay frozen [Leaderboards]. The game layer must not add loss, decay, or pressure.
3. **Light and readable outdoors.** Meet the budget: install under about 50 MB and cold start under 3 seconds on a budget Android phone with about 3 GB RAM [Main › Release 1]. Keep animations light [Rive experience]. Use high contrast for bright daylight, and large tap targets for use on the trail.

**Visual direction [Design].** Editorial outdoor / technical editorial: photo-heavy, like a printed field guide. Organic pebble photo masks, frosted glass stat cards over photos, monospace uppercase metadata, a clean grotesk headline with one ink line and one muted line, faint topographic contour lines on the warm off-white base, dark pill buttons, outlined pill chips, and one bright accent used sparingly as dots, markers, and tiny labels.

## 2. Game layer mapped to real features

| Mechanic | Attaches to | Trigger rule | Status / source |
| --- | --- | --- | --- |
| **Summit points** (the score) | Track Records check-in result, Leaderboards, profile summary | Server awards points for a verified GPS check-in: minor 100, major 200, technical 300. Only one climb per mountain per month scores. No points if the trail was known closed on the check-in date. Unknown status still scores. Manual visits never score. | [Spec] [Main › Release 1; Leaderboards › Safe scoring; Track records › Acceptance] |
| **Points chip on a climb** | Track Records history row, check-in result | Show "+100 / +200 / +300" only when the server returns awarded points. Otherwise show "0 pts" plus the reason. | [Design] on [Spec] scoring |
| **Monthly climb** (season framing) | Leaderboards, profile summary | Rankings are monthly. Show the current month's points and rank as "this month's climb". The month resets when the board rolls over. Never frame the reset as a loss. | [Design] on [Spec] monthly rankings [Leaderboards › Status history, regions and difficulty labels] |
| **Leaderboards** | Rankings screen | Monthly global and regional boards. Regions follow PSGC, and a climb counts toward the destination's region. The screen explains the score. Public rows show display name and avatar only. | [Spec] [Main › Release 1; Leaderboards] |
| **Quarterly rankings** | Rankings screen | "Quarterly rankings come later." | [Spec, later] [Leaderboards] |
| **Next climb** (quest framing) | What's Next | What's Next returns one eligible random destination from the user's filters and lets them save it. Closed trails are never returned. Present the result as "Your next climb". | [Design] on [Spec] [What's Next; Flows › Flow 6] |
| **Saved climbs** (quest list) | Saves | Saves are listed as offline-readable data. Where saving happens is not described [Flows › Flow 4, Assumption]. Show saved destinations as a "Planned climbs" list. | [Design] on [Spec] saves [Main › Release 1] |
| **Conquered list** (collection) | Track Records history | List destinations with a verified check-in as "Conquered". Manual visits appear as "Visited", visually distinct and with no points. | [Design] on [Spec] history vs scoring split [Track records › Target objective] |
| **Feedback moments** | Check-in result, sync, review outcome | Celebrate only when the server confirms a verified, scored check-in. Pending, under review, not verified, and rejected states get calm, clear status, never a celebration. | [Design]; Rive rules [Rive experience › Acceptance] |
| **Team play** | Trip Rooms (Release 2) | Hosts create rooms and share expiring invites. Hosts record attendance, and each attendee confirms their own check-in. Attendance never creates a check-in. | [Spec] [Trip Rooms; Flows › Flow 17]. No team score exists in the spec. |
| **Trail Twin recap** | Trail Twin (Release 3) | Quarterly recap and matches from frozen snapshots. Opt-out is honoured. Share cards carry no precise GPS or private trip details. | [Spec] [Trail Twin; Main › Release 3] |
| Lifetime altitude / levels | Profile | Sum of frozen awarded points shown as "lifetime points", with optional named tiers. | **[Optional]**. Needs a server total; do not compute it on the client from partial history. |
| Badges / achievements | Profile, check-in result | For example "First verified summit" or "First technical summit". | **[Optional]**. Not in the spec. |
| Streaks | None | Not recommended. If ever added, count months with a climb, never break visibly, and never notify about loss. | **[Optional]**, discouraged |
| Challenges | What's Next, catalog | For example "Climb a major this month". | **[Optional]** |

## 3. Visual system (design tokens)

All values are [Design] proposals. Colours were sampled from Jarren's reference mockup with a script (PIL); sample points are listed in §3.2. Contrast ratios were computed with the WCAG 2.x relative-luminance formula.

### 3.1 Palette and roles

| Token | Role | Light | Dark |
| --- | --- | --- | --- |
| `bg` | App background, warm off-white (sampled) | #F4F0ED | #12110F |
| `surface` | Solid cards, sheets, rows | #FBFAF8 | #1C1B19 |
| `sunken` | Inset areas, progress tracks, skeletons, neutral chips | #EAE6E2 | #0C0B0A |
| `ink` | Primary text, icons (sampled near-black) | #12110E | #F4F0ED |
| `ink-muted` | Secondary text, muted headline line, mono metadata | #5C5B59 | #B5B1AC |
| `ink-muted-ref` | Reference grey, **large decorative display text only** (≥ 24 px) | #8E8C8A | #8E8C8A |
| `pill` | Dark pill buttons, dark chips, active nav (sampled) | #171717 | #F4F0ED |
| `on-pill` | Text/icon on pill | #F4F0ED | #12110E |
| `accent` | Bright magenta (sampled): dots, markers, tiny non-text indicators only | #F683F6 | #F683F6 |
| `accent-ink` | Accent used as text or icon, focus ring | #944B94 | #F2A6F1 |
| `on-accent-ink` | Text on an accent-ink fill | #FBFAF8 | #12110E |
| `glass-fill` | Frosted stat card fill (use with alpha, §3.6) | #F4F0ED @ 90% | #1C1B19 @ 85% |
| `glass-border` | Frosted card edge | #FFFFFF @ 60% | #FFFFFF @ 14% |
| `contour` | Topographic contour lines, decorative | #E6E2DF | #242220 |
| `hairline` | Decorative dividers, outlined chip stroke (decorative) | #CFCBC8 | #34322F |
| `border` | Input and control outlines that need 3:1 | #85827E | #7A7671 |
| `focus` | Focus ring | #944B94 | #F2A6F1 |
| `status-verified` | Verified, scored; trail open | #3F5E4A | #9DB8A4 |
| `status-pending` | Pending upload, pending sync | #6B5426 | #D2BC8C |
| `status-review` | Under review | #3E5266 | #A6B8C9 |
| `status-error` | Not verified, rejected, mock location; trail closed | #7E3B36 | #E0A09A |
| `status-neutral` | Verified but no points (repeat, closed), manual visit; trail unknown | #5C5B59 | #B5B1AC |

**Retired tokens.** The earlier pine green (`primary` #1F5E45 / #6FC79B), sunrise orange (`accent` #9C4708 / #F2A35E), gold (#8A6400 / #E6C35C) and the coloured difficulty tokens are retired. Map old `primary` to `pill` for fills and `ink` for text; map old `text` to `ink`.

**Accent rules**
- `accent` #F683F6 is 1.95:1 on `bg` in light mode. Use it only for non-text dots and markers, always next to a text label. Never use it for text, icons that carry meaning, or control borders in light mode.
- Any accent text or meaningful accent icon uses `accent-ink`.
- Use the accent sparingly: a dot before a mono label, the current-user marker, the summit marker on the celebration. Not for large fills.

**Ranking "gold" decision.** Drop gold. Top-3 ranks use an `ink` rank number in mono with a small `accent` dot marker and a text label such as "1ST". Reason: the style allows one accent, gold would be a second brand colour, and rank must be readable as text anyway.

**Difficulty and trail status.** Difficulty chips (minor, major, technical) are neutral: `sunken` fill, `ink` mono label, plus a 1, 2 or 3 peak glyph. Trail status uses `status-verified` (open), `status-error` (closed), `status-neutral` (unknown), always with an icon and label.

**Status colours** are desaturated to sit on the neutral base, but stay distinguishable by hue and always paired with an icon and a label.

### 3.2 Sampled reference colours

Reference image 2048 × 1618 px. Values are the median of the sampled pixels.

| What | Sampled hex | Where (pixel x, y) |
| --- | --- | --- |
| Off-white background, outer canvas | #F4F0ED | (20, 600)–(120, 900) |
| Off-white background, left screen | #F3F0ED | (330, 330)–(420, 420) |
| Off-white background, right screen | #F5F1EE | (1130, 330)–(1230, 420) |
| Headline ink "Built for" | #060503 | (349, 352)–(492, 383) |
| Wordmark ink | #0C0B08 | (347, 250)–(480, 285) |
| Dark pill (Menu) | #171717 | (760, 256)–(800, 262) |
| Dark blob (Explore) | #232323 | (600, 800)–(640, 830) |
| Muted headline line "somewhere else." | #8E8C8A | (350, 395)–(690, 440) |
| Muted headline line "your plans." | #908D8B | (1155, 395)–(1360, 440) |
| Mono metadata lines | #8B8985 | (345, 1180)–(700, 1300) |
| Mono coordinates | #565652 | (777, 422)–(858, 430) |
| Accent dot, poster | #F97EFA | (262, 120)–(270, 127) |
| Accent dot, "LIVE UPDATE" pill | #F683F6 | (1557, 266)–(1567, 276) |
| Accent dot, "FIELD NOTE" | #FA7EFB | (351, 1168)–(359, 1176) |
| Glass card tint, top card | #CACED0 | (1240, 575)–(1300, 600) |
| Glass card tint, middle card | #C2C4C3 | (1240, 715)–(1300, 735) |
| Glass card tint, lower card | #BAB9B4 | (1250, 975)–(1300, 990) |
| Contour lines | #EAE6E3 | (882, 492) |
| Outlined chip stroke | #CFCBC8 | (348, 1360) |

Glass alpha estimate: comparing each glass tint with the photo beside it gives about 66% white (about 72% if the tint is the off-white base). See §3.6 for why text-bearing glass uses a higher alpha.

**Reference contrast gaps.** The reference's muted grey #8E8C8A is 2.96:1 on #F4F0ED, below AA for text. Use `ink-muted` #5C5B59 (5.99:1) for muted text; `ink-muted-ref` may be used only for large decorative display lines of 24 px or more, and even then it is below the 3:1 large-text threshold, so prefer `ink-muted`.

### 3.3 Contrast check (computed)

Thresholds: 4.5:1 for text, 3:1 for control borders, focus rings, and meaningful UI graphics.

| Pair | Light | Dark |
| --- | --- | --- |
| ink on bg | 16.66 | 16.65 |
| ink on surface | 18.10 | 15.19 |
| ink on sunken | 15.21 | 17.36 |
| ink-muted on bg | 5.99 | 8.85 |
| ink-muted on surface | 6.50 | 8.07 |
| ink-muted on sunken | 5.46 | 9.22 |
| on-pill on pill | 15.82 | 16.66 |
| pill fill vs bg (UI, 3:1) | 15.82 | 16.65 |
| accent-ink on bg | 5.02 | 10.33 |
| accent-ink on surface | 5.45 | 9.42 |
| accent-ink on sunken | 4.58 | 10.77 |
| accent on bg (dots only) | 1.95 (decorative only) | 8.53 |
| status-verified on surface | 6.91 | 8.05 |
| status-pending on surface | 6.89 | 9.27 |
| status-review on surface | 7.73 | 8.46 |
| status-error on surface | 7.85 | 7.92 |
| status-neutral on surface | 6.50 | 8.07 |
| border on surface (3:1) | 3.67 | 3.82 |
| border on bg (3:1) | 3.37 | 4.19 |
| focus on surface (3:1) | 5.45 | 9.42 |
| text on glass, worst case (ink) | 13.33 | 9.57 |
| text on glass, worst case (ink-muted) | 4.79 | 5.08 |

All text pairs pass. The lowest text ratio is accent-ink on sunken in light mode, 4.58. Status colours on `bg` also pass 4.5:1. `hairline` and `contour` are decorative and must never be the only boundary of a control; use `border` for inputs and controls.

### 3.4 Typography

Two families, both free (SIL Open Font License) [Design, proposal]:
- **Grotesk sans:** Inter for headlines, titles, body, buttons. Alternative: Space Grotesk for display only.
- **Monospace:** IBM Plex Mono for field-guide metadata. Alternative: Space Mono.

Bundle only the weights used, subset to Latin, to protect the install-size budget.

| Style | Family | Size / line height | Weight | Case / tracking | Use |
| --- | --- | --- | --- | --- | --- |
| display | Grotesk | 40 / 44 | 500 | Sentence case, −1% | Screen headline, line 1 in `ink` |
| display-muted | Grotesk | 40 / 44 | 400 | Sentence case, −1% | Headline line 2 in `ink-muted` |
| headline | Grotesk | 28 / 34 | 500 | Sentence case | Section titles |
| title | Grotesk | 20 / 26 | 500 | Sentence case | Card titles, destination names |
| body | Grotesk | 16 / 24 | 400 | – | Main copy |
| body-strong | Grotesk | 16 / 24 | 600 | – | Emphasis, row names |
| label | Grotesk | 14 / 20 | 500 | – | Buttons, chips, tabs |
| meta | Mono | 12 / 16 | 500 | UPPERCASE, +8% tracking | FIELD NOTE labels, ELEV., status labels, points |
| meta-strong | Mono | 14 / 18 | 500 | UPPERCASE, +6% tracking | Stat values on glass cards |
| caption | Grotesk | 12 / 16 | 400 | – | Metadata that is a sentence |

Use tabular figures for points, ranks, and stat values. Two-tone headline: line 1 `ink`, line 2 `ink-muted`. Mono labels are uppercase in the UI only; keep the source strings in normal case and apply uppercase in the widget so Taglish and screen readers get normal text.

### 3.5 Spacing, radius, elevation, targets

- **Spacing (4/8 pt):** 4, 8, 12, 16, 24, 32, 48. Screen edge padding 16–20. Card padding 16. Gap between cards 12.
- **Radius:** 8 inputs, 16 solid cards, 24 glass cards and sheets, full for pills, chips, and avatars. Blob masks use their own organic paths (§3.7).
- **Elevation:** mostly flat. Solid cards use a `hairline` edge instead of shadow. Glass cards use blur, not shadow. Sheets and modals: y 8, blur 24, 12% black. In dark mode, raise surfaces by lightening.
- **Tap targets:** at least 48 × 48.

### 3.6 Glass stat card

- **Use:** small stat cards laid over photos (for example difficulty, points value, trail status, elevation if the catalog has it). Not for long text.
- **Blur:** `BackdropFilter` with `ImageFilter.blur(sigmaX: 20, sigmaY: 20)`, clipped to the card shape (radius 24).
- **Fill:** light `#F4F0ED` at 90% alpha; dark `#1C1B19` at 85% alpha.
- **Border:** 1 px, `glass-border` (white at 60% light, 14% dark).
- **Content:** mono label on top (`meta`, `ink-muted`), value (`meta-strong` or `title`, `ink`), optional small line icon.
- **Legibility rule over photos:** the reference glass is about 66% opaque, which drops `ink-muted` to 2.85:1 over a black photo. Text-bearing glass therefore uses 90% (light) / 85% (dark). Worst case (pure black photo in light mode, pure white photo in dark mode): ink 13.33 / 9.57, ink-muted 4.79 / 5.08. If a design needs the lighter 66% look, put no text on it, or add a scrim behind the text area: a solid `surface` layer at 80% alpha under the text.
- **Fallback:** if blur is too costly on the budget phone, or the OS reduces transparency, use an opaque `surface` fill with the same border.
- **Text on glass:** `ink`, `ink-muted`, and status colours only. No `accent-ink` text on light glass (3.56:1 at 85%).

### 3.7 Blob / pebble photo masks

- **Fixed set of 6 blob paths [Design]**, drawn in a 100 × 100 viewBox, stored as SVG files in assets:
  - `blob_01` tall pebble, `blob_02` wide pebble, `blob_03` rounded square pebble, `blob_04` tilted egg, `blob_05` soft triangle pebble, `blob_06` circle.
- **Flutter:** clip photos with `ClipPath`. Parse each SVG path once into a unit `Path` (for example with `path_drawing`, or convert to a `CustomClipper<Path>`), then scale it to the widget size in the clipper. Cache parsed paths.
- **Organic bento cluster:** arrange 5–8 blob-masked photos plus one dark blob action (for example "EXPLORE") in a loose cluster, with 8–12 px gaps. Use it on Discover / catalog headers and empty states. Each photo keeps a semantics label with the destination name.
- **Single blob:** destination thumbnails in lists and the conquered collection.
- **Don't** animate blob shapes. Don't use blobs for text containers.

### 3.8 Topographic contour background

- One SVG asset, `topo_contours.svg`, thin lines (1 px) in `contour`, no fills. Tile or scale it to cover the screen behind content.
- Decorative only: exclude from semantics. Never place it behind small text at higher contrast than `contour`.
- Keep it under 30 KB. Don't use raster images for it.

### 3.9 Chips and buttons

- **Primary button:** `pill` fill, `on-pill` label, full pill radius, height 48+. Optional trailing arrow "→".
- **Secondary button:** transparent fill, 1 px `border` outline, `ink` label, pill radius.
- **Dark chip:** `pill` fill, `on-pill` mono label, optional `accent` dot before the label (for example "● LIVE"-style markers, with your own wording).
- **Outlined category chip:** transparent fill, 1 px `hairline` stroke (decorative; the chip is identified by its label), `ink` label, small line icon. Selected: `pill` fill, `on-pill` label.
- **Status chip:** `surface` fill, 1 px `hairline`, status-colour icon and mono label.

### 3.10 Iconography, illustration, photography

- Icons: thin line icons, 1.5 px stroke on a 24 px grid, `ink` or `ink-muted`. Always pair a status icon with a text label.
- Illustration: minimal line drawings of ridgelines and contour lines in `ink` / `ink-muted`, used sparingly. Prefer real photos.
- **Photography direction:** real Philippine mountains and trails, moody natural light (mist, cloud, early or late light), muted colour, people shown from behind or at a distance. **Jarren supplies the photos.** Don't use the reference's photos or any unlicensed image. If a destination has no photo, use a `sunken` blob with a contour-line drawing.
- Never draw maps or coordinates into photos, illustrations, or share cards [Trail Twin › Acceptance; Track records › Acceptance]. Mono "coordinate-style" labels must never show a user's GPS evidence.

### 3.11 Motion

| Token | Duration | Use |
| --- | --- | --- |
| `motion-fast` | 120 ms | Press, chip toggle |
| `motion-base` | 200 ms | State change, toast in |
| `motion-slow` | 320 ms | Sheet, progress fill, contour draw-on segment |
| `motion-celebrate` | 900 ms max | Verified scored check-in |

| Easing | Curve |
| --- | --- |
| `ease-standard` | cubic-bezier(0.2, 0, 0, 1) |
| `ease-enter` | cubic-bezier(0, 0, 0, 1) |
| `ease-exit` | cubic-bezier(0.3, 0, 1, 1) |
| `ease-celebrate` | cubic-bezier(0.34, 1.56, 0.64, 1) |

**Celebrations**
- **Verified and scored:** contour lines draw on behind the result, a small `accent` summit dot appears at the peak with the flag mark in `ink`, the mono points value counts up to the awarded value, and the monthly progress fills in `ink`. One-shot only.
- **Verified, no points** (repeat climb or closed trail): no celebration. Show a calm confirmation with the reason.
- **Level or badge unlock:** [Optional], only if those features are approved.

**Motion rules**
- Fire a one-shot trigger once per domain event [Rive experience › Acceptance].
- A missing or slow animation never blocks the action [Rive experience › Acceptance].
- Honour reduced motion [Rive experience › Acceptance]: replace movement with a 120 ms cross-fade, skip count-ups, and show final values at once. Read it from the platform setting (`MediaQuery.disableAnimations`).
- Never animate a pending or under-review check-in as if it scored.

## 4. Component patterns

Every component uses tokens only, supports light and dark, and exposes its state to screen readers.

### 4.1 Points bar (monthly climb progress)
- **Anatomy:** mono label ("DECEMBER CLIMB"), points value in grotesk `title` with tabular figures, horizontal track (`sunken`) with fill (`ink`), a small `accent` dot at the fill end, optional caption in `ink-muted`.
- **Scale:** the spec sets no target or level, so do not invent a goal. Fill the bar relative to the user's own best previous month, and label it "vs your best month: N pts". With no previous month, show the points number without a bar.
- **States:** loading (skeleton), empty (0 pts, "No scored climbs this month yet"), offline cached (show "Last updated" time), normal.
- **A11y:** `Semantics` value "N points this month".

### 4.2 Level badge — [Optional]
- Build only if lifetime levels are approved. Anatomy: circular badge with `ink` outline, tier name in mono, lifetime points. Until then, show the monthly points total in a plain stat tile.

### 4.3 Achievement card — [Optional]
- Build only if badges are approved. Anatomy: blob-masked icon area, title, unlock rule, date earned in mono. States: locked (show the rule, never a tease), earned (small `accent` dot).

### 4.4 Streak counter — [Optional], discouraged
- Do not build by default. If approved: show months with a scored climb, never show a broken streak, and never send loss reminders.

### 4.5 Leaderboard row
- **Anatomy:** rank in mono, avatar (circle or blob mask), display name, points in mono tabular figures. Nothing else: public rows expose display name and avatar only [Leaderboards › Acceptance].
- **States:** default; top 3 (`ink` rank, small `accent` dot marker, mono label such as "1ST", `sunken` row tint); current user (1.5 px `ink` outline, label "YOU"); tied ranks as returned by the server.
- **Header:** board switch (Global / Regional, plus PSGC region picker) as outlined pill chips, month label in mono, and a "How scoring works" link that opens the score explanation [Leaderboards › Safe scoring].
- **Offline:** show cached rankings with "Last updated" [Flows › Flow 10].

### 4.6 Next climb card (quest card)
- **Anatomy:** mono label with accent dot ("● YOUR NEXT CLIMB", label in `accent-ink` if coloured), blob-masked destination photo, destination name in grotesk `title`, difficulty chip, trail status chip with last-checked date in mono, "status not recently checked" label when unknown, Save button (dark pill), and a shuffle action for another pick.
- **States:** loading; result; unknown status; saved; empty (name the constraints the user can remove [What's Next › Acceptance]); offline.
- **Tokens:** `surface` card, `ink` text, neutral difficulty chips.

### 4.7 Summit path (progress map)
- **Anatomy:** a vertical contour-line ridgeline of the user's climbs in date order, newest at the top. Each node is a small blob or circle: verified scored (filled `ink`, small `accent` dot), verified no points (`status-neutral`), manual visit (outline, "VISITED"), pending upload (`status-pending`, dashed), under review (`status-review`), not verified or rejected (`status-error`). Dates and points in mono.
- **Rule:** it is a history view, not a map. Never plot GPS coordinates [Track records › Acceptance].
- **States:** empty ("Your climbs will appear here"), loading, offline cached.

### 4.8 Check-in status chip
- **States and labels:** "PENDING UPLOAD", "UNDER REVIEW", "VERIFIED · +N PTS", "VERIFIED · NO POINTS", "NOT VERIFIED", "REJECTED", "SAVED · MANUAL VISIT", in mono.
- **Colours:** pending `status-pending`, review `status-review`, verified scored `status-verified`, no points and manual `status-neutral`, not verified and rejected `status-error`.
- **Rule:** always show the reason text for no points, not verified, or rejected [Track records; Main › Release 1].

### 4.9 Reward modal / toast
- **Modal:** only for a verified, scored check-in confirmed by the server. Anatomy: blob-masked destination photo or contour-line ridgeline, mono label "SUMMIT VERIFIED" with `accent` dot, destination, difficulty, "+N PTS" in grotesk display, monthly total, "See rankings" (secondary pill) and "Done" (dark pill).
- **Toast:** dark `pill` fill with `on-pill` text, for saves, manual visits, sync complete, and reports sent. Auto-dismiss after 4 s, and keep it reachable by screen reader.
- **Never** show a reward modal for pending, under-review, or unscored results.

### 4.10 Empty states
- **Anatomy:** blob shape with contour-line drawing or a supplied photo, one-line title, one-line explanation in `ink-muted`, one dark pill action.
- **Examples:** no climbs yet → "Log your first climb"; no rankings yet → "Rankings appear after the first verified climbs this month"; What's Next empty → list removable constraints.

### 4.11 Glass stat card
- See §3.6. Use for compact stats over photos: difficulty, points value, trail status with last-checked date.

## 5. Screen-by-screen guidance

Screen names the spec does not give are marked (assumed). All screens use `bg` with the faint contour background, grotesk headlines, and mono metadata.

| Screen | Guidance | Source |
| --- | --- | --- |
| Onboarding | Explain the core loop as the climb in plain English, in under one minute. Two-tone headline, blob-masked photos supplied by Jarren, mono step label ("01 / 03"). Show Skip. Restore the unfinished step on relaunch. No location or notification permission dialog. | [Onboarding; Main › Readable timeline] |
| Registration / sign-in | Applied Dec 27, 2026. Two-tone `AuthHeader`, outlined inputs, dark pill primary, outlined Sign in on the gate, icon-paired generic errors. Solid `bg`, no climb scene. Google and Apple still queued. | [Login and registration] |
| Consent | Applied Dec 27, 2026. Two-tone headline, surface card, privacy notice linked, dark pill Agree, outlined Not now. No game elements, no pressure styling. | [Main › Release 1] |
| Catalog (Discover) | Two-tone headline, searchable list and nearby map (Mapbox). Optional organic bento cluster of featured destinations. Destination cards use blob-masked photos, difficulty chip and trail status with last-checked date in mono. "Unknown" instead of blanks. Outlined category/difficulty chips. Works offline after first load. | [Destination catalog; Flows › Flow 4] |
| Destination detail | Large blob or full-bleed photo header with glass stat cards (difficulty, status, last checked). Permit, guide, fees, source in mono metadata rows. "Report a closure" as secondary pill. Show the user's own history here: "CONQUERED" or "VISITED". Points value shown as information ("TECHNICAL · 300 PTS"). | [Destination catalog]; entry point for check-in assumed [Flows › Gaps 4] |
| What's Next (Organize) | Next climb card (4.6). Save result. Later it can seed a Trip Room. | [What's Next] |
| Check-in (Conquer) (assumed screen) | Big dark pill action for GPS check-in, secondary for manual visit. Explain the dwell / 2-fix rule in one line. Show capture progress calmly. | [Track records; Flows › Flow 8] |
| Check-in result | Show the server outcome with 4.8 chip. Celebrate only verified and scored (4.9). Pending upload: "Saved on this phone. It will upload when you're back online." Under review: "Under review. Reviews usually take under 72 hours." | [Track records; Main › Release 1] |
| Track Records history | Summit path (4.7) plus list with blob thumbnails. Manual visits marked "NO POINTS". | [Track records] |
| Leaderboards (Compare) | Rows (4.5), monthly climb progress (4.1), score explanation. Top 3 marked with ink rank and accent dot, no gold. | [Leaderboards] |
| Profile / settings (assumed) | Monthly points, optional home region (not used for scoring), privacy notice, delete account. | [Main › Release 1] |
| Trip Rooms (Release 2) | Room card: blob photo, destination, date in mono, slots filled / capacity, host name and photo. Invite states: valid, "Invite no longer valid", full, offline. Report or block in the overflow menu. No team score. | [Trip Rooms; Flows › Flows 15–18] |
| Community sites (Release 2) | Submission form with catalog fields. Status: pending moderation, mono chip. | [Community sites] |
| Trail Twin (Release 3) | Quarterly recap as an editorial climb summary: two-tone headline, glass stat cards, blob photos. Share card without precise GPS or private trip details. Opt-out respected. | [Trail Twin; Main › Release 3] |
| Phone OTP, account linking (Release 2) | Plain forms, no game elements. | [Login and registration] |
| Splash | See the splash Rive spec: contour-line draw-on, neutral background, accent summit dot. | Splash spec |

Admin review is a Laravel admin screen [Main › Release 1] and is outside this mobile design.

## 6. Copy and tone

- Write plain English, short sentences, second person. Sound like a fellow hiker: warm, calm, factual.
- Celebrate verified results only. Never celebrate a pending, under-review, or unscored result.
- Always give the reason when points are not awarded.
- Never shame, threaten, or create urgency. No countdowns to loss.
- Never mention exact locations or coordinates.
- Keep strings centralised for a later Taglish version.
- Mono uppercase styling is visual only; write source strings in sentence case.

| Moment | Copy |
| --- | --- |
| Verified, scored | "Summit verified. +200 pts for a major climb." |
| Verified, repeat this month | "Verified and saved. You already scored this mountain this month." |
| Verified, closed trail | "Verified and saved to your history. This trail was closed on your climb date, so no points." |
| Pending upload | "Saved on this phone. It will upload when you're back online." |
| Under review | "Under review. We'll update this once it's checked." |
| Not verified | "Not verified: [server reason]. No points this time." |
| Rejected | "Not approved: [review reason]." |
| Manual visit | "Visit saved to your history. Manual visits don't earn points." |
| What's Next result | "Your next climb: [destination]." |
| What's Next empty | "No climbs match. Try removing: [constraints]." |
| Empty history | "Your climbs will appear here. Log your first climb." |
| Month rollover | "A new month, a new climb. Last month's results are saved." |

## 7. Implementation rules for the coding agent

1. **Tokens.** Define all tokens once: a Dart theme extension (`SummitTokens`) for colour, spacing, radius, elevation, type, and motion, with light and dark variants. For any web surface, mirror them as CSS custom properties (`--color-ink`, `--space-4`, and so on). Never hard-code a hex, size, or duration in a widget. Don't use the retired pine, orange, or gold tokens.
2. **Server decides.** Render points, verification, rank, and review outcomes exactly as the API returns them. Never compute or predict them on the device [Offline-first › Target objective].
3. **States.** Every screen implements loading, success, empty, and error, plus offline read and pending sync where data is cached or queued [Main › Definition of done].
4. **Privacy.** Never show raw GPS evidence or coordinates in public views, illustrations, or share cards [Track records › Acceptance; Trail Twin › Acceptance]. Public leaderboard rows show display name and avatar only.
5. **Accessibility.** Meet WCAG AA using the checked pairs. Use `accent` only as non-text dots next to labels. Put text on glass only at the §3.6 alpha or over a scrim. Support text scaling to 200% without clipping. Give every status an icon and a label. Add `Semantics` labels to progress, chips, and rows. Keep tap targets at least 48 × 48. Honour reduced motion.
6. **Performance.** Keep assets light and vector where possible; compress supplied photos. Blur is costly: limit glass cards per screen (3 or fewer) and fall back to opaque `surface` on slow frames. Stay within install under about 50 MB and cold start under 3 seconds on the budget Android test phone. Animations never block actions.
7. **Assets.** Use only photos supplied or licensed by Jarren. Don't copy the reference's brand, wordmark, or photos.
8. **Scope.** Build [Optional] mechanics only after Jarren approves them.

**Don't**
- Don't add dark patterns: no fake urgency, no guilt copy, no forced sharing, no hidden opt-outs.
- Don't punish inactivity or a lost streak. Don't send "you're falling behind" notifications.
- Don't show points before the server awards them.
- Don't gamify consent, permissions, safety status, or closure reports.
- Don't rank or reward manual visits.
- Don't use colour as the only signal.
- Don't use `accent` #F683F6 for text in light mode.
- Don't introduce a second brand colour (no pine green, sunrise orange, or gold).
- Don't invent difficulty scales. Use minor, major, technical only.

**Done checklist (verify before calling a screen done)**
- [ ] Uses only theme tokens; light and dark both checked; no retired colours.
- [ ] Text pairs meet 4.5:1 and control borders and focus rings meet 3:1.
- [ ] `accent` appears only as dots/markers beside labels; accent text uses `accent-ink`.
- [ ] Glass cards with text use the §3.6 fill alpha or a scrim.
- [ ] Blob masks come from the fixed set of 6 paths; contour background is decorative and excluded from semantics.
- [ ] Loading, success, empty, and error states exist; offline and pending states exist where relevant.
- [ ] Points and verification shown only from server results; reasons shown for every no-points outcome.
- [ ] Celebrations fire only on verified, scored check-ins, once per event, and respect reduced motion.
- [ ] No raw GPS or coordinates shown; leaderboard rows show display name and avatar only.
- [ ] Status and difficulty never rely on colour alone.
- [ ] Text scales to 200%; tap targets at least 48 × 48; screen reader labels present.
- [ ] All strings come from the centralised source, in plain English.
- [ ] Photos are supplied or licensed by Jarren; nothing copied from the OUTSIDE reference.
- [ ] No [Optional] mechanic shipped without approval.
- [ ] The feature's own acceptance criteria in Notion pass.
