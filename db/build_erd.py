# 20241476-김도훈-(2026-12-17)
"""schema.sql 을 읽어 docs/db/erd.mmd(Mermaid ERD)를 만든다. 스키마를 고치면 다시 실행한다."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sql = (ROOT / "db" / "schema.sql").read_text(encoding="utf-8")
entities, relations = [], []
for name, body in re.findall(r"CREATE TABLE (\w+) \(\n(.*?)\n\) COMMENT", sql, re.S):
    lines = [line.strip().rstrip(",") for line in body.split("\n")]
    pk = re.search(r"PRIMARY KEY \((.*?)\)", body).group(1).split(", ")
    fks = re.findall(r"FOREIGN KEY \((\w+)\) REFERENCES (\w+)", body)
    uniques = {cols for cols in re.findall(r"UNIQUE KEY \w+ \((\w+)\)", body)}
    nullable = set()
    entity = [f"  {name} {{"]
    for line in lines:
        col = re.match(r"([a-z]\w*)\s+([A-Z]+(?:\(\d+\))?)", line)
        if not col:
            continue
        column, kind = col.groups()
        if "NOT NULL" not in line:
            nullable.add(column)
        keys = [k for k, on in (("PK", column in pk), ("FK", column in dict(fks)), ("UK", column in uniques)) if on]
        entity.append(f"    {kind} {column} {','.join(keys)}".rstrip())
    entities += entity + ["  }"]
    for column, target in fks:
        left = "|o" if column in nullable else "||"
        right = "o|" if pk == [column] else "o{"
        relations.append(f"  {target} {left}--{right} {name} : {column}")
out = ROOT / "docs" / "db" / "erd.mmd"
out.write_text("erDiagram\n" + "\n".join(relations + entities) + "\n", encoding="utf-8")
print(out, len(re.findall("CREATE TABLE", sql)), "tables", len(relations), "relations")
