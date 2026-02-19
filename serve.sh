#!/bin/sh
# Quick static server to preview the site locally
DIR=$(cd "$(dirname "$0")" && pwd)
cd "$DIR"
python3 -m http.server 8000
