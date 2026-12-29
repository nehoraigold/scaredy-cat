# Product

Owner: **product-manager**. *Draft written from the existing code. The PM refines it, and the human confirms changes to Vision and Principles.*

## Vision

People who are scared of horror movies can still watch them with friends, because they know when the scares are coming.

## Target users

- **The reluctant viewer** gets dragged to horror movies and wants to stay in control.
- **The anxious fan** loves the genre but hates being startled.

## How it works today

1. Browse or search the movie list. It comes from data bundled with the app, or from the backend when a build configures one.
2. Open a movie to see its jump scares (timestamp, major/minor, description).
3. Tap **Watch Movie** when the movie starts. A timer runs, and the phone vibrates at each jump scare.
4. Pause or resume to stay in sync.

## Product principles

1. **Usable in a dark theater.** It must be glanceable, low-brightness, silent and operable one-handed. Haptics come before visuals.
2. **Never spoil the movie.** Spoiler-free is the default: during playback only the next scare shows (countdown, intensity), with no description, no future timestamps and no remaining count. The prep list is collapsed by default, shows no scare count, and keeps each description hidden until tapped. The user can turn spoiler-free off in Settings, which adds only the next scare's description.
3. **Trust comes from accuracy.** A warning that comes too late is worse than none. Staying in sync is a core feature, not a detail.
4. **Simple first.** Every feature must justify the complexity it adds.

## Open questions (for the human)

- The bundled test data takes its movie facts and scare times from wheresthejump.com, with our own descriptions. Is that source licensed for a public release? Can users contribute data?
- Which platforms are in scope: iOS, Android, or both? When is the first store release?
- How will the app make money, if at all?

## Roadmap

Maintained by the PM. The order reflects priority.

1. **Foundation:** a working build, CI, tests, and a clean architecture (see the open [tech-debt](https://github.com/nehoraigold/scaredy-cat/issues?q=is%3Aissue+is%3Aopen+label%3Atech-debt) issues).
2. **Visual revamp:** horror theme and redesigned screens (#49 and its sub-issues).
3. **Timer that persists:** keep playback alive across navigation and backgrounding (#69), then a now-playing bar (#70).
4. **Settings:** an extensible screen (#71), then alert lead time and style (#72).
5. **Later, owner input needed:** movie posters (#73) and local showings that auto-start the timer (#74).
