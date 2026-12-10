#!/bin/bash

# Путь к .env файлу (по умолчанию в текущей директории)
ENV_FILE=".env"

# Проверяем, существует ли файл
if [ ! -f "$ENV_FILE" ]; then
    echo "Файл $ENV_FILE не найден."
    exit 1
fi

# Загружаем переменные окружения из .env файла.
# Уже заданные переменные окружения имеют приоритет над значениями из .env.
while IFS='=' read -r key value || [[ -n "$key" ]]; do
    # Убираем CR от Windows-окончаний строк
    value="${value%$'\r'}"
    # Пропускаем пустые строки, комментарии и строки без '='
    [[ -z "$key" || "$key" =~ ^[[:space:]]*# ]] && continue
    [[ "$key" != *'='* && -z "$value" ]] && continue
    key="${key#"${key%%[![:space:]]*}"}"
    key="${key%"${key##*[![:space:]]}"}"
    [[ "$key" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] || continue

    if [[ -z "${!key+x}" ]]; then
        # Убираем необязательные кавычки вокруг значения
        if [[ "$value" =~ ^\".*\"$ || "$value" =~ ^\'.*\'$ ]]; then
            value="${value:1:${#value}-2}"
        fi
        export "$key=$value"
    fi
done < "$ENV_FILE"

echo "Переменные окружения загружены из $ENV_FILE"