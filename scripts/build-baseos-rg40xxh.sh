#!/bin/sh
# Reproducible BaseOS stable baseline build for Anbernic RG40XX H.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UPSTREAM="$ROOT/upstream/BaseOS"
EXPECTED_COMMIT="7034be106eb32eee4979056f6bfa5fe63c10f75d"
EXPECTED_VERSION="1.7.2"
TARGET="rg40xxh"

[ -e "$UPSTREAM/.git" ] || {
  echo "BaseOS submodule is missing. Run: git submodule update --init --recursive" >&2
  exit 1
}

actual_commit="$(git -C "$UPSTREAM" rev-parse HEAD)"
actual_version="$(tr -d ' \n' < "$UPSTREAM/VERSION")"

[ "$actual_commit" = "$EXPECTED_COMMIT" ] || {
  echo "Unexpected BaseOS commit: $actual_commit" >&2
  echo "Expected: $EXPECTED_COMMIT" >&2
  exit 1
}
[ "$actual_version" = "$EXPECTED_VERSION" ] || {
  echo "Unexpected BaseOS version: $actual_version" >&2
  echo "Expected: $EXPECTED_VERSION" >&2
  exit 1
}

command -v docker >/dev/null 2>&1 || { echo "Docker is required" >&2; exit 1; }
docker info >/dev/null

cd "$UPSTREAM"
echo "==> BaseOS $EXPECTED_VERSION / $EXPECTED_COMMIT / $TARGET"
echo "==> Restore checksum-verified prepared vendor inputs"
# Prepared-input and emulation suites cover every BaseOS device profile.
# Restore the full checksum-verified cache; only RG40XX H is built below.
make fetch

echo "==> Unit and policy tests"
make test
echo "==> Regression and Docker integration tests"
make test-docker
echo "==> Prepared-input tests"
make test-prepared
echo "==> Bootloader emulation tests"
make test-emulation

echo "==> Build the RG40XX H image with one worker"
JOBS=1 make build TARGET="$TARGET"

echo "==> QEMU boot and update round-trip tests"
make test-image TARGET="$TARGET"

IMAGE="work/$TARGET/baseos-$TARGET-$EXPECTED_VERSION.img.zip"
UPDATE="work/$TARGET/baseos-$TARGET-$EXPECTED_VERSION.bosupd"
[ -s "$IMAGE" ] || { echo "Missing image artifact: $IMAGE" >&2; exit 1; }
[ -s "$UPDATE" ] || { echo "Missing update artifact: $UPDATE" >&2; exit 1; }

(
  cd "work/$TARGET"
  sha256sum "$(basename "$IMAGE")" "$(basename "$UPDATE")" > SHA256SUMS
)

echo "==> Baseline build and automated tests passed"
cat "work/$TARGET/SHA256SUMS"
