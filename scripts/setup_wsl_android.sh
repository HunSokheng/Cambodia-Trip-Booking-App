#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# Android toolchain setup for Linux / WSL2 (user space, no sudo required).
#
# Installs, if missing:
#   - Eclipse Temurin JDK 21          -> ~/sdk/jdk-21
#   - Android command-line tools      -> ~/Android/Sdk/cmdline-tools/latest
#   - platform-tools, Android 36 platform, build-tools 36
#   - (with --emulator) emulator + Android 36 system image + "pixel_8" AVD
# Then adds a marked block to ~/.bashrc and points Flutter at the SDK/JDK.
#
# Usage:  bash scripts/setup_wsl_android.sh [--emulator]
# Safe to re-run: every step is skipped when already done.
# Requires Flutter for Linux on PATH (see docs/setup/environment.md).
# -----------------------------------------------------------------------------
set -euo pipefail

WITH_EMULATOR=false
[[ "${1:-}" == "--emulator" ]] && WITH_EMULATOR=true

JDK_DIR="$HOME/sdk/jdk-21"
SDK_DIR="$HOME/Android/Sdk"
API_LEVEL=36
BUILD_TOOLS="36.0.0"
SYSTEM_IMAGE="system-images;android-${API_LEVEL};google_apis;x86_64"
AVD_NAME="pixel_8"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

FLUTTER_BIN="$HOME/flutter/bin/flutter"
if [[ ! -x "$FLUTTER_BIN" ]]; then
  FLUTTER_BIN="$(command -v flutter || true)"
fi
if [[ -z "$FLUTTER_BIN" ]]; then
  echo "Linux Flutter not found. Install it under ~/flutter or add it to PATH."
  exit 1
fi
case "$FLUTTER_BIN" in
  /mnt/*)
    echo "Flutter resolved to a Windows-mounted SDK. Use the Linux SDK in WSL."
    exit 1
    ;;
esac
export PATH="$(dirname "$FLUTTER_BIN"):$PATH"

echo "=== JDK 21 (Eclipse Temurin)"
if [[ ! -x "$JDK_DIR/bin/java" ]]; then
  mkdir -p "$JDK_DIR"
  curl -fsSL -o "$TMP/jdk.tar.gz" \
    "https://api.adoptium.net/v3/binary/latest/21/ga/linux/x64/jdk/hotspot/normal/eclipse"
  tar -xzf "$TMP/jdk.tar.gz" -C "$JDK_DIR" --strip-components=1
fi
"$JDK_DIR/bin/java" -version 2>&1 | head -1

echo "=== Android command-line tools"
if [[ ! -x "$SDK_DIR/cmdline-tools/latest/bin/sdkmanager" ]]; then
  ZIP="$(curl -fsSL https://dl.google.com/android/repository/repository2-3.xml \
    | grep -o 'commandlinetools-linux-[0-9]*_latest.zip' \
    | sort -t- -k3,3n -u | tail -1)"
  curl -fsSL -o "$TMP/clt.zip" "https://dl.google.com/android/repository/$ZIP"
  mkdir -p "$SDK_DIR/cmdline-tools"
  unzip -q "$TMP/clt.zip" -d "$TMP/clt"
  mv "$TMP/clt/cmdline-tools" "$SDK_DIR/cmdline-tools/latest"
fi

export JAVA_HOME="$JDK_DIR"
export ANDROID_HOME="$SDK_DIR"
export PATH="$HOME/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

echo "=== Android SDK licences and packages"
yes | sdkmanager --licenses >/dev/null 2>&1 || true
PACKAGES=("platform-tools" "platforms;android-${API_LEVEL}" "build-tools;${BUILD_TOOLS}")
$WITH_EMULATOR && PACKAGES+=("emulator" "$SYSTEM_IMAGE")
sdkmanager --install "${PACKAGES[@]}" 2>&1 | grep -vE '^\[=*' | tail -3

if $WITH_EMULATOR; then
  echo "=== Emulator AVD: $AVD_NAME"
  if ! avdmanager list avd -c | grep -qx "$AVD_NAME"; then
    echo "no" | avdmanager create avd -n "$AVD_NAME" -k "$SYSTEM_IMAGE" -d pixel_8 --force
  fi
  if [[ ! -w /dev/kvm ]]; then
    echo "!! /dev/kvm is not writable. Run once:  sudo usermod -aG kvm \$USER"
    echo "!! then in Windows PowerShell:          wsl --shutdown"
  fi
fi

echo "=== Shell profile"
MARK="# >>> cambodia-trip android toolchain >>>"
if ! grep -qF "$MARK" "$HOME/.bashrc"; then
  cat >> "$HOME/.bashrc" <<'EOF'

# >>> cambodia-trip android toolchain >>>
export JAVA_HOME="$HOME/sdk/jdk-21"
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$HOME/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
# <<< cambodia-trip android toolchain <<<
EOF
fi

"$FLUTTER_BIN" config --android-sdk "$SDK_DIR" --jdk-dir "$JDK_DIR" >/dev/null
yes | "$FLUTTER_BIN" doctor --android-licenses >/dev/null 2>&1 || true
echo "=== Done. Open a new terminal (or: source ~/.bashrc) and run: flutter doctor"
