# 05. Удалённые репозитории и GitHub

[← Назад](04-branches.md) · [К программе](../README.md) · [Далее →](06-team.md)

**Цель:** различать fetch, pull и push; настроить upstream и безопасно обработать отказ push.

Клонирование копирует историю, добавляет origin и настраивает отслеживание основной ветки; не создаёт удалённый репозиторий на сервере. Каталог назначения должен отсутствовать или быть пустым. origin — имя, не обязательный сервер; может быть несколько remote.

## Тренировка без интернета

Снаружи git-course-lab создай новый каталог для серверного репозитория. Продолжи в git-course-lab:

~~~bash
git init --bare --initial-branch=main ../course-remote.git
git remote add origin ../course-remote.git
git push -u origin main
git remote -v
git branch -vv
git clone ../course-remote.git ../course-peer
cd ../course-peer
git config --local user.name "Peer"
git config --local user.email "peer@example.invalid"
printf 'from peer\n' > peer.txt
git add peer.txt
git commit -m "docs: add peer notes"
git push
cd ../git-course-lab
git fetch origin
git log --oneline HEAD..origin/main
git merge --ff-only origin/main
cat peer.txt
~~~

fetch скачивает объекты и двигает удалённые отслеживаемые ссылки вроде origin/main; рабочее дерево сам по себе не обновляет. pull выполняет fetch и интеграцию (merge или rebase, в зависимости от настроек и флагов); в уроках предпочтителен явный git pull --ff-only, который откажет при расхождении. push отправляет выбранные коммиты и обновляет ссылки на сервере. Незакоммиченные правки не отправляются.

## Настоящий GitHub

1. Создай пустой репозиторий в аккаунте, если переносишь уже существующую локальную историю. Не добавляй автоматически README в пустой сервер, иначе придётся объединять две разные истории.
2. Для HTTPS используй GitHub CLI (gh auth login) или менеджер учётных данных/токен с минимальными правами. Пароль аккаунта не подходит для Git-операций. Для SSH: создай отдельный ключ при необходимости, добавь **публичную** часть в GitHub, проверь отпечаток хоста по официальной документации и подключение командой ssh -T git@github.com. Никогда не пересылай приватный ключ.
3. В своём реальном проекте задай корректный remote: git remote add origin <URL> или git remote set-url origin <URL>, если origin уже есть. Не меняй origin учебного репозитория на рабочий.
4. Проверь git remote -v и git branch --show-current; затем git push -u origin <имя-своей-ветки>. В следующих push можно опускать имя при настроенном upstream.

## Если push отклонён

Не делай force-push вслепую. Начни с git status, git fetch origin, git log --left-right --graph --oneline HEAD...origin/main (подставь нужную ветку). Если отстаёшь без своих дополнительных коммитов — git merge --ff-only origin/main. Если есть собственные коммиты и расхождение — согласуй merge/rebase, выполни тесты, затем обычный push. Отказ может быть вызван правилами защиты ветки, отсутствием прав или аутентификацией; форсирование их не исправляет.

[remote](https://git-scm.com/docs/git-remote) · [fetch](https://git-scm.com/docs/git-fetch) · [pull](https://git-scm.com/docs/git-pull) · [push](https://git-scm.com/docs/git-push) · [аутентификация GitHub](https://docs.github.com/en/authentication)
