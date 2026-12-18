#! /usr/bin/env bash

set -e

SCRIPT_NAME="$(basename "$0")"

readonly VERSION="2026.12.19-1"

readonly HELP_MAIN="Usage: ./$SCRIPT_NAME COMMAND

  COMMAND:
    run                 Run Nexon Plug.
    install             Install Nexon Plug from an installer.
    setup-desktop       Setup a desktop entry."
readonly HELP_RUN="Usage: ./$SCRIPT_NAME run [OPTION] PREFIX_PATH

  Run Nexon Plug using umu-launcher.

  PREFIX_PATH           Wine prefix path which has Nexon Plug installed.

  [OPTIONS]:
    -p, --proton        Proton version name, or a directory where 'proton' bin lives.
    -m, --mako          Launch with MAKO Renderer.
    -h, --help          Show this help."
readonly HELP_INSTALL="Usage: .$SCRIPT_NAME install SETUP_EXE_PATH INSTALL_PATH

  Install a Nexon Plug.

  SETUP_EXE_PATH        Path of the .exe installer.
  INSTALL_PATH          Path of the wine prefix where Nexon Plug to be installed.
                        It creates a new prefix if the path is not a wine prefix."
readonly HELP_SETUP_DESKTOP="Usage: .$SCRIPT_NAME setup-desktop [OPTION] PREFIX_PATH

  Create a desktop entry.

  PREFIX_PATH           Wine prefix path which has Nexon Plug installed.

  [OPTIONS]:
    -p, --proton        Proton version name, or a directory where 'proton' bin lives.
    -h, --help          Show this help."

readonly SCRIPT_UPSTREAM_URL="https://raw.githubusercontent.com/XezolesS/linux-nexon-plug/main/nexon-plug.sh"

readonly STEAM_ROOT_CANDIDATES=(
  "$HOME/.steam/steam"
  "$HOME/.steam/root"
  "$HOME/.local/share/Steam"
  "$XDG_DATA_HOME/Steam"
  "$HOME/Steam"

  # Flatpak
  "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
  "$HOME/.var/app/com.valvesoftware.Steam/.steam/steam"
  "$HOME/.var/app/com.valvesoftware.Steam/data/Steam"

  # Snap
  "$HOME/snap/steam/common/.local/share/Steam"
  "$HOME/.snap/data/steam/common/.local/share/Steam"

  "/usr/local/games/steam"
  "/usr/local/share/Steam"
)

readonly XDG_APPLICATIONS="$HOME/.local/share/applications"

# Global variables
STEAM_ROOT=
STEAM_LIBRARIES=()
COMPAT_DATA_PATH=
WINEPREFIX_PATH=
PROTONS=()
PROTON_PATH=

__INIT__=0

# General utilities
print_info() {
  >&2 echo -e "\033[0;36m[INFO]\033[0m $1"
}

print_success() {
  >&2 echo -e "\033[0;32m[SUCCESS]\033[0m $1"
}

print_error() {
  >&2 echo -e "\033[0;31m[ERROR]\033[0m $1"
}

win_path() {
  local drive="$1"
  local path="$2"
  printf "%s:%s" "$drive" "${path//\//\\}"
}

expand_path() {
  local path="$1"
  path="${path/#\~/$HOME}"
  path="${path/#\./$PWD}"
  printf "%s" "${path}"
}

get_upstream_version() {
  # prevent recursion
  if [[ ! "$SCRIPT_NAME" =~ (^|/)nexon-plug(\.sh)?$ ]]; then
    return 0
  fi

  curl -fsSL "https://raw.githubusercontent.com/XezolesS/linux-nexon-plug/main/nexon-plug.sh" | bash -s -- -v | cat
}

# Path discovery utilities
search_steam_root() {
  for steam in "${STEAM_ROOT_CANDIDATES[@]}"; do
    if [[ -d "$steam" ]] && [[ -r "$steam" ]]; then
      STEAM_ROOT="$steam"
      print_success "Found a Steam: $STEAM_ROOT"
      return 0
    fi
  done

  print_error "Cannot find installed Steam."
  return 1
}

search_steam_libraries() {
  if [[ -z "$STEAM_ROOT" ]]; then
    print_error "Cannot find installed Steam."
    return 1
  fi

  print_info "Searching for Steam Libraries..."

  STEAM_LIB_VDF="$STEAM_ROOT/config/libraryfolders.vdf"
  steam_lib_list=$(
    awk -v appid="$APPID" '
/^[[:space:]]*"path"[[:space:]]/ {
    sub(/^[[:space:]]*"path"[[:space:]]*"/, "")
    sub(/"[[:space:]]*$/, "")
    print
  }
  ' "$STEAM_LIB_VDF"
  )
  mapfile -t STEAM_LIBRARIES < <(printf "%s" "$steam_lib_list")

  if [[ "${#STEAM_LIBRARIES[@]}" -ne 0 ]]; then
    print_success "Found ${#STEAM_LIBRARIES[@]} Steam Library:"
    for sl in "${STEAM_LIBRARIES[@]}"; do
      echo "  - $sl"
    done
  else
    print_error "Cannot find any steam library!"
    return 1
  fi
}

search_protons() {
  print_info "Searching for Protons..."

  for sl in "${STEAM_LIBRARIES[@]}"; do
    for dir in "$sl"/steamapps/common/*; do
      [[ -d "$dir" ]] || continue
      [[ -e "$dir/proton" ]] && PROTONS+=("$dir")
    done
  done

  for dir in "$STEAM_ROOT"/compatibilitytools.d/*; do
    [[ -d "$dir" ]] || continue
    [[ -e "$dir/proton" ]] && PROTONS+=("$dir")
  done

  if [[ "${#PROTONS[@]}" -ne 0 ]]; then
    print_success "Found ${#PROTONS[@]} Protons:"
    for p in "${PROTONS[@]}"; do
      echo "  - $p"
    done
  else
    print_error "Cannot find any Proton installed!"
    return 1
  fi
}

# launch options utilities
init_app() {
  if [[ -z "$__INIT__" ]]; then
    return 0
  fi

  if search_steam_root; then
    search_steam_libraries || return 1
  fi

  __INIT__=1
}

select_proton() {
  if ((${#PROTONS[@]} == 0)); then
    search_protons || return 1
  fi

  # accept argument as path or name.
  local ARG_PROTON="$1"

  if [[ -n "$ARG_PROTON" ]]; then
    if [[ -d "$ARG_PROTON" ]]; then
      [[ -e "$ARG_PROTON/proton" ]] && PROTON_PATH="$ARG_PROTON"
    else
      for p in "${PROTONS[@]}"; do
        echo "$p"
        if [[ "$ARG_PROTON" == "$(basename "$p")" ]]; then
          PROTON_PATH="$p"
          break
        fi
      done
    fi
  fi

  # setup PROTON_BIN
  if [[ -z "$PROTON_PATH" ]]; then
    [[ -n "$ARG_PROTON" ]] && print_error "'$ARG_PROTON' not found."
    printf "\nList of Protons:\n"
    for i in "${!PROTONS[@]}"; do
      printf "  %d) \033[0;33m%s\033[0m\n" "$((i + 1))" "$(basename "${PROTONS[$i]}")"
    done
    printf "\n"

    while true; do
      read -r -p "Select proton version. [1-${#PROTONS[@]}]: " select

      if ((1 <= select)) && ((select <= "${#PROTONS[@]}")); then
        PROTON_PATH="${PROTONS[$((select - 1))]}"
        break
      fi
    done
  fi
}

# commands
run() {
  eval set -- "$(
    getopt \
      -o p:,m,h \
      -l proton,mako,help \
      -n "run" -- "$@"
  )"

  ARG_PROTON=""
  MAKO=0

  local launcher=()

  while true; do
    case "$1" in
    -p | --proton)
      ARG_PROTON="$2"
      shift 2
      ;;
    -m | --mako)
      MAKO=1
      launcher=(mako-launch)
      shift 1
      ;;
    -h | --help)
      echo "$HELP_RUN"
      return 0
      ;;
    --)
      shift
      break
      ;;
    esac
  done

  if ! which umu-run &>/dev/null; then
    print_error "\033[0;36mumu-launcher\033]m is not installed! Please install it first."
    return 1
  fi

  if ((MAKO == 1)) && ! which mako-launch &>/dev/null; then
    print_error "\033[0;36mMAKO Renderer\033[0m is not installed! Please install it first."
    return 1
  fi

  if [[ -z "${1:-}" ]]; then
    print_error "Game prefix path is not given."
    return 1
  else
    if [[ ! -d "$1" ]]; then
      print_error "Game prefix path must be the directory."
      return 1
    fi

    COMPAT_DATA_PATH="$(expand_path "$1")"
    WINEPREFIX_PATH="$COMPAT_DATA_PATH/pfx"
  fi

  init_app || return 1
  select_proton "$ARG_PROTON" || return 1

  local stmroot="$STEAM_ROOT"
  local stmcmpt="$COMPAT_DATA_PATH"
  local winepfx="$WINEPREFIX_PATH"
  local prtpath="$PROTON_PATH"

  # Add .desktop file for a protocol handler
  local exec="Exec=env 'STEAM_COMPAT_CLIENT_INSTALL_PATH=$stmroot' 'STEAM_COMPAT_DATA_PATH=$stmcmpt' 'WINEPREFIX=$winepfx' '$prtpath/proton' run %u"

  # ngm://
  if [[ ! -f "$XDG_APPLICATIONS/proton-protocol-ngm.desktop" ]] ||
    ! grep -q "$exec" "$XDG_APPLICATIONS/proton-protocol-ngm.desktop"; then
    printf "%s\n" \
      "[Desktop Entry]" \
      "Type=Application" \
      "Name=Nexon Game Manager" \
      "MimeType=x-scheme-handler/ngm;" \
      "$exec" \
      "NoDisplay=true" \
      "StartupNotify=true" >"$XDG_APPLICATIONS/proton-protocol-ngm.desktop"

    print_info "Write a new \033[0;36mproton-protocol-ngm.desktop\033[0m."
  fi

  # nexonplug://
  if [[ ! -f "$XDG_APPLICATIONS/proton-protocol-nexonplug.desktop" ]] ||
    ! grep -q "$exec" "$XDG_APPLICATIONS/proton-protocol-nexonplug.desktop"; then
    printf "%s\n" \
      "[Desktop Entry]" \
      "Type=Application" \
      "Name=Nexon Game Manager" \
      "MimeType=x-scheme-handler/ngm;" \
      "$exec" \
      "NoDisplay=true" \
      "StartupNotify=true" >"$XDG_APPLICATIONS/proton-protocol-nexonplug.desktop"

    print_info "Write a new \033[0;36mproton-protocol-nexonplug.desktop\033[0m."
  fi

  update-desktop-database "$XDG_APPLICATIONS"
  xdg-mime default proton-protocol-ngm.desktop x-scheme-handler/ngm
  xdg-mime default proton-protocol-nexonplug.desktop x-scheme-handler/nexonplug

  env \
    "WINEPREFIX=$winepfx" \
    "PROTONPATH=$prtpath" \
    "${launcher[@]}" \
    umu-run "C:\\Nexon\\NexonPlug\\NexonPlug.exe"
}

install() {
  if [[ -z "${1:-}" ]]; then
    print_error "Please provide a Nexon Plug installer executable. (Install_NGM.exe)"
    print_info "You can download it from https://platform.nexon.com/NGM/Bin/Install_NGM.exe"
    echo "$HELP_INSTALL"
    return 1
  fi

  if [[ -z "${2:-}" ]]; then
    print_error "Please provide an installation path."
    echo "$HELP_INSTALL"
    return 1
  fi

  local p_exe
  p_exe="$(expand_path "$1")"

  local p_install
  p_install="$(expand_path "$2")"

  if [[ -f "$p_exe" ]] && [[ "$p_exe" =~ \.exe ]]; then
    if [[ ! -d "$p_install" ]] || [[ ! -d "$p_install/drive_c" ]]; then
      read -r -p "Create a wine prefix at: '$p_install'? [Y/n] " confirm
      if [[ "${confirm,,}" == "n" ]]; then
        print_info "Installation canceled."
        return 0
      fi

      env "WINEPREFIX=$p_install" wine "wineboot"
      ln -s "." "$p_install/pfx" # for proton support

      # Create a simlink under ~/.local/share/wineprefixes for a wine tricks
      read -r -p "Create a symlink at: '~/.local/share/wineprefixes/$(basename "$p_install")'? [Y/n] " confirm
      if [[ "${confirm,,}" != "n" ]]; then
        ln -s "$p_install" "$HOME/.local/share/wineprefixes/$(basename "$p_install")"
      fi
    fi

    env "WINEPREFIX=$p_install" wine "$p_exe" "/install"
  else
    print_error "\033[0;36m$1\033[0m is not an executable."
    return 1
  fi
}

setup-desktop() {
  eval set -- "$(
    getopt \
      -o p:,h \
      -l proton,help \
      -n "run" -- "$@"
  )"

  ARG_PROTON=""

  while true; do
    case "$1" in
    -p | --proton)
      ARG_PROTON="$2"
      shift 2
      ;;
    -h | --help)
      echo "$HELP_SETUP_DESKTOP"
      return 0
      ;;
    --)
      shift
      break
      ;;
    esac
  done

  if [[ -z "${1:-}" ]]; then
    print_error "Game prefix path is not given."
    return 1
  else
    if [[ ! -d "$1" ]]; then
      print_error "Game prefix path must be the directory."
      return 1
    fi

    COMPAT_DATA_PATH="$(expand_path "$1")"
    WINEPREFIX_PATH="$COMPAT_DATA_PATH/pfx"
  fi

  init_app || return 1
  select_proton "$ARG_PROTON" || return 1

  # copy script to ~/.local/bin
  if [[ ! -d "$HOME/.local/bin" ]]; then
    mkdir "$HOME/.local/bin"
  fi

  if [[ "$(dirname "${BASH_SOURCE[0]}")" != "$HOME/.local/bin" ]]; then
    cp "$(expand_path "${BASH_SOURCE[0]}")" "$HOME/.local/bin/nexon-plug"
    chmod +x "$HOME/.local/bin/nexon-plug"
    print_info "Copied script at: $HOME/.local/bin/nexon-plug"
  fi

  # write .desktop file
  if [[ -f "$XDG_APPLICATIONS/proton-NexonPlug.desktop" ]]; then
    printf "\033[0;33mproton-NexonPlug.desktop\033[0m already exists. Overwrite? [Y/n] "
    read -r confirm
    if [[ "${confirm,,}" == "n" ]]; then
      print_info "Action canceled."
      return 0
    fi
  fi

  printf "%s\n" \
    "[Desktop Entry]" \
    "Type=Application" \
    "Icon=" \
    "Name=Nexon Plug" \
    "Comment=Launch Nexon Plug using umu-launcher." \
    "NoDisplay=false" \
    "Path=$winepfx" \
    "Exec='$HOME/.local/bin/nexon-plug' run -p '$PROTON_PATH' '$WINEPREFIX_PATH'" \
    "StartupNotify=true" \
    "StartupWMClass=nexonplug.exe" \
    "Terminal=false" >"$XDG_APPLICATIONS/proton-NexonPlug.desktop"
  print_info "Created desktop entries: $XDG_APPLICATIONS/proton-NexonPlug.desktop"
}

update() {
  if [[ "$VERSION" == "$UPSTREAM_VERSION" ]]; then
    print_info "Already up to date."
    return 0
  fi

  local srcpath tmpfile
  srcpath="$(expand_path "${BASH_SOURCE[0]}")"

  if [[ -d "$(dirname "$srcpath")/.git" ]]; then
    local prevpath="$PWD"
    cd "$(dirname "$srcpath")" && git pull && cd "$prevpath"
  else
    if ! tmpfile="$(mktemp)"; then
      print_error "Cannot write a temporary file. Check your file permission."
      return 1
    fi

    if curl -fsSL "$SCRIPT_UPSTREAM_URL" -o "$tmpfile"; then
      if ! mv "$tmpfile" "$srcpath"; then
        rm -f "$tmpfile"
        print_error "Cannot write to the script. Check your file permission."
        return 1
      fi

      chmod +x "$srcpath"
      print_success "The script is updated. \033[0;33m$VERSION\033[0m -> \033[0;32m$("$srcpath" -v)\033[0m."
    else
      rm -f "$tmpfile"
      print_error "Unknown error occured while updating the script."
    fi
  fi
}

# main
UPSTREAM_VERSION="$(get_upstream_version)"
if [[ -n "$UPSTREAM_VERSION" ]] && [[ "$VERSION" != "$UPSTREAM_VERSION" ]]; then
  print_info "The script have a new update: \033[0;32m$UPSTREAM_VERSION\033[0m"
  print_info "Current: \033[0;33m$VERSION\033[0m"
  print_info "To update, please run '$SCRIPT_NAME update' manually."
fi

case "$1" in
run)
  shift
  run "$@"
  ;;
install)
  shift
  install "$@"
  ;;
setup-desktop)
  shift
  setup-desktop "$@"
  ;;
update)
  shift
  update
  ;;
-v | --version)
  echo "$VERSION"
  exit 0
  ;;
-h | --help)
  echo "$HELP_MAIN"
  exit 0
  ;;
*)
  echo "$HELP_MAIN"
  exit 0
  ;;
esac
