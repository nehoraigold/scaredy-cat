# Ideas inbox

Owner: **human**. Write rough ideas, feedback or annoyances here, one bullet each, in any format. The product-manager reads this daily and turns ideas into issues. It marks each processed bullet with the issue number (`→ #12`) or a reason it was declined.

- icons for movies - show movie poster in search and when selecting the movie → #73
- maintain existing movie state beyond the selected movie screen. Navigating away from the movie screen or elsewhere in the app (or even moving the app to the background) should not stop the timer. We can display it in a small bar on the bottom with the currently playing movie and the time to next jump scare or something. → #69, #70
- settings page to configure preferences (how to be notified of each jump scare, how many seconds before, etc.). This should be flexible as it perhaps may later include other settings (appearance, notifications, privacy, location, etc.). → #71, #72
- Find local movie times based on time/location and select a specific showing rather than needing to select and start the timer yourself. Selecting a showing would start the clock automatically when the movie begins showing (we'd need to take trailers into account). Large idea that would need to be broken down. → #74 (waiting on owner answers)
- Continuous dev release cycle (after each merge or once a day or something) such that I could have the latest version automatically updated on my device without needing to connect to the MacBook and manually building and deploying it. It doesn't HAVE to be the paid Apple program. → #210 (waiting on owner answer)
- Change UI to be more iOS-native (glass-like menu bar at the bottom), sleeker colors with gradients or shadows, more unique typefaces, generally better UI. I want to approve any and all designs before proceeding with development. → #49, #99, #198
- Add IMDb link to movies for additional information about the film (can open in webview in-app or link to IMDb app or browser). Low priority at the moment. → #211
- Allow users to provide feedback on jump scare data (timing, intensity, description) and overall movie experience (thumbs up, thumbs down) → #212 (waiting on owner answer)
- Movies with no jump scares shouldn't even have the option to start - we can still provide valuable information in that the movie doesn't have any jump scares, but we can just say on the movie screen that there are no jump scares so the user can enjoy the movie without worrying. (I'd still limit our movie list to horror/thriller and not add other genres that will DEFINITELY not have jump scares) → #307
- Find another source of jump scare data for new movies, soon enough to be useful while they're still in theaters (research to do later, separate from the first backend version). wheresthejump.com is unreliable for new films (6 from 2023, none later), and with 0 users we can't rely on crowdsourcing yet. Leads: WhenJumpScare and NotScare list 2026 films, but WhenJumpScare's terms restrict republishing its data and NotScare's robots.txt disallows its API; BooMeter bans scraping without permission. Includes how to treat unverified times. → #308 (waiting on owner answer)
- Extract the agent team's tooling (workflows, agent roles, skills) from this repo so I can reuse it across my repos instead of copying it, for example in scaredy-cat-backend. Do it after the backend MVP. → #309
- Disable haptics for other apps so the user can be certain that buzzing during the movie is a jump scare warning and not something else (is this possible?) declined: iOS and Android give apps no way to silence another app's haptics, so we can't build it.
- Progress bar and/or controls on the lock screen so you can see the next jump scare time without needing to go to the app itself → #361
- Release on app store with proper versioning and continuous delivery (should be split up into multiple tasks) → #362 (waiting on owner answer)
- watchOS support (at least for playback movie controls) → #363
- sorting/filtering the movie list (alphabetical, default, or by number of scares, year, director, etc) → #364
- movie description on the movie page → #365
- labels at the jump scare or movie level about other horror things (gore, other possible categories)
