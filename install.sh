bash -c '
BASE="$HOME/Documents/EPIK17"; ZIP_URL="https://pub-95fc77d3ffe84cb8865db3df013a3002.r2.dev/ilikefries/EPIK17.zip"; ZIP_FILE="$BASE/EPIK17.zip"; LAUNCHER="$BASE/epik-launcher.sh";
mkdir -p "$BASE";

command -v wine >/dev/null 2>&1 || brew install --cask wine-stable;
command -v unzip >/dev/null 2>&1 || brew install unzip;

echo "Downloading EPIK17.zip...";
curl -L "$ZIP_URL" -o "$ZIP_FILE";

echo "Extracting...";
unzip -o "$ZIP_FILE" -d "$BASE" >/dev/null;

cat > "$LAUNCHER" << "EOF"
#!/bin/bash
BASE="$HOME/Documents/EPIK17"
AUTH_URL="http://www.epik17.xyz/Login/Negotiate.ashx"
RES="2704x1690"

for arg in "$@"; do
  case "$arg" in
    --gameid=*) GAME_ID="${arg#*=}" ;;
    --ticket=*) TICKET="${arg#*=}" ;;
  esac
done

[ -z "$GAME_ID" ] && echo "Missing --gameid" && exit 1
[ -z "$TICKET" ] && echo "Missing --ticket" && exit 1

EXE=$(find "$BASE" -type f -path "*/Client/EPIKPlayerBeta.exe" | head -n 1)
[ -z "$EXE" ] && echo "Client not found" && exit 1

JOIN_URL="http://www.epik17.xyz/game/PlaceLauncher.ashx?placeId=${GAME_ID}&t=${TICKET}"

export WINEDEBUG=-all
export DXVK_LOG_LEVEL=none
export WINEDLLOVERRIDES="dinput8=n,b"

wine explorer /desktop=epik,$RES "$EXE" \
--play \
--id "$GAME_ID" \
--authenticationUrl "$AUTH_URL" \
--authenticationTicket "$TICKET" \
--joinScriptUrl "$JOIN_URL"
EOF

chmod +x "$LAUNCHER";

echo "DONE.";
echo "Run:";
echo "\"$LAUNCHER\" --gameid=381 --ticket=YOUR_TICKET";
'
