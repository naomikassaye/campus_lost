# Accessibility audit - CampusLost

- **Milestone:** 2 — First pass
- **Audit date:** 21 December 2026
- **Auditor:** Naomi Kassaye Tuffa
- **Device:** Android Studio Medium Phone emulator, Android 17 (API 37)
- **Screens audited:** Login, Feed and Report Item
- **Text scaling:** Default and 200% (`font_scale=2.0`)
- **Themes:** Light and dark in automated tests; light theme in manual large-text checks.

**Checks:** Labels, focus order, contrast, touch targets, 200% text scaling and colour as the only indicator of a state.

## Audit findings

| # | Screen | Check | What goes wrong | Who is affected | Severity | Fix | Fixed and checked with TalkBack? |
|---|---|---|---|---|---|---|---|
| 1 | Feed | Labels | The clear-search icon has no descriptive accessibility label. | Screen-reader users | Makes use harder | Added the `Clear search` tooltip. | Fixed; automated semantic-label and activation tests passed in both themes. |
| 2 | Feed | Text scale 200% | Category and status dropdowns overflow horizontally when text is enlarged. | Users requiring larger text | Makes use harder | Dropdowns adapt their widths and item heights at increased text sizes. | Fixed; automated tests and emulator visual inspection passed. |
| 3 | Report Item | Text scale 200% | The category field causes a horizontal layout overflow. | Users requiring larger text | Makes use harder | Expanded dropdown content and adaptive item height and density. | Fixed; automated tests and emulator visual inspection passed. |
| 4 | Feed | Text scale 200% | Item descriptions are truncated by the three-line subtitle limit. | Users requiring larger text | Makes use harder | Removed the subtitle line restriction when large text is enabled. | Fixed; manually verified that the previously truncated description is readable. |
| 5 | Report Item | Colour and selected state | Report-type selection relies mainly on background and border styling, making the selected choice less obvious. | Users with colour vision deficiencies and screen-reader users | Makes use harder | Added a visible checkmark and explicit selected-state semantics. | Fixed in code; accessibility regression tests passed. |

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
| Feed | 12 |
| Report Item | 12 |
| **Total** | **34** |

Run the tests using:

```sh
flutter test test/accessibility/screen_accessibility_test.dart
```

The initial test runs identified missing semantic labels and layout overflows. Following the fixes, all 34 accessibility tests passed.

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

## Follow-up before final submission

- Extend accessibility verification to the remaining application screens.
- Recheck individual spoken labels and selected-state announcements on the final integrated application.
- Repeat manual checks in both themes.
- Repeat accessibility tests after Firebase and local-cache integration.
