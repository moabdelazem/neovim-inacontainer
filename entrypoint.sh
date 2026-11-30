#!/bin/sh
# A directory mounted on /nvi hides the baked files, so fill it from /opt/nvi.
# config goes last, so an interrupted copy is retried on the next start.
set -e
if [ ! -e /nvi/config/nvim/init.lua ]; then
  mkdir -p /nvi/config
  cp -a /opt/nvi/data /nvi/
  rm -rf /nvi/config/nvim.tmp
  cp -a /opt/nvi/config/nvim /nvi/config/nvim.tmp
  # an existing config without init.lua is kept aside, never deleted
  if [ -e /nvi/config/nvim ]; then
    mv /nvi/config/nvim "/nvi/config/nvim.bak.$(date +%s)"
  fi
  mv /nvi/config/nvim.tmp /nvi/config/nvim
fi
exec "$@"
