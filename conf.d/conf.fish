#да заебало уже
# Сама функция

# Создаём функцию заново
function dots
    if test (count $argv) -eq 0
        cdls ~/dots/
        else 
            cdls ~/dots/$argv[1]
        end
end

# Добавляем автодополнение (ВАЖНО: без пробелов и кавычек)
complete -c dots -a "(ls ~/dots/)"

# Автодополнение (показывает варианты при нажатии TAB)
complete -c dots -f -a "(ls -d ~/dots/*/ 2>/dev/null | sed 's|.*/||' | sed 's|/||')"





##конфиг для открытия самогоо фиша
function conf_fish
    set -l fish_dir ~/.config/fish
    
    if test (count $argv) -eq 0
        cdls $fish_dir/conf.d
        return 0
    end
    
    switch $argv[1]
        case all
            cdls $fish_dir
        case main m
            nvim $fish_dir/config.fish
        case '*'
            set -l file $fish_dir/conf.d/$argv[1].fish
            if test -f $file
                nvim $file
            else
                read -l -P "Файл $argv[1].fish не существует. Создать? [y/n]: " answer
                if string match -q -r '^[YyДд]?$' "$answer"
                    touch $file
                    nvim $file
                else
                    echo "❌ Отменено"
                end
            end
    end
end

# Автодополнение для conf_fish
complete -c conf_fish -f -a "all main m (ls ~/.config/fish/conf.d/*.fish 2>/dev/null | xargs -n1 basename | sed 's/\.fish//')"

##конфиг открытия нвима
function conf_nvim
    cd ~/.config/nvim/
    switch $argv[1]
    case readme
        glow ./Readme/README.md
    case r
        glow ./Readme/README.md
    case lua
        set -l subfolder $argv[2]
        if string match -q "k" $subfolder
            nvim ~/.config/nvim/lua/keymaps.lua
        else if string match -q "key" $subfolder
            nvim ~/.config/nvim/lua/keymaps.lua
        else if string match -q "plugin" $subfolder
            nvim ~/.config/nvim/lua/plugins.lua
        else if string match -q "p" $subfolder
            nvim ~/.config/nvim/lua/plugins.lua
        else if string match -q "settings" $subfolder
            nvim ~/.config/nvim/lua/settings.lua
        else if string match -q "s" $subfolder
            nvim ~/.config/nvim/lua/settings.lua
        else if string match -q "treesiter" $subfolder
            nvim ~/.config/nvim/lua/treesitter.lua
        else if string match -q "t" $subfolder
            nvim ~/.config/nvim/lua/treesitter.lua
        else
            cd ~/.config/nvim/lua
        end
        case l
        set -l subfolder $argv[2]
        if string match -q "k" $subfolder
            nvim ~/.config/nvim/lua/keymaps.lua
        else if string match -q "key" $subfolder
            nvim ~/.config/nvim/lua/keymaps.lua
        else if string match -q "plugin" $subfolder
            nvim ~/.config/nvim/lua/plugins.lua
        else if string match -q "p" $subfolder
            nvim ~/.config/nvim/lua/plugins.lua
        else if string match -q "settings" $subfolder
            nvim ~/.config/nvim/lua/settings.lua
        else if string match -q "s" $subfolder
            nvim ~/.config/nvim/lua/settings.lua
        else if string match -q "treesiter" $subfolder
            nvim ~/.config/nvim/lua/treesitter.lua
        else if string match -q "t" $subfolder
            nvim ~/.config/nvim/lua/treesitter.lua
        else
            cdls ~/.config/nvim/lua
        end
        case init 
            nvim ~/.config/nvim/init.lua
        case i
            nvim ~/.config/nvim/init.lua
        case plugin
            nvim ~/.config/nvim/plugin/packer_compiled.lua
        case p
            nvim ~/.config/nvim/plugin/packer_compiled.lua
        case ""
            cdls ~/.config/nvim
        case '*'
            echo "Сам то понял, что написал?" 
    end
end

## конфиг для открытия hyprland
#шорткаты
function hyprUK
    nvim ~/.config/hypr/UserConfigs/UserKeybinds.conf
end
function hyprUS
    nvim ~/.config/hypr/UserConfigs/UserSettings.conf
end
function hyprWM
    nvim ~/.config/hypr/UserConfigs/WindowRules.conf
end
##основная функция
function conf_hypr
    cd ~/.config/hypr/
    switch $argv[1]
    case "conf"
        cdls ./UserConfigs/
        set -l subfolder $argv[2]
        if string match -q "k" $subfolder
            nvim ./UserKeybinds.conf
        else if string match -q "key" $subfolder
            nvim ./UserKeybinds.conf
        else if string match -q "settings" $subfolder
            nvim ./UserSettings.conf
        else if string match -q "s" $subfolder
            nvim ./UserSettings.conf
        else if string match -q "w" $subfolder
            nvim ./WindowRules.conf
        else if string match -q "windows_rules" $subfolder
            nvim ./WindowRules.conf
        else if string match -q "start_apps" $subfolder
            nvim ./Startup_Apps.conf
        else if string match -q "apps" $subfolder
            nvim ./Startup_Apps.conf
        else if string match -q "dec"
            nvim ./UserDecorations.conf
        end
    case "c"
        cdls ./UserConfigs/
        set -l subfolder $argv[2]
        if string match -q "k" $subfolder
            nvim ./UserKeybinds.conf
        else if string match -q "key" $subfolder
            nvim ./UserKeybinds.conf
        else if string match -q "settings" $subfolder
            nvim ./UserSettings.conf
        else if string match -q "s" $subfolder
            nvim ./UserSettings.conf
        else if string match -q "w" $subfolder
            nvim ./WindowRules.conf
        else if string match -q "windows_rules" $subfolder
            nvim ./WindowRules.conf
        else if string match -q "start_apps" $subfolder
            nvim ./Startup_Apps.conf
        else if string match -q "apps" $subfolder
            nvim ./Startup_Apps.conf
        else if string match -q "dec"
            nvim ./UserDecorations.conf
        end
    case "scripts"
        cdls ./UserScripts
    case "s"
        cdls ./UserScripts
    case "animations"
        cdls ./animations
    case "a"
        cdls ./animations
    case "--help"
        echo "s(sripts) to open UserScripts"
        echo "a(animations) to open /animations"
        echo "c(conf) to open UserConfigs with any additions keys"
        echo "in c(conf) k(key), s(settings), apps(start_apps), dec,w(window_rules)"
        echo "also u can use hyprUK for open UserKeybinds, hyprUS - UserSettings, hyprWM - windows rules"
    end 
end
