#!/usr/bin/env bash
# Compares releases.txt with what Steam has on each Workshop item, and the
# working tree's version with the last one recorded.
set -uo pipefail
cd "$(dirname "$0")/.."

version=$(sed -n 's/^version = "\(.*\)"$/\1/p' modinfo.lua)
echo "modinfo.lua: $version"
bad=0

for channel in test live; do
    id=$(sed -n "s/^$channel=\([0-9]*\)$/\1/p" workshop.ids)
    if [[ -z $id ]]; then echo "$channel: no item id in workshop.ids"; continue; fi
    last=$(grep -E "^[^#].*\| $channel +\|" releases.txt | tail -1)
    steam=$(curl -s --max-time 30 -d itemcount=1 -d "publishedfileids[0]=$id" \
        https://api.steampowered.com/ISteamRemoteStorage/GetPublishedFileDetails/v1/ \
        | jq -r '.response.publishedfiledetails[0].time_updated // empty')
    if [[ -z $steam ]]; then echo "$channel ($id): Steam lookup failed"; bad=1; continue; fi
    steam_at=$(date -u -d "@$steam" +%Y-%m-%dT%H:%M:%SZ)
    if [[ -z $last ]]; then
        echo "$channel ($id): nothing recorded; Steam updated $steam_at"; bad=1; continue
    fi
    IFS='|' read -r at _ ver commit _ <<< "$last"
    at=${at// /} ver=${ver// /} commit=${commit// /}
    echo "$channel ($id): $ver at $commit, recorded $at; Steam updated $steam_at"
    # The record is written after the upload, so Steam can't be newer than it.
    if (( steam > $(date -u -d "$at" +%s) )); then
        echo "  Steam is newer than the record: an upload wasn't recorded"; bad=1
    fi
    if [[ $ver == "$version" ]] && ! git diff --quiet "$commit" HEAD -- modinfo.lua modmain.lua scripts 2>/dev/null; then
        echo "  shipped files changed since $commit but the version is still $ver: bump it before the next upload"
    fi
done
exit "$bad"
