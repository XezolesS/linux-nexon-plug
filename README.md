# Linux Nexon Plug

[![AI:0 ZERO](https://img.shields.io/badge/AI-ZERO-grey?style=flat&logoSize=auto&labelColor=13171f)](https://0rwx.com)

*I assume most of the users are Korean, so docs are written in Korean only.*

Linux 환경에서 넥슨플러그 실행에 편의를 주는 Bash 스크립트입니다.

## 지원사양

다음과 같은 환경에서 정상 작동을 확인했습니다.

- Arch Linux, 7.3.6-zen1-1-zen
- KDE Plasma 6.8.3-1, Wayland
- DW-Proton 11.0-17

---

해당 게임의 정상 작동을 확인했습니다.

- 아주르 프로밀리아

## 요구사항

- `bash`
- `wine`
- [`umu-launcher`](https://github.com/Open-Wine-Components/umu-launcher)
- `steam`
- [MAKO](https://github.com/eugeniosegala/MAKO), `run -m` 사용시

## 주의사항

> [!Warning]
> 최신 인스톨러(`Install_NexonPlug.exe`)는 wine 및 Proton으로 실행시 UI가 표시되지 않는 버그가 있습니다.
>
> 해당 인스톨러는 mshtml.dll(Trident, Internet Explorer 기반 브라우저 엔진)로 GUI를 렌더링하는 것으로 보이며,
wine의 자체 IE 엔진인 Gecko의 한계로 GUI가 정상적으로 표시되지 않는 것으로 추정중입니다.
>
> 따라서, [여기](https://platform.nexon.com/NGM/Bin/Install_NGM.exe)에서 구형 인스톨러를 받아
> 설치하는 것을 권장합니다. (`Install_NGM.exe`)

> [!Note]
> 넥슨플러그 실행에 다소 시간이 소요됩니다. (스타트업에 ~30초 소요)
>
> 넥슨플러그 로그인 시 OAuth를 사용하여 로그인하는 경우, 브라우저에서 "앱으로 돌아가기" 버튼을
> 클릭하고 4~5초 정도 기다리면 로그인 가능합니다.

## Wine Prefix 레이아웃

Proton 호환성을 위하여 wine prefix 경로 내에 다음과 같은 symlink를 추가해야 합니다.

```
PREFIX_PATH/
└── pfx/     -> .
```

`umu-launcher`, 또는 `./nexon-plug.sh install` 실행시 자동으로 해당 symlink를 추가합니다.

또는, 다음 명령어로 symlink를 직접 생성할 수 있습니다. (`$PREFIX_PATH`는 wine prefix의 경로)

```bash
ln -s "." "$PREFIX_PATH/pfx"
```

## 사용법

### 스크립트 다운로드 (리포지토리 클론)

```bash
git clone https://github.com/XezolesS/linux-nexon-plug.git
cd linux-nexon-plug
./nexon-plug.sh ...
```

### 스크립트 실행

```ansi
./nexon-plug.sh COMMAND
COMMAND:
  run                 넥슨플러그 실행.
  install             넥슨플러그 설치.
  setup-desktop       데스크톱 엔트리 추가."
```

---

#### `run`

```ansi
./nexon-plug.sh run [OPTION] PREFIX_PATH

  umu-launcher를 통해 넥슨플러그 실행.

  PREFIX_PATH           넥슨플러그가 설치된 wine prefix의 경로.

  [OPTIONS]:
    -p, --proton        Proton 버전 이름, 또는 proton 바이너리가 있는 디렉토리 경로.
    -m, --mako          MAKO Renderer를 사용하여 실행합니다.
    -h, --help          이 메시지를 표시.
```

`umu-launcher`를 통해 넥슨플러그를 실행합니다.

> [!Note]
> 사용자 임의 환경변수를 사용하고 싶은 경우 다음과 같이 실행할 수 있습니다.
>
> ```bash
> MANGOHUD=1 ./nexon-plug.sh -p Proton-GE\ Latest ~/Games/NexonPlug
> ```
>
> 위 명령어는 [MangoHud](https://github.com/flightlessmango/MangoHud)를 활성화하여
> Proton-GE Latest로 넥슨플러그를 실행하는 명령어입니다.

> [!Note]
> MAKO Renderer 실행시 `MAKO_PROFILE` 환경변수를 설정해주어야 합니다.
>
> ```bash
> MAKO_PROFILE="PROFILE_NAME" ./nexon-plug.sh -m ...
> ```

##### `run` 상세

1. 브라우저 로그인(OAuth) 문제를 해결하는 desktop 파일을 작성합니다.

    - `~/.local/share/applications/proton-protocol-ngm.desktop`
    - `~/.local/share/applications/proton-protocol-nexonplug.desktop`

1. 다음 명령어로 `ngm://` 프로토콜과 `nexonplug://` 프로토콜의 기본 실행 파일을 변경합니다.

    ```bash
      update-desktop-database "$XDG_APPLICATIONS"
      xdg-mime default proton-protocol-ngm.desktop x-scheme-handler/ngm
      xdg-mime default proton-protocol-nexonplug.desktop x-scheme-handler/nexonplug
    ```

1. `umu-run`으로 넥슨플러그를 실행합니다.

    ```
      env \
        "WINEPREFIX=$winepfx" \
        "PROTONPATH=$prtpath" \
        umu-run "C:\\ProgramData\\Nexon\\NGM\\NGM.exe" "ngm://launch/" "-mode:pluglaunch" -SkipBuildPatchPrereq
    ```

---

#### `install`

```ansi
./nexon-plug install SETUP_EXE_PATH INSTALL_PATH

  넥슨플러그를 설치.

  SETUP_EXE_PATH        인스톨러 .exe 파일의 경로.
  INSTALL_PATH          넥슨플러그가 설치될 wine prefix의 경로.
                        주어진 경로가 wine prefix가 아닐 경우 새로 생성함.
```

[`Install_NGM.exe`](https://platform.nexon.com/NGM/Bin/Install_NGM.exe)로부터 넥슨플러그를 주어진 wine prefix에 설치합니다.
이때, wine prefix가 존재하지 않는 경우 새로 생성합니다.

##### `install` 상세

1. 주어진 디렉토리 `INSTALL_PATH`가 wine prefix인지 확인합니다.

1. `INSTALL_PATH`가 wine prefix가 아닌 경우 `env "WINEPREFIX=$INSTALL_PATH" wine "wineboot"`를 통해
새 wine prefix를 작성합니다.

1. `env "WINEPREFIX=$INSTALL_PATH" wine "$SETUP_EXE_PATH" "/install"`를 실행합니다.

---

#### `setup-desktop`

```ansi.
./nexon-plug setup-desktop [OPTION] PREFIX_PATH

  데스크톱 엔트리를 추가.

  PREFIX_PATH           넥슨플러그가 설치된 wine prefix의 경로.

  [OPTIONS]:
    -p, --proton        Proton 버전 이름, 또는 proton 바이너리가 있는 디렉토리 경로.
    -h, --help          이 메시지를 표시.
```

Application launcher(`krunner`, `rofi`, `tofi`, `dmenu`, `anyrun` 등)에서 실행할 수 있도록
[XDG Desktop Entry Specification](https://eode.pages.freedesktop.org/xdg-specs/desktop-entry-spec/desktop-entry-spec-latest.html)
을 따르는 데스크톱 엔트리를 추가합니다.

##### `setup-desktop` 상세

1. 스크립트를 `~/.local/bin`에 복사합니다.

1. 다음과 같은 `proton-NexonPlug.desktop` 파일을 `~/.local/bin/applications` 디렉토리에 작성합니다.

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

---

#### `update`

```ansi.
./nexon-plug update

  스크립트를 업데이트.
```

스크립트를 업데이트합니다.

##### `update` 상세

1. 스크립트가 존재하는 디렉토리가 git 리포지토리인 경우 `git clone`을 실행합니다.

2. 그 외의 경우엔 GitHub 리포지토리의 `main` 브랜치에서 스크립트를 읽어 덮어씁니다.
    > `setup-desktop`으로 생성된 `~/.local/bin/nexon-plug`를 업데이트할 때 유용합니다.

> [!Warning]
> [`bb76fbc`](https://github.com/XezolesS/linux-nexon-plug/commit/bb76fbcf0dff4c0f19f79d63507edf4255bd7542)
> 이전 버전은 아래 방법으로 업데이트를 진행해야합니다.
>
> ```bash
> cd ./linux-nexon-plug     # linux-nexon-plug의 git 리포지토리
> git pull
> cp ./nexon-plug.sh ~/.local/bin/nexon-plug
> ```

---

## TODO

- [ ] `zenity`를 통한 GUI 서포트
- [x] NGS, 넥슨플러그 그리드 등 퍼포먼스에 영향을 주는 기능들의 리눅스 환경에서의 영향 진단 및 대처
