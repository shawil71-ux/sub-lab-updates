#!/bin/bash
# SUB-LAB launcher for the Steam Deck. Add this file to Steam as a Non-Steam Game (see README.txt).
# Your SUB-LAB folders (Projects, Samples, Presets ...) live on the Deck's own storage, in SUB-LAB-data in your Home.
# A microSD card is extra space: it shows up inside SUB-LAB as a folder called "SD Card".
cd "$(dirname "$0")" || exit 1
chmod +x ./sub-lab ./fetch ./fetch-update ./update.sh ./set-artwork.sh 2>/dev/null

# 1. card-path.txt next to this file wins (one line: the folder that holds Projects, Samples ...)
DATA=""
if [ -s card-path.txt ]; then DATA="$(head -n 1 card-path.txt)"; fi
# 2. otherwise SUB-LAB-data in your Home (the Deck's own storage)
[ -n "$DATA" ] || DATA="$HOME/SUB-LAB-data"
mkdir -p "$DATA"

# The microSD card, if one is in: a link called "SD Card" inside SUB-LAB-data points at it.
# (Only a link: deleting it in SUB-LAB's Library removes the link, never the card's files.)
LINK="$DATA/SD Card"
SD=""
for d in /run/media/*/* /run/media/*; do
  [ -d "$d" ] && mountpoint -q "$d" 2>/dev/null || continue
  case "$DATA" in "$d"|"$d"/*) continue ;; esac   # (card-path.txt already points at this card)
  SD="$d"; break
done
if [ -n "$SD" ]; then
  if [ -L "$LINK" ] || [ ! -e "$LINK" ]; then ln -sfn "$SD" "$LINK"; fi
elif [ -L "$LINK" ]; then
  rm -f "$LINK"                                    # no card in: no empty "SD Card" folder
fi

./sub-lab "$DATA" > launch.log 2>&1
