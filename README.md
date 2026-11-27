# Linux Nexon Plug

[![AI:0 ZERO](https://img.shields.io/badge/AI-ZERO-grey?style=flat&logoSize=auto&labelColor=13171f)](https://0rwx.com)

*I assume most of the users are Korean, so docs are written in Korean only.*

Linux 환경에서 넥슨플러그 실행에 편의를 주는 Bash 스크립트입니다.

## 지원사양

다음과 같은 환경에서 정상 작동을 확인했습니다.

- Arch Linux, 7.3.6-zen1-1-zen
- KDE Plasma 6.8.3-1, Wayland
- DW-Proton 11.0-17

해당 게임의 정상 작동을 확인했습니다.

- 아주르 프로밀리아

## 요구사항

- `bash`
- `wine`
- `umu-launcher`
- `steam`, Proton 실행용, optional

## 설치시 주의사항

최신 인스톨러(`Install_NexonPlug.exe`)는 wine 및 proton으로 실행시 UI가 표시되지 않는 버그가 있습니다.
(해당 인스톨러는 mshtml.dll로 GUI를 렌더링하는 것으로 보이며, wine의 자체 IE 엔진인 Gecko의 한계로
GUI가 정상적으로 표시되지 않는 것으로 추정.)

따라서, [여기](https://platform.nexon.com/NGM/Bin/Install_NGM.exe)에서 구형 인스톨러를 받아
설치하는 것을 권장합니다. (`Install_NGM.exe`)

## Wine Prefix 레이아웃

Proton 호환성을 위하여 wine prefix 경로 내에 다음과 같은 symlink를 추가해야 합니다.

```
PREFIX_PATH/
└── pfx/     -> .
```

`nexon-plug.sh install` 실행시 자동으로 해당 symlink를 추가합니다.

또는, 다음 명령어로 symlink를 직접 생성할 수 있습니다. (`$PREFIX_PATH`는 wine prefix의 경로)

```bash
ln -s "." "$PREFIX_PATH/pfx"
```

## 사용법

```ansi
./nexon-plug.sh COMMAND
COMMAND:
  run                 넥슨플러그 실행.
  install             넥슨플러그 설치.
  setup-desktop       데스크톱 엔트리 추가."
```

### `run`

```ansi
./nexon-plug.sh run [OPTION] PREFIX_PATH

  umu-launcher를 통해 넥슨플러그 실행.

  PREFIX_PATH           넥슨플러그가 설치된 wine prefix의 경로.

  [OPTIONS]:
    -p, --proton        Proton 버전 이름, 또는 proton 바이너리가 있는 디렉토리 경로.
    -h, --help          이 메시지를 표시.
```

### `install`

```ansi
./nexon-plug install SETUP_EXE_PATH INSTALL_PATH

  넥슨플러그를 설치.

  SETUP_EXE_PATH        인스톨러 .exe 파일의 경로.
  INSTALL_PATH          넥슨플러그가 설치될 wine prefix의 경로.
                        주어진 경로가 wine prefix가 아닐 경우 새로 생성함.
```

### `setup-desktop`

```ansi.
./nexon-plug setup-desktop PROTON PREFIX_PATH

  데스크톱 엔트리를 추가.

  PROTON                프로톤 버전 이름, 또는 proton 바이너리가 있는 디렉토리 경로.
  PREFIX_PATH           넥슨플러그가 설치된 wine prefix의 경로.
```

다음과 같은 `proton-NexonPlug.desktop` 파일을 `~/.local/bin/applications` 디렉토리에 작성합니다.

```
[Desktop Entry]
Comment=Launch Nexon Plug using umu-launcher.
Exec=$HOME/.local/bin/nexon-plug run -p '%PROTON%' '%PREFIX_PATH%' 
Icon=
Name=Nexon Plug
NoDisplay=false
Path=
StartupNotify=true
StartupWMClass=nexonplug.exe
Terminal=false
Type=Application
```
