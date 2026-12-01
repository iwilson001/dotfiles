#!/usr/bin/env bash
set -euo pipefail

export LC_ALL=C

echo "Official repository packages:"
pacman -Qqen | sort

echo
echo "Foreign packages:"
pacman -Qqem | sort
