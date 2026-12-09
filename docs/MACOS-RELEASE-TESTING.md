# macOS release validation — v0.7.3 / build 19

Last updated: 2026-11-18. Distribution status: **Developer ID signed, Apple notarized and stapled; user reports successful operation on multiple machines. Offline clean-machine testing skipped by user decision**.

## Automated checks

| Check | Result |
| --- | --- |
| Portable regression and release-pipeline checks | PASS: 32 tests |
| Native CPU sampling, settings, controls and wallpaper fixtures | PASS |
| Native view and shared-world tests | PASS: all three modes, per-display crops, explicit overview, scaled host views and T-layout remote-coordinate cases |
| Modern adaptive simulation | PASS: synthetic 128-CPU E/P/S/unknown topology, grids and per-CPU scheduling |
| Address/undefined-behavior sanitizer stress | PASS: 36,300 desktop-domain passes; 160,000 historical 4.2 passes and 20,000 session intervals; 19,200 enhanced-coordinate/domain passes |
| Build and ad-hoc bundle signatures | PASS |
| Development DMG | PASS: HFS+ creation and checksum verification; earlier packaging rehearsal also verified a read-only mount and all 11 payload file hashes |

Run `./tools/run-macos-tests.sh` for current results. Release preparation retains its own `checks.log` and artifact checksum in `build/releases/`. These artifacts and logs are not committed.

## Signed release candidate — 2026-11-18

- Source: `277d0e7b5a3ca9112044f34f7a1f4039baf53a6b`, clean checkout at preparation.
- Artifact: `NetWareSnake-0.7.3-build19-arm64.dmg` (Apple Silicon, macOS 13+).
- Final SHA-256 after stapling: `c65439e97d37a5045c1ed0deb92e9c085ac8019461e5df320d5acc3a4433d32d`.
- Full automated suite repeated successfully during signed preparation.
- Both bundles signed with Developer ID Application, secure timestamps and hardened runtime; signature verification passed.
- Bundles submission `ea8ddd0f-268c-4cc7-b4a5-0cda1854a5e7`: Accepted, no issues. Preview ticket stapled and validated.
- DMG submission `6b2700c5-16c9-4b72-be20-ccf0e7be8f13`: Accepted, no issues. DMG ticket stapled and validated; signature verification passed.
- Local Gatekeeper DMG assessment: accepted, `source=Notarized Developer ID`.
- Apple logs hash the submitted DMG before stapling; the final checksum above covers the stapled distribution file.
- `.saver` is covered by Apple's acceptance and the stapled DMG; direct saver stapling is unsupported. Clean-account/offline saver activation remains untested and was explicitly skipped by the user.
- Bundled README/changelog describe the earlier development status; `RELEASE-STATUS.txt` identifies the signed candidate. This record documents the completed Apple stages without altering the accepted payload.
- Artifacts and service logs remain local under `build/releases/20261118T142714.579714Z/`. The v0.7.3 GitHub release uses this exact finalized artifact and checksum.

## User-reported field results

| Check | Result |
| --- | --- |
| New installation, upgrade and removal | PASS, reported 2026-11-17 during development packaging tests |
| Two displays, side by side | PASS, including snakes crossing the screen boundary |
| Three displays, side by side | PASS, initially reported with build 16 |
| Three displays, T arrangement | PASS with build 19 after reloading the cached host |
| Signed/notarized build on multiple machines | PASS, user reports no issues with installation/activation and expected behavior |

These are user-reported visual/functional results. Exact Mac model, macOS version, animation mode, fresh-account conditions and preference-retention details were not recorded for every test. They do not establish all-layout compatibility or notarized distribution acceptance.

### T-layout resolution

Builds 16–18 showed whole-scene duplication or lower-display mirroring. The actual build-18 host log showed missing upper screen IDs and negative-Y remote rectangles, which selected the lower screen as fallback. Build 19 added exact matching in both desktop coordinate systems.

The first post-update report contained build-19 fixture logs but only build-18 actual-host logs. After replacing the saver and restarting `legacyScreenSaver`, the user confirmed the T layout looked exactly as expected. For update investigations, verify the build tag from the actual host, not just the Options footer or fixture logs.

The captured host served all three displays in one process. Sharing remains process-local; separate host processes do not synchronize.

## Pending public-distribution checks

- Gatekeeper acceptance of a browser-downloaded, quarantined final release.
- Fresh-account/offline installation and launch without cached tickets: **SKIPPED**, explicitly accepted by the user for this release; no clean machine available.
- Rollback, sleep/wake and other display/host configurations beyond those reported above.

Use [the release procedure](MACOS-RELEASE.md) for the complete checklist. Record exact artifact SHA-256, version/build, Mac model, macOS version, layout, date and outcome for new field tests. Do not include account details or credentials.

## v0.7.5 / build 21 — Active VGA bounds candidate

Prepared on a macOS-only branch based on public main, without Windows source or
history. The tester reproduced the internal scanline margins on macOS. Historical
4:3 now uses 112x42, 80x30 and 64x24 grids, filling the largest 4:3 viewport while
preserving 1:2 character proportions. This extends the recovered 80x25 geometry;
historical golden checks and movement code remain unchanged. Modern, Widescreen
and Unified Desktop geometry are unchanged.

- PASS: 34 portable regression/release checks, including active VGA bounds on wide,
  ultrawide, 4:3, portrait and preview-sized surfaces.
- PASS: native CPU reader, settings, wallpaper, configuration and actual view tests,
  including enhanced 80x30 origin and existing T-layout/shared-world coverage.
- PASS: domain, 4.2 and enhanced-coordinate sanitizer stress; both bundle signatures.
- Physical upgrade/activation and per-size bounds confirmation remain pending.
- Signing and notarization status is recorded alongside the generated artifact.

### Build 21 artifact verification

- Developer ID signed with hardened runtime and secure timestamps.
- Signed bundles and final DMG both accepted by Apple notarization.
- Preview ticket stapled/validated; final DMG ticket stapled/validated.
- Final DMG Gatekeeper assessment: accepted, Notarized Developer ID.
- Source commit: `5e7c984303b5094b450dab82f82d5a0596d65fe0` (macOS-only branch).
- Artifact: `NetWareSnake-0.7.5-build21-arm64.dmg`.
- SHA-256: `870b36abbed3100e2079e6afff1b4fcc4839f96f1e27e5d576d380ee84784d6e`.
- Local candidate only; public v0.7.4 download remains unchanged. User upgrade and
  actual screen saver bounds verification remain pending; no offline-clean-machine
  result is claimed.

## v0.7.6 / build 22 — Full Screen candidate

Built from the macOS-only branch, with no Windows source/history. Widescreen is
renamed Full Screen (stored index unchanged). Historical Full Screen geometry
covers both axes with 1:2 characters and crops at most half a cell per edge.
Portrait layouts add rows instead of enforcing an 80-column minimum that causes
large top/bottom bands. Modern's existing display-union renderer and 4:3/Unified
geometry retain their previous behavior.

PASS: 35 portable tests, native CPU/settings/configuration/wallpaper/view tests,
sanitizer stress, bundle build and signatures. New geometry tests cover both-axis
coverage, cell aspect and bounded clipping at all sizes on wide, 4:3 and portrait
surfaces. Physical Full Screen and final distribution checks remain pending.

### Build 22 artifact verification

Developer ID signed with hardened runtime and secure timestamps. Apple accepted
both the signed bundles and final DMG. Preview and DMG tickets were stapled and
validated; final Gatekeeper assessment was accepted as Notarized Developer ID.

- Source: `ed1c4eda15c6df07ec94fc5b067ccaa2788e89cd` (macOS-only history).
- Artifact: `NetWareSnake-0.7.6-build22-arm64.dmg`.
- SHA-256: `72f9c3bb434f7fa375760b0ed54c978622298ca2d6097b39533c640749da1b3a`.
- Candidate remains local; public download unchanged. Physical Full Screen and
  upgrade/activation checks remain pending; no new offline-clean-machine result.

## v0.7.7 / build 23 — Modern CPU details candidate

Modern Options uses the animation's shared topology detector to show host and
animated counts, reported class totals and adaptive sizes. CPU Details lists each
animated logical processor, reported class, size and palette color. Missing or
unsupported metadata remains Unclassified with Medium sizing. Full host counts
remain visible above the 128-snake limit; class totals describe the animated subset.

Native fixtures cover synthetic E/P/S/unknown CPUs, immutable snapshots, zero-count
fallback, hosts above 128 CPUs, all 32 palette offsets, and opening/closing the
details without changing saved preferences. The build host reports 10 logical
processors: 4 Efficiency and 6 Performance. The native bitmap preview returned no
RGB content, so screenshot inspection is not claimed.

Field checks pending: Modern summary and CPU Details layout, scrolling, Done and
Cancel in both the preview application and installed screen saver Options; palette
changes; retained settings; upgrade/activation with the build 23 footer.

### Build 23 preparation status

- Source: `f4c230cc25bc917f5a93f4b87cd96bc00886a03c` (clean macOS-only history).
- PASS: 35 portable tests, native CPU/settings/wallpaper/topology/configuration/
  Modern/view fixtures, sanitizer stress and bundle signature checks.
- Saver and preview Developer ID signed with hardened runtime and timestamps.
- On November 30, 2026, after restoration of the local Keychain profile, Apple
  accepted both the signed bundles and final DMG. The preview and DMG tickets
  were stapled and validated. Final DMG signature verification passed; Gatekeeper
  accepted it as Notarized Developer ID.
- Artifact: `NetWareSnake-0.7.7-build23-arm64.dmg`.
- SHA-256: `dc09c10393a0d5a6776a9eeff50877cdbf901ab6d0809a243997b23f7da43483`.
- Signed bundles retained locally in
  `build/releases/20261126T050253.281761Z/signed-bundles.zip`.
- The final DMG is in the same directory. Physical installation and CPU Details
  UI checks remain pending; no clean-machine offline result is claimed.
- Published on November 30, 2026 as [v0.7.7](https://github.com/sclements1/netware-snake/releases/tag/v0.7.7), with the finalized DMG and matching checksum. Windows artifacts remain private and unchanged.

## PR #1 — diskutil packaging validation (December 9, 2026)

Tested contributor `zebe`'s exact change at
`5b4af8a140f30b5c42545f9617adf806746131bf`, merged locally with the current
macOS main, on Apple Silicon macOS 27.2.1. Repackaged the existing signed build
23 payload into a separate test image; no application code was rebuilt or
installed and the published v0.7.7 asset was not replaced.

- PASS: exact `diskutil image create from ... --volname ...` invocation, image
  checksum verification and Developer ID signing.
- PASS: image mounted read-only as APFS; every packaged file matched the signed
  payload hash. Extracted saver and preview signatures and version/build matched.
- PASS: Apple accepted the test DMG, its ticket stapled and validated, and local
  Gatekeeper assessment accepted it as Notarized Developer ID.
- Test DMG SHA-256:
  `598e335502288b270dec5254883e2286dd193cbb0570c4f1a208a4f3178c0671`.
- PASS: all 37 portable tests, including the release-state safeguards, image
  creation failure handling and selection of the packaging command for simulated
  macOS 13, 14 and 27 hosts.

A follow-up retains `hdiutil create` on macOS 13 and uses the contributor's
command on macOS 14+. This preserves the documented build-host minimum.
`hdiutil verify` remains for image checksum validation on both paths; it is not
one of the operations listed with a replacement in the host's deprecation table.
Actual creation on macOS 13/14 and mounting on older recipient Macs were not
tested on those OS versions. Fresh installation, UI behavior and offline clean-Mac
operation are not established by this packaging test. The local test image is
not a new public release. Windows source and artifacts are unchanged.
