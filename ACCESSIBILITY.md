# Accessibility audit - CampusLost

- **Milestone:** 2 — First pass
- **Audit date:** 21 December 2026
- **Auditor:** Naomi Kassaye Tuffa
- **Device:** Android Studio Medium Phone emulator, Android 17 (API 37)
- **Screens audited:** Login, Feed and Report Item
- **Text scaling:** Default and 200% (`font_scale=2.0`)
- **Themes:** Light and dark in automated tests; light theme in manual large-text checks.

**Checks:** Labels, focus order, contrast, touch targets, 200% text scaling and colour as the only indicator of a state.

| # | Screen | Check | What goes wrong | Who is affected | Severity | Fix | Fixed and checked with TalkBack? |
|---|---|---|---|---|---|---|---|
| 1 | Feed | Labels | The clear-search icon lacked a descriptive accessibility label. | Screen-reader users | Makes use harder | Added the `Clear search` tooltip. | Fixed; semantic-label and activation tests passed in both themes. Not yet individually rechecked with TalkBack. |
| 2 | Feed | Text scale 200% | Category and status dropdowns overflowed horizontally at enlarged text sizes. | Users requiring larger text | Makes use harder | Added adaptive dropdown widths and heights. | Fixed; automated tests and emulator visual checks passed. Not yet individually rechecked with TalkBack. |
| 3 | Report Item | Text scale 200% | The category field caused a horizontal layout overflow. | Users requiring larger text | Makes use harder | Expanded dropdown content and adapted item height and density. | Fixed; automated interaction tests and emulator visual checks passed. Not yet individually rechecked with TalkBack. |
| 4 | Feed | Enlarged text | Item descriptions were truncated by the three-line subtitle limit. | Users requiring larger text | Makes use harder | Removed the subtitle line restriction at enlarged text sizes while retaining compact default-size previews. | Fixed; visually verified at 200%; automated tests confirm no paragraph truncation at 125%, 150% and 200% in both themes. Not yet individually rechecked with TalkBack. |
| 5 | Report Item | Colour and selected state | Report-type selection relied mainly on background and border styling. | Users with colour vision deficiencies and screen-reader users | Makes use harder | Added a visible checkmark and explicit selected-state semantics. | Fixed; direct regression tests verify Lost-to-Found and Found-to-Lost selection, rendered semantics and checkmark visibility in both themes. Not yet individually rechecked with TalkBack. |

### Severity definitions

- **Blocks use:** The user cannot finish the task.
- **Makes use harder:** The user can finish, with effort or a guess.
- **Minor:** The user notices the issue, but it does not slow them down.

## Automated accessibility tests

The accessibility tests are located at:

`test/accessibility/screen_accessibility_test.dart`

The following Flutter accessibility guidelines are checked:

- Android tap target sizes.
- iOS tap target sizes.
- Semantic labels on tappable controls.
- Text contrast.

Additional tests cover active search controls, found-item form controls and 200% text scaling.

| Screen | Tests passed |
|---|---:|
| Login | 10 |
| Feed | 18 |
| Report Item | 14 |
| **Total** | **42** |

Run the tests using:

```sh
flutter test test/accessibility/screen_accessibility_test.dart
```

The initial test runs identified missing semantic labels and layout overflows. Following the fixes, all 42 accessibility tests passed.

The revised tests additionally verify rendered report-type selection semantics and checkmark visibility, untruncated Feed descriptions at 125%, 150% and 200% text scaling, and interaction with login, search, filtering and reporting controls at 200% text scaling.

## Manual accessibility checks

TalkBack was enabled on the Android emulator and spoken interaction was exercised. Password entry was confirmed to work. No application defect preventing password entry was established.

The emulator's font scaling was independently confirmed using:

```sh
adb shell settings get system font_scale
```

Result: `2.0`.

| Screen | Manual large-text observations |
|---|---|
| Login | Input fields, labels, sign-in button and registration link remained visible. |
| Feed | Filters used the available width, and item descriptions became fully readable after the subtitle fix. |
| Report Item | Report-type options, information fields, image action, handover field and submit button remained accessible through scrolling. |

## Problems the automated tests reported

- Missing semantic label on the Feed clear-search button.
- Horizontal overflow in Feed dropdowns at 200% text scaling.
- Horizontal overflow in the Report Item form at 200% text scaling.

## Problems only TalkBack or the large font showed

- Three-line subtitle truncation concealed item-description information at enlarged text sizes.
- Report-type selection needed a clearer visual indicator independent of colour.

## Other accessibility checks

- Touch targets: No failures were found in the automated Android
  and iOS tap-target checks for the three audited screens.
- Focus order: TalkBack navigation was exercised on the emulator.
  No confirmed focus-order defect was identified; a complete
  per-screen focus-order recheck remains pending.

## Follow-up before final submission

- Extend accessibility verification to the remaining application screens.
- Recheck individual spoken labels and selected-state announcements on the final integrated application.
- Repeat manual checks in both themes.
- Repeat accessibility tests after Firebase and local-cache integration.

**Peer-review revision:** 22 December 2026.
