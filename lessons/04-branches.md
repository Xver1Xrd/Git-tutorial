# 04. Ветки, merge и конфликт

[← Назад](03-history.md) · [К программе](../README.md) · [Далее →](05-remotes.md)

**Цель:** создать ветку задачи, объединить историю и самостоятельно устранить конфликт.

## Ветка и fast-forward

~~~bash
git switch main
git switch -c feature/docs
printf 'Запуск: учебный пример\n' >> README.md
git add README.md
git commit -m "docs: describe startup"
git switch main
git merge --ff-only feature/docs
git branch -d feature/docs
git log --oneline --graph --all
~~~

switch -c создаёт ветку и переключает на неё, branch создаёт без переключения. Если основная ветка не продвинулась, fast-forward просто передвигает ссылку. --ff-only откажется при расхождении истории. При нормальном merge двух разошедшихся веток появляется merge-коммит с двумя родителями. --no-ff создаёт merge-коммит даже когда возможен fast-forward.

~~~text
       C---D  feature
      /
A---B---E      main

после merge:
       C---D
      /     \
A---B---E----M  main
~~~

checkout — старая многофункциональная команда; switch для веток и restore для файлов яснее.

## Конфликт намеренно (только учебный репозиторий)

~~~bash
printf 'color=blue\n' > theme.conf
git add theme.conf
git commit -m "feat: add theme"
git switch -c feature/theme
printf 'color=green\n' > theme.conf
git commit -am "feat: green theme"
git switch main
printf 'color=orange\n' > theme.conf
git commit -am "feat: orange theme"
git merge feature/theme
~~~

Merge ожидаемо завершится конфликтом (код выхода ненулевой). Это не означает, что из веток потерялись коммиты. git status покажет unmerged paths. В theme.conf увидишь маркеры:

~~~text
<<<<<<< HEAD
color=orange
=======
color=green
>>>>>>> feature/theme
~~~

Решаем содержательно, например сохраняем orange; обращаем внимание на остальные изменения. Если нужен отменённый merge вместо разрешения, git merge --abort возвращает состояние до слияния (поэтому начинай с чистого дерева).

~~~bash
printf 'color=orange\n' > theme.conf
git add theme.conf
git diff --check
git commit -m "merge: resolve theme conflict"
git status --short
git log --graph --oneline --all
git branch -d feature/theme
~~~

Во время rebase команды и смысл ours/theirs отличаются; не выбирай сторону механически.

**Задание:** повтори конфликт с другим текстом, в первый раз сделай abort, второй раз разреши конфликт. Убедись, что merge-коммит содержит двух родителей: git show -s --format=%P HEAD.

[branch](https://git-scm.com/docs/git-branch) · [switch](https://git-scm.com/docs/git-switch) · [merge](https://git-scm.com/docs/git-merge)
