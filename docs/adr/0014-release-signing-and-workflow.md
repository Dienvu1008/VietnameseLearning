# ADR-0014: Release signing, shrinking and workflow

Status: Accepted

## Context

The app must be releasable later without committing secrets, and nothing may be published by automation. The first Android release builds were debug-signed and not shrunk.

## Decision

- Release signing reads `android/key.properties`, which is git-ignored. With no file, the release build is debug-signed and prints a warning, so contributors and CI can still build. A tagged release in CI fails if the signing secrets are missing.
- R8 minification and resource shrinking are on for release builds. The Gradle heap is 3 GB because 8 GB crashed the daemon on a 16 GB machine; R8 does not need more for this app.
- `release.yml` runs on `v*` tags and manual dispatch. Manual dispatch is a dry run by default. A tag creates a draft GitHub release only. Uploading to Google Play or the Microsoft Store stays a manual step by the owner.
- The tag must equal `v` plus the `pubspec.yaml` version, checked by `tools/check_release_version.dart`.
- MSIX packaging is deferred until a Partner Center identity exists (docs/RELEASE_ENGINEERING.md).

## Consequences

- Debug-signed builds look like release builds. The artifact name in dry runs says `DRYRUN-debug-signed`, and docs say such builds cannot be uploaded.
- R8 can remove classes that plugins load by reflection. The launch check on one emulator found no crash. Microphone, TTS and audio playback in the minified build still need a device check.