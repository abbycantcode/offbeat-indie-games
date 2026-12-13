#!/bin/sh
set -eu
./node_modules/.bin/esbuild src/main.js --bundle --format=iife --platform=browser \
  --target=es2021 --loader:.webp=dataurl --minify --outfile=../borrowed-air/game.js
