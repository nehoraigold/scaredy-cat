# ScaredyCat

A Flutter app that warns people about jump scares in horror movies, so they can enjoy the film without being caught off guard.

## How it works

1. Pick a movie from the list.
2. Start the timer when the movie starts.
3. The phone vibrates at each known jump scare.

The movie list ships with the app. A build can instead load it from a separate backend over HTTPS.

## Getting started

Use the Flutter version that CI uses. It is pinned in `.github/actions/setup-flutter/action.yml`, and the bump procedure is under "Toolchain" in [docs/TESTING.md](docs/TESTING.md#ci-gates-githubworkflowsciyml).

```bash
flutter pub get
flutter run -d chrome                # run the web build locally with the bundled movie data (no backend)
flutter run -d chrome --dart-define=BACKEND_URL=https://<host>/   # run the web build against a backend (HTTPS required)
```

`BACKEND_URL` is optional. When it's not set, the app reads the bundled `assets/movies.json`. When it is set, it must be just the backend's address: an absolute `https` URL with a host, no query or fragment, and no version path (the app adds `/v1/` itself). The app fails at startup if it's invalid. The same flags work on other devices (`flutter run -d <device>`).

## Development

```bash
dart format lib test tool            # CI fails on unformatted code
flutter analyze                      # CI fails on any warning
flutter test                         # all tests
flutter test --coverage              # writes coverage/lcov.info
```

## Documentation

| Doc | Contents |
|---|---|
| [docs/PRODUCT.md](docs/PRODUCT.md) | Vision, users, principles, roadmap |
| [docs/DESIGN.md](docs/DESIGN.md) | Design system and UX patterns |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Code standards, layers, target design |
| [docs/TESTING.md](docs/TESTING.md) | Test strategy, coverage, CI/CD |
| [docs/WORKFLOW.md](docs/WORKFLOW.md) | Labels, handoffs, escalation, WIP limits |

This repo is built by a team of AI agents, and the human owner approves every PR. See [docs/WORKFLOW.md](docs/WORKFLOW.md) for how they work together.
