#!/bin/bash

SOURCE="$HOME/"
DEST="/tmp/backup"
LOGGER_TAG="backup-home"
LOCKFILE="/tmp/backup-home.lock"

log() {
    local status="$1"
    local message="$2"
    logger -t "$LOGGER_TAG" -p "user.$status" "$message"
}

if [ -f "$LOCKFILE" ]; then
    log "warning" "Предыдущая копия ещё выполняется, пропуск запуска"
    exit 1
fi
trap 'rm -f "$LOCKFILE"' EXIT
touch "$LOCKFILE"

mkdir -p "$DEST"

rsync -a --delete --checksum --exclude='.*/' "$SOURCE" "$DEST"
EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    log "notice" "Резервное копирование успешно завершено: $SOURCE -> $DEST"
else
    log "err" "Ошибка резервного копирования (код: $EXIT_CODE): $SOURCE -> $DEST"
fi

exit $EXIT_CODE
