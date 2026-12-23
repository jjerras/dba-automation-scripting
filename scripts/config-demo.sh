#!/usr/bin/env bash

config="${1:config/database.conf}"
value="${2:-WARNING}"

if [[ $value != INFO && $value != WARNING && $value != ERROR ]]; then
    echo "Invalid log level value: '$value'. Allowed values are INFO, WARNING, or ERROR." >&2
    exit 1
fi

if [[ ! -f "$config" || ! -r "$config" || ! -w "$config" ]]; then
    echo "Cannot read config file '$config'. Please check if it exists and has read and write permissions." >&2
    exit 1
fi

count=$(grep -c '^log_level=' "$config")
status=$?

if [[ $status -gt 1 || $count != 1 ]]; then
    echo "Unexpected number of log_level entries in $config: $count. Expected exactly one." >&2
    exit 1
fi

if [[ "$config" && -r "$config" ]]; then
    echo "Changing log_level in $config to $value..."
fi

if grep -Fxq "log_level=$value" "$config"; then
    echo "Config file already has log_level set to $value. No changes made."
    exit 0
else
    status=$?
if [[ $status -gt 1 ]]; then exit 1; fi
fi

tmp=$(mktemp "${config}.XXXXXX") || exit 1
trap 'rm -f -- "$tmp"' EXIT
cp -p "$config" "$tmp" || exit 1
sed "s/^log_level=.*/log_level=$value/" "$config" > "$tmp" || exit 1 
mv -- "$tmp" "$config" || exit 1
echo "log_level in $config changed to $value."
