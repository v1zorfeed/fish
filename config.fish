#bash ~/.config/fish/config.fish

for file in ~/.config/fish/conf.d/*.fish
    source $file
end

function fish_prompt
    set -l color_prompt d500f9
    set -l color_branch aa00ff
    set -l color_clean green
    set -l color_dirty red
    set -l color_arrow white

    # Начальный блок с <
    set_color normal
    echo -n ""
    set_color $color_prompt -b normal
    echo -n " "
    set_color black -b $color_prompt
    echo -n (string replace '~' '🏠' (prompt_pwd))

    # Git информация
    if git rev-parse --git-dir >/dev/null 2>&1
        set -l branch (git symbolic-ref --short HEAD 2>/dev/null)
        set -l clean_status 0
        if git diff --quiet --ignore-submodules HEAD >/dev/null 2>&1; and git diff --cached --quiet --ignore-submodules HEAD >/dev/null 2>&1
            set clean_status 1
        end
        # Переход к блоку ветки
        set_color $color_prompt -b $color_branch
        echo -n ""
        set_color black -b $color_branch
        echo -n "  $branch "

        # Переход к блоку статуса
        if test $clean_status -eq 1
            set_color $color_branch -b $color_clean
            echo -n ""
            set_color black -b $color_clean
            echo -n " ✔ "
            set_color $color_clean -b normal
            echo -n ""
        else
            set_color $color_branch -b $color_dirty
            echo -n ""
            set_color black -b $color_dirty
            echo -n " ✗ "
            set_color $color_dirty -b normal
            echo -n ""
        end
    else
        # Завершение блока пути если нет git
        set_color $color_prompt -b normal
        echo -n ""
    end

    set_color normal

    # Стрелка промпта
    set_color $color_prompt
    echo -n ' ~'
    set_color $color_arrow
    echo -n '>'
    set_color normal
    echo -n ' '
end
# Загрузка модулей LLM утилиты
# Загрузка модулей LLM утилиты
alias llm='~/.config/llama-cpp/scripts/llm.sh'
alias v=nvim
