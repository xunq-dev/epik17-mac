#!/bin/bash

BASE="$HOME/Documents/EPIK17"
ZIP_URL="https://pub-95fc77d3ffe84cb8865db3df013a3002.r2.dev/ilikefries/EPIK17.zip"
LAUNCHER="$BASE/epik-launcher.sh"

mkdir -p "$BASE"

echo "Creating launcher..."

cat > "$LAUNCHER" << 'EOF'
#!/bin/bash

set -u

BASE="$HOME/Documents/EPIK17"
ZIP_URL="https://pub-95fc77d3ffe84cb8865db3df013a3002.r2.dev/ilikefries/EPIK17.zip"
ZIP_FILE="$BASE/EPIK17.zip"
AUTH_URL="http://www.epik17.xyz/Login/Negotiate.ashx"
RES="2704x1690"
SETUP_MARKER="$BASE/.wine_setup_done"

mkdir -p "$BASE"

GAME_ID=""
TICKET=""

for arg in "$@"; do
  case "$arg" in
    --gameid=*) GAME_ID="${arg#*=}" ;;
    --ticket=*) TICKET="${arg#*=}" ;;
  esac
done

if [ -z "$GAME_ID" ] || [ -z "$TICKET" ]; then
  echo "Usage: $0 --gameid=381 --ticket=YOUR_TICKET"
  exit 1
fi

command -v wine >/dev/null 2>&1 || brew install --cask wine-stable
command -v unzip >/dev/null 2>&1 || brew install unzip
command -v winetricks >/dev/null 2>&1 || brew install winetricks

if [ ! -f "$ZIP_FILE" ]; then
  echo "Downloading client..."
  curl -L "$ZIP_URL" -o "$ZIP_FILE" || exit 1
fi

EXE=$(find "$BASE" -type f -path "*/Client/EPIKPlayerBeta.exe" | head -n 1)

if [ -z "$EXE" ]; then
  echo "Extracting..."
  unzip -o "$ZIP_FILE" -d "$BASE" >/dev/null 2>&1 || exit 1
fi

EXE=$(find "$BASE" -type f -path "*/Client/EPIKPlayerBeta.exe" | head -n 1)

if [ -z "$EXE" ]; then
  echo "Client not found"
  exit 1
fi

if [ ! -f "$SETUP_MARKER" ]; then
  echo "Setting up Wine..."

  winetricks -q vcrun2019 d3dx9 win10 corefonts
  winetricks -q dxvk || true
  winetricks -q settings renderer=vulkan || true

  wine reg add "HKCU\\Software\\Wine\\Direct3D" /v renderer /d vulkan /f >/dev/null 2>&1
  wine reg add "HKCU\\Software\\Wine\\DirectInput" /v MouseWarpOverride /t REG_SZ /d force /f >/dev/null 2>&1
  wine reg add "HKCU\\Software\\Wine\\DllOverrides" /v winemenubuilder.exe /d "" /f >/dev/null 2>&1

  touch "$SETUP_MARKER"
fi

JOIN_URL="http://www.epik17.xyz/game/PlaceLauncher.ashx?placeId=${GAME_ID}&t=${TICKET}"

echo "Launching..."

export WINEDEBUG=-all
export DXVK_LOG_LEVEL=none
export WINEDLLOVERRIDES="dinput8=n,b;dxgi=b"
export MESA_GL_VERSION_OVERRIDE=4.1
export MESA_GLSL_VERSION_OVERRIDE=410

wine explorer /desktop=epik,$RES "$EXE" \
  --play \
  -a "$AUTH_URL" \
  -t "$TICKET" \
  -j "$JOIN_URL"

EOF

echo "Making launcher executable..."
chmod +x "$LAUNCHER"

echo
echo "✅ DONE!"
echo "Run it like:"
echo "$LAUNCHER --gameid=381 --ticket=YOUR_TICKET"
