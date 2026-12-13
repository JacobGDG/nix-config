#!/usr/bin/env sh
# Threat model 8.1: block identifying values (domain, IPs, ...) from this public repo.
# Patterns live in a gitignored file because the list itself is identifying.
patterns=".pre-commit/identifiers"

if [ ! -s "$patterns" ]; then
  echo "warning: $patterns not found, identifier check skipped"
  exit 0
fi

! grep -v '^[[:space:]]*$' "$patterns" | grep -HnIFf - -- "$@"
