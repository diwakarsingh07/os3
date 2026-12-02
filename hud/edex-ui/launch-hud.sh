#!/usr/bin/env bash
cd ~/edex-ui || exit 1
exec npx electron . \
  --enable-features=UseOzonePlatform \
  --ozone-platform=wayland \
  --disable-gpu-sandbox
