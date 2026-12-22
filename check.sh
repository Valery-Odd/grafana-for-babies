#!/bin/sh
set -eu
docker compose config -q
docker compose exec -T prometheus promtool check config /etc/prometheus/prometheus.yml
curl -fsS http://127.0.0.1:3000/api/health
curl -fsSG http://127.0.0.1:9090/api/v1/query --data-urlencode 'query=up{job="node"}' |
python3 -c 'import json,sys
rows=json.load(sys.stdin)["data"]["result"]
if not rows or rows[0]["value"][1]!="1": sys.exit("Нет ответа от экспортера. Проверь /targets")
print("\nOK: up = 1")'
