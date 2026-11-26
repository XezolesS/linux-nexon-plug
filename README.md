# Linux Nexon Plug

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
- `steam`, Proton 실행용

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

*추가예정*

### `install`

*추가예정*

### `setup-desktop`

*추가예정*
