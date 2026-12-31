# Quality reviews (Phase 06)

## Accessibility

Automated checks (`test/features/accessibility_test.dart`):

- Android tap-target size (48 dp), labelled tap targets and text contrast on mode selection, the lesson map, a choice exercise and the animation controls.
- 1.5x and 2x system font scale on the lesson map, the learn steps and six exercise types: no overflow.
- Screen-reader semantics: cards expose a tap action, feedback is a live region, pictures have Vietnamese descriptions ("Hình con cá"), progress dots are labelled "Bước n trên m".

Defects these checks found and that were fixed:

- Mode and lesson cards could not be activated through a screen reader, because `excludeSemantics` removed their tap action.
- Animation step dots were 30 dp wide and had no label.
- Button rows overflowed at large font sizes.
- A picture label used the developer-facing English `meaning` field.
- An exercise reused its previous state when a different exercise replaced it in the same slot.

Not done (open): a manual TalkBack and Windows Narrator pass, keyboard-only traversal of every screen on Windows, colour-blind simulation, switch access. Space, arrow keys and R control the animation; tab order elsewhere is Flutter's default.

## UI consistency

- One theme (`lib/ui/theme.dart`), one string table (`lib/ui/strings.dart`), shared tiles and feedback banner (`lib/ui/widgets.dart`).
- Wrong answers use amber, never red. There are no timers, scores, streaks or loss states.
- Primary actions are 64 dp high. Answer tiles are at least 88 dp.
- Layout classes: compact (< 600 dp), medium, expanded. Content is capped at 960 dp wide on desktop.
- Known inconsistencies: the feedback banner sits below the answer area and scrolls out of view on small phones; Windows uses text buttons in the app bar where phones use icons.

## Performance

Measured on the development PC (Windows 11):

| Measure | Result |
|---|---|
| Release folder size (Windows) | 32 MB |
| Release APK (all ABIs, debug-signed) | 58.8 MB |
| Working set after start | about 150 MB |
| Time until the window appears (warm) | 3.4 to 3.6 s; 8.6 s on the first run after a build |
| Frame times while the spelling animation runs (debug build, integration test) | build avg 9.9 ms, p90 16.4 ms; raster avg 1.3 ms, p90 1.1 ms |

The frame numbers come from a debug build, so they only guard against regressions (the test fails above 50 ms at p90). Nothing was measured on an Android device. Start-up was not profiled; the pack and the database are opened before the first frame, which is the first thing to optimise if start-up matters.

## Offline behaviour

The app contains no network code (tested). Content, audio assets, database and recordings are all local. The computer-voice fallback uses the device's installed voices. When no Vietnamese voice exists, the lesson continues with text only (tested with a fake TTS that reports the language as unavailable).
