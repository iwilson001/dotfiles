#!/usr/bin/env bash
# prevent silent failures
set -euo pipefail

# consistent sorting for `comm`
export LC_ALL=C

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

MANIFESTS=(
  "$DIR/system.txt"
  "$DIR/programs.txt"
)

read_packages() {
  sed -E '
    s/#.*$//;
    s/^[[:space:]]+//;
    s/[[:space:]]+$//;
    /^$/d
  ' "${MANIFESTS[@]}" | sort -u
}

# Read declared packages.
declared="$(read_packages)"

if [[ -z "$declared" ]]; then
  echo "No packages declared." >&2
  exit 1
fi

# Read explicitly installed packages.
installed="$(pacman -Qqe | sort -u)"

# Identify installed packages missing from the manifests.
undeclared="$(comm -23 \
  <(printf '%s\n' "$installed") \
  <(printf '%s\n' "$declared"))"

# Abort if any undeclared packages exist.
if [[ -n "$undeclared" ]]; then
  echo "Undeclared packages found:"
  echo
  printf '%s\n' "$undeclared"
  echo
  echo "Add these packages to a manifest or remove them."
  exit 1
fi

# Install declared packages and update the system.
mapfile -t packages <<< "$declared"

echo "Package audit passed."
echo "Installing packages and updating system..."
echo

sudo pacman -Syu --needed "${packages[@]}"
