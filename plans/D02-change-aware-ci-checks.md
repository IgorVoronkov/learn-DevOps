# D02 — План: Change-aware CI checks

- **Этап** — [D02 Change-aware CI checks](../ROADMAP.md#d02-change-aware-ci-checks)
- **Статус** — В работе
- **Обновлён** — 2026-12-24
- **Ветка / PR** — `d02-change-aware-ci-checks` @ `450d48c`, PR [#6](https://github.com/IgorVoronkov/learn-DevOps/pull/6) — единственный итоговый PR, остаётся открытым до конца этапа
- **Окружение** — локальный репозиторий с установленными зависимостями в `front/` и `back/` (`npm ci`); GitHub-репозиторий `IgorVoronkov/learn-DevOps` публичный, Actions включён; VPS и NGINX на сервере в D02 не меняются

## Цель и критерии завершения

- Добавить переиспользуемый workflow (`workflow_call`), который запускает lint и тесты для одного сервиса.
- При изменениях независимо определять `front/**` и `back/**` и запускать проверки только для затронутых сервисов.
- Держать `main` защищённым: все изменения только через pull request, прямой push отклоняется.
- **Критерий завершения** — изменение только во front проверяет только `front/`, только в back — только `back/`, изменение обоих сервисов проверяет оба, изменение только документации пропускает проверки приложений.
- Поскольку в `main` изменения попадают только через PR, а в D02 используется один итоговый PR, четыре сценария проверяются в запусках проверок PR #6 на рабочей ветке. Финальный merge-коммит проверяет `push`-запуск на `main` для изменений без приложений.

## Решения и текущее состояние

- **Один итоговый PR** — пользователь хочет выполнить всю работу D02 в текущей ветке и влить PR (#6) один раз в конце. Промежуточных PR и отдельных сценарных веток нет.
- **Как проверяются сценарии в ветке** — push в `d02-change-aware-ci-checks` запускает `pull_request`-запуск в PR #6, и `dorny/paths-filter` сравнивает весь дифф ветки с `main`. Чтобы чисто проверить один сценарий: сделать сценарный коммит, запушить, записать запуск PR, затем вернуть ветку к базовому коммиту с одними workflow — `450d48c` (`git reset --hard 450d48c` + `git push --force-with-lease origin d02-change-aware-ci-checks`). Force-push в feature-ветку разрешён; ruleset ограничивает только `main`. Неотслеживаемый файл `plans/` переживает `git reset --hard`.
- **PR-only `main`** выбран пользователем. Репозиторий переведён из приватного в публичный, потому что приватные репозитории на бесплатном GitHub Free отклоняют branch protection и rulesets с HTTP 403; публичным репозиториям доступны rulesets и безлимитные стандартные минуты Actions.
- **Ruleset `Protect main`** — id `30417792`, active, target `refs/heads/main`: обязательный pull request с 0 обязательными ревью, обязательные проверки `Detect changes`, `Frontend`, `Backend` (skipped считается успехом), запрет удаления и `non_fast_forward`, `bypass_actors: []` (`current_user_can_bypass: never`).
- **Workflow** — `.github/workflows/ci.yml` запускается на `push` и `pull_request` в `main`, права `contents: read` и `pull-requests: read`; задана группа `concurrency` по ветке с отменой старых запусков только для `pull_request` (push в `main` не отменяется); job `changes` (`timeout-minutes: 5`) использует `dorny/paths-filter` (SHA коммита тега `v4.0.3`) без явного `base` (по умолчанию `main`, без warning на PR) и фильтрами `front/**`, `back/**`; job'ы `Frontend` и `Backend` независимо вызывают `.github/workflows/checks.yml` с `service: front|back`. `checks.yml` (`timeout-minutes: 10`) выполняет `npm ci`, `npm run lint`, `npm test` в каталоге сервиса на Node 22 с кэшем npm. Путь `.github/workflows/**` намеренно не добавлен в фильтры до merge PR #6: пока PR содержит сами workflow-файлы, они попадали бы в diff с `main` при каждом сценарии и мешали проверке `skipped`. Временные изменения триггеров workflow не нужны.
- **Правило подтверждений** — `git commit`, `git push` (включая force-push), `gh pr create`, `gh pr merge`, удаление веток и изменение настроек репозитория требуют показать точные команды и получить явное подтверждение пользователя.
- **Проверка перед продолжением** — `git status`, `git log --oneline -3`, `gh pr view 6`, `gh run list --limit 5`.

## Шаги

### Выполнено

- [x] **1. Проверить локальные команды lint и test**
  - `front/`: `npm ci`, `npm run lint` (0 ошибок), `npm test` (2 файла, 2 теста, vitest).
  - `back/`: `npm ci`, `npm run lint` (0 ошибок, 9 предупреждений `no-console`), `npm test` (3 набора, 23 теста, jest; база данных не требуется).
  - Локально Node v26.12.0; в CI зафиксирован Node 22, как в обоих Dockerfile.

- [x] **2. Добавить workflow и проверить синтаксис**
  - Добавлены `.github/workflows/checks.yml` и `.github/workflows/ci.yml`.
  - `actionlint` 1.7.12 и разбор YAML проходят без ошибок.

- [x] **3. Опубликовать ветку и открыть PR #6**
  - Репозиторий переведён в public (`gh repo edit ... --visibility public --accept-visibility-change-consequences`).
  - Коммит `450d48c` "Add change-aware CI workflow" запушен в `d02-change-aware-ci-checks`.
  - Создан PR #6: https://github.com/IgorVoronkov/learn-DevOps/pull/6
  - Evidence: PR-запуск [51571096197](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/51571096197) (`pull_request`) завершился с `Detect changes` success, `Frontend` skipped, `Backend` skipped (ожидаемо: изменены только файлы workflow).

- [x] **4. Защитить `main` через ruleset**
  - Ruleset `Protect main` создан через API (`id 30417792`, `enforcement: active`, `current_user_can_bypass: never`).
  - PR #6 показывает `mergeStateStatus: CLEAN`; обязательные проверки `Detect changes`, `Frontend`, `Backend` отображаются в PR.

### Осталось

- [ ] **5. Убедиться, что прямой push в `main` отклоняется**
  - Требуется подтверждение для попытки push. Убедиться, что в `git status` нет отслеживаемых изменений (неотслеживаемый `plans/` допустим).
  - Переключиться на актуальный `main`, создать пустой локальный коммит, попытаться запушить напрямую, убрать локальный коммит, вернуться в рабочую ветку:

    ```bash
    git switch main
    git pull --ff-only
    git commit --allow-empty -m "Test direct push protection"
    git push origin main    # ожидается ошибка
    git reset --mixed HEAD~1
    git switch d02-change-aware-ci-checks
    ```

  - Ожидание: удалённый репозиторий отклоняет обновление с ошибкой ruleset/protected branch; коммит не появляется в `main`. Записать точный фрагмент ошибки. Если push прошёл, остановиться и исправить ruleset перед продолжением.

- [ ] **6. Сценарий обоих сервисов в PR #6**
  - Требуется подтверждение для commit, push и force-push отката. Начать с чистого базового коммита `450d48c` в `d02-change-aware-ci-checks`.
  - Добавить короткую заметку "Checks" в `front/README.md` и `back/README.md` (например, `npm run lint`, `npm test`); закоммитить и запушить.

    ```bash
    git add front/README.md back/README.md
    git commit -m "Test both services change"
    git push
    gh pr checks 6 --watch --interval 5
    ```

  - Ожидаемый запуск PR #6: `Detect changes` success, `Frontend` success, `Backend` success (оба сервиса выполняют `npm ci`, lint, тесты). Не мёржить.
  - Записать id запуска PR и результаты проверок, затем вернуть ветку к чистому базовому коммиту с workflow:

    ```bash
    git reset --hard 450d48c
    git push --force-with-lease origin d02-change-aware-ci-checks
    ```

- [ ] **7. Сценарий только front с практикой падающего теста в PR #6**
  - Требуется подтверждение для commit, push, фиксирующего push и force-push отката. Начать с чистого базового коммита `450d48c`.
  - Добавить осмысленное изменение только во front (например, заметку "Checks" в `front/README.md`).
  - Временно сломать тест в `front/src/components/Header.test.jsx`, строка 7: заменить `'🛍️ IT-INCUBATOR'` на `'WRONG TEXT'`.
  - Запустить локально `cd front && npm test` и записать ошибку (ожидается сообщение Testing Library `Unable to find an element with the text: WRONG TEXT`).
  - Закоммитить, запушить, открыть проверки PR. Ожидаемый запуск PR #6: `Detect changes` success, `Frontend` падает на шаге Test, `Backend` skipped.
  - Посмотреть лог упавшего запуска Actions (`gh run list --branch d02-change-aware-ci-checks --event pull_request --limit 1 --json databaseId,status,conclusion`, затем `gh run view <run-id> --log-failed`) и сопоставить ошибку с локальным выводом.
  - Вернуть исходное ожидание в тесте, проверить, что `cd front && npm test` проходит, закоммитить и запушить исправление. Ожидаемый перезапуск PR #6: `Detect changes` success, `Frontend` success, `Backend` skipped.
  - Записать id упавшего и успешного запусков и совпавшую строку ошибки. Затем вернуть ветку:

    ```bash
    git reset --hard 450d48c
    git push --force-with-lease origin d02-change-aware-ci-checks
    ```

- [ ] **8. Сценарий только back в PR #6**
  - Требуется подтверждение для commit, push и force-push отката. Начать с чистого базового коммита `450d48c`.
  - Изменить `back/README.md` (например, отметить, что CI запускает lint и тесты на Node 22); закоммитить и запушить.
  - Ожидаемый запуск PR #6: `Detect changes` success, `Backend` success, `Frontend` skipped.
  - Записать id запуска PR и результаты проверок, затем вернуть ветку:

    ```bash
    git reset --hard 450d48c
    git push --force-with-lease origin d02-change-aware-ci-checks
    ```

- [ ] **9. Финализация docs-only, merge PR #6, проверка `push`-запуска в `main`**
  - Требуется подтверждение для commit, push, merge и удаления ветки. Начать с чистого базового коммита `450d48c`.
  - Обновить [ROADMAP.md](../ROADMAP.md): отметить чекбокс D02.
  - Обновить [PROGRESS.md](../PROGRESS.md): добавить `### D02 — Change-aware CI checks` в раздел "Verified results and learning notes" с `Result`, `Evidence`, `Learned`, `Practice`, `Review later` по всем собранным PR/run id; в "Current checkpoint" перевести этап на [D03 Image publishing](../ROADMAP.md#d03-image-publishing) со статусом `Pending`, окружением и одним конкретным следующим действием; актуализировать открытые вопросы и раздел repository setup (публичность, ruleset).
  - Обновить этот файл: отметить шаги 5–9 выполненными, заполнить таблицу evidence, убрать устаревшие шаги. Закоммитить документацию вместе с `plans/D02-change-aware-ci-checks.md` и запушить.
  - Ожидаемый запуск PR #6: только `Detect changes` success; `Frontend` и `Backend` skipped; PR остаётся доступным для merge, потому что skipped обязательные проверки считаются успешными.
  - Влить единственный итоговый PR и обновить локальный `main`:

    ```bash
    gh pr merge 6 --merge --delete-branch
    git switch main
    git pull --ff-only
    gh run list --branch main --event push --limit 1 --json databaseId,status,conclusion,headSha,url
    ```

  - Ожидаемый `push`-запуск в `main`: только `Detect changes` success; `Frontend` и `Backend` skipped (merge-коммит меняет только `.github/workflows/*`, `plans/*`, `ROADMAP.md`, `PROGRESS.md`). Записать id запуска.
  - Удалить оставшуюся локальную ветку, если она ещё есть (требуется подтверждение); убедиться, что `git status` чистый. Этап D02 завершён только после проверки этого запуска.

## Evidence, которое нужно собрать

| Сценарий | Ветка / PR | Запуск PR | `push`-запуск в `main` | Наблюдаемые job'ы |
|---|---|---|---|---|
| Только workflow (первый PR #6) | `d02-change-aware-ci-checks` / #6 | `51571096197` — success, front/back skipped | н/д | PR: только `Detect changes` |
| Отклонение прямого push | `main` | н/д | н/д | фрагмент ошибки: |
| Оба сервиса | `d02-change-aware-ci-checks` / #6 | | н/д | |
| Только front + падающий тест | `d02-change-aware-ci-checks` / #6 | | н/д | |
| Только back | `d02-change-aware-ci-checks` / #6 | | н/д | |
| Только документация (итоговый PR #6) | `d02-change-aware-ci-checks` / #6 | | | |
