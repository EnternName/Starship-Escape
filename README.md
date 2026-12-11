# Starship Escape

A story in mini games about A and B, two fictional characters who are performers on stage. They meet when neither of them expects it, and it ends with the two of them running for the last rockets off a collapsing planet.

Built with Flutter and the [Flame](https://flame-engine.org) engine. It runs in the browser as a Flutter web build.

## Story

Two people who did not expect to meet each other. It is sudden, fast and a little explosive, and it feels right.

- **A** (Alessandra) is Italian: very light brown skin, dark hair, Italian turns of phrase.
- **B** (Bogdan) is Slavic: fair skin, reddish blond hair, freckles, Slavic turns of phrase.

Their looks live in `lib/shared/characters.dart`, shared by every game.

## In story order

1. **The Bar** (scene): they meet. A spots B across the bar and tries to catch his eye. Space or tap for the next line.
2. **The Party** (top down): the venue is packed and B is oblivious. As A, push through the crowd, get in front of B and stay there until B notices you.
3. **Keep Warm** (tap): A and B wait on a frozen launch pad. Hug and kiss to stay cozy, then board on time.
4. **Rooftop Run** (side view): A and B run across the collapsing city together. You steer A; B follows a moment behind. At the rocket they embrace, then board.

## Encores (Easter eggs)

Parked outside the story for now. Type `encore` on the menu, or tap the title five times, to show them.

- **Stage Fright** (timing): show night. B performs, then A, and later they share the stage in a duet.
- **Workshop** (rhythm): movement class with the other performers.

A new game is one entry in `lib/minigames.dart`: a screen widget that takes `onExit`, usually wrapped in `StageFrame` from `lib/shared/stage_frame.dart`.

## Play locally

```sh
flutter pub get
flutter run -d chrome
```

## Controls

- Left / Right or A / D: run
- Space, W or Up: jump (hold for a higher jump)
- R: restart, M: sound on or off
- On a phone, use the on-screen buttons.

## What is in this prototype

- **Forgiving movement:** ledge assist that turns near-miss jumps into a grab and pull-up, coyote time, jump buffering, and a short stagger instead of damage after a long fall.
- **The chase:** three rockets launch on a timer. The HUD shows the time to the next launch, but not how many rockets are left. Catching any rocket wins; the game ends only when the last one leaves without you.
- **Routes:** a rooftop route leads to the first rocket. If you miss it, the gantry collapses and you continue on the street route, which rejoins at the second pad and funnels toward the final launch pad.
- **Soft hazards:** falling debris (with a ground shadow as a warning), fire vents and lava knock you back and cost time. Nothing kills you.
- **Hidden shortcuts:** a water tower that topples into a bridge, a sealed tunnel under the ridge, and a crane that lowers a girder across the chasm. Each one hints at itself with drifting dust, a flickering light and a faint creak, and fires when you run through it.

## Code layout

- `lib/main.dart`: the page around the game (stage, controls caption, touch buttons).
- `lib/game/starship_game.dart`: the `FlameGame`: input, level layout, physics, hazards, rockets and the camera.
- `lib/game/render.dart`: all drawing (background, world, player, particles, HUD and screens).
- `lib/game/model.dart`: the plain data classes.
- `lib/game/audio.dart`: sound effects through `flame_audio`. The WAV files in `assets/audio` are synthesized.
- `test/widget_test.dart`: simulation tests for movement, staggering, triggers, boarding and losing.

## Deploying

`.github/workflows/pages.yml` builds the web version and publishes it to GitHub Pages on every push to `main`. In the repository settings, under Pages, set the source to **GitHub Actions** once.

Fonts: Bungee and Chakra Petch, both under the SIL Open Font License (see `assets/fonts`).
