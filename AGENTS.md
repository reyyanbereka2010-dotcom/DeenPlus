# Deen+ - offline iOS Islamic prayer app
Swift 5.0 + SwiftUI + Xcode project

<directory>
Deen+/ - main iOS application sources and assets
DeenWidget/ - home-screen widget sources
Deen+Tests/ - offline XCTest unit test suite
Deen+.xcodeproj/ - Xcode project and shared schemes
.paradev/ - Paradev workspace lifecycle configuration
.github/ - CI workflows, release configuration, and release notes template
</directory>
<config>
.gitignore - ignores Xcode, archive/IPA outputs, and local build artifacts
README.md - project overview, requirements, build, release, and privacy guidance
CONTRIBUTING.md - development, validation, and pull request guidance
install.sh - explicitly builds and installs the app on a named device
</config>
Laws: keep workspace setup local, repeatable, and free of device actions.

[PROTOCOL]: Update this header on change, then check AGENTS.md
