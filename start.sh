#!/usr/bin/env bash
# 로컬 미리보기 서버를 백그라운드로 켠다. 끌 때는 ./stop.sh
set -euo pipefail

cd "$(dirname "$0")"
export PATH="$HOME/.local/share/gem/ruby/3.2.0/bin:$PATH"

PID_FILE=.server.pid
LOG_FILE=.server.log
URL=http://localhost:4000

if [[ -f $PID_FILE ]] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  echo "이미 켜져 있습니다: $URL (끄려면 ./stop.sh)"
  exit 0
fi
rm -f "$PID_FILE"

if ss -ltn 2>/dev/null | grep -q ':4000 '; then
  echo "4000번 포트를 다른 프로그램이 쓰고 있습니다. 다른 터미널에서 켠 서버가 있다면 먼저 꺼 주세요."
  exit 1
fi

setsid bundle exec jekyll serve --livereload >"$LOG_FILE" 2>&1 </dev/null &
echo $! >"$PID_FILE"

echo -n "서버를 켜는 중"
for _ in $(seq 1 60); do
  if curl -s -o /dev/null "$URL"; then
    echo
    echo "켜졌습니다: $URL"
    echo "글을 저장하면 자동으로 반영됩니다. _config.yml을 고쳤다면 ./stop.sh 후 ./start.sh"
    exit 0
  fi
  if ! kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
    echo
    echo "서버가 켜지지 못했습니다. 로그:"
    tail -20 "$LOG_FILE"
    rm -f "$PID_FILE"
    exit 1
  fi
  echo -n "."
  sleep 1
done

echo
echo "60초 안에 응답이 없습니다. 로그를 확인해 주세요: $LOG_FILE"
exit 1
