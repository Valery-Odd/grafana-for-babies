#!/bin/sh
set -eu
cd "$(dirname "$0")"

if ! docker compose version >/dev/null 2>&1; then
    echo 'Нужен Docker с плагином Compose. См. раздел «Перед запуском» в README.' >&2
    exit 1
fi

docker compose up -d

printf '\nGrafana: http://127.0.0.1:3000/d/linux-lab/linux-lab\nЛогин: admin\n'
if [ -n "${GRAFANA_PASSWORD:-}" ] || grep -qE '^[[:space:]]*GRAFANA_PASSWORD=.' .env 2>/dev/null; then
    echo 'При первом запуске используется пароль из GRAFANA_PASSWORD.'
else
    echo 'Пароль для нового стенда: admin'
fi
echo 'Если уже менял пароль в Grafana, используй свой.'
