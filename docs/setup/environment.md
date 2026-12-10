# Development environment

## Supported setup on this Windows machine: WSL (Ubuntu)

Flutter on Windows is blocked here by **Smart App Control**, which refuses
to run `dartvm.exe`. Turning Smart App Control off is a one-way change in
Windows 11, so instead the toolchain runs inside WSL Ubuntu, and the project
stays on the Windows drive.

| Tool | Location (WSL) | Version |
|---|---|---|
| Flutter / Dart | `~/flutter` | 3.50.2 / 3.14.2 |
| JDK (Temurin) | `~/sdk/jdk-21` | 21 |
| Android SDK | `~/Android/Sdk` | platform 36, build-tools, platform-tools, NDK 28.2 |

> Use the **Linux** Flutter SDK in WSL. Running the Windows SDK from WSL
> fails with `$'\r': command not found` (CRLF line endings).

### Install / repair (idempotent, no sudo)

```bash
cd /mnt/c/Users/<you>/OneDrive/Desktop/CambodiaTrip-BookingApp/Cambodia-Trip-Booking-App
bash scripts/setup_wsl_android.sh              # JDK + Android SDK
bash scripts/setup_wsl_android.sh --emulator   # + emulator, Android 36 image, AVD "pixel_8" (~2 GB)
source ~/.bashrc
flutter doctor -v
```

### Emulator inside WSL (one-time, needs your password)

The emulator needs hardware acceleration via `/dev/kvm`:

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

## Not installed (not needed for Android)

- Chrome (web target) and clang/CMake/ninja (Linux desktop target): shown
  as ✗ in `flutter doctor`, safe to ignore.
- GitHub CLI: install on Windows with `winget install GitHub.cli`, then
  `gh auth login` (interactive; you sign in yourself).
