# Redesign: Moonlit glass

**Status:** approved by the owner as the target look. Movies, Movie, the Switch movie sheet, Ready, the timer, Settings, About and About's move into Settings have shipped, and their mockups are deleted (they stay in git history). What's left here is still open.

`docs/DESIGN.md` describes the app as it is today. Each PR that builds part of this redesign updates `docs/DESIGN.md` for that part, and deletes the mockups and sources it shipped, in the same PR. The PR that ships the last open part deletes this folder.

Where this file is silent, today's rules in `docs/DESIGN.md` still apply: behavior, copy, accessibility, silence, haptics, spoilers and reduced motion don't change. iOS and Android get the same look.

## Match the mockups exactly

**The app must look the same as the mockups.** They are the spec, not inspiration. Sizes, spacing, radii, colors, opacities, icons, type and shadows all come from them, never from an existing token or a stock Material widget that is merely close. If a token or widget doesn't fit, add or replace it.

- **Exact values** are in the HTML the images were rendered from, in [`source/`](source/). 1 CSS px is 1 dp. `source/render.sh` renders it again and reproduces the images.
- **Tech plans** list the exact values for the part they cover, copied from the source.
- **Every PR** shows each screen it changes next to its mockup, at 390×844 with the same data and state, and lists every remaining difference with its reason.
- **The design review** compares against the mockup image and the source values, not only `docs/DESIGN.md`. A visible difference that isn't allowed below is **blocking**.
- **If something can't match,** or matching would break accessibility, ask the owner with `needs-human`. Don't approximate.

The only differences allowed without asking: how each platform rasterizes text and blur, Android's own system font, and layout changes needed for other screen sizes or larger text. The movies come from the bundled list and the times are examples.

| Source | Images |
|---|---|
| `ASettingsMenu.dc.html` | `settings_menu` |
| `AWarningTest`, `AWarningTestWaiting`, `AWarningTestQuestion`, `AWarningTestFelt` (`.dc.html`) | `warning_test`, `warning_test_waiting`, `warning_test_question`, `warning_test_felt` |
| `AWarningTestNotFelt.dc.html` | `warning_test_not_felt`, `warning_test_not_felt_watch` |
| `AReadyFirst`, `AReadyOffer`, `AReadyLater` (`.dc.html`) | `ready_first_time`, `ready_offer_test`, `ready_later` |
| `ASettingsWarnings`, `ASettingsSpoilers`, `ASettingsDisplay` (`.dc.html`) | `settings_warnings`, `settings_spoilers`, `settings_display_motion` |

## Screens

### Settings areas

Settings becomes a menu of areas, and each area opens its own screen. These replace the content of the shipped Settings screen, whose two mockup rows only showed the style.

| Menu | Warnings | Spoilers | Display & Motion |
|---|---|---|---|
| ![Settings menu](settings_menu.png) | ![Warnings](settings_warnings.png) | ![Spoilers](settings_spoilers.png) | ![Display & Motion](settings_display_motion.png) |

- **The menu, the shared area screen and the About card** shipped in #247 and #248 and are in `docs/DESIGN.md`. The areas themselves ship with their settings.
- **Area screens** have the shared screen header and the now-playing bar, but no tab bar.
- **Each setting ships with its own issue.** An area with no settings yet isn't shown, so the menu grows into the one drawn here.
- **Warnings:** "Warn me" (#72), "Warn me about" (#249) and the "Test background warning" row (#356) have shipped and are in `docs/DESIGN.md`.
- **"Next scare in"** replaced "Next warning in" in #72, when warnings began to come early: the countdown runs to the scare, not to the warning. The other mockups still show the old label.
- **Spoilers is on hold** with the spoiler-free setting (#108), so that screen may change.

### Background warning test

Part of #188, not of the redesign PRs. The screen and its Warnings row shipped in #356 and are in `docs/DESIGN.md`, with the #262 help text in place of the Not felt mockup's rows. Opening it from Ready is still to come (#188).

| Start | Waiting | Did you feel it? |
|---|---|---|
| ![Start](warning_test.png) | ![Waiting](warning_test_waiting.png) | ![Did you feel it?](warning_test_question.png) |

| Felt | Not felt | Not felt, Apple Watch open |
|---|---|---|
| ![Felt](warning_test_felt.png) | ![Not felt](warning_test_not_felt.png) | ![Not felt, Apple Watch open](warning_test_not_felt_watch.png) |

These replace the shipped Ready screen once #188 ships. Until then Ready keeps its vibration test.

| Ready, first time | Ready, offer to test | Ready, every later visit |
|---|---|---|
| ![Ready, first time](ready_first_time.png) | ![Ready, offer to test](ready_offer_test.png) | ![Ready, every later visit](ready_later.png) |

- **No now-playing bar** on the test screens: the action buttons take its place.
- **The offer to test** shows only once background warnings are on, because the test can't work without them.
- **Placeholders:** the advice under "Things to check", and the normal cat on Felt, which becomes a happy cat.

## Look

- **Background:** a dark violet light at the top that fades to near-black. The timer's is much fainter, so it stays about as dark as today.
- **Purple comes from the cat artwork,** not today's bluer accent.
- **Text on a violet fill is white,** not near-black.
- **Orange is used once:** the dot at the tip of the timer ring. It turns lilac when a scare is imminent, so red is the only warm color then.
- **Red** keeps its meaning: real warnings only.
- **Type:** Bricolage Grotesque (bundled) for the app name, titles, section headings, stat numbers and countdowns. The system font for everything else. Section headings are sentence case, no longer upper case.
- **Lists** are one rounded card with hairline dividers, not a card per row.
- **Depth:** soft black shadows and a thin light top edge on cards, buttons and glass. Nothing glows or pulses.

Main colors (the source has the rest):

| Role | Value |
|---|---|
| Background gradient | `#2B1252` → `#140A22` → `#08060C` |
| Timer background gradient | `#180B2C` → `#08060C` |
| Card gradient | `#27173C` → `#190F28` |
| Primary button gradient | `#9042F5` → `#6F27D7` |
| Timer ring gradient, and its track | `#9D51FA` → `#7C32EF`, on `#2A1D3B` |
| `Cat` in the app name | `#A865FF` |
| Icons and accents | `#D4B5F7` |
| Muted text | `#B3A6C6` |
| Timer dot | `#FFC857` |
| Warning | `#FF8A8A` |

## Components

- **Tab bar:** a floating glass capsule. Content scrolls behind it and blurs.
- **Search:** a round glass button beside the tab bar replaces the field at the top of Movies. Tapping it turns the bar into a search field with a close button, above the keyboard, and hides the now-playing bar until search closes.
- **Now-playing bar:** brighter violet glass than the tab bar, so it stands apart from the movie list. It has a small progress ring on the left and the time in white. No chevron.
- **Screen header:** Movie, Ready and the timer share one: a round glass back button with the title beside it. On Movie, the year, runtime and director sit under the title.
- **Timer:** a progress ring around the label, the countdown and the elapsed time replaces the horizontal bar. The rules for what the progress shows don't change, and the ring has no scare markers.
- **About:** the cat is centered at the top. The version, commit hash and build time are at the bottom.

The two rows in the shipped Settings mockup were examples to show the style, not planned settings. For the planned ones, see [Settings areas](#settings-areas).

## To settle while building

- **Glass:** Flutter can't draw Apple's own Liquid Glass, so this is a background blur. Check scrolling on a low-end Android phone, and use a solid fill where the blur is too slow or the user has asked for less transparency.
- **Text over glass** must keep 4.5:1 contrast whatever scrolls behind it. Test it against the brightest content the app can really put there, after the fade and the blur, not against pure white: no screen has that, and it forces glass far more opaque than the mockups. **One exception, decided by the owner:** the imminent now-playing time (`error`, `#FF8A8A`, 26 dp bold) keeps the mockup's red and glass and needs **3.6:1** (it scores 3.65:1). It's large text, so it still clears WCAG's 3:1. Everything else on glass stays at 4.5:1.
- **Display font (resolved in #245):** the mockups use Bricolage Grotesque's automatic optical size (`opsz` equals the font size). The app now bundles the variable font and sets `opsz` to each style's size, so its letterforms match.
- **Small screens and 2x text:** the mockups show neither. The timer must still fit a 360×640 phone at 2x text, and a countdown over an hour (`h:mm:ss`) must fit inside the ring.
- **Not drawn:** loading, error, paused, finished, "No more warnings", an expanded scare, an empty Settings, and the warning states on Ready.
- **Fonts in golden tests:** the bundled font must load in them too (see "Golden fonts" in `docs/TESTING.md`).
- **Build info (resolved in #204):** the version, commit hash and build time are passed in with `--dart-define` when the app is built. Only `/deploy-ios` stamps them; other builds show "unknown".

## Rules this changes in `docs/DESIGN.md`

- Shadows only on floating surfaces.
- The system font only, with no bundled fonts.
- Near-black text on an accent fill, never white.
- The logo only on a flat `background`, never on a gradient. It now also sits on the dark violet background gradient, but still never on a card or a light fill.
- The horizontal progress bar on the timer.
- The search field at the top of Movies.
