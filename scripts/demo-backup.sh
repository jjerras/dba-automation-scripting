#!/usr/bin/env bash

mkdir -p backups || exit 1

stamp=$(date '+%Y-%m-%d_%H.%M.%S') || exit 1
target="backups/snapshot-$stamp"

mkdir "$target" || exit 1

if tar -czf "$target/files.tar.gz" data config; then
    echo "Backup skapad: $target/files.tar.gz"
else
    echo "FEL: Misslyckades med att skapa backup: $target/files.tar.gz" >&2
    exit 1
fi

