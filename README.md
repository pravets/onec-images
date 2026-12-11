# onec-images

![CodeRabbit Pull Request Reviews](https://img.shields.io/coderabbit/prs/github/pravets/onec-images?utm_source=oss&utm_medium=github&utm_campaign=pravets%2Fonec-images&labelColor=171717&color=FF570A&link=https%3A%2F%2Fcoderabbit.ai&label=CodeRabbit+Reviews)
![License](https://img.shields.io/github/license/pravets/oscript-images)
[![Telegram](https://telegram-badge.vercel.app/api/telegram-badge?channelId=@pravets_IT)](https://t.me/+GKGRmAwghxllYzIy)

Всё необходимое для сборки docker-образов с платформой 1С и сопутствующими инструментами.

Проект вдохновлён идеями [onec-docker](https://github.com/firstBitMarksistskaya/onec-docker). Но некоторые подходы переосмыслены. Например мне не трeбуются образы агента Jenkins, k8s, gitsync и я не планирую их делать и поддерживать, поэтому если они вам требуются, то рекомендую обратиться к [onec-docker](https://github.com/firstBitMarksistskaya/onec-docker). При этом мне нужна автоматизированная сборка в GitHub Actions и минимально возможное покрытие образов тестами.

## Оглавление

- [Как собрать образы](#как-собрать-образы)
    - [Сборка через GitHub Actions](#сборка-через-github-actions)
    - [Локальная сборка](#локальная-сборка)
- [1С:Исполнитель (executor)](#1сисполнитель)
- [1С:EDT (edt)](#1сedt)
- [1С:EDT CLI (edtcli)](#1сedt-cli)
- [1С:EDT MCP Server (edt-mcp-server)](#1сedt-mcp-server)
- [1С:EDT CodePilot1C MCP (edt-codepilot1c)](#1cedt-codepilot1c-mcp)
- [EDT vanessa-runner (edt-vrunner)](#edt-vanessa-runner-edt-vrunner)
- [1С:Платформа (onec-platform)](#1сплатформа-onec-platform)
- [vanessa-runner (vrunner)](#vanessa-runner-vrunner)
- [bsl-sonar-scanner-cli](#bsl-sonar-scanner-cli)
- [1С:Сервер взаимодействия (cs-*)](#1ссервер-взаимодействия-cs-)

## Как собрать образы

У вас есть 2 способа для сборки необходимых вам образов:

1. С помощью форка данного репозитория и сборки через [GitHub Actions](#сборка-через-github-actions) (предпочтительный вариант).
2. Клонирование и [локальная сборка](#локальная-сборка) на вашем компьютере. Сборка возможна только на ПК с ОС Linux.

[↑ Наверх](#onec-images)

### Сборка через GitHub Actions

1. Форкаем этот репозиторий.
2. Включаем GitHub Actions, если не включилось автоматически.
3. Пробрасываем в GitHub Actions необходимые секреты. В общем случае это:
    - `DOCKER_REGISTRY_URL` — адрес вашего приватного docker registry, куда будут запушены собранные образы.
    - `DOCKER_LOGIN` — логин для вашего registry.
    - `DOCKER_PASSWORD` — пароль для вашего registry.
4. Для образов, установщики, которых требуется скачать с сайта релизов также требуются:
    - `ONEC_USERNAME` — логин к сайту релизов 1С.
    - `ONEC_PASSWORD` — пароль к сайту релизов 1С.

5. "Навешиваем" нужные теги для триггера сборки. Если теги уже есть, предварительно их удаляем или пушим теги с --force. Теги можно "навешивать" на последний коммит или на последний релиз необходимого для сборки образа.
6. После завершения сборки получаем готовые образы в вашем registry.

[↑ Наверх](#onec-images)

### Локальная сборка

1. Клонируем репозиторий.
2. Копируем файл `.env.example` в `.env`.
3. Заполняем необходимые для сборки переменные среды в файле `.env`.
4. Запускаем скрипты для сборки нужных образов. Скрипты лежат в директории `src` и имеют имя вида `build-ОбразДляСборки.sh`.

[↑ Наверх](#onec-images)

## 1С:Исполнитель

Для сборки требуется также ключ API для скачивания установщика 1С:Исполнителя с сайта https://developer.1c.ru. Ключ необходимо записать в переменную среды/секрет `DEV1C_EXECUTOR_API_KEY`.

- Триггером для сборки в Actions является тег вида `executor_ВерсияДляСборки`, например `executor_3.0.2.2`.
- Для PR‑проверок добавлен workflow, который собирает и тестирует образ без публикации.

- Локальная сборка:
  1. Заполните `.env` значениями `DOCKER_REGISTRY_URL`, `DOCKER_LOGIN`, `DOCKER_PASSWORD`, `DEV1C_EXECUTOR_API_KEY`.
  2. Укажите версию Executor:
     - однократно в текущей сессии: `export EXECUTOR_VERSION=3.0.2.2`
     - либо инлайном при запуске: `EXECUTOR_VERSION=3.0.2.2 ./src/build-executor.sh`
  3. Запустите сборку: `./src/build-executor.sh`.

  - без публикации в реестр (локальная проверка):
    - один запуск: `PUSH_IMAGE=false EXECUTOR_VERSION=3.0.2.2 ./src/build-executor.sh`
    - либо через `.env`: `PUSH_IMAGE=false`

- Результат локальной сборки — образ с тегом `$DOCKER_REGISTRY_URL/executor:$EXECUTOR_VERSION`.

[↑ Наверх](#onec-images)

## 1С:EDT

Для сборки требуется доступ к сайту релизов 1С для скачивания установщика EDT. Данные учётной записи необходимо передать через переменные среды/секреты `ONEC_USERNAME` и `ONEC_PASSWORD`.

- В GitHub Actions, помимо общих секретов `DOCKER_REGISTRY_URL`, `DOCKER_LOGIN`, `DOCKER_PASSWORD`, добавьте:
  - `ONEC_USERNAME` — логин к сайту релизов 1С.
  - `ONEC_PASSWORD` — пароль к сайту релизов 1С.

- Триггер для сборки в Actions — тег вида `edt_ВерсияEDT`, например `edt_2024.1.3`.

- Локальная сборка:
  1. Заполните `.env` значениями `DOCKER_REGISTRY_URL`, `DOCKER_LOGIN`, `DOCKER_PASSWORD`, `ONEC_USERNAME`, `ONEC_PASSWORD`.
  2. Укажите версию EDT (поддерживаются мажорные версии с 2023 по 2026; версии ниже 2023 не поддерживаются, так как начиная с 2023 появилась `1cedtcli` и была упразднена `ring`):
     - однократно в текущей сессии: `export EDT_VERSION=2024.1.3`
     - либо инлайном при запуске: `EDT_VERSION=2024.1.3 ./src/build-edt.sh`
  3. Запустите сборку: `./src/build-edt.sh`.

- Результат локальной сборки — образ с тегом `$DOCKER_REGISTRY_URL/edt:$EDT_VERSION`.

- Память JVM:
  - В образе задана переменная окружения `EDT_JAVA_XMX` со значением по умолчанию `12g` (12 ГБ). Файл `1cedt.ini` сохраняет дистрибутивное значение `-Xmx4096m`.
  - Переменная используется нижестоящими образами (`edt-mcp-server` и др.). Подробнее см. в разделах соответствующих образов.
  - Общая информация об аргументах JVM: [документация 1С](https://its.1c.ru/db/edtdoc#content:10624:hdoc).

- Полезно знать:
  - Переменная `NO_CACHE=true` отключит кэш сборки.
  - Переменная `DOCKER_SYSTEM_PRUNE=true` перед сборкой очистит ненужные слои/объекты Docker.
  - Образ собирается с предустановленным [плагином запрета редактирования (Disable Editing Plugin)](https://github.com/Pravets/edt-editing). Плагин устанавливается из [update‑site плагина](https://pravets.github.io/edt-editing/update) в процессе сборки. Репозиторий update-site переопределяется переменной `EDT_EDITING_PLUGIN_REPOSITORY`, версия плагина — `EDT_DISABLE_EDITING_VERSION` (по умолчанию выбирается по версии EDT: 2023.x → 0.5.0, 2024.x–2026.1.x → 0.6.0, 2026.2.0+ → 0.7.0).
  - В образах EDT 2025.1 и новее плагин **1C:Workmate** (`com.e1c.edt.ai.feature.feature.group`) удаляется на этапе сборки через Eclipse p2 director.
  - Базовый образ `edt` собирается БЕЗ `ENTRYPOINT` для корректной работы в GitLab CI. Запуск `1cedtcli` выполняется явно (в производных образах, таких как `edtcli`, задаётся `ENTRYPOINT`).

Скрипт для локальной сборки — `build-edt.sh`.

[↑ Наверх](#onec-images)

## 1С:EDT CLI

Образ-обёртка над базовым `edt`, который добавляет `ENTRYPOINT` с `1cedtcli` и объявляет том `/edt`. Собирается одновременно с базовым образом EDT.

- Требования:
  - `DOCKER_REGISTRY_URL`, `DOCKER_LOGIN`, `DOCKER_PASSWORD` — доступ к приватному реестру, содержащему базовый образ `edt`.
  - `EDT_VERSION` — версия EDT, совпадает с базовым образом.

- Локальная сборка:
  1. Убедитесь, что в реестре доступен образ `edt:$EDT_VERSION`. Если образ отсутствует локально — скрипт авторизуется и попытается сделать `docker pull`. Если образа нет и в реестре — скрипт выполнит локальную сборку базового `edt` через `build-edt.sh`, а затем соберёт `edtcli`. При этом, если был собран образ `edt`, то он будет запушен, если пуш явно не запрещён при сборке `edtcli` через `PUSH_IMAGE=false`
  2. Запуск: `./src/build-edtcli.sh`

- Результат локальной сборки — образ с тегом `$DOCKER_REGISTRY_URL/edtcli:$EDT_VERSION`.

- Память JVM:
  - Файл `1cedt.ini` в образе содержит дистрибутивное значение `-Xmx4096m` (4 ГБ). Для увеличения памяти используйте опцию `-vmargs` согласно [документации 1C:EDT CLI](https://its.1c.ru/db/edtdoc#content:10608:hdoc).
  - Аргументы JVM, переданные через `-vmargs`, добавляются после аргументов из `1cedt.ini`, и JVM использует последнее значение `-Xmx`:
    ```bash
    # Задать 8 ГБ для импорта проекта
    docker run --rm $DOCKER_REGISTRY_URL/edtcli:2024.1.3 \
      -vmargs -Xmx8g \
      -command import --configuration-files /src --project /edt/my-project
    ```
  - Подробнее об аргументах JVM: [документация 1С](https://its.1c.ru/db/edtdoc#content:10624:hdoc).

[↑ Наверх](#onec-images)

## 1С:EDT MCP Server

Образ на базе `edt`, запускающий EDT через `xvfb` с установленным плагином [EDT-MCP](https://github.com/DitriXNew/EDT-MCP). Предоставляет MCP-сервер для LLM. Поддерживается EDT 2025.2.3 и выше.

- Требования:
  - `DOCKER_REGISTRY_URL`, `DOCKER_LOGIN`, `DOCKER_PASSWORD` — доступ к приватному реестру, содержащему базовый образ `edt`.
  - `EDT_VERSION` — версия EDT (>= 2025.2.3).
  - `EDT_MCP_VERSION` — версия плагина EDT-MCP (например `1.24.5`). Плагин устанавливается из [GitHub релизов проекта](https://github.com/DitriXNew/EDT-MCP/releases).

- Переменные окружения (runtime):
  - `MCP_SERVER_PORT` — порт MCP-сервера (по умолчанию `8765`).
  - `WORKSPACE_DIR` — путь к workspace (по умолчанию `/edt`).
  - `EDT_JAVA_XMX` — объём памяти JVM (по умолчанию `12g`). Значение передаётся в `-Xmx` при запуске EDT.

- Триггер для сборки в Actions — тег вида `edt-mcp-server_ВерсияEDT_ВерсияMCP`, например `edt-mcp-server_2025.2.3_1.24.5`.

- Локальная сборка:
  1. Убедитесь, что в реестре доступен образ `edt:$EDT_VERSION`. Если образ отсутствует — скрипт попытается сделать `docker pull`, а при неудаче выполнит локальную сборку через `build-edt.sh`.
  2. Запуск: `EDT_VERSION=2025.2.3 EDT_MCP_VERSION=1.24.5 ./src/build-edt-mcp-server.sh`

- Результат локальной сборки — образ с тегом `$DOCKER_REGISTRY_URL/edt-mcp-server:$EDT_VERSION`.

- Пример запуска:
  ```bash
  # Запуск с портом по умолчанию (8765)
  docker run -p 8765:8765 $DOCKER_REGISTRY_URL/edt-mcp-server:2025.2.3_1.24.5

  # Запуск с кастомным портом
  docker run -p 9999:9999 -e MCP_SERVER_PORT=9999 $DOCKER_REGISTRY_URL/edt-mcp-server:2025.2.3_1.24.5

  # Запуск с монтированием локального workspace
  docker run -p 8765:8765 -v /path/to/project:/edt $DOCKER_REGISTRY_URL/edt-mcp-server:2025.2.3_1.24.5
  ```

- Полезно знать:
  - При запуске entrypoint-скрипт автоматически создаёт workspace с MCP-конфигом (если конфиг ранее не был создан).
  - EDT запускается через Xvfb (виртуальный X-сервер).
  - Дополнительные аргументы можно передать через `CMD` (они передаются в `1cedt`).
  - Entrypoint автоматически применяет `EDT_JAVA_XMX` через `-vmargs -Xmx` при запуске `1cedt`. Для тестов или ограниченных сред можно снизить потребление памяти:
    ```bash
    docker run -e EDT_JAVA_XMX=4g -p 8765:8765 $DOCKER_REGISTRY_URL/edt-mcp-server:2025.2.3_1.24.5
    ```

[↑ Наверх](#onec-images)

## 1C:EDT CodePilot1C MCP

Образ на базе `edt`, запускающий 1C:EDT в headless-режиме с установленным плагином [CodePilot1C](https://github.com/ondysss/codepilot1c-edt). Предоставляет MCP HTTP-сервер на порту `8765` для подключения LLM-агентов напрямую к EDT — без графического интерфейса.

- Требования:
  - `DOCKER_REGISTRY_URL`, `DOCKER_LOGIN`, `DOCKER_PASSWORD` — доступ к приватному реестру, содержащему базовый образ `edt`.
  - `EDT_VERSION` — версия EDT (совпадает с базовым образом), например `2025.2.3`.
  - `EDT_CODEPILOT_VERSION` — версия плагина CodePilot1C (например `0.1.7.20260301-0607`). Плагин устанавливается из [GitHub-релизов проекта ondysss/codepilot1c-edt](https://github.com/ondysss/codepilot1c-edt/releases) через механизм p2 director.

- Триггер для сборки в Actions — тег вида `edt-codepilot1c_ВерсияEDT_ВерсияCodePilot`, например `edt-codepilot1c_2025.2.3_0.1.7.20260301-0607`.

- Локальная сборка:
  1. Убедитесь, что в реестре доступен образ `edt:$EDT_VERSION`. Если образ отсутствует локально — скрипт авторизуется и попытается сделать `docker pull`. Если образа нет и в реестре — скрипт выполнит локальную сборку базового `edt` через `build-edt.sh`, а затем соберёт `edt-codepilot1c`.
  2. Запустите сборку:
     ```bash
     EDT_VERSION=2025.2.3 EDT_CODEPILOT_VERSION=0.1.7.20260301-0607 ./src/build-edt-codepilot1c.sh
     ```
  - Без публикации в реестр:
    ```bash
    PUSH_IMAGE=false EDT_VERSION=2025.2.3 EDT_CODEPILOT_VERSION=0.1.7.20260301-0607 ./src/build-edt-codepilot1c.sh
    ```
  - Принудительная пересборка базового образа `edt` перед сборкой:
    ```bash
    FORCE_BUILD_BASE=true EDT_VERSION=2025.2.3 EDT_CODEPILOT_VERSION=0.1.7.20260301-0607 ./src/build-edt-codepilot1c.sh
    ```

- Результат локальной сборки — образ с тегом `$DOCKER_REGISTRY_URL/edt-codepilot1c:$EDT_VERSION_$EDT_CODEPILOT_VERSION`.

- Переменные окружения (runtime):
  - `WORKSPACE_DIR` — путь к workspace EDT (по умолчанию `/edt`).
  - `EDT_JAVA_XMX` — размер кучи JVM (по умолчанию `12g`). Применяется к параметру `-Xmx` в `1cedt.ini` при каждом старте контейнера.
  - `EDT_CODEPILOT_BEARERTOKEN` — Bearer-токен для аутентификации MCP API. Если не задан — при первом запуске автоматически генерируется с помощью `uuidgen` и записывается в `1cedt.ini`; сгенерированный токен выводится в лог-вывод. Если задан — значение переменной записывается (или обновляется) в `1cedt.ini`.

- Примеры запуска:
  ```bash
  # Запуск с автогенерацией Bearer-токена (токен будет выведен в логи)
  docker run -d -p 8765:8765 $DOCKER_REGISTRY_URL/edt-codepilot1c:2025.2.3_0.1.7.20260301-0607

  # Запуск с явным Bearer-токеном
  docker run -d -p 8765:8765 \
    -e EDT_CODEPILOT_BEARERTOKEN=my-secret-token \
    $DOCKER_REGISTRY_URL/edt-codepilot1c:2025.2.3_0.1.7.20260301-0607

  # Запуск с монтированием workspace и ограниченной памятью JVM
  docker run -d -p 8765:8765 \
    -e EDT_JAVA_XMX=4g \
    -e EDT_CODEPILOT_BEARERTOKEN=my-secret-token \
    -v /path/to/edt-workspace:/edt \
    $DOCKER_REGISTRY_URL/edt-codepilot1c:2025.2.3_0.1.7.20260301-0607
  ```

- Полезно знать:
  - EDT запускается в headless-режиме (`eclipse.ignoreApp=true`, `osgi.noShutdown=true`) — без GUI.
  - MCP-сервер по умолчанию принимает все мутации (`defaultMutationDecision=ALLOW`) и открывает весь инструментарий (`exposedTools=*`).
  - Параметры CodePilot прописаны статически в `1cedt.ini` во время сборки; runtime-переменные управляют только Bearer-токеном и `-Xmx`.
  - `FORCE_BUILD_BASE=true` — принудительно пересобрать базовый образ `edt` перед сборкой `edt-codepilot1c`.
  - `NO_CACHE=true` — отключить кэш сборки.
  - `DOCKER_SYSTEM_PRUNE=true` — предварительно очистить неиспользуемые слои/объекты Docker.

[↑ Наверх](#onec-images)

## EDT vanessa-runner (edt-vrunner)

Образ на базе `edt` с предустановленным vanessa-runner 3.x (канал `SNAPSHOT`). Предназначен для CI/CD-сценариев, где уже используется EDT и требуется vanessa-runner. В отличие от образа `vrunner`, здесь отсутствует серверная платформа 1С, поэтому команды, зависящие от `ibcmd` или информационной базы, недоступны.

- Требования:
  - `DOCKER_REGISTRY_URL`, `DOCKER_LOGIN`, `DOCKER_PASSWORD` — доступ к приватному реестру, содержащему базовый образ `edt`.
  - `EDT_VERSION` — версия EDT (совпадает с базовым образом), например `2025.2.3`.
  - `ONEC_USERNAME`, `ONEC_PASSWORD` — для пересборки базового образа `edt`, если он отсутствует в реестре.

- Триггер для сборки в Actions — тег вида `edt-vrunner_<EDT_VERSION>`, например `edt-vrunner_2025.2.3`.

- Локальная сборка:
  1. Убедитесь, что в реестре доступен образ `edt:$EDT_VERSION`. Если образ отсутствует — скрипт попытается сделать `docker pull`, а при неудаче выполнит локальную сборку через `build-edt.sh`.
  2. Запустите сборку:
     ```bash
     EDT_VERSION=2025.2.3 ./src/build-edt-vrunner.sh
     ```
  - Без публикации в реестр:
    ```bash
    PUSH_IMAGE=false EDT_VERSION=2025.2.3 ./src/build-edt-vrunner.sh
    ```
  - Принудительная пересборка базового образа `edt` перед сборкой:
    ```bash
    FORCE_BUILD_BASE=true EDT_VERSION=2025.2.3 ./src/build-edt-vrunner.sh
    ```

- Результат локальной сборки — образ с тегом `$DOCKER_REGISTRY_URL/edt-vrunner:$EDT_VERSION`.

- Примеры запуска:
  ```bash
  # Справка по vrunner
  docker run --rm $DOCKER_REGISTRY_URL/edt-vrunner:2025.2.3 --help

  # Проверка версии vanessa-runner
  docker run --rm $DOCKER_REGISTRY_URL/edt-vrunner:2025.2.3 version

  # Запуск произвольной команды vrunner
  docker run --rm $DOCKER_REGISTRY_URL/edt-vrunner:2025.2.3 <команда>
  ```

- Полезно знать:
  - `FORCE_BUILD_BASE=true` — принудительно пересобрать базовый образ `edt` перед сборкой `edt-vrunner`.
  - `NO_CACHE=true` — отключить кэш сборки.
  - `DOCKER_SYSTEM_PRUNE=true` — предварительно очистить неиспользуемые слои/объекты Docker.

[↑ Наверх](#onec-images)

## 1С:Платформа (onec-platform)

Для сборки требуется доступ к сайту релизов 1С для скачивания установщиков платформы. Данные учётной записи необходимо передать через переменные среды/секреты `ONEC_USERNAME` и `ONEC_PASSWORD`.

- Сборка в GitHub Actions (PR‑проверки):
  - Есть workflow `ci-onec-platform.yml`, который при изменении файлов в `src/onec-platform/*.Dockerfile` автоматически формирует матрицу версий и собирает соответствующие образы без публикации в реестр.
  - Секреты: `ONEC_USERNAME`, `ONEC_PASSWORD`.
  
- Сборка и публикация через GitHub Actions по тегу:
  - Триггером является тег вида `onec_platform_ВерсияПлатформы`, например `onec_platform_8.3.22.2557`.
  - После выпуска такого тега workflow соберёт и опубликует образ `onec-platform:$ONEC_VERSION` в указанный реестр.

- Локальная сборка:
  1. Заполните `.env` значениями `DOCKER_REGISTRY_URL`, `DOCKER_LOGIN`, `DOCKER_PASSWORD`, `ONEC_USERNAME`, `ONEC_PASSWORD`.
  2. Укажите версию платформы 1С (поддерживаются минорные ветки 8.3.20–8.3.27, 8.5.1, 8.5.4). Скрипт выбирает `Dockerfile` по первым трём компонентам версии: `8.3.22.x` → `src/onec-platform/8.3.22.Dockerfile`.
     - однократно в текущей сессии: `export ONEC_VERSION=8.5.1.1621`
     - либо инлайном при запуске: `ONEC_VERSION=8.5.1.1621 ./src/build-onec-platform.sh`
  3. Запустите сборку: `./src/build-onec-platform.sh`.

- Результат локальной сборки — образ с тегом `$DOCKER_REGISTRY_URL/onec-platform:$ONEC_VERSION`.

- Полезно знать:
  - `PUSH_IMAGE=false` — собрать без публикации в реестр.
  - `NO_CACHE=true` — отключить кэш сборки.
  - `DOCKER_SYSTEM_PRUNE=true` — предварительно очистить неиспользуемые слои/объекты Docker.
  - Секреты для скачивания установщиков передаются в сборку через BuildKit‑секреты, которые готовятся скриптом `scripts/prepare_onec_credentials.sh` на основе переменных `ONEC_USERNAME`/`ONEC_PASSWORD`.

[↑ Наверх](#onec-images)

## vanessa-runner (vrunner)

Проект поставляет два образа vanessa-runner:

- `vrunner` — актуальная версия vanessa-runner 3 (устанавливается из канала `SNAPSHOT`).
- `vrunner2` — стабильная версия vanessa-runner 2.6.1.

Оба образа создаются на базе `onec-platform` (onec-docker) и используют общие механизмы сборки.

- При сборке соответствующий скрипт (`src/build-vrunner.sh` или `src/build-vrunner2.sh`) сначала проверяет наличие базового образа локально (без префикса и с префиксом). Если образ не найден локально, скрипт попытается выполнить `docker pull` из реестра — но только если задан реальный `DOCKER_REGISTRY_URL` (в CI для fork'ов по умолчанию может использоваться безопасный префикс `local`, при котором pull не выполняется).
- Если базовый образ отсутствует и в реестре, скрипт автоматически вызовет `./src/build-onec-platform.sh` для локальной сборки базового образа `onec-platform:$ONEC_VERSION`. При включённом `PUSH_IMAGE=true` базовый образ будет также запушен в реестр.

Требования и ключевые переменные:
- `ONEC_VERSION` — версия платформы (например `8.3.27.1644`). Для tag-trigger сборок переменная вычисляется из имени тега (`vrunner_<ONEC_VERSION>` или `vrunner2_<ONEC_VERSION>`).
- `DOCKER_REGISTRY_URL`, `DOCKER_LOGIN`, `DOCKER_PASSWORD` — для доступа к приватному реестру.
- `ONEC_USERNAME`, `ONEC_PASSWORD` — для скачивания установщиков платформы в процессе сборки `onec-platform`.
- `PUSH_IMAGE` — если `false`, сборка не будет пушить итоговый образ (удобно для локальной проверки и PR).

Примеры:

Локальная сборка (с автоматическим созданием базового образа, если его нет):

```bash
# собрать vrunner на vanessa-runner 3
PUSH_IMAGE=false ONEC_VERSION=8.3.27.1644 ./src/build-vrunner.sh

# собрать vrunner2 на vanessa-runner 2.6.1
PUSH_IMAGE=false ONEC_VERSION=8.3.27.1644 ./src/build-vrunner2.sh
```

Сборка через GitHub Actions по тегу (пример):

1. Создайте нужный тег и запушьте его в репозиторий:
   - `vrunner_8.3.27.1644` — соберёт образ `vrunner` (vanessa-runner 3).
   - `vrunner2_8.3.27.1644` — соберёт образ `vrunner2` (vanessa-runner 2.6.1).
2. Workflow извлечёт `ONEC_VERSION` из тега и запустит соответствующий скрипт сборки. При необходимости будет предварительно собран и (если разрешён) запущен push базового `onec-platform`.

## bsl-sonar-scanner-cli

Образ на базе [sonarsource/sonar-scanner-cli](https://hub.docker.com/r/sonarsource/sonar-scanner-cli) с добавленными файлами синтакс-помощника 1С (`shcntx_*.hbk`, `shlang_*.hbk`) из образа `onec-platform`. Файлы копируются по тем же путям, что и в исходном образе (`/opt/1cv8/x86_64/$ONEC_VERSION/`). Нужен для анализа BSL-кода в SonarQube (диагностика Typo и т.п.).

- Версия `onec-platform` (источник hbk-файлов) **прибита молотком**: `8.3.27.2214` (последняя актуальная). Переопределяется через `ONEC_VERSION` при сборке — файлы нужны только из актуальной версии платформы, поэтому на каждый релиз платформы образ пересобирать не требуется.
- Версия `sonar-scanner-cli` — по умолчанию `12.1.0.3233_8.0.1`, переопределяется через `SONAR_SCANNER_VERSION`.

Примеры:

```bash
# локальная сборка без публикации (базовый onec-platform берётся локально или из реестра)
PUSH_IMAGE=false ./src/build-bsl-sonar-scanner-cli.sh

# с переопределением версии onec-platform и сканера
PUSH_IMAGE=false ONEC_VERSION=8.3.27.1859 SONAR_SCANNER_VERSION=12.1.0.3233_8.0.1 ./src/build-bsl-sonar-scanner-cli.sh
```

Сборка через GitHub Actions по тегу. Формат тега: `bsl-sonar-scanner-cli_<SONAR_SCANNER_VERSION>[-<ONEC_VERSION>]`, где `ONEC_VERSION` опционален (если не задан — берётся прибитая молотком версия). Разделитель `-`, т.к. в версии сканера встречается `_` (JRE-суффикс):

```bash
# сканер 12.1.0.3233_8.0.1, onec-platform = молоток (8.3.27.2214)
git tag bsl-sonar-scanner-cli_12.1.0.3233_8.0.1

# сканер + явная версия onec-platform
git tag bsl-sonar-scanner-cli_12.1.0.3233_8.0.1-8.3.27.1859
```

Тег Docker-образа повторяет git-тег: `bsl-sonar-scanner-cli:12.1.0.3233_8.0.1[-8.3.27.1859]`.

Теги вида `bsl-sonar-scanner-cli-v<N>` — маркеры релиза, сборку **не** запускают.

[↑ Наверх](#onec-images)

## 1С:Сервер взаимодействия (cs-*)

Семейство образов для **1С:Сервера взаимодействия** (Collaboration server, CS 30.x). Каждый компонент можно взять **встроенным** (контейнер из этого репозитория) или **внешним** (адрес из переменных окружения) — образы при этом не меняются.

### Состав

| Образ | Назначение | Порты |
|-------|------------|-------|
| `cs-base` | Базовый слой: JRE 11, компоненты CS, утилита `ring`, пользователь `cs` | — |
| `cs-server` | Сервер взаимодействия (WebSocket, административный REST, интеграция) | 8086, 8087, 8443, 8444 |
| `cs-hazelcast` | Hazelcast — кластерная координация | 5701 |
| `cs-elasticsearch` | Elasticsearch — полнотекстовый поиск | 9200, 9300 |
| `cs-site` | Сайт внешних пользователей (статика + nginx) | 80 |
| `cs-web-chat` | Web-chat (статика + nginx) | 80 |

### Что можно сделать встроенным или внешним

| Компонент | Встроенный вариант | Внешний вариант |
|-----------|--------------------|-----------------|
| PostgreSQL 15 | — (только внешняя) | `CS_DB_URL`, `CS_DB_USER`, `CS_DB_PASSWORD` |
| Hazelcast | `cs-hazelcast` | `CS_HAZELCAST_ADDRESSES` |
| Elasticsearch | `cs-elasticsearch` | `CS_ES_ADDRESSES` (порт **9300**) |
| S3-хранилище | RustFS (`--profile s3`) | `CS_S3_ENDPOINT` и ключи |
| Видеосвязь (Janus) | — (только внешняя) | `CS_MEDIA_SERVER_URL` |
| TURN/STUN | — (только внешний coturn) | `CS_TURN_URL` и учётные данные |
| Сайт внешних пользователей | `cs-site`, `cs-web-chat` | отключить профиль `site` |

### Сборка

Дистрибутив `1c_cs_<версия>_linux_x86_64.tar.gz` в репозитории не хранится: его скачивает [yard](https://github.com/yellow-hammer-studio/yard) в отдельной стадии `downloader` внутри Dockerfile — тот же загрузчик и тот же образ `sleemp/onec-installer-downloader`, что и для платформы 1С/EDT. yard не привязан к конкретным продуктам: он читает список приложений `releases.1c.ru/total` и фильтрует их по названию, поэтому для сервера взаимодействия используется `--app-filter "Сервер взаимодействия"` и `--distr-filter "Сервер взаимодействия (64-bit) Linux"`. Учётные данные передаются BuildKit-секретами (`ONEC_USERNAME`/`ONEC_PASSWORD`), а сам архив в слои образа не попадает.

`CS_VERSION` обязательна, а версия в имени скачанного архива сверяется с ней:

```bash
CS_VERSION=30.0.42 PUSH_IMAGE=false ./src/build-cs-base.sh
```

Сборка через GitHub Actions — по тегу `cs_<версия>`:

```bash
git tag cs_30.0.42
git push origin cs_30.0.42
```

В CI нужны секреты `ONEC_USERNAME` и `ONEC_PASSWORD` (они уже используются остальными образами). Фильтры при необходимости переопределяются build-аргументами `CS_YARD_APP_FILTER` и `CS_YARD_DISTR_FILTER`.

```bash
# порядок важен: cs-base нужен остальным
CS_VERSION=30.0.42 PUSH_IMAGE=false ./src/build-cs-base.sh
CS_VERSION=30.0.42 PUSH_IMAGE=false ./src/build-cs-hazelcast.sh
CS_VERSION=30.0.42 PUSH_IMAGE=false ./src/build-cs-elasticsearch.sh
CS_VERSION=30.0.42 PUSH_IMAGE=false ./src/build-cs-server.sh
CS_VERSION=30.0.42 PUSH_IMAGE=false ./src/build-cs-site.sh
CS_VERSION=30.0.42 PUSH_IMAGE=false ./src/build-cs-web-chat.sh
```

`cs-site` и `cs-web-chat` собираются из статики, которую установщик уже распаковал в образ `cs-base`, поэтому дистрибутив для них повторно не скачивается.

### Запуск стека

```bash
cd compose/cs
cp .env.example .env      # заполнить CS_DB_URL, пароли, адреса
docker compose up -d
docker compose --profile site --profile s3 up -d   # + сайт, web-chat и RustFS
```

Подробное руководство по эксплуатации — [compose/cs/README.md](compose/cs/README.md).

### Особенности реализации

- **systemd не используется.** Утилита `ring` умеет только создавать юниты systemd, поэтому конфигурация пишется через `ring` (как в руководстве 1С), а компонент запускается напрямую его лаунчером. В контейнере один процесс — один компонент.
- **`gawk` обязателен**: shell-обёртка `ring` использует `awk`-функцию `gensub`, которой нет в `mawk`.
- **Elasticsearch слушает 0.0.0.0** (по умолчанию компонент слушает только 127.0.0.1), данные и логи вынесены в `/var/cs`.
- **Регистрация зависимостей** (СУБД, S3, Janus, TURN) выполняется сервисом `init` через административный REST и идемпотентна: `CS_BOOTSTRAP=once|always|never`.
- **Пароль администратора** обязателен: `CS_ADMIN_PASSWORD`; значения по умолчанию в образе нет, без переменной подготовка контейнера завершается ошибкой.
- **Регистрация информационной базы** в сервере взаимодействия выполняется вручную внешней обработкой `CollaborationSystemRegister.epf` — это клиентская операция, в контейнерах она не автоматизируется (см. руководство, раздел 9.4).

[↑ Наверх](#onec-images)
