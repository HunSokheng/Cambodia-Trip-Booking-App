# Development environment

## Current machine (validated 2026-12-10)

Use the WSL2 toolchain for Android and Linux desktop development. Windows
Flutter is available for Chrome; Windows desktop builds need the missing Visual
Studio C++ components. Its Android SDK and JDK are not configured. Do not
switch Windows and WSL Flutter commands back and forth in the same checkout:
both write to `.dart_tool/`, `build/` and the lockfile.

| Environment | Installed toolchain and status |
|---|---|
| Windows 11 | Flutter 3.44.8 / Dart 3.12.2; Chrome, Edge and Windows devices found. Android SDK and Java are not configured. Visual Studio is installed but lacks the C++ desktop workload components. |
| WSL2 Ubuntu 24.04 | Flutter 3.50.2 / Dart 3.14.2 at `~/flutter`; JDK Temurin 21 at `~/sdk/jdk-21`; Android SDK 36 at `~/Android/Sdk`. Android and Linux toolchains pass `flutter doctor`. |
| WSL devices | Linux desktop found. No Android AVD is currently registered; Chrome is not installed inside WSL. `/dev/kvm` is not writable by the current user. |

The interactive Ubuntu shell already puts `~/flutter/bin` first on `PATH`.
Check with `type -a flutter`; the first result should be
`/home/ubuntu/flutter/bin/flutter`, not a path under `/mnt/c`. Non-interactive
WSL commands do not always source `.bashrc`, so run setup and daily commands
from the Ubuntu terminal.

At the audit, WSL had 7.6 GiB RAM and the Windows C: drive had about 48 GB free.
The optional Android emulator and system image require about 2 GB more storage.

### Install / repair (idempotent, no sudo)

```bash
cd /mnt/c/Users/<you>/OneDrive/Desktop/CambodiaTrip-BookingApp/Cambodia-Trip-Booking-App
bash scripts/setup_wsl_android.sh              # JDK + Android SDK
bash scripts/setup_wsl_android.sh --emulator   # + emulator, Android 36 image, AVD "pixel_8" (~2 GB)
source ~/.bashrc
flutter doctor -v
```

### Emulator inside WSL (one-time, needs your password)

No AVD is currently installed. Install the emulator and create the `pixel_8`
AVD with:

```bash
bash scripts/setup_wsl_android.sh --emulator
```

Hardware acceleration requires `/dev/kvm`:

```bash
sudo usermod -aG kvm $USER
```

Then, from Windows PowerShell: `wsl --shutdown`, and reopen Ubuntu.
Start it with `flutter emulators --launch pixel_8`. The window appears
through WSLg.

### Physical Android phone

USB devices are not visible to WSL by default. Either use
[usbipd-win](https://github.com/dorssel/usbipd-win) to attach the phone, or
use wireless debugging (`adb pair` / `adb connect <phone-ip>:<port>`).

## Daily commands

```bash
flutter pub get
bash scripts/verify.sh            # gen-l10n, format, analyze, test
bash scripts/verify.sh --build    # + debug APK
flutter run --dart-define-from-file=env/dev.json
```

Performance tip: builds are faster if the project is cloned inside the WSL
filesystem (`~/src/...`) instead of `/mnt/c`.

## iOS

Building, signing and running iOS apps **requires macOS with Xcode** (and an
Apple Developer account to install on devices or publish). It cannot be
done on Windows or WSL. The `ios/` project is included and kept up to date.
On a Mac: `flutter build ios --simulator` or open `ios/Runner.xcworkspace`.
CI can also build iOS on a `macos-latest` GitHub Actions runner.

## Other platform notes

- WSL cannot automatically discover Windows Chrome. Use Windows Flutter from
  PowerShell for the Chrome target, or install a Linux browser in WSL.
- If Linux desktop builds try to install to `/usr/local`, the cached CMake
  install prefix is stale. Run `flutter clean` and then `flutter run -d linux`;
  do not use `sudo flutter run`.
- GitHub CLI: install on Windows with `winget install GitHub.cli`, then
  `gh auth login` (interactive; you sign in yourself).
