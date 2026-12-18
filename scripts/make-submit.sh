#!/usr/bin/env bash
# 20241476-김도훈-(2026-12-17)
# 제출할 파일을 submit/ 에 만든다: 이클립스 프로젝트 압축, React 소스 압축, SQL 덤프, 실행 방법.
# SQL 은 빈 MySQL 에 db/*.sql 을 넣고 뽑는다. 서비스에서 쓰는 DB 는 건드리지 않고, 실제 회원 정보도 들어가지 않는다. 체험 계정(db/seed-demo.sql)만 더한다.
# 사용법: scripts/make-submit.sh
set -euo pipefail
cd "$(dirname "$0")/.."
NAME=20241476_김도훈
OUT="$PWD/submit"
WORK="$(mktemp -d)"
DB="eumjal-dump-$$"
# 데이터를 메모리에만 두고 바깥 포트를 열지 않는다. 끝나면 컨테이너째 사라진다
trap 'docker rm -fv "$DB" >/dev/null 2>&1 || true; rm -rf "$WORK"' EXIT

[ -z "$(git status --porcelain -- src frontend db pom.xml .project .classpath .settings)" ] || echo "커밋하지 않은 변경이 함께 들어갑니다" >&2
rm -rf "$OUT" && mkdir -p "$OUT"

echo "1. SQL 덤프"
docker run -d --name "$DB" --network none --tmpfs /var/lib/mysql -e MYSQL_ALLOW_EMPTY_PASSWORD=1 mysql:8.4 >/dev/null
sql() { docker exec -i "$DB" mysql -uroot --default-character-set=utf8mb4 "$@"; }
# 처음에는 준비용 서버가 켜졌다 꺼지므로, 진짜 서버(3306)가 답할 때까지 기다린다
for _ in $(seq 90); do docker exec "$DB" mysqladmin -uroot -h127.0.0.1 ping >/dev/null 2>&1 && break; sleep 1; done
# seed-demo.sql 은 세트와 곡 번호를 그대로 적어 두었으므로 seed-sets-more.sql 보다 먼저 넣는다
cat db/schema.sql db/seed.sql db/seed-sets.sql db/seed-demo.sql db/seed-sets-more.sql | sql
tables="$(sql -N -e "SELECT GROUP_CONCAT(table_name ORDER BY table_name) FROM information_schema.tables WHERE table_schema = 'eumjal'")"
sums() { sql -N eumjal -e "CHECKSUM TABLE $tables"; }
before="$(sums)"
{
  echo "-- 20241476-김도훈-(2026-12-17)"
  echo "-- 음잘알 DB 덤프(MySQL 8.0.19 이상). DB 만들기, 테이블 18개, 기본 세트 19개, 봇, 체험 계정(demo, demoadmin)이 들어 있다."
  echo "-- 다시 실행하면 eumjal DB 의 테이블을 지우고 처음 상태로 만든다."
  docker exec "$DB" mysqldump -uroot --databases eumjal --default-character-set=utf8mb4 --set-gtid-purged=OFF --no-tablespaces --skip-dump-date
} > "$OUT/eumjal_dump.sql"
sql -e "DROP DATABASE eumjal"
sql < "$OUT/eumjal_dump.sql"
[ "$before" = "$(sums)" ] || { echo "덤프를 다시 넣은 결과가 원본과 다릅니다" >&2; exit 1; }
echo "   테이블 $(tr ',' '\n' <<< "$tables" | wc -l)개, 빈 DB 에 다시 넣어 내용이 같음"

echo "2. 이클립스 프로젝트"
mkdir "$WORK/eumjal"
git ls-files -z -- . ':!docs/design' ':!docs/screenshots' ':!docs/submit' ':!docs/report' ':!docs/prompt-log.md' ':!scripts/deploy' \
  | tar --null -T - -cf - docs/design/design-spec.md | tar -xf - -C "$WORK/eumjal"
cp "$OUT/eumjal_dump.sql" "$WORK/eumjal/db/"
cat > "$WORK/eumjal/src/main/resources/eumjal.env" <<'ENV'
# 20241476-김도훈-(2026-12-17)
# MySQL 접속 정보. DB_PASSWORD 에 내 컴퓨터의 MySQL 비밀번호를 적는다.
DB_URL=jdbc:mysql://localhost:3306/eumjal?serverTimezone=Asia/Seoul&allowPublicKeyRetrieval=true
DB_USER=root
DB_PASSWORD=
ENV
(cd "$WORK" && zip -qr "$OUT/eumjal_이클립스_$NAME.zip" eumjal)

echo "3. React 소스"
mkdir "$WORK/eumjal-react"
(cd frontend && git ls-files -z | tar --null -T - -cf - | tar -xf - -C "$WORK/eumjal-react")
(cd "$WORK" && zip -qr "$OUT/eumjal-react_소스_$NAME.zip" eumjal-react)

cp docs/submit/실행방법.pdf "$OUT/이클립스_실행방법.pdf"
ls -lh "$OUT" | awk 'NR > 1 {print "   " $5 "  " $9}'
