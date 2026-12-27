# Redesign: Moonlit glass

**Status:** approved by the owner as the target look. Not built yet.

`docs/DESIGN.md` still describes the app as it is today. Each PR that builds part of this redesign updates `docs/DESIGN.md` for that part, in the same PR. When everything here has shipped, delete this folder.

Where this file is silent, today's rules in `docs/DESIGN.md` still apply: behavior, copy, accessibility, silence, haptics, spoilers and reduced motion don't change. iOS and Android get the same look.

The images are 390×844 mockups drawn in HTML, not Flutter. Match their look, not their exact pixels. Movie data comes from the bundled list; the timer times are examples.

## Screens

| Movies | Search | No results |
|---|---|---|
| ![Movies](movies.png) | ![Search](movies_search.png) | ![No results](movies_no_results.png) |

| Movie | Switch movie | Ready |
|---|---|---|
| ![Movie](movie.png) | ![Switch movie sheet](switch_movie_sheet.png) | ![Ready](ready.png) |

| Timer, start | Timer, playing | Timer, jump scare now |
|---|---|---|
| ![Timer at the start](timer_start.png) | ![Timer playing](timer_playing.png) | ![Timer, jump scare now](timer_imminent.png) |

| Settings | About |
|---|---|
| ![Settings](settings.png) | ![About](about.png) |

## Look

- **Background:** a dark violet light at the top that fades to near-black. The timer's is much fainter, so it stays about as dark as today.
- **Purple comes from the cat artwork,** not today's bluer accent.
- **Text on a violet fill is white,** not near-black.
- **Orange is used once:** the dot at the tip of the timer ring. It turns lilac when a scare is imminent, so red is the only warm color then.
- **Red** keeps its meaning: real warnings only.
- **Type:** Bricolage Grotesque (bundled) for the app name, titles, section headings, stat numbers and countdowns. The system font for everything else. Section headings are sentence case, no longer upper case.
- **Lists** are one rounded card with hairline dividers, not a card per row.
- **Depth:** soft black shadows and a thin light top edge on cards, buttons and glass. Nothing glows or pulses.

Starting values, until they become tokens in `lib/ui/theme/`:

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

The two rows on Settings are examples to show the style, not planned settings.

## To settle while building

- **Glass:** Flutter can't draw Apple's own Liquid Glass, so this is a background blur. Check scrolling on a low-end Android phone, and use a solid fill where the blur is too slow or the user has asked for less transparency.
- **Text over glass** must keep 4.5:1 contrast whatever scrolls behind it.
- **Small screens and 2x text:** the mockups show neither. The timer must still fit a 360×640 phone at 2x text, and a countdown over an hour (`h:mm:ss`) must fit inside the ring.
- **Not drawn:** loading, error, paused, finished, "No more warnings", an expanded scare, an empty Settings, and the warning states on Ready.
- **Fonts in golden tests:** the bundled font must load in them too (see "Golden fonts" in `docs/TESTING.md`).
- **Build info:** the commit hash and build time have to be passed in when the app is built, which may need a change under `.github/`.

## Rules this changes in `docs/DESIGN.md`

- Shadows only on floating surfaces.
- The system font only, with no bundled fonts.
- Near-black text on an accent fill, never white.
- The logo only on a flat `background`, never on a gradient. It now also sits on the dark violet background gradient, but still never on a card or a light fill.
- The horizontal progress bar on the timer.
- The search field at the top of Movies.
