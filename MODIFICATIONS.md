# Modifications from upstream tiann/iauth

andauth is a modified version of [tiann/iauth](https://github.com/tiann/iauth), licensed
GPL-3.0-or-later like the original. As the GPL requires, the changes from the upstream
version are:

- **Build targets iOS 18.0 instead of 27.0** (`build.sh`, `build_deps.sh`). Upstream pins the
  deployment target to the SDK major version (27.0 on current Xcode), so its binaries will not
  load on iOS 18.7.2. andauth sets a fixed `IOS_MIN_VER=18.0` so the same binaries load on
  iOS 18.7.2 (iPhone XR) and iOS 27.2.1 to 27.3 (iPhone 18 Pro) in Androi, as well as iDroid's
  iOS 27.2.1. A lower deployment target still runs on newer iOS. The Objective-C hooks look up
  classes and selectors at run time, so a hook whose iOS 27 class is absent on 18.7.2 is simply
  not installed.
- **iOSStore charconv patch** (`patches/iosstore-charconv-ios18.patch`): upstream iOSStore parses and
  formats doubles with `std::from_chars`/`std::to_chars`, which this SDK's libc++ marks as introduced
  in iOS 26; at the iOS 18.0 target that fails to compile (and the symbols are absent on iOS 18
  anyway). The patch uses `strtod`/`snprintf` instead, which are in libSystem on every iOS.
- **CI: `.github/workflows/ios.yml`** dumps the Objective-C class/method layout of the hooked
  programs and frameworks for both iOS 18.7.2 and 27.3 (artifacts `classes-*`), to check each
  hook against the classes that version actually ships. Nothing of Apple's is committed.
- **Download site / APT repo publishes to this repo's own GitHub Pages** (`sileo-repo.yml`), not to
  upstream's `iauth.cc`. `actions/configure-pages` sets the URL automatically (e.g.
  `https://ranpray.github.io/andauth/`). The `site/` text and depiction still carry upstream's
  wording and are a follow-up to rebrand.

Upstream copyright, `LICENSE`, and third-party credits are kept unchanged.
