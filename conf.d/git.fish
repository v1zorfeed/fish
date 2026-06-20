function githelp
    echo "📦 ghinit  -- git init + git add . + коммит 'initial commit'"
    echo ""
    echo "📦 ghcr   [--опции] [имя_репозитория]"
    echo "           Создание репозитория на GitHub с авто-пушем"
    echo "           Для подробной справки: ghcr --help"
    echo ""
    echo "📦 gco    [--force] [--dry-run] [ветка]"
    echo "           Переключение веток с авто-созданием (если нет)" echo "           Без аргумента — создаёт develop, если есть — переключается/создаёт"
    echo ""
    echo "📦 ga     [--all] [файлы...]"
    echo "           git add . (без аргументов) или git add <файлы>"
    echo ""
    echo "📦 gc     [-m|--message <сообщение>] [сообщение]"
    echo "           Коммит с сообщением"
    echo "           Без сообщения — 'Current changes'"
    echo ""
    echo "📦 gaddm  [-m|--message <сообщение>] [сообщение]"
    echo "           git add . + commit с сообщением"
    echo "           Без сообщения — 'Current changes'"
    echo ""
    echo "📦 gph    [--dry-run] [--verbose] [remote] [ветка]"
    echo "           git push origin <branch>"
    echo "           Без аргументов — текущая ветка, 1 аргумент — remote, 2 — branch"
    echo ""
    echo "📦 gm     [--force] [--dry-run] [--help]"
    echo "           Мердж в зависимости от текущего уровня ветки:"
    echo "             • на feature/* -> merge feature → develop"
    echo "             • на develop → merge main into develop"
    echo "           Для прямого мерджа: gm <final_branch> или gm gm"
end

# gco — git checkout
function gco -d "Git checkout with automatic branch detection"
    set -l force 0
    set -l dry_run 0

    for arg in $argv
        switch $arg
            case --force -f
                set force 1
            case --dry-run -n
                set dry_run 1
            case --help -h
                echo "📦 gco — git checkout с авто-созданием ветки"
                echo ""
                echo "Использование: gco [--force] [--dry-run] [ветка]"
                echo ""
                echo "Опции:"
                echo "  --force, -f    Принудительно создать ветку (даже если она существует)"
                echo "  --dry-run, -n  Показать что будет сделано, но не выполнять"
                echo "  --help, -h     Показать эту справку"
                return 0
            case '*'
                if not string match -q -- "--*" $arg
                    set argv[1] $arg
                end
        end
    end

    if test (count $argv) = 0
        if git show-ref --verify --quiet refs/heads/develop
            git checkout develop
        else
            git checkout -b develop
            echo "⚠️ ветка develop создана"
        end
        return 0
    end
    # Проверяем существование ветки
    if git show-ref --verify --quiet refs/heads/$argv[1]
        # Ветка существует - переключаемся без -b
        git checkout $argv[1]
    else
        # Ветки нет - создаем новую
        if test $force = 0
            read -l -P "⚠️  Ветка '$argv[1]' не существует. Создать? (y/n): " confirm
            if test "$confirm" != y
                echo "❌ Отмена создания ветки"
                return 1
            end
        end
        git checkout -b $argv[1]
    end

    if test $dry_run = 1
        echo "ℹ️  Dry-run: ветка '$argv[1]' создана/переключена"
    end
end

# gaddm — git add . и git commit
function gaddm
    set -l message ""
    set -l force 0

    for arg in $argv
        switch $arg
            case --force -f
                set force 1
            case --message -m
                if test (count $argv) >2
                    set message "$argv[3]"
                    set argv[3] ""
                end
            case --help -h
                echo "📦 gaddm — git add . + commit"
                echo ""
                echo "Использование: gaddm [-f|--force] [-m|--message <сообщение>] [сообщение]"
                echo ""
                echo "Опции:"
                echo "  --force, -f    Принудительно добавить конфликтующие файлы"
                echo "  --message, -m  Указать сообщение для коммита"
                echo "  --help, -h     Показать эту справку"
                return 0
            case '*'
                if not string match -q -- "--*" $arg
                    set argv[1] $arg
                end
        end
    end

    git add .

    if test (count $argv) = 0
        git commit -m "Current changes"
    else
        if test "$message" = ""
            git commit -m "$argv[1]"
        else
            git commit -m "$message"
        end
    end

    if test $force = 1
        echo "ℹ️  Force mode: конфликтующие файлы добавлены принудительно"
    end
end

function ga
    set -l all 0

    for arg in $argv
        switch $arg
            case --all -a
                set all 1
            case --help -h
                echo "📦 ga — git add"
                echo ""
                echo "Использование: ga [-a|--all] [файлы...]"
                echo ""
                echo "Опции:"
                echo "  --all, -a      Добавить все новые файлы (вместо 'git add .')"
                echo "  --help, -h     Показать эту справку"
                return 0
            case '*'
                if not string match -q -- "--*" $arg
                    set argv[1] $arg
                end
        end
    end

    if test $all = 1
        git add .
    else
        if test (count $argv) = 0
            git add .
        else
            git add $argv
        end
    end
end

function gc
    set -l message ""
    set -l force 0

    for arg in $argv
        switch $arg
            case --force -f
                set force 1
            case --message -m
                if test (count $argv) >2
                    set message "$argv[3]"
                    set argv[3] ""
                end
            case --help -h
                echo "📦 gc — git commit"
                echo ""
                echo "Использование: gc [-f|--force] [-m|--message <сообщение>] [сообщение]"
                echo ""
                echo "Опции:"
                echo "  --force, -f    Принудительно коммитить (даже с конфликтами)"
                echo "  --message, -m  Указать сообщение для коммита"
                echo "  --help, -h     Показать эту справку"
                return 0
            case '*'
                if not string match -q -- "--*" $arg
                    set argv[1] $arg
                end
        end
    end

    if test (count $argv) = 0
        git commit -m "Current Changes"
    else
        if test "$message" = ""
            git commit -m "$argv[1]"
        else
            git commit -m "$message"
        end
    end

    if test $force = 1
        echo "ℹ️  Force mode: коммит создан принудительно"
    end
end

# gph — git push $argv[1] $argv[2]
function gph
    set -l dry_run 0
    set -l verbose 0

    for arg in $argv
        switch $arg
            case --dry-run -n
                set dry_run 1
            case --verbose -v
                set verbose 1
            case --help -h
                echo "📦 gph — git push"
                echo ""
                echo "Использование: gph [-n|--dry-run] [-v|--verbose] [remote] [ветка]"
                echo ""
                echo "Опции:"
                echo "  --dry-run, -n  Показать что будет сделано, но не выполнять push"
                echo "  --verbose, -v  Выводить подробную информацию о пуше"
                echo "  --help, -h     Показать эту справку"
                return 0
            case '*'
                if not string match -q -- "--*" $arg
                    set argv[1] $arg
                end
        end
    end

    set current_branch (git branch --show-current)

    if test (count $argv) = 0
        git push origin $current_branch
    else if test (count $argv) = 1
        git push $argv $current_branch
    else if test (count $argv) = 2
        git push $argv[1] $argv[2]
    end

    if test $dry_run = 1
        echo "ℹ️  Dry-run: пуш в '$argv[1]' ветки '$argv[2]' отложен"
    else
        if test $verbose = 1
            echo "📤 Pushing to origin..."
        end
    end
end
# GitHub-cli создание нового репозитория
function ghcr
    # --- Парсинг аргументов (в любом порядке) ---
    set -l visibility --private
    set -l action "" # clone, push, или пусто (авто)
    set -l repo_name ""
    set -l template ""

    for arg in $argv
        switch $arg
            case --public
                set visibility --public
            case --private
                set visibility --private
            case --clone
                set action clone
            case --push
                set action push
            case --help -h
                echo "📦 ghcr - создание репозитория на GitHub"
                echo ""
                echo "Использование: ghcr [опции] [название_репозитория]"
                echo ""
                echo "Опции:"
                echo "  --public           Публичный репозиторий (по умолчанию --private)"
                echo "  --private          Приватный репозиторий"
                echo "  --clone            Клонировать пустой репозиторий"
                echo "  --push             Запушить существующие коммиты"
                echo "  --template=URL     Создать из шаблона"
                echo "  --help, -h         Показать эту справку"
                return 0
            case '--template=*'
                set template $arg
            case '*'
                if not string match -q -- "--*" $arg
                    set repo_name $arg
                end
        end
    end

    # --- Запрашиваем имя если не указано ---
    if test -z "$repo_name"
        echo ""
        echo "⚠️  Не указано имя репозитория"
        echo ""
        read -l -P "📝 Введите название репозитория: " repo_name

        if test -z "$repo_name"
            echo "у тебя бошка пустая или ты забыл ввести?"
            echo "пробуй заново, коль забыл"
            return 1
        end
    end

    # --- Анализируем текущее состояние ---
    set -l has_git 0
    set -l has_commits 0
    set -l has_remote 0
    set -l has_endles 0
    set -l current_remote_url ""

    if git rev-parse --git-dir >/dev/null 2>&1
        set has_git 1

        if git rev-parse HEAD >/dev/null 2>&1
            set has_commits 1
        end

        set current_remote_url (git remote get-url origin 2>/dev/null)
        if test -n "$current_remote_url"
            set has_remote 1
        end
    end

    set -l endle_count (count (ls -A | grep -v ".git" 2>/dev/null))
    if test $endle_count -gt 0
        set has_endles 1
    end

    # --- Автоопределение действия, если не указано ---
    if test -z "$action"
        if test -n "$template"
            set action clone
        else if test $has_endles -eq 1
            set action push
        else if test $has_git -eq 1 -a $has_commits -eq 1
            set action push
        else if test $has_git -eq 1 -a $has_commits -eq 0 -a
            set action push
        else
            set action clone
        end
    end

    # --- Показываем что будет сделано ---
    echo ""
    echo "═══════════════════════════════════════════════════════════"
    echo "📦 СОСТОЯНИЕ И ПЛАН СОЗДАНИЯ РЕПОЗИТОРИЯ:"
    echo ""
    echo "📁 Репозиторий: $repo_name"
    echo "👁️  Видимость:   $visibility"

    if test -n "$template"
        echo "📝 Шаблон:      $template"
    end

    echo ""
    echo "🔍 Текущее состояние:"
    if test $has_git -eq 1
        echo "   ✅ Git репозиторий инициализирован"
        if test $has_commits -eq 1
            echo "   ✅ Есть коммиты"
        else
            echo "   ⚠️  Нет коммитов"
        end
        if test $has_remote -eq 1
            echo "   ✅ Есть remote origin: $current_remote_url"
        else
            echo "   ⚠️  Нет remote origin"
        end
    else
        echo "   ⚠️  Git не инициализирован"
    end

    if test $has_endles -eq 1
        echo "   📄 Есть файлы ($endle_count файлов)"
    else
        echo "   📂 Пустая директория"
    end

    echo ""
    echo "🎯 План действий: $action"

    if test "$action" = clone
        echo "   → Будет создан и склонирован репозиторий"
    else if test "$action" = push
        echo "   → Будут созданы коммиты (если нужно) и выполнен push"
    end
    echo "═══════════════════════════════════════════════════════════"
    echo ""

    # --- Интерактивное подтверждение или изменение плана ---
    echo "Выберите действие:"
    echo "  1) Продолжить как запланировано ($action)"
    echo "  2) Клонировать репозиторий (--clone)"
    echo "  3) Запушить существующие изменения (--push)"
    echo "  4) Отмена"
    echo ""
    read -l -P "👉 Ваш выбор (1-4): " choice

    switch $choice
        case 2
            set action clone
        case 3
            set action push
        case 4
            echo ""
            echo "🚫Ля ты, че ты? теперь лапками все сам пиши🚫"
            return 1
        case 1
            echo ""
            echo "✅ Продолжаем с действием: $action"
        case '*'
            echo ""
            echo "✅ Продолжаем с действием: $action"
    end

    # --- Выполнение действий в зависимости от состояния ---
    echo ""
    echo "🚀 Выполняем..."
    echo ""

    if test "$action" != clone
        if test $has_git -eq 0
            echo "📦 Инициализируем git репозиторий..."
            git init
            set has_git 1
            echo "✅ Git инициализирован"
            echo ""
        end

        set -l need_commit 0

        if test $has_commits -eq 0
            if test $has_endles -eq 1
                echo "📝 Есть файлы, но нет коммитов"
                read -l -P "   Создать первый коммит? (y/n): " create_commit
                if test "$create_commit" = y
                    set need_commit 1
                else
                    echo "❌ Без коммитов невозможно выполнить push"
                    return 1
                end
            else
                echo "⚠️  Нет ни коммитов, ни файлов"
                read -l -P "   Создать тестовый файл и коммит? (y/n): " create_endle
                if test "$create_endle" = y
                    echo "# Репозиторий $repo_name" >README.md
                    echo "Создано $(date)" >>README.md
                    set need_commit 1
                else
                    echo "❌ Невозможно выполнить push без коммитов"
                    return 1
                end
            end
        end

        if test $need_commit -eq 1
            git add .
            git commit -m "Initial commit: $repo_name"
            echo "✅ Первый коммит создан"
            echo ""
            set has_commits 1
        end
    end

    # 3. Обработка существующего remote (безопасно)
    if test $has_remote -eq 1 -a "$action" != clone
        echo "⚠️  Обнаружен существующий remote 'origin'"
        echo "   URL: $current_remote_url"
        echo ""
        echo "Выберите действие с существующим remote:"
        echo "  1) Переименовать в 'origin-backup' и создать новый"
        echo "  2) Удалить и создать новый"
        echo "  3) Использовать существующий (попробовать push туда)"
        echo "  4) Отмена"
        echo ""
        read -l -P "👉 Ваш выбор (1-4): " remote_choice

        switch $remote_choice
            case 1
                git remote rename origin origin-backup
                echo "   ✅ Старый remote переименован в 'origin-backup'"
                set has_remote 0
            case 2
                git remote remove origin
                echo "   ✅ Старый remote удален"
                set has_remote 0
            case 3
                echo "   ℹ️  Будет использован существующий remote"
            case 4
                echo "🚫 Отмена."
                return 1
            case '*'
                echo "⚠️  Неверный выбор, используем существующий remote"
        end
        echo ""
    end

    # 4. Создаем репозиторий на GitHub
    echo "🌐 Создаем репозиторий на GitHub..."
    echo ""

    set -l result 0

    if test "$action" = clone
        if test -d "$repo_name"
            echo "⚠️  Папка '$repo_name' уже существует"
            read -l -P "   Удалить и клонировать заново? (y/n): " remove_dir
            if test "$remove_dir" = y
                rm -rf "$repo_name"
                echo "   ✅ Папка удалена"
            else
                echo "❌ Клонирование невозможно"
                return 1
            end
        end

        if test $has_git -eq 1 -a "$PWD" != (git rev-parse --show-toplevel 2>/dev/null)
            echo "⚠️  Вы находитесь внутри git репозитория"
            read -l -P "   Клонировать в подпапку '$repo_name'? (y/n): " clone_in_subdir
            if test "$clone_in_subdir" != y
                echo "❌ Отмена"
                return 1
            end
        end

        if test -n "$template"
            gh repo create $repo_name $visibility --template=$template --clone
        else
            gh repo create $repo_name $visibility --clone
        end
        set result $status

        if test $result -eq 0
            echo ""
            echo "✅ Репозиторий склонирован в папку: $repo_name"
        end

    else if test "$action" = push
        if test $has_remote -eq 0
            gh repo create $repo_name $visibility --source=. --remote=origin --push
        else
            gh repo create $repo_name $visibility --source=. --remote=origin --push
        end
        set result $status
    end

    # --- Финальный результат ---
    echo ""
    if test $result -eq 0
        echo "═══════════════════════════════════════════════════════════"
        echo "✅ РЕПОЗИТОРИЙ УСПЕШНО СОЗДАН!"
        echo "═══════════════════════════════════════════════════════════"
        echo ""

        set -l repo_url ""
        if test "$action" = clone
            if test -d "$repo_name"
                pushd "$repo_name" >/dev/null
                set repo_url (git remote get-url origin 2>/dev/null)
                popd >/dev/null
            end
        else
            set repo_url (git remote get-url origin 2>/dev/null)
        end

        if test -n "$repo_url"
            set repo_url (echo $repo_url | sed 's/git@github.com:/https:\/\/github.com\//' | sed 's/\.git$//')
            echo "🔗 Ссылка: $repo_url"
        end

        echo ""

        if test "$action" = clone
            echo "📁 Перейдите в папку: cd $repo_name"
        else
            echo "📤 Изменения запушены на GitHub"
            echo "💡 Совет: проверьте статус: git status"
        end

        # Дополнительная информация о backup remote
        if git remote | grep -q origin-backup
            echo ""
            echo "ℹ️  Старый remote сохранен как 'origin-backup'"
            echo "   Просмотреть: git remote get-url origin-backup"
        end
    else
        echo "═══════════════════════════════════════════════════════════"
        echo "❌ ОШИБКА ПРИ СОЗДАНИИ РЕПОЗИТОРИЯ"
        echo "═══════════════════════════════════════════════════════════"
        echo ""
        echo "Возможные причины:"
        echo "  • Нет авторизации в GitHub (запустите 'gh auth login')"
        echo "  • Репозиторий с таким именем уже существует"
        echo "  • Нет прав на создание репозитория"
        echo "  • Проблемы с сетью"
        echo ""
        echo "Проверьте подключение: gh auth status"
    end

    return $result
end

#git init with commit -m "initial commit"
function ghinit
    git init
    gaddm "initial commit"
end

function gm
    set -l final_branch main
    set -l period_branch develop
    set -l force 0
    set -l dry_run 0

    for arg in $argv
        switch $arg
            case --force -f
                set force 1
            case --dry-run -n
                set dry_run 1
            case --help -h
                echo "📦 gm — git merge"
                echo ""
                echo "Использование: gm [--force] [--dry-run] [main]"
                echo ""
                echo "Опции:"
                echo "  --force, -f    Принудительно мерджить (даже с конфликтами)"
                echo "  --dry-run, -n  Показать что будет сделано, но не выполнять"
                echo "  --help, -h     Показать эту справку"
                return 0
            case '*'
                if not string match -q -- "--*" $arg
                    set argv[1] $arg
                end
        end
    end

    if test (count $argv) = 0
        # Простой gm — зависит от текущего уровня ветки
        set -l current_branch (git branch --show-current)

        if test "$current_branch" = main
            # main ~> main  
            git merge $current_branch -m "Merge main into main"
            echo -e "\033[32m✅ all merged to main \033[0m"
        else if test "$current_branch" = develop
            # develop → main
            gco $final_branch
            git merge $current_branch -m "Merge main into main"
            echo -e "\033[32m✅ all merged to main \033[0m"
        else
            # любая другая ветка → develop
            git checkout -b $period_branch >/dev/null 2>&1 || true
            git merge "$current_branch" -m "Merge $current_branch into $period"
            echo -e "\033[32m✅ all merged to develop \033[0m"
        end
        return
    else if test (count $argv) = 1
        set final_branch "$argv[1]"
        if not git show-ref --verify --quiet refs/heads/$final_branch
            echo -e "\033[31m❌ error: branch '$final_branch' does not exist\033[0m"
            return 1
        end
        # Прямой мердж в указанную ветку
        set -l current_branch (git branch --show-current)
        git checkout $final_branch >/dev/null 2>&1 || true

        if ! git merge "$current_branch" -m "Merge $current_branch into $final_branch"
            echo -e "\033[31m❌ error: failed to merge '$current_branch' into '$final_branch'\033[0m"
            return 1
        end

        echo -e "\033[32m✅ all merged to $final_branch\033[0m"

    else
        echo -e "\033[31m❌ error: invalid arguments. Usage: gm [main]\033[0m"
        return 1
    end

    if test $dry_run = 1
        echo "ℹ️  Dry-run: мердж отложен"
        fi

        return 0
    end
end
