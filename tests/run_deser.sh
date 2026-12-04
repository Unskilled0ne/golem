#!/usr/bin/env bash
# Run the golem deserialization proof inside a pinned Python image (stdlib only:
# pickle demonstrates the RCE, json + hmac provide the safe paths).
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
docker run --rm -v "$PWD":/w -w /w python:3.12-slim python3 -I tests/test_golem.py
