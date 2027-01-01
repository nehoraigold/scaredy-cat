# Product

Owner: **product-manager**. *Draft written from the existing code. The PM refines it, and the human confirms changes to Vision and Principles.*

## Vision

People who are scared of horror movies can still watch them with friends, because they know when the scares are coming.

## Target users

- **The reluctant viewer** gets dragged to horror movies and wants to stay in control.
- **The anxious fan** loves the genre but hates being startled.

## How it works today

1. Browse or search the movie list. It comes from data bundled with the app, or from the backend when a build configures one.
2. Open a movie to see its jump scares (major/minor and description, plus the timestamp with Spoiler-free off).
3. Tap **Watch Movie** when the movie starts. A timer runs, and the phone vibrates at each jump scare.
4. Pause or resume to stay in sync.

## Product principles

1. **Usable in a dark theater.** It must be glanceable, low-brightness, silent and operable one-handed. Haptics come before visuals.
2. **The viewer decides how much to know.** Spoiler-free is a setting, on by default. On, the app tells the viewer only what they need to brace for the next scare. Off, it also shows counts, times and the next scare's description. Warnings are identical in both modes. See "Spoiler-free" below.
3. **Trust comes from accuracy.** A warning that comes too late is worse than none. Staying in sync is a core feature, not a detail.
4. **Simple first.** Every feature must justify the complexity it adds.

## Spoiler-free

What each screen should show once built (decided in #108):

| Screen | On (default) | Off |
|---|---|---|
| Movies list | Title, year and a rough scare level, no scare count. "No jump scares" still shows. | Exact count instead of the scare level |
| Movie page | Poster, description and details, a rough scare level, and the scare list collapsed with no count | Exact counts instead of the scare level, and the list open |
| Movie page, opened scare list | Intensity only, in order, each description hidden until tapped | Adds the time of each scare |
| Timer | Countdown to the next scare and its intensity | Adds the next scare's description, always visible, and tick marks for all scares on the ring |
| Timer, while dragging the dot | Elapsed time only; the countdown returns on release | Live countdown and tick marks |
| Now-playing bar | Countdown to the next scare | Same |
| Warning notification | "Jump scare coming up" | Same |
| Lock screen and watch | Countdown to the next scare and its intensity | Same, since other people can see these screens |

## Open questions (for the human)

- The bundled test data takes its movie facts and scare times from wheresthejump.com, with our own descriptions. Is that source licensed for a public release? Can users contribute data?
- The first store release is iOS only, through TestFlight first (#362). Is Android released later?
- How will the app make money, if at all?

## Roadmap

Maintained by the PM. The order reflects priority. Open [tech-debt](https://github.com/nehoraigold/scaredy-cat/issues?q=is%3Aissue+is%3Aopen+label%3Atech-debt) issues are balanced against it.

1. **iOS release:** TestFlight, then the App Store (#362).
2. **Know the movie:** posters (#73).
3. **First launch:** an optional walkthrough (#535).
4. **Accessibility and looks:** high-contrast mode (#539), then accent colors (#538).
5. **Know when something breaks:** crash reports and usage events (#536).
6. **Release checks:** automated checks on a real phone, starting with research (#454).
7. **Later:** Apple Watch (#462, #463, #363) and local showings that auto-start the timer (#74).

On hold: the lock screen (#361), until the backend can push updates.

Done: foundation (build, CI, tests, architecture), visual redesign (#198), a timer that persists (#69, #70), Settings (#71, #72), warnings and the running movie surviving a closed app (#419, #420, #402), spoiler-free (#422, #108, #121), content labels (#394), sorting and filtering (#364), dragging the timer and scare marks on the ring (#404, #405), movie descriptions and details (#365, #407), finer timer steps (#403, #505, #526), and starting the timer straight from Watch Movie (#524).
