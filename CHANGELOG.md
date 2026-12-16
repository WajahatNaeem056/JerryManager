# Changelog
## What's New in v4.9

### Keybox

- Improved automatic Keybox updates with a 6-hour check interval.
- Smarter main Keybox and RKP fallback handling.
- Added automatic recovery if a Keybox update fails.
- Improved revoked and expired Keybox detection.

### PIF

- Updated built-in PIF to v4.10.
- Added live PIF device list fetching with a built-in fallback.
- Updated default PIF profile to Pixel 7 (Canary).
- PIF working status is now displayed in the module description.

### Custom ROM

- Improved Custom ROM hiding and identity cleanup.
- Added cleanup for leftover NikGapps, BitGApps and LiteGApps logs.
- Simplified Custom ROM-related toggles.

### Fixes

- Fixed built-in Tricky Store OSS detection when running JerryManager from its own folder.
- Improved overall reliability of background Keybox management.
  
## What's New in v4.8

### Backend
- Tricky Store OSS is now built into the module and is the default keystore backend.
- If you install TEESimulator, TEESimulator-RS, OhMyKeymint (OMK) or another Tricky Store module, Jerry detects it and uses it instead. The built-in one then stays off.
- On a fresh install, existing keystore modules are removed on reboot, so only the built-in Tricky Store OSS runs.

### Keybox
- Added a new RKP Keybox Catalog page to browse and install available RKP keyboxes.
- Added Generate RKP Keybox If your device supports this feature, you can generate your own private keybox and use it
- Keybox status is now detected in real time.
- Added keybox expiry date with time left, and key types (ECDSA / RSA).
- Google revocation check now covers the full certificate chain, not only the leaf.

### WebUI
- Redesigned homepage and navbar.
- Updated languages and translations (zh, ar, tr).

### Detection
- Improved Root detection and Rom detection  logic 

### Boot & Props
- Missing vbmeta values (avb_version, hash_alg, size) are filled automatically.
- Boot props now run from scripts instead of system.prop, and are applied again after 120 s.

### Fixes
- Force-stopping GMS no longer closes the Magisk app.

## What's New in v4.7

This update brings a redesigned WebUI, backend improvements and several new configuration options. A lot of work has gone into making things easier to manage and improving compatibility between different backends.

### WebUI
- Redesigned the WebUI with a cleaner and more modern interface.
- Added a dedicated page for OhMyKeymint (OMK) configuration.
- Added a separate Custom Keybox page, including active backend information during uploads.
- Improved App Targeting with better search and selection controls.
- Added Turkish language support.

### Backend
- Improved OhMyKeymint and TEESimulator support.
- Added automatic OMK configuration sync, trust configuration and Injector settings.
- Added automatic backend conflict detection and cleanup when multiple keybox backends are installed.
- Improved keystore backend detection and boot-time configuration.

### Keybox
- Added automatic keybox update checks every 12 hours.
- Added real-time keybox status: Valid, Expired or Softbanned.
- Improved custom keybox installation, backup handling and support for more keybox formats.

### Boot & Device Info
- Added manual Security Patch entry.
- Added manual Boot Hash entry for users facing Boot Hash issues.
- Added VBMeta information to the Boot Hash UI.
- Root and ROM status now show their actual detected values.
- Improved root manager detection across supported solutions.

### ROM & Build
- Added ROM Built-in Spoofing with separate GMS and Play Store controls.
- Added Kernel Build Time synchronization with system build properties.

### App Targeting
- Improved Select All, Deselect All and Deselect Unnecessary controls with a cleaner button UI.
- Added custom app blacklist.
- Added custom Security Patch date for app targeting.
- Added automatic removal of uninstalled apps from the target list.

### PIF Settings
- Improved Custom PIF import. Spoof settings (Build, Props, Provider, Signature and Play Store) are now applied automatically, with toggles updating on their own.

### Other
- Updated language files and WebUI assets.
- Various backend fixes and optimizations.
- Fixed various bugs and improved overall stability.

## What's New in v4.6

Added

- Built-in PIF Integration: Integrated Play Integrity Fix directly into JerryManager, with Zygisk required for injection.
- PIF Settings WebUI: Added a dedicated settings page to fetch fingerprints from GitHub or AutoPIF, select random or device-specific fingerprints, manage spoofing options, view "pif.prop", and access the terminal.
- Add Auto Target Immediately toggle: Real-time Auto Target Newly installed apps are automatically added to "target.txt" within seconds using "inotifyd", with a 60-second polling fallback for unsupported devices.
- Smart Target Exclusions: Root managers, LSPosed/EdXposed managers, and detected Xposed modules are automatically excluded from targeting.
- System Notifications: Added native system notifications without requiring a companion app.
- Live Security Patch Detection: Fetches the actual Pixel security bulletin patch level, retries failed requests, caches the result for 20 hours, and falls back to date-based calculation when necessary.
- TEE-attested VBHash: Reads the verified boot hash from the device's hardware-backed attestation and refreshes it after boot, so it always matches the real device.
- Added fingerprint import from local storage.
- Added AERA Recovery support to Auto-Hide Recovery Folders

Improved

- Improved Security Patch, "boot_hash", and package-list handling.
- Boot property modifications now respect the Boot Props toggle.
- Refined spacing across the Actions and Community cards
- Added AERA Recovery support to Auto-Hide Recovery Folders.
- Improved the language selector and Arabic layout.
- Improved file browser handling and language file organization.

Cleanup

- Moved TEESimulator configuration helpers into "lib/teesim.sh" and streamlined "lib/common.sh".
- Moved the Set Fingerprint (PIF) action to the dedicated PIF Settings page.
- Added installation-time cleanup for conflicting modules to reduce compatibility issues.
- Added handling for standalone PIF/Fork modules to prevent duplicate injection.

## What's New in v4.5

Added

- Added Chinese and Arabic language support.
- Added Hide Other Root Solutions toggle to hide leftover files from inactive root solutions. Files are restored when disabled, in Safe Mode, or upon uninstall. Disabled by default.

Improved

- Improved TEESimulator and TEESimulator-RS compatibility and custom keybox handling.
- Improved PIF Status, Recovery, and "boot_hash" detection.
- Optimized Canary property retrieval.
- Improved keybox status and revocation checks.
- Improved boot property restoration and "persist.*" handling.

Fixed

- Fixed incorrect Pixel 6 identification and "Unknown" PIF Status.
- Fixed false keybox update notifications.
- Fixed keybox installation and app targeting issues on TEESimulator without Tricky Store.
- Fixed incorrect keybox status and false revocation results.
- Fixed "persist.*" properties not being restored on uninstall.

Cleanup

- Removed unused TEESimulator code and obsolete keybox handling logic.
- Simplified TEESimulator configuration synchronization.

## What's New in v4.3

### UI
- Reworked the Control section and its toggles for a cleaner layout.
- Redesigned the Set Custom Keybox section.
- Improved the Action UI with a cleaner execution flow.
- Improved overall UI consistency, clarity, and visibility.

### Custom ROM
- Added new Custom ROM options and related toggles.
- Improved and fixed existing Custom ROM controls.

### Keybox
- Added backup folder support for Keybox handling.

### Action
- Improved runtime output and state handling.
- Removed unnecessary Action state files.

## What's New in v4.2

This update is mostly focused on cleaning things up and fixing issues found in the previous release.

Changes

- Fixed a few issues in the module source files
- Cleaned up some old and unnecessary code
- Fixed some configuration and fallback issues
- Improved compatibility with newer Android versions
- Fixed a few bugs that could cause certain features to not work properly
- Made some changes to the module's internal scripts
- General stability and performance improvements

Other

- Small cleanup across the project
- Updated a few files and internal components
- Nothing major in the UI — this release is mainly about fixes

## What's New in v4.1

Added

- OhMyKeymint support for improved Keybox handling.

Improvements

- Improved App Targeting functionality and reliability.
- Improved overall UI consistency and responsiveness.
- Improved stability and compatibility across the app.

Fixes

- Fixed multiple bugs and minor UI issues.
- Fixed various App Targeting-related issues.
- Fixed other minor stability and performance issues.

## What's New in v4.0

### Added
- PIF Status indicator for quick, at-a-glance status monitoring.
- Custom Options for greater flexibility and configuration.

### Changed
- Refined the Black Theme for a cleaner, more consistent appearance.
- General UI consistency and usability improvements.

### Fixed
- Various minor UI and functionality issues.
- Overall stability, performance, and reliability improvements.

## What's New in v3.9

### Added
- Swipe gesture navigation between tabs.

### Changed
- Keybox verification now runs in the background, keeping the UI responsive.
- Improved Dark Mode colors and overall UI consistency.
- Smoother navigation and improved general responsiveness.
- General performance optimizations.

### Fixed
- Tab switching no longer blocked during Keybox verification.
- App Targeting visibility issue in Dark Mode.
- Minor UI issues and general bug fixes.

## What's New in v3.8

### Added
- New toggles for quicker access and better usability.

### Changed
- Redesigned Home UI with a cleaner, more modern layout.
- Improved UI responsiveness and overall user experience.

### Fixed
- Various bug fixes.
- Improved stability and performance.

## What's New in v3.6

### Changed
- Improved the Banking Mode script.
- Improved other configuration options.
- General feature additions and refinements.

## What's New in v3.4

### Added
- Keybox availability checker.
- App Targeting.
- Banking Mode.

## What's New in v3.2

### Added
- New control bar for fixing detection issues.
- Jerry Assistant, an in-app helper.
- Integrity Checker built into the manager.

## What's New in v3.0

### Added
- Online and offline buttons for easier keybox installation.
- Keybox status reporting, now surfacing one of four states:
  1. **Generic** — keybox not issued by Jerry.
  2. **Outdated** — a Jerry keybox is installed, but a newer version is available.
  3. **Revoked** — the installed Jerry keybox has been revoked.
  4. **Up to Date** — the latest Jerry keybox is installed and not revoked.

### Fixed
- Integrity detection issue.
- General bug fixes and stability improvements.

## What's New in v2.6

### Fixed
- Dark Mode rendering issue.
- General bug fixes and stability improvements.

## What's New in v2.5

### Added
- New Theme page.

### Changed
- Improved Strong Integrity handling.
- Better overall performance.

## What's New in v2.0

### Added
- New UI.

### Changed
- Better device compatibility.
- Improved performance.

### Fixed
- General bug fixes.

## What's New in v1.0

- First release.
