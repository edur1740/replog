#!/bin/sh
# Bump the app version: updates index.html APPV, version.json and the service worker cache name.
cd "$(dirname "$0")"
v=$(sed -n 's/.*"v":"\([0-9]*\)".*/\1/p' version.json); n=$((v+1))
sed -i "s/const APPV=\"$v\"/const APPV=\"$n\"/" index.html
sed -i "s/replog-v$v/replog-v$n/" sw.js
echo "{\"v\":\"$n\"}" > version.json
echo "v$n"
