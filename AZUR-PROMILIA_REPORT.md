# 아주르 프로밀리아 실행 보고서

## 테스트 사양

```ansi
   CPU       │ AMD Ryzen 9 9900X @ 5.66 GHz
  󰍛 GPU       │ AMD Radeon 610M
  󰍛 GPU       │ NVIDIA GeForce RTX 5070 Ti
   RAM       │ 11.91 GB / 60.46 GB (19.7%)
  󰣇 OS        │ Arch Linux x86_64
   Kernel    │ Linux 7.3.9-zen1-1-zen
```

Proton Version: `dwproton-11.0-17`  
umu-launcher Version: `umu-launcher version 1.4.4 (3.14.10 (main, Nov  4 2026, 18:21:50) [GCC 16.2.1 20260810])`

## 넥슨플러그, NGS 실행 영향

### 비교 게임 실행 상태

- `AzurPromilia_NGSKilled`: 넥슨플러그, NGS를 종료한 아주르 프로밀리아 세션.
- `AzurPromilia_NoOp`: 넥슨플러그, NGS를 종료하지 않은 아주르 프로밀리아 세션.

### 특이사항

- 각각의 세션 사이에는 게임 종료를 하지 않음.
- 5분간 필드에서 프레임 로그를 녹화함.
- 게임 내 그래픽 옵션은 **원본** 옵션임.
- Frame Generation 기술은 사용하지 않음.
- NGS를 종료한 게임은 수 분후 연결이 끊김. (12/11 패치의 영향인 것으로 보임)

### 결과

![AzurPromiliaAvgFpsPlot](./assets/AzurPromiliaAvgFpsPlot.png)

|Metric|`NoOp`|`NGSKilled`|
|-|-|--|
|Avg FPS|60.72|**61.51**|
|50% FPS|62.91|**63.54**|
|1% Low FPS|24.19|**28.23**|
|0.1% Low FPS|**8.68**|7.39|

NGS, 넥슨플러그를 종료한 세션이 근소하게 우위를 보이나,
평균 FPS 및 50% FPS는 비슷하며, 1% Low FPS가 비교적 큰 차이가 남.

CPU 및 GPU 사용률은 각각 15-20%, 40-70%로 두 세션 모두 비슷하게 측정됨.

결론적으로, NGS 및 넥슨플러그가 게임 성능에 크게 관여한다는 정황은 확인하지 못 함.

## 넥슨플러그 그리드 실행

현재까지의 프로세스 모니터링 중 `NxDownload` 실행 정황을 확인하지 못 함.
