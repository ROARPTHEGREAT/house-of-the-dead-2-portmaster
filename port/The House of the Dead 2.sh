#!/bin/bash
# PORTMASTER: hotd2.zip, The House of the Dead 2.sh

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

[ -f "$controlfolder/control.txt" ] && source "$controlfolder/control.txt"
[ -n "$CFW_NAME" ] && [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
type get_controls >/dev/null 2>&1 && get_controls

# The port folder: beside this script (Anbernic stock / modified stock OS), else where PortMaster keeps ports.
SCRIPTDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GAMEDIR=""
for d in "$SCRIPTDIR/hotd2" "/$directory/ports/hotd2" "/roms/ports/hotd2" \
         "/mnt/mmc/Roms/PORTS/hotd2" "/mnt/sdcard/Roms/PORTS/hotd2" "/mnt/mmc/ports/hotd2" "/mnt/sdcard/ports/hotd2"; do
  [ -f "$d/hotd2.aarch64" ] || continue
  [ -z "$GAMEDIR" ] && GAMEDIR="$d"
  # Prefer the copy that has the game data, in case the installer left two.
  if [ -f "$d/gamedata/Hod2.exe" ]; then GAMEDIR="$d"; break; fi
done
if [ -z "$GAMEDIR" ]; then
  echo "The House of the Dead 2: the hotd2 folder was not found next to this script or in ports/"
  sleep 5
  exit 1
fi

cd "$GAMEDIR" || exit 1
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# Enough to tell what went wrong from log.txt alone.
echo "port folder: $GAMEDIR | OS: ${CFW_NAME:-unknown} ${CFW_VERSION:-} | $(uname -m) | $(getconf GNU_LIBC_VERSION 2>/dev/null)"

BINARY="hotd2.aarch64"
CONFDIR="$GAMEDIR/conf"
mkdir -p "$CONFDIR"
[ -f "$CONFDIR/settings.ini" ] || cp "$GAMEDIR/default_settings.ini" "$CONFDIR/settings.ini"

say() {
  echo "$1"
  if type pm_message >/dev/null 2>&1; then pm_message "$1"; else printf '\n%s\n' "$1" > "${CUR_TTY:-/dev/tty0}" 2>/dev/null; fi
}
finish() {
  if type pm_finish >/dev/null 2>&1; then pm_finish; else $ESUDO kill -9 $(pidof gptokeyb) 2>/dev/null; printf '\033c' > /dev/tty0 2>/dev/null; fi
}

if [ ! -f "$GAMEDIR/gamedata/Hod2.exe" ]; then
  say "Game data is missing: copy the game's files to hotd2/gamedata (see hotd2/README.md)."
  sleep 8
  finish
  exit 1
fi

$ESUDO chmod +x "$GAMEDIR/$BINARY" 2>/dev/null

[ -n "$sdl_controllerconfig" ] && export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

# gptokeyb only provides the Select+Start exit; the game reads the pad itself.
[ -n "$GPTOKEYB" ] && $GPTOKEYB "$BINARY" &

type pm_platform_helper >/dev/null 2>&1 && pm_platform_helper "$GAMEDIR/$BINARY"

# Optional troubleshooting files: conf/env.txt (one NAME=value per line) and conf/args.txt (extra options, one line).
if [ -f "$CONFDIR/env.txt" ]; then
  while IFS='=' read -r name value; do
    [[ "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] && export "$name=$value"
  done < <(tr -d '\r' < "$CONFDIR/env.txt"; echo)
fi
EXTRA=""
[ -f "$CONFDIR/args.txt" ] && EXTRA="$(tr -d '\r' < "$CONFDIR/args.txt" | head -n 1)"
"./$BINARY" "$GAMEDIR/gamedata" --audio --no-update-check \
  --settings "$CONFDIR/settings.ini" --save "$CONFDIR/save.bin" $EXTRA
echo "game ended with code $?"

finish
