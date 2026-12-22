#!/bin/sh
set -eu
cd "$(dirname "$0")"

if ! docker compose version >/dev/null 2>&1; then
    echo 'Нужен Docker с плагином Compose. См. раздел «Перед запуском» в README.' >&2
    exit 1
fi

# Сохраняем пароль только для нового стенда. У существующего он уже есть.
if [ ! -e .env ] && [ -z "${GRAFANA_PASSWORD:-}" ]; then
    password=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')
    if [ "${#password}" -ne 32 ]; then
        echo 'Не удалось создать пароль для Grafana.' >&2
        exit 1
    fi
    (umask 077; set -C; printf 'GRAFANA_PASSWORD=%s\n' "$password" > .env)
fi

docker compose up -d

printf '\nGrafana: http://127.0.0.1:3000/d/linux-lab/linux-lab\nЛогин: admin\n'
if [ -n "${GRAFANA_PASSWORD:-}" ]; then
    echo 'Пароль задан переменной GRAFANA_PASSWORD.'
elif [ -t 1 ]; then
    sed -n 's/^GRAFANA_PASSWORD=/Пароль: /p' .env
else
    echo 'Пароль сохранён в .env'
fi
