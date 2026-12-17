#!/usr/bin/env bash
# 20241476-김도훈-(2026-12-17)
# WAR 를 만들어 Tomcat 11 로 띄운다. 설치본은 건드리지 않고 .run/tomcat 에서 돌린다.
# 사용법: scripts/run-local.sh [start|stop]
set -euo pipefail
cd "$(dirname "$0")/.."
export CATALINA_HOME="${CATALINA_HOME:-$HOME/.local/opt/tomcat11}"
export CATALINA_BASE="$PWD/.run/tomcat"
export CATALINA_PID="$CATALINA_BASE/tomcat.pid"
MVN="${MVN:-$HOME/.local/opt/maven/bin/mvn}"
PORT=18490
# 개발 서버는 운영과 DB 를 같이 쓴다. 켤 때 운영에서 열린 방을 닫힌 것으로 적지 않게 한다
export EUMJAL_SHARED_DB=true

stop() {
  if [ -f "$CATALINA_PID" ]; then
    "$CATALINA_HOME/bin/catalina.sh" stop 20 -force >/dev/null
  fi
}

case "${1:-start}" in
  stop) stop ;;
  start)
    "$MVN" -q package
    stop
    mkdir -p "$CATALINA_BASE"/{conf,logs,temp,webapps,work}
    cp "$CATALINA_HOME"/conf/*.{xml,properties,policy} "$CATALINA_BASE/conf/" 2>/dev/null || true
    sed -i -e 's/port="8005"/port="18406"/' -e "s/port=\"8080\"/port=\"$PORT\" address=\"127.0.0.1\"/" "$CATALINA_BASE/conf/server.xml"
    rm -rf "$CATALINA_BASE/webapps/eumjal"
    cp target/eumjal.war "$CATALINA_BASE/webapps/"
    "$CATALINA_HOME/bin/catalina.sh" start >/dev/null
    for _ in $(seq 60); do
      if curl -sf "http://localhost:$PORT/eumjal/api/health"; then echo; echo "http://localhost:$PORT/eumjal/"; exit 0; fi
      sleep 0.5
    done
    echo "서버가 뜨지 않았습니다. $CATALINA_BASE/logs 를 확인하세요." >&2
    exit 1 ;;
  *) echo "사용법: $0 [start|stop]" >&2; exit 2 ;;
esac
