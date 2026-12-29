#!/usr/bin/env bash
# ./start.sh로 켠 로컬 미리보기 서버를 끈다.
set -uo pipefail

cd "$(dirname "$0")"

PID_FILE=.server.pid

if [[ ! -f $PID_FILE ]]; then
  echo "꺼져 있습니다."
  exit 0
fi

PID=$(cat "$PID_FILE")
if ! kill -0 "$PID" 2>/dev/null; then
  rm -f "$PID_FILE"
  echo "꺼져 있습니다."
  exit 0
fi

# setsid로 켰으므로 프로세스 그룹 전체(서버와 자식 프로세스)를 끈다.
kill -TERM -- "-$PID" 2>/dev/null || kill -TERM "$PID"
for _ in $(seq 1 10); do
  kill -0 "$PID" 2>/dev/null || break
  sleep 0.5
done
if kill -0 "$PID" 2>/dev/null; then
  kill -KILL -- "-$PID" 2>/dev/null || kill -KILL "$PID"
fi

rm -f "$PID_FILE"
echo "껐습니다."
