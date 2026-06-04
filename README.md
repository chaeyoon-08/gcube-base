# gcube-base

gcube GPU 플랫폼용 베이스 이미지. 공식 이미지(`pytorch/pytorch`, `nvidia/cuda`)에 gcube 공통 설정만 얹어, GitHub Actions matrix로 ghcr 에 일괄 빌드합니다.

## 두 계열

| 계열 | 이미지 이름 | 부모(FROM) | 내용 |
|---|---|---|---|
| PyTorch | `gcube-base-pytorch-<torch>-cuda<cuda>` | `pytorch/pytorch` | PyTorch·CUDA·cuDNN·Python 포함 |
| 깡통(CUDA) | `gcube-base-cuda<cuda>-ubuntu<ubuntu>` | `nvidia/cuda` | CUDA 만 포함, 프레임워크 없음 |

버전 조합은 이미지 이름으로 구분하고, 태그는 `runtime` / `devel` 두 종만 둡니다.

```
ghcr.io/<org>/gcube-base-pytorch-2.11-cuda13.0:runtime
ghcr.io/<org>/gcube-base-cuda13.0-ubuntu24.04:devel
```

ghcr 패키지는 이름별로 17개로 갈리며, `LABEL org.opencontainers.image.source` 로 모두 `gcube-base` repo 아래 묶입니다.

## 라인업 (이미지 17개 × 2 태그 = 34개)

### PyTorch — `gcube-base-pytorch-<torch>-cuda<cuda>`

| PyTorch \ CUDA | 12.6 | 12.8 | 13.0 |
|---|:---:|:---:|:---:|
| 2.8 | O | O | — |
| 2.9 | O | O | O |
| 2.10 | O | O | O |
| 2.11 | O | O | O |

- 11 이미지 × {runtime, devel} = 22개
- 2.8 은 공식 13.0 이미지가 없어 제외(2.8 의 최신 CUDA 는 12.9, 12.9 는 미사용).
- Ubuntu 는 공식 이미지에 고정(종속).

### 깡통 — `gcube-base-cuda<cuda>-ubuntu<ubuntu>`

| 축 | 값 |
|---|---|
| CUDA | 12.6, 12.8, 13.0 |
| Ubuntu | 22.04, 24.04 |

- 6 이미지 × {runtime, devel} = 12개
- 깡통은 부모 이미지를 직접 고르므로 Ubuntu 도 선택 (22.04 = Python 3.10, 24.04 = Python 3.12).

`latest` 태그는 두지 않습니다. 이름으로 환경을 고르고 runtime/devel 만 선택합니다.

## 공통 설정 (모든 이미지)

1. 시스템 유틸: `git`, `curl`, `wget`, `vim`, `tmux`, `htop`, `ca-certificates`
2. 작업 디렉토리 `/workspace`
3. 캐시 경로: `HF_HOME=/workspace/.cache/huggingface`, `PIP_CACHE_DIR=/workspace/.cache/pip`
4. entrypoint: git 정보를 환경변수로 받아 자동 설정(전부 옵션), 이후 `exec "$@"` 로 본래 CMD 실행

공식 이미지의 PyTorch·CUDA·Python 은 건드리지 않습니다.

## 계열별 차이

| 항목 | PyTorch | 깡통 |
|---|---|---|
| 부모 이미지 | `pytorch/pytorch` | `nvidia/cuda` (cudnn 포함) |
| Python | 공식 이미지 그대로 | 직접 설치 (`python3`, `python3-pip`, `python3-venv`) |
| pip 최신화 | 안 함 (원본 보존) | 함 (`--break-system-packages`) |
| Ubuntu 선택 | 불가 (종속) | 가능 (22.04 / 24.04) |
| PyTorch | 포함 | 미포함 |

## 사용 예

```dockerfile
FROM ghcr.io/<org>/gcube-base-pytorch-2.11-cuda13.0:runtime
RUN pip install ...
```

gcube 워크로드로 직접 띄울 때는 이미지명을 입력하고, 작업 볼륨을 `/workspace` 에 마운트합니다.

## 환경변수 (git 자동 설정, 전부 선택)

| 변수 | 기본값 | 설명 |
|---|---|---|
| `GIT_USER_NAME` | — | 커밋 작성자 이름 |
| `GIT_USER_EMAIL` | — | 커밋 작성자 이메일 |
| `GIT_TOKEN` | — | PAT. private repo clone/push 인증 |
| `GIT_HOST` | `github.com` | git 호스트 |
| `GIT_USERNAME` | `git` | 인증 계정명 |

값을 넣지 않으면 해당 설정을 건너뜁니다. `GIT_TOKEN` 은 최소 권한·짧은 만료·전용 토큰으로 발급하세요. 자격증명은 `~/.git-credentials`(`/workspace` 밖, 권한 600)에 저장됩니다.

## 빌드

- **ghcr (자동)**: `main` 푸시 또는 수동 실행 시 matrix 가 34개를 빌드·푸시 (`.github/workflows/build.yml`).
- **Docker Hub (수동)**:

```bash
docker pull ghcr.io/<org>/gcube-base-pytorch-2.11-cuda13.0:runtime
docker tag  ghcr.io/<org>/gcube-base-pytorch-2.11-cuda13.0:runtime \
            chaeyoon08/gcube-base-pytorch-2.11-cuda13.0:runtime
docker push chaeyoon08/gcube-base-pytorch-2.11-cuda13.0:runtime
```

### 빌드 시 확인

- `build.yml` 의 패치버전 매핑(예: 2.9→2.9.1, 13.0→13.0.1)이 Docker Hub 에 실재하는지.
- `build-essential` 은 devel 에만 포함, runtime 에는 없음.
- Ubuntu 24.04 깡통에서 사용자가 pip 설치 시 `--break-system-packages` 필요할 수 있음.