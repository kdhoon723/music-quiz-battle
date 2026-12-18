#!/usr/bin/env bash
# 20241476-김도훈-(2026-12-17)
# 운영 서버를 설치하거나 새 버전으로 바꾼다. 테스트가 실패하면 지금 도는 서버는 그대로 둔다.
# 새 버전으로 바꾸면 하던 판은 사라진다.
# 사용법: EUMJAL_ENV=<DB 접속 파일 경로> scripts/deploy/install.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${EUMJAL_ENV:?DB 접속 파일 경로를 EUMJAL_ENV 로 알려 주세요}"
[ -r "$EUMJAL_ENV" ] || { echo "DB 접속 파일을 읽을 수 없습니다" >&2; exit 1; }
HOME_DIR="${CATALINA_HOME:-$HOME/.local/opt/tomcat11}"
BASE="$PWD/.prod/tomcat"
JAVA="${JAVA_HOME:-/usr/lib/jvm/java-21-openjdk-amd64}"
UNIT="$HOME/.config/systemd/user/eumjal.service"
TUNNEL="${EUMJAL_TUNNEL:-cloudflared-kdhoon-me}"
TUNNEL_IP=$(docker inspect -f '{{(index .NetworkSettings.Networks "kdhoon-public").IPAddress}}' "$TUNNEL" 2>/dev/null || true)
[ -n "$TUNNEL_IP" ] || { echo "터널 컨테이너 $TUNNEL 의 주소를 찾지 못했습니다" >&2; exit 1; }
ADDRESS=http://172.17.0.1:8797

"${MVN:-$HOME/.local/opt/maven/bin/mvn}" -q package

mkdir -p "$BASE"/{conf,temp,webapps,work,logs} "$(dirname "$UNIT")"
chmod 700 .prod
cp "$HOME_DIR"/conf/{web.xml,catalina.properties,context.xml} scripts/deploy/logging.properties "$BASE/conf/"
mkdir -p "$BASE/conf/Catalina/localhost"
cp scripts/deploy/rewrite.config "$BASE/conf/Catalina/localhost/"
sed "s/TUNNEL_IP/${TUNNEL_IP//./\\\\.}/" scripts/deploy/ROOT.xml > "$BASE/conf/Catalina/localhost/ROOT.xml"
(umask 077; sed "s/SHUTDOWN_WORD/$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')/" scripts/deploy/server.xml > "$BASE/conf/server.xml")
sed -e "s|@CATALINA_HOME@|$HOME_DIR|g" -e "s|@CATALINA_BASE@|$BASE|g" -e "s|@JAVA_HOME@|$JAVA|g" \
    -e "s|@EUMJAL_ENV@|$EUMJAL_ENV|g" scripts/deploy/eumjal.service > "$UNIT"

systemctl --user daemon-reload
systemctl --user stop eumjal
rm -rf "$BASE/webapps/ROOT"
cp target/eumjal.war "$BASE/webapps/ROOT.war"
systemctl --user enable --quiet eumjal
systemctl --user start eumjal

for _ in $(seq 60); do
  if curl -sf "$ADDRESS/api/health"; then echo; echo "$ADDRESS 에서 돌고 있습니다"; exit 0; fi
  sleep 0.5
done
echo "서버가 뜨지 않았습니다. journalctl --user -u eumjal -n 50 을 확인하세요." >&2
exit 1
