#!/bin/sh
# SUB-LAB updater (folder > Update SUB-LAB). Downloads the newest version over Wi-Fi from
# github.com/shawil71-ux/sub-lab-updates and swaps the files in place. Your projects and samples
# live elsewhere on the card, so they are never touched.
# Result line in update-result.txt:  ok <version> | same <version> | fail <reason>
cd "$(dirname "$0")" || exit 1
BASE="https://raw.githubusercontent.com/shawil71-ux/sub-lab-updates/main/trimui"
R=update-result.txt
rm -f "$R"
chmod +x ./fetch 2>/dev/null

chmod +x ./fetch-update 2>/dev/null
get1() {   # get1 <url> <file>: the proven update downloader, then the radio helper, then whatever the system has
  rm -f "$2"
  [ -x ./fetch-update ] && ./fetch-update get "$1" "$2" ./cacert.pem && [ -s "$2" ] && return 0
  ./fetch get "$1" "$2" ./cacert.pem && [ -s "$2" ] && return 0
  command -v curl >/dev/null 2>&1 && curl -fsSL --max-time 300 -o "$2" "$1" && [ -s "$2" ] && return 0
  command -v wget >/dev/null 2>&1 && wget -q -O "$2" "$1" && [ -s "$2" ] && return 0
  return 1
}

# v1.38.2: the Brick's Wi-Fi sometimes fails to look up an address ("TemporaryNameServerFailure") and has it a moment later: try up to 5 times
get() {
  for n in 1 2 3 4 5; do
    get1 "$1" "$2" && return 0
    echo "try $n of 5 didn't work: $1"; sleep "${SUBLAB_RETRY_WAIT:-3}"
  done
  return 1
}

sha() { ./fetch-update sha "$1" 2>/dev/null || ./fetch sha "$1" 2>/dev/null; }

mkdir -p update; rm -f update/manifest.txt update/files.txt update/progress.txt   # (files that arrived whole last time are kept)
if ! get "$BASE/manifest.txt" update/manifest.txt; then
  echo "fail no connection (is Wi-Fi on?)" > "$R"; exit 1
fi
NEW=$(sed -n 's/^version //p' update/manifest.txt)
CUR=$(cat version.txt 2>/dev/null)
[ -n "$NEW" ] || { echo "fail the update list looks wrong" > "$R"; exit 1; }
if [ "$NEW" = "$CUR" ]; then echo "same $CUR" > "$R"; exit 0; fi

# manifest lines: file <sha256> <name>   (names are plain file names in this folder)
grep '^file ' update/manifest.txt > update/files.txt
for f in update/*; do   # anything the list doesn't name goes
  n=$(basename "$f"); case "$n" in manifest.txt|files.txt) continue ;; esac
  grep -q "^file [0-9a-f]* $n\$" update/files.txt || rm -rf "$f"
done
TOTAL=$(wc -l < update/files.txt); I=0
while read -r k sha name; do
  I=$((I + 1)); echo "file $I $TOTAL $name" > update/progress.txt   # (v1.06.6: SUB-LAB's window shows how far it is)
  case "$name" in */*|.*|"") continue ;; esac
  if [ -f "$name" ] && [ "$(sha "$name")" = "$sha" ]; then rm -f "update/$name"; continue; fi
  if [ -f "update/$name" ] && [ "$(sha "update/$name")" = "$sha" ]; then continue; fi
  get "$BASE/$name" "update/$name" || { echo "fail could not download $name" > "$R"; break; }
  [ "$(sha "update/$name")" = "$sha" ] || { echo "fail $name arrived damaged, try again" > "$R"; break; }
done < update/files.txt
[ -f "$R" ] && exit 1

# everything arrived intact: swap the files in (the running program keeps its old copy until it quits)
echo install > update/progress.txt
for f in update/*; do
  n=$(basename "$f")
  case "$n" in manifest.txt|files.txt|progress.txt) continue ;; esac
  mv -f "$f" "./$n" || { echo "fail could not replace $n" > "$R"; exit 1; }
done
chmod +x ./sub-lab ./fetch ./fetch-update ./launch.sh ./update.sh 2>/dev/null
echo "$NEW" > version.txt
sync
echo "ok $NEW" > "$R"
