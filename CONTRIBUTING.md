# Contributing to Deen+

Thank you for helping improve Deen+. Keep changes focused, test them on the smallest practical target, and explain user-visible behavior in the pull request.

## Before you start

1. Read the project [README](README.md).
2. Check open issues and pull requests before starting duplicate work.
3. For a larger change, open an issue first so the design can be discussed.

## Development setup

```bash
git clone https://github.com/reyyanbereka2010-dotcom/DeenPlus.git
cd DeenPlus
xcodebuild -project "Deen+.xcodeproj" -scheme "Deen+" -resolvePackageDependencies
open "Deen+.xcodeproj"
```

Use the `Deen+` scheme for the application and `DeenWidget` for the widget extension. Do not commit `DerivedData`, Xcode user state, signing credentials, provisioning profiles, or local device configuration.

## Code changes

- Keep SwiftUI views focused on presentation and place reusable state or services in the existing managers and models.
- Preserve offline behavior unless a change explicitly documents a new network dependency.
- Request permissions only when the related feature requires them.
- Keep user-facing text clear and consistent with the existing app vocabulary.
- Do not add credentials, private URLs, or personal device identifiers to source files.

## Validation

Before opening a pull request:

1. Build the affected scheme in Xcode (`Deen+` or `DeenWidget`).
2. Run the unit tests (`Cmd + U` in Xcode or `xcodebuild test` with the `Deen+` scheme).
3. Run the relevant flow in a simulator or on a test device.
4. Test notification, location, compass, audio, widget, or Live Activity changes on hardware when possible.
5. Review the diff for generated files, signing artifacts, and unrelated changes.

Include the scheme, device or simulator, OS version, and validation steps in the pull request description.

## Pull requests

Keep one logical change per pull request. Include:

- A short summary of the change.
- The reason for the change.
- Validation performed.
- Screenshots or a short recording for UI changes.
- Known limitations or follow-up work.

Be respectful and specific in reviews. Report security or privacy issues privately to the repository maintainers instead of opening a public issue.
