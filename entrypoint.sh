#!/usr/bin/env bash
# gcube-base 공통 entrypoint
# git 정보를 환경변수로 받아 자동 설정한다. 전부 선택(optional) — 값이 없으면 건너뛴다.
# 마지막에 exec "$@" 로 본래 CMD(또는 상위 이미지 CMD)를 그대로 실행한다.

set -e

# [옵션] git 커밋 작성자 정보
if [ -n "$GIT_USER_NAME" ]; then
  git config --global user.name "$GIT_USER_NAME"
fi
if [ -n "$GIT_USER_EMAIL" ]; then
  git config --global user.email "$GIT_USER_EMAIL"
fi

# [옵션] git 인증 토큰 — private repo clone/push
#   GIT_TOKEN     : PAT (최소 권한·짧은 만료·전용 토큰 권장)
#   GIT_HOST      : 기본 github.com (gitlab.com 등 지정 가능)
#   GIT_USERNAME  : 기본 git (계정명 지정 가능)
# 자격증명은 /workspace(볼륨) 밖 홈에만 저장하고 권한을 잠근다.
if [ -n "$GIT_TOKEN" ]; then
  HOST="${GIT_HOST:-github.com}"
  USER="${GIT_USERNAME:-git}"
  git config --global credential.helper store
  echo "https://${USER}:${GIT_TOKEN}@${HOST}" > ~/.git-credentials
  chmod 600 ~/.git-credentials
fi

# 본래 명령 실행 (상위 이미지/사용자 CMD 그대로)
exec "$@"