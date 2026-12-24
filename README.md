# Color Stroop

**v1.0.0 · Godot 4.7.2 · GDScript · MIT**

Practise inhibition, selective attention and switching between rules. Identify ink colors or read color words in Catalan, Spanish or English.

| Start screen | Exercise |
| --- | --- |
| ![Color Stroop start screen](screenshots/cover.png) | ![Color Stroop exercise](screenshots/exercise.png) |

This exercise is part of a modular cognitive training platform. It runs independently and integrates with [Cognitive Games for Odoo 18](https://github.com/domadordelvent/odoo-cognitive-games). It is not a clinical diagnostic instrument. No claim of clinical efficacy is made.

## From game to dashboard

[![Watch Color Stroop in Odoo 18](screenshots/demo/video.jpg)](https://youtu.be/x8Bm84hVuAU)

[Watch the 90-second demo in Catalan](https://youtu.be/x8Bm84hVuAU) · [Play Color Stroop on itch.io](https://cognitiveworks.itch.io/color-stroop)

Jump to [gameplay](https://youtu.be/x8Bm84hVuAU?t=10), [the saved session](https://youtu.be/x8Bm84hVuAU?t=34) or [the dashboard](https://youtu.be/x8Bm84hVuAU?t=48). The charts combine one automated session with twelve simulated sessions.

YouTube playlists · [CognitiveWorks](https://www.youtube.com/playlist?list=PLc4yaqq65_3g) · [Odoo](https://www.youtube.com/playlist?list=PLzQDHTPYipKF5iB32uhhaXOV7qjtFhtnQ) · [Godot](https://www.youtube.com/playlist?list=PLzQDHTPYipKGFLocjSwXRxe2s8ls8jiAL)

[Full walkthrough in Catalan](https://youtu.be/Ol1i234kZ3U) · 2 min 45 s

Follow a complete session, see how the Stroop interference cost is calculated and review the automatically recorded results in Odoo 18 Community.

## Quick start

Import `project.godot` in Godot 4.7.2 and press **F5**. For a fresh checkout from a terminal, run the following commands in the repository root.

```sh
godot --headless --editor --import
godot --path .
```

## Odoo integration

Open **Cognitive Games → Play** in [18.0.8.0.0](https://github.com/domadordelvent/odoo-cognitive-games/releases/tag/18.0.8.0.0). The bundled Web export queues completed sessions for the signed-in user. **Results** retains the original JSON and **Statistics** supports longitudinal review. Retries reuse the session ID to prevent duplicates.

| Exercise | Saved session |
| --- | --- |
| [![Color Stroop · Exercise](screenshots/demo/play.jpg)](screenshots/demo/play.jpg) | [![Color Stroop · Saved session](screenshots/demo/results.jpg)](screenshots/demo/results.jpg) |
| **Performance dashboard** | **Daily accuracy** |
| [![Color Stroop · Performance dashboard](screenshots/demo/dashboard.jpg)](screenshots/demo/dashboard.jpg) | [![Color Stroop · Daily accuracy](screenshots/demo/accuracy.jpg)](screenshots/demo/accuracy.jpg) |

[Original integration screenshot](screenshots/odoo.png)

Desktop sessions are written to `user://cognitive-results/color_stroop/`. Set `COGNITIVE_RESULTS_DIR` to change the parent directory.

## Rules and scoring

Each session contains 24 trials. **Easy** uses four colors and matching words. **Normal** includes 12 congruent and 12 incongruent trials. **Advanced** uses six colors and alternates ink and word judgments, with an explicit instruction before each stimulus. Each correct response earns 10 points. Finishing early saves a session after at least one answer.

Reaction time starts at stimulus presentation. The overall mean and population standard deviation include errors. Session duration includes instructions and feedback. The JSON separates congruent and incongruent trials. With at least three correct ink responses per condition, the difference between incongruent and congruent mean reaction times equals `stroop_cost_ms - stroop_benefit_ms`. Both values remain null with insufficient observations.

## Development

Edit [the translation table](i18n/messages.csv) and reimport it in Godot. Register additional locales in project.godot and the language selector in main.gd. Install matching Godot web templates before exporting.

```sh
STROOP_TEST_DIR=$(mktemp -d) godot --headless -s tests/check.gd
mkdir -p build
godot --headless --export-release Web build/index.html
```

## License

The game is released under the [MIT License](LICENSE). DejaVu Sans retains its [font license](fonts/LICENSE.txt). See the [Godot license and third-party notices](https://godotengine.org/license/).
