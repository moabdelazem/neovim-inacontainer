#!/usr/bin/env bash
# Usage: ./build.sh [-n name] [-t tag] [podman build options]
# Example: ./build.sh -n localhost/moabdelazem/neovim-inacontainer -t v1 --no-cache
set -euo pipefail

name=localhost/moabdelazem/neovim-inacontainer
tag=latest
while (($#)); do
  case $1 in
    -n) name=${2:?-n needs a name}; shift 2 ;;
    -t) tag=${2:?-t needs a tag}; shift 2 ;;
    -h) sed -n '2,3s/^# //p' "$0"; exit 0 ;;
    *) break ;;
  esac
done

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
podman build "$@" -t "$name:$tag" .
