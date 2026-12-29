# 03. История и сравнение версий

[← Назад](02-commits.md) · [К программе](../README.md) · [Далее →](04-branches.md)

**Цель:** читать историю без изменений файлов, находить автора, причину и объём изменения.

~~~bash
git log --oneline --graph --decorate --all
git log -3 --stat
git log -- app.conf
git show HEAD
git show HEAD:app.conf
git diff HEAD~1 HEAD
~~~

HEAD~1 — первый родитель текущего коммита, HEAD~2 — первый родитель первого родителя. HEAD^2 — второй родитель merge-коммита. Идентификатор хеша можно сокращать только до уникального префикса.

| Команда | Сравнивает |
| :-- | :-- |
| git diff | Рабочее дерево с индексом (unstaged) |
| git diff --staged | Индекс с HEAD (следующий коммит) |
| git diff HEAD | Отслеживаемые правки на диске с HEAD, staged + unstaged |
| git diff A B | Содержимое двух снимков |
| git diff A...B | Общий предок A/B и B (полезно для изменений своей ветки) |

Неотслеживаемый файл обычный diff не показывает: используй status. Для git log A..B означает коммиты, достижимые из B, но не из A; A...B — симметрическую разность истории. Это не то же самое, что три точки в git diff.

~~~bash
git log -p -- app.conf
git log -S 'version=2' -- app.conf
git blame -- app.conf
git grep 'version' HEAD --
git shortlog -sn HEAD
git rev-parse --short HEAD
~~~

blame показывает последний коммит для строки; это инструмент понимания контекста, а не поиска виноватого. -S ищет изменение количества вхождений, -G — паттерн в добавленных/удалённых строках.

**Задание:** найди коммит появления version=2, покажи предыдущий вариант файла без переключения ветки. Используй log -S, show и diff.

[log](https://git-scm.com/docs/git-log) · [diff](https://git-scm.com/docs/git-diff) · [show](https://git-scm.com/docs/git-show)
