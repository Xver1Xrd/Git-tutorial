# 02. Индекс, коммиты и .gitignore

[← Назад](01-basics.md) · [К программе](../README.md) · [Далее →](03-history.md)

**Цель:** управлять содержанием коммита; отличать staged, unstaged и untracked.

Продолжай в учебном репозитории из урока 01.

~~~bash
printf 'version=1\n' > app.conf
git add app.conf
printf 'version=2\n' > app.conf
git status --short
git diff -- app.conf
git diff --staged -- app.conf
git commit -m "feat: add application configuration"
git show HEAD:app.conf
cat app.conf
~~~

После второго редактирования status показывает AM: добавление в индекс и последующее изменение в рабочем дереве. Коммит содержит version=1, файл на диске содержит version=2. Это демонстрирует, что add фиксирует выбранное содержимое именно в момент вызова.

~~~bash
git add app.conf
git commit -m "chore: update app version"
~~~

## Выбор изменений

- git add <файл> — добавить конкретное изменение; git add -p — интерактивно выбрать фрагменты.
- git add . — добавить изменения под текущей папкой (включая удаление).
- git add -A — подготовить все изменения всего рабочего дерева, кроме игнорируемых неотслеживаемых файлов.
- git commit -a -m "..." — автоматически подготовить изменения уже отслеживаемых файлов; новые неотслеживаемые файлы не добавляет.
- git restore --staged <файл> — убрать из индекса, не стирая правки с диска (при существующем HEAD).
- git commit --amend — заменить последний коммит новым; меняет идентификатор. Используй только для своей непубличной истории.

## Исключения

~~~bash
printf '.env\n*.log\nbuild/\n' > .gitignore
printf 'EXAMPLE_ONLY=true\n' > .env
mkdir build
printf 'generated\n' > build/output.txt
git status --short --ignored
git check-ignore -v .env
git add .gitignore
git commit -m "chore: ignore local and generated files"
~~~

.gitignore не удаляет отслеживаемый файл из истории. Если нужно перестать отслеживать уже добавленный файл, сначала проверь последствия: git rm --cached -- <файл> убирает его из индекса, оставляя локальную копию. После коммита коллеги могут потерять их отслеживаемую копию при обновлении. Игнорирование не защищает секрет, уже попавший в старые коммиты. Такой токен или пароль сначала надо отозвать/заменить.

Удобная практика: хранить .env.example с фиктивными значениями, реальные ключи — вне истории; не встраивать токены в URL.

## Как писать сообщения

Один коммит отвечает на вопрос «что и зачем изменилось». Уместны префиксы feat, fix, docs, refactor, test, chore. Они являются соглашением, не требованием Git. Перед каждым коммитом: git status, git diff, git diff --staged, тесты.

**Задание:** создать notes.txt и дважды изменить его после add; объяснить, какая версия уйдёт в коммит. Проверь через git show HEAD:notes.txt.

[add](https://git-scm.com/docs/git-add) · [commit](https://git-scm.com/docs/git-commit) · [gitignore](https://git-scm.com/docs/gitignore)
