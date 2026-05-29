#!/usr/bin/env bash
set -e

ts=$(date +"%Y-%m-%d_%H-%M")
script_dir="$(cd "$(dirname "$0")" && pwd)"

cd "$script_dir/app"
npx expo start "$@" 2>&1 | tee "$script_dir/logs/expo-$ts.log"
