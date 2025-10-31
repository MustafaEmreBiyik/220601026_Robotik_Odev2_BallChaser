#!/usr/bin/env bash
set -euo pipefail

USER_NAME="mustafaemrebiyik"
HOST_NAME="220601026"
MACHINE_ID="470986a87c0d4608beb871d159cd1756"
PRODUCT_UUID="N/A"

MACS=""

NOW_UTC="2025-10-31T18:30:39Z"

read -r -p "Ogrenci Numaraniz: " STUDENT_ID

RAW="${STUDENT_ID}|${USER_NAME}|${HOST_NAME}|${MACHINE_ID}|${PRODUCT_UUID}|${MACS}|${NOW_UTC}"

HASH="$(printf "%s" "$RAW" | sha256sum | awk '{print $1}')"

printf "\n===== SSF RAW =====\n%s\n" "$RAW"
printf "\n===== SSF SHA256 =====\n%s\n" "$HASH"

printf "%s\n" "$HASH" > "$HOME/SSF_HASH.txt"
echo "Kaydedildi: $HOME/SSF_HASH.txt"
