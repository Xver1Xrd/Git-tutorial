# Шпаргалка Git

[К курсу](README.md)

## Сначала посмотри

| Задача | Команда |
| :-- | :-- |
| Текущая ветка и статус | git status -sb |
| Изменения вне индекса | git diff |
| Изменения в индексе | git diff --staged |
| Граф истории | git log --graph --oneline --decorate --all |
| Последний коммит | git show HEAD |
| Оригинал файла в HEAD | git show HEAD:path/to/file |
| Список серверов | git remote -v |
| Отслеживание веток | git branch -vv |
| Локальная история ссылок | git reflog |

## Обычный цикл

| Задача | Команда |
| :-- | :-- |
| Инициализация | git init -b main |
| Клон | git clone URL |
| Добавить файл | git add -- file |
| Выбрать фрагменты | git add -p |
| Коммит | git commit -m "message" |
| Новая ветка | git switch -c feature/name |
| Сменить ветку | git switch main |
| Скачать изменения | git fetch origin |
| Обновиться без merge-коммита | git pull --ff-only |
| Отправить ветку и настроить upstream | git push -u origin feature/name |
| Слияние | git merge feature/name |
| Применить один коммит | git cherry-pick SHA |
| Удалить интегрированную локальную ветку | git branch -d feature/name |

## Отмена и диагностика

| Задача | Команда / осторожность |
| :-- | :-- |
| Убрать из индекса | git restore --staged -- file |
| Снять правки с диска | git restore -- file (теряет unstaged) |
| Отменить опубликованный коммит | git revert SHA |
| Прекратить слияние | git merge --abort |
| Прекратить rebase | git rebase --abort |
| Прекратить cherry-pick | git cherry-pick --abort |
| Отложить незавершённую работу | git stash push -u -m "name" |
| Вернуть отложенную работу | git stash apply stash@{0} |
| Спасти коммит из reflog | git branch rescue SHA |
| Поиск изменения | git log -S 'text' -- file |
| Строки и история | git blame -- file |
| Просмотр очистки | git clean -nd |
| Релизный тег | git tag -a v1.0.0 -m "Release" |
| Бинарный поиск ошибки | git bisect start, bad, good, reset |

Не запускай reset --hard, clean -fdx, branch -D, force-push без конкретной причины, резервной копии и проверки выбранных ссылок. Если не уверен, остановись на status/diff/log.

Справка: git help <команда> или [git-scm.com/docs](https://git-scm.com/docs).
