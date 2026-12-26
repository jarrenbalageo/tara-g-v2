---
name: summit-tracker-gamified-design
description: Use when designing or building any Flutter screen, component, or animation for the Summit Tracking & Joiner App so it follows the gamified "climb" design concept, its tokens, and its fair-play rules.
---

# Summit Tracking & Joiner App: gamified design skill

Apply this skill to every mobile screen of the Summit Tracking & Joiner App. The client is Flutter (feature-first Clean Architecture, flutter_bloc, GetIt), so build mobile-first.

## 0. Ground rules

- **Source of truth.** The product rules come from the Notion spec "Summit Tracking & Joiner App", its Feature timeline rows, "Suggested improvements (for review)" (approved and merged Dec 25, 2026), and "User Flows & Journeys". Citations below name the page and section, like [Main › Release 1] or [Flows › Flow 8].
- **The game layer is presentation.** It restyles what the server already decides. It never creates points, ranks, verification, or rewards of its own. The spec says: "Animation never decides business outcomes" [Main › Readable timeline] and "Animation never calculates progress, rank, capacity, or rewards" [Rive experience › Objective]. The client never decides verification or points [Offline-first › Target objective].
- **Labels.** **[Spec]** means the spec states it. **[Design]** means this concept proposes how to present a spec feature. **[Optional]** means a suggested addition the spec does not include. Do not build an [Optional] item unless Jarren approves it.
- **The spec defines no XP, levels, badges, streaks, or visual style.** Every palette value, type size, and spacing value below is a [Design] proposal.
- **Language.** Launch copy is plain English, and all strings are centralised so an optional Taglish version can be added later [Main › Release 1; Platform foundation].

## 1. Concept

**Metaphor: the climb.** The spec's core loop is "Discover → Organize → Conquer → Compare → repeat" [Main › Outcome]. Present it as one climb: scout the trail (Discover), plan the trip (Organize), reach the summit (Conquer), and see where you stand (Compare). Leaderboard points are the climb's score. The spec already ties them to difficulty: minor 100, major 200, technical 300 [Main › Release 1].

**Three design pillars**

1. **Trust is the trophy.** The spec's positioning is "verified summits you can trust, plus regional rankings" and "the edge is trust" [Suggested improvements › Recommended positioning]. Celebrate only server-verified results. Always show why a climb scored or did not score.
2. **Fair play, never punishment.** Scoring is built to be fair: only verified GPS check-ins score, one climb per mountain per month scores, and awarded points stay frozen [Leaderboards]. The game layer must not add loss, decay, or pressure.
3. **Light and readable outdoors.** Meet the budget: install under about 50 MB and cold start under 3 seconds on a budget Android phone with about 3 GB RAM [Main › Release 1]. Keep animations light [Rive experience]. Use high contrast for bright daylight, and large tap targets for use on the trail.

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

All values are [Design] proposals. Contrast ratios were computed with the WCAG 2.x relative-luminance formula.

### 3.1 Palette and roles

| Token | Role | Light | Dark |
| --- | --- | --- | --- |
| `bg` | App background (warm stone) | #F6F4EE | #0F1512 |
| `surface` | Cards, sheets, rows | #FFFFFF | #18211C |
| `sunken` | Inset areas, progress tracks, skeletons | #ECEAE2 | #0B100E |
| `text` | Primary text | #1B2420 | #EEF2EE |
| `text-secondary` | Secondary text, metadata | #4E5A54 | #B4BDB7 |
| `primary` | Pine green: main actions, active nav, progress fill | #1F5E45 | #6FC79B |
| `on-primary` | Text/icon on primary fill | #FFFFFF | #0B1F15 |
| `primary-soft` | Selected chips, tinted panels | #DDEBE3 | #1E3A2C |
| `accent` | Sunrise orange: celebration highlights, "next climb" | #9C4708 | #F2A35E |
| `on-accent` | Text/icon on accent fill | #FFFFFF | #0B100E |
| `accent-soft` | Celebration / next-climb tint | #FBE8D6 | #3A2616 |
| `gold` | Rank 1–3 marker, points emphasis | #8A6400 | #E6C35C |
| `gold-soft` | Top-rank row tint | #F6EBC8 | #3A3218 |
| `status-verified` | Verified, scored | #1B6E3C | #6FD08F |
| `status-pending` | Pending upload, pending sync | #7A5200 | #E8BE5A |
| `status-review` | Under review | #1F4E8C | #8FB8F0 |
| `status-not-verified` | Not verified, rejected, mock location | #B3261E | #FF8A80 |
| `status-neutral` | Verified but no points (repeat, closed), manual visit | #55605A | #A9B3AD |
| `difficulty-minor` | Minor (100 pts) | #2F6B4F | #7FC9A4 |
| `difficulty-major` | Major (200 pts) | #8A4B12 | #E8A866 |
| `difficulty-technical` | Technical (300 pts) | #6B3FA0 | #C3A6F0 |
| `trail-open` | Trail open | #1B6E3C | #6FD08F |
| `trail-closed` | Trail closed | #B3261E | #FF8A80 |
| `trail-unknown` | Trail unknown / not recently checked | #55605A | #A9B3AD |
| `border` | Input and control outlines (needs 3:1) | #7C8781 | #7A867F |
| `divider` | Decorative separators only | #D9D6CC | #2A352F |
| `focus` | Focus ring | #1F4E8C | #8FB8F0 |

### 3.2 Contrast check (computed)

Thresholds: 4.5:1 for text, 3:1 for control borders, focus rings, and meaningful UI graphics.

| Pair | Light | Dark |
| --- | --- | --- |
| text on bg | 14.47 | 16.34 |
| text on surface | 15.91 | 14.59 |
| text on sunken | 13.21 | 16.96 |
| text-secondary on bg | 6.55 | 9.60 |
| text-secondary on surface | 7.21 | 8.56 |
| text-secondary on sunken | 5.98 | 9.96 |
| on-primary on primary | 7.65 | 8.45 |
| primary on bg | 6.96 | 9.08 |
| primary on surface | 7.65 | 8.10 |
| primary on primary-soft | 6.22 | 6.08 |
| text on primary-soft | 12.93 | 10.94 |
| accent on bg | 5.75 | 8.96 |
| accent on surface | 6.33 | 7.99 |
| accent on accent-soft | 5.31 | 6.93 |
| on-accent on accent | 6.33 | 9.30 |
| text on accent-soft | 13.35 | 12.64 |
| gold on surface | 5.38 | 9.68 |
| gold on gold-soft | 4.52 | 7.47 |
| text on gold-soft | 13.36 | 11.26 |
| status-verified on surface | 6.28 | 8.71 |
| status-pending on surface | 6.92 | 9.38 |
| status-review on surface | 8.31 | 8.08 |
| status-not-verified on surface | 6.54 | 7.23 |
| status-neutral on surface | 6.55 | 7.65 |
| difficulty-minor on surface | 6.29 | 8.48 |
| difficulty-major on surface | 6.78 | 8.03 |
| difficulty-technical on surface | 7.38 | 7.88 |
| trail-closed on surface | 6.54 | 7.23 |
| trail-unknown on surface | 6.55 | 7.65 |
| border on surface (3:1) | 3.72 | 4.35 |
| border on bg (3:1) | 3.39 | 4.88 |
| focus on surface (3:1) | 8.31 | 8.08 |

All listed pairs pass. Status colours on `bg` also pass 4.5:1 in both modes (lowest: light status-verified 5.71). `divider` is decorative (light 1.45, dark 1.30) and must never be the only boundary of a control.

### 3.3 Typography

Use the platform font (Roboto on Android, SF on iOS) to protect the install-size budget. Sizes are in logical pixels (sp) and scale with the OS text size.

| Style | Size / line height | Weight | Use |
| --- | --- | --- | --- |
| display | 32 / 40 | 700 | Points total, celebration headline |
| headline | 24 / 32 | 700 | Screen titles |
| title | 20 / 28 | 600 | Card titles, destination names |
| body | 16 / 24 | 400 | Main copy |
| body-strong | 16 / 24 | 600 | Emphasis, row names |
| label | 14 / 20 | 600 | Buttons, chips, tabs |
| caption | 12 / 16 | 400 | Metadata, last-checked date |

Use tabular figures for points, ranks, and countdowns.

### 3.4 Spacing, radius, elevation, targets

- **Spacing (4/8 pt):** 4, 8, 12, 16, 24, 32, 48. Screen edge padding 16. Card padding 16. Gap between cards 12.
- **Radius:** 8 chips and inputs, 12 buttons, 16 cards, 24 sheets and modals, full for pills and avatars.
- **Elevation:** 0 flat cards with a `divider` or `border`; 1 raised cards (y 1, blur 3, 8% black); 2 sheets and menus (y 4, blur 12, 12%); 3 modals (y 8, blur 24, 16%). In dark mode, raise surfaces by lightening instead of adding shadow.
- **Tap targets:** at least 48 × 48.

### 3.5 Iconography and illustration

- Icons: rounded outline, 2 px stroke on a 24 px grid, filled variant for the active state. Always pair a status icon with a text label.
- Difficulty: show the label text (minor, major, technical) plus a 1, 2, or 3 peak glyph. Never rely on colour alone.
- Illustration: flat, layered mountain silhouettes with simple ridgelines, in `primary`, `primary-soft`, and `accent`. Use it for onboarding, empty states, and celebrations. Keep assets vector or small, within the performance budget.
- Never draw maps or coordinates into illustrations or share cards [Trail Twin › Acceptance; Track records › Acceptance].

### 3.6 Motion

| Token | Duration | Use |
| --- | --- | --- |
| `motion-fast` | 120 ms | Press, chip toggle |
| `motion-base` | 200 ms | State change, toast in |
| `motion-slow` | 320 ms | Sheet, progress fill |
| `motion-celebrate` | 900 ms max | Verified scored check-in |

| Easing | Curve |
| --- | --- |
| `ease-standard` | cubic-bezier(0.2, 0, 0, 1) |
| `ease-enter` | cubic-bezier(0, 0, 0, 1) |
| `ease-exit` | cubic-bezier(0.3, 0, 1, 1) |
| `ease-celebrate` | cubic-bezier(0.34, 1.56, 0.64, 1) |

**Celebrations**
- **Verified and scored:** a summit flag plants on a small ridgeline, the points chip counts up to the awarded value, and the monthly progress fills. One-shot only.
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
- **Anatomy:** label ("December climb"), points value, horizontal track (`sunken`) with fill (`primary`), optional caption.
- **Scale:** the spec sets no target or level, so do not invent a goal. Fill the bar relative to the user's own best previous month, and label it "vs your best month: N pts". With no previous month, show the points number without a bar.
- **States:** loading (skeleton), empty (0 pts, "No scored climbs this month yet"), offline cached (show "Last updated" time), normal.
- **A11y:** `Semantics` value "N points this month".

### 4.2 Level badge — [Optional]
- Build only if lifetime levels are approved. Anatomy: circular badge, tier name, lifetime points. Until then, show the monthly points total in a plain stat tile.

### 4.3 Achievement card — [Optional]
- Build only if badges are approved. Anatomy: icon, title, unlock rule, date earned. States: locked (show the rule, never a tease), earned.

### 4.4 Streak counter — [Optional], discouraged
- Do not build by default. If approved: show months with a scored climb, never show a broken streak, and never send loss reminders.

### 4.5 Leaderboard row
- **Anatomy:** rank, avatar, display name, points. Nothing else: public rows expose display name and avatar only [Leaderboards › Acceptance].
- **States:** default; top 3 (rank marker in `gold`, row tint `gold-soft`, plus a text label such as "1st"); current user (outline `primary`, label "You"); tied ranks as returned by the server.
- **Header:** board switch (Global / Regional, plus PSGC region picker), month label, and a "How scoring works" link that opens the score explanation [Leaderboards › Safe scoring].
- **Offline:** show cached rankings with "Last updated" [Flows › Flow 10].

### 4.6 Next climb card (quest card)
- **Anatomy:** "Your next climb" label, destination name, difficulty chip, trail status chip with last-checked date, "status not recently checked" label when unknown, Save button, and a shuffle action for another pick.
- **States:** loading; result; unknown status; saved; empty (name the constraints the user can remove [What's Next › Acceptance]); offline.
- **Tokens:** `accent` for the label, `surface` card, difficulty tokens for the chip.

### 4.7 Summit path (progress map)
- **Anatomy:** a vertical illustrated ridgeline of the user's climbs in date order, newest at the top. Each node is a climb: verified scored (filled `status-verified`, flag), verified no points (`status-neutral`), manual visit (outline, "Visited"), pending upload (`status-pending`, dashed), under review (`status-review`), not verified or rejected (`status-not-verified`).
- **Rule:** it is a history view, not a map. Never plot GPS coordinates [Track records › Acceptance].
- **States:** empty ("Your climbs will appear here"), loading, offline cached.

### 4.8 Check-in status chip
- **States and labels:** "Pending upload", "Under review", "Verified · +N pts", "Verified · no points", "Not verified", "Rejected", "Saved · manual visit".
- **Rule:** always show the reason text for no points, not verified, or rejected [Track records; Main › Release 1].

### 4.9 Reward modal / toast
- **Modal:** only for a verified, scored check-in confirmed by the server. Anatomy: illustration, "Summit verified", destination, difficulty, "+N pts", monthly total, "See rankings" and "Done".
- **Toast:** for saves, manual visits, sync complete, and reports sent. Auto-dismiss after 4 s, and keep it reachable by screen reader.
- **Never** show a reward modal for pending, under-review, or unscored results.

### 4.10 Empty states
- **Anatomy:** small ridgeline illustration, one-line title, one-line explanation, one action.
- **Examples:** no climbs yet → "Log your first climb"; no rankings yet → "Rankings appear after the first verified climbs this month"; What's Next empty → list removable constraints.

## 5. Screen-by-screen guidance

Screen names the spec does not give are marked (assumed).

| Screen | Guidance | Source |
| --- | --- | --- |
| Onboarding | Explain the core loop as the climb in plain English, in under one minute. Show Skip. Restore the unfinished step on relaunch. No location or notification permission dialog. Use ridgeline illustrations. | [Onboarding; Main › Readable timeline] |
| Registration / sign-in | Email and password, Google, and Apple on iOS. Generic errors. No game elements. | [Login and registration] |
| Consent | Plain explanation of location and summit evidence, privacy notice linked. No game elements, no pressure styling. | [Main › Release 1] |
| Catalog (Discover) | Searchable list and nearby map (Mapbox). Destination cards show difficulty chip and trail status with last-checked date. "Unknown" instead of blanks. Works offline after first load. | [Destination catalog; Flows › Flow 4] |
| Destination detail | Difficulty, permit, guide, fees, status, source, last-checked date. "Report a closure" action. Show the user's own history here: "Conquered" or "Visited". Points value shown as information ("Technical · 300 pts"). | [Destination catalog]; entry point for check-in assumed [Flows › Gaps 4] |
| What's Next (Organize) | Next climb card (4.6). Save result. Later it can seed a Trip Room. | [What's Next] |
| Check-in (Conquer) (assumed screen) | Big primary action for GPS check-in, secondary for manual visit. Explain the dwell / 2-fix rule in one line. Show capture progress calmly. | [Track records; Flows › Flow 8] |
| Check-in result | Show the server outcome with 4.8 chip. Celebrate only verified and scored (4.9). Pending upload: "Saved on this phone. It will upload when you're back online." Under review: "Under review. Reviews usually take under 72 hours." | [Track records; Main › Release 1] |
| Track Records history | Summit path (4.7) plus list. Manual visits marked "No points". | [Track records] |
| Leaderboards (Compare) | Rows (4.5), monthly climb progress (4.1), score explanation. | [Leaderboards] |
| Profile / settings (assumed) | Monthly points, optional home region (not used for scoring), privacy notice, delete account. | [Main › Release 1] |
| Trip Rooms (Release 2) | Room card: destination, date, slots filled / capacity, host name and photo. Invite states: valid, "Invite no longer valid", full, offline. Report or block in the overflow menu. No team score. | [Trip Rooms; Flows › Flows 15–18] |
| Community sites (Release 2) | Submission form with catalog fields. Status: pending moderation. | [Community sites] |
| Trail Twin (Release 3) | Quarterly recap as a climb summary. Share card without precise GPS or private trip details. Opt-out respected. | [Trail Twin; Main › Release 3] |
| Phone OTP, account linking (Release 2) | Plain forms, no game elements. | [Login and registration] |

Admin review is a Laravel admin screen [Main › Release 1] and is outside this mobile design.

## 6. Copy and tone

- Write plain English, short sentences, second person. Sound like a fellow hiker: warm, calm, factual.
- Celebrate verified results only. Never celebrate a pending, under-review, or unscored result.
- Always give the reason when points are not awarded.
- Never shame, threaten, or create urgency. No countdowns to loss.
- Never mention exact locations or coordinates.
- Keep strings centralised for a later Taglish version.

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

1. **Tokens.** Define all tokens once: a Dart theme extension (`SummitTokens`) for colour, spacing, radius, elevation, type, and motion, with light and dark variants. For any web surface, mirror them as CSS custom properties (`--color-primary`, `--space-4`, and so on). Never hard-code a hex, size, or duration in a widget.
2. **Server decides.** Render points, verification, rank, and review outcomes exactly as the API returns them. Never compute or predict them on the device [Offline-first › Target objective].
3. **States.** Every screen implements loading, success, empty, and error, plus offline read and pending sync where data is cached or queued [Main › Definition of done].
4. **Privacy.** Never show raw GPS evidence or coordinates in public views, illustrations, or share cards [Track records › Acceptance; Trail Twin › Acceptance]. Public leaderboard rows show display name and avatar only.
5. **Accessibility.** Meet WCAG AA using the checked pairs. Support text scaling to 200% without clipping. Give every status an icon and a label. Add `Semantics` labels to progress, chips, and rows. Keep tap targets at least 48 × 48. Honour reduced motion.
6. **Performance.** Keep assets light and vector where possible. Stay within install under about 50 MB and cold start under 3 seconds on the budget Android test phone. Animations never block actions.
7. **Scope.** Build [Optional] mechanics only after Jarren approves them.

**Don't**
- Don't add dark patterns: no fake urgency, no guilt copy, no forced sharing, no hidden opt-outs.
- Don't punish inactivity or a lost streak. Don't send "you're falling behind" notifications.
- Don't show points before the server awards them.
- Don't gamify consent, permissions, safety status, or closure reports.
- Don't rank or reward manual visits.
- Don't use colour as the only signal.
- Don't invent difficulty scales. Use minor, major, technical only.

**Done checklist (verify before calling a screen done)**
- [ ] Uses only theme tokens; light and dark both checked.
- [ ] Text pairs meet 4.5:1 and control borders and focus rings meet 3:1.
- [ ] Loading, success, empty, and error states exist; offline and pending states exist where relevant.
- [ ] Points and verification shown only from server results; reasons shown for every no-points outcome.
- [ ] Celebrations fire only on verified, scored check-ins, once per event, and respect reduced motion.
- [ ] No raw GPS or coordinates shown; leaderboard rows show display name and avatar only.
- [ ] Status and difficulty never rely on colour alone.
- [ ] Text scales to 200%; tap targets at least 48 × 48; screen reader labels present.
- [ ] All strings come from the centralised source, in plain English.
- [ ] No [Optional] mechanic shipped without approval.
- [ ] The feature's own acceptance criteria in Notion pass.
