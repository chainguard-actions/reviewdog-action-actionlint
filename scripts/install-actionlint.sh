#!/bin/bash

set -euo pipefail
if [ -n "${RUNNER_DEBUG:-}" ] ; then
  set -x
fi

ACTIONLINT_VERSION=1.17.1

if [ "${GITHUB_ACTIONS:-}" = "true" ]; then
  INSTALL_DIR=$(mktemp -d)
  echo "$INSTALL_DIR" >> "$GITHUB_PATH"
else
  INSTALL_DIR=/usr/local/bin/
fi

cd "$INSTALL_DIR"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    # download-actionlint.bash uses unzip, which is not available on recent Windows runner images.
    # Download the archive directly and extract it with the bsdtar bundled with Windows.
    case "$(uname -m)" in
      arm64|aarch64) ARCH=arm64 ;;
      *) ARCH=amd64 ;;
    esac
    curl -sSL "https://github.com/kjanat/actionlint/releases/download/v${ACTIONLINT_VERSION}/actionlint_${ACTIONLINT_VERSION}_windows_${ARCH}.zip" -o actionlint.zip
    "$(cygpath -u "${SYSTEMROOT}")/System32/tar.exe" -xf actionlint.zip actionlint.exe
    rm actionlint.zip
    ;;
  *)
    DOWNLOAD_SCRIPT="$(mktemp)"
    # Script fetched from an immutable commit; download to a file, verify, then run.
    curl -fsSL https://raw.githubusercontent.com/kjanat/actionlint/08bb2c4f0d039744455b87aef1c647fb8b66d37b/scripts/download-actionlint.bash -o "$DOWNLOAD_SCRIPT"
    if [ ! -s "$DOWNLOAD_SCRIPT" ] || ! head -n 1 "$DOWNLOAD_SCRIPT" | grep -q '^#!'; then
      echo "downloaded actionlint install script is invalid" >&2
      rm -f "$DOWNLOAD_SCRIPT"
      exit 1
    fi
    bash "$DOWNLOAD_SCRIPT" "$ACTIONLINT_VERSION"
    rm -f "$DOWNLOAD_SCRIPT"
    ;;
esac
