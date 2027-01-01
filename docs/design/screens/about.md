# About

Part of the [design system](../../DESIGN.md), which has the rules for every screen. Write one sentence per line.

**About layout** (pushed over the shell from Settings' About row, like a Settings area): `screenEdge` sides, `headerTop` below the top safe area, then `ScreenHeader` "About".
It has the now-playing bar at the bottom, placed as on a Settings area, and no tab bar or search button; it scrolls as a whole behind the bar over a scroll-aware `BottomFade` (`ScrollAwareBottomFade`), as a Settings area does, and ends `screenEdge` plus the bottom inset (which counts the bar) clear of the edge.
So when everything fits, or at the end of the scroll, the fade covers only the bar area and never dims the build info.
Back (the header button, system Back or the iOS edge swipe) returns to Settings.
The body in `AppAboutTypography.body` (`AppSurfaceColors.aboutBody`), `aboutBodyTop` below the header and `headingInset` in from both sides, then `aboutBodyBottom` and the happy cat at `logoHero` (152), centered and decorative (the owner's choice on #300: text first, then the happy cat).
At the bottom, at least `aboutBuildInfoTop` below the cat, the build info: one centered text in `AppAboutTypography.buildInfo` (tabular figures, `onSurfaceVariant`), three lines worded by `BuildInfoLines`: "Version 0.0.1 (1)", "Commit c42f7e4" and "Built 27 Dec 2026, 08:00 UTC" (always UTC).
Each missing value says so on its own line ("Version unknown", "Commit unknown", "Build time unknown"), so a local build keeps the same layout.
When everything fits, the build info is pinned to the bottom; at large text it scrolls into view last.
