# cat с выводом названия файлов

function cddir
    set -l 
    if test (count $argv) -eq 0
        cdls 
    else if test (count $argv) -eq 1
        mkdir $argv[1]
        cdls $argv[1]
    end
end


function catf
    set opts
    set files
    set clean_mode 0

    for arg in $argv
        # Проверяем, начинается ли аргумент с '-', и отключаем разбор флагов string match с '--'
        if string match -qr '^-' -- $arg
            if test $arg = "-clean"
                set clean_mode 1
            else
                set opts $opts $arg
            end
        else
            switch $arg
                case cpp
                    set files $files *.h *.hpp *.c *.cpp *.cc
                case py
                    set files $files *.py
                case '*'
                    set files $files $arg
            end
        end
    end

    if test (count $files) -eq 0
        cat $opts
        return
    end

    for f in $files
        if not test -e "$f"
            echo (set_color red)"[!] Файл '$f' не существует"(set_color normal)
            continue
        end

        # --- CLEAN MODE ---
        if test $clean_mode -eq 1
            echo "//=============================="
            echo "//=== $f ==="
            echo "//=============================="
            cat -- "$f"
            echo
            continue
        end

        # --- NORMAL MODE ---
        set bold_blue (set_color --bold blue)
        set bold_green (set_color --bold green)
        set reset (set_color normal)

        echo
        echo "$bold_green//==================================================$reset"
        echo "$bold_blue//==> $f <==$reset"
        echo "$bold_green//--------------------------------------------------$reset"
        cat $opts -- "$f"
        echo
    end
end

#тоже самое что и catf, только с подсветкой синтаксиса
function batf
    set opts
    set files
    set fbat "bat --paging=never --theme=dark"

    for arg in $argv
        if string match -qr '^-' $arg
            set opts $opts $arg
        else
            switch $arg
                case "cpp"
                    eval $fbat $opts *.h *.c*
                case "py"
                    eval $fbat $opts *.py
                case '*'
                    set files $files $arg
            end
        end
    end

    # если указаны обычные файлы, выводим их
    if test (count $files) -gt 0
        for f in $files
            eval $fbat $opts -- "$f"
        end
    end
end    

# функции для изменения маштаба шрифта в терминале
function kitty-font -d "Change font size in Kitty config and reload"
    if test (count $argv) -eq 0
        echo "Usage: kitty-font <size>"
        echo "Current font size: "(grep '^font_size' ~/.config/kitty/kitty.conf 2>/dev/null | cut -d' ' -f2 || echo "unknown")
        return 1
    end
    
    set size $argv[1]
    
    # Проверяем что это число
    if not string match -qr '^[0-9]+$' -- $size
        echo "Error: '$size' is not a valid number"
        return 1
    end
    
    # Проверяем существование конфига
    if not test -f ~/.config/kitty/kitty.conf
        echo "Error: ~/.config/kitty/kitty.conf not found"
        return 1
    end
    
    # Меняем размер шрифта в конфиге
    if grep -q '^font_size' ~/.config/kitty/kitty.conf
        # Если строка font_size уже существует - заменяем
        sed -i "s/^font_size.*/font_size $size/" ~/.config/kitty/kitty.conf
    else
        # Если нет - добавляем в конец
        echo "font_size $size" >> ~/.config/kitty/kitty.conf
    end
    
    # Перезагружаем Kitty
    echo "Font size set to $size in kitty.conf and reloaded"
end

#обертка для исопльзования изменения шрифта
function set-font -d "Set specific font size"
    if test (count $argv) -eq 0
        echo "Usage: set-font <size>"
        return 1
    end
    kitty-font $argv[1]
end

#создание MakeFile 
#В будущеми додедать флаги, чтобы можно было создавать разные конфигурации для gcov и прочего
#
#
function mkmake --description "Generate a clean C++ Makefile with build/ structure"
    if test (count $argv) -ne 1
        echo "Usage: mkmake <target_name>"
        return 1
    end

    set TARGET $argv[1]

    begin
        echo "# Compiler and Flags"
        echo "CXX = g++"
        echo "CXXFLAGS = -Wall -Werror -Wextra"
        echo ""
        echo "# Project structure"
        echo "SRC_DIR = ."
        echo "TEST_DIR = tests"
        echo "BUILD_DIR = build"
        echo ""
        echo "SRCS = \$(wildcard \$(SRC_DIR)/*.cpp)"
        echo "OBJS = \$(patsubst \$(SRC_DIR)/%.cpp,\$(BUILD_DIR)/%.o,\$(SRCS))"
        echo ""
        echo "TEST_SRCS = \$(wildcard \$(TEST_DIR)/test_*.cpp)"
        echo "TEST_OBJS = \$(patsubst \$(TEST_DIR)/%.cpp,\$(BUILD_DIR)/%.test.o,\$(TEST_SRCS))"
        echo ""
        echo "NAME = $TARGET"
        echo "LIBRARY = \$(BUILD_DIR)/lib$TARGET.a"
        echo ""
        echo ".PHONY: all launch open clean clean_all test valgrind"
        echo ""
        echo "all: \$(BUILD_DIR) \$(LIBRARY) \$(NAME)"
        echo ""
        echo "launch: rebuild open"
        echo ""
        echo "open: "
        echo -e "\t./\$(NAME)"
        echo ""
        echo "rebuild: clean_all all"
        echo ""
        echo "\$(BUILD_DIR):"
        echo -e "\tmkdir -p \$(BUILD_DIR)"
        echo ""
        echo "# Build main objects"
        echo "\$(BUILD_DIR)/%.o: \$(SRC_DIR)/%.cpp"
        echo -e "\t\$(CXX) \$(CXXFLAGS) -c \$< -o \$@"
        echo ""
        echo "# Build test objects"
        echo "\$(BUILD_DIR)/%.test.o: \$(TEST_DIR)/%.cpp"
        echo -e "\t\$(CXX) \$(CXXFLAGS) -c \$< -o \$@"
        echo ""
        echo "# Build static library in build/"
        echo "\$(LIBRARY): \$(OBJS)"
        echo -e "\tar rcs \$@ \$(OBJS)"
        echo ""
        echo "# Build main executable in root"
        echo "\$(NAME): \$(OBJS) \$(LIBRARY)"
        echo -e "\t\$(CXX) \$(CXXFLAGS) \$(OBJS) -o \$@"
        echo ""
        echo "# Build and run tests"
        echo "test: \$(LIBRARY) \$(TEST_OBJS)"
        echo -e "\t\$(CXX) \$(CXXFLAGS) \$(OBJS) \$(TEST_OBJS) -lcheck -lm -lpthread -lsubunit -o \$(NAME)"
        echo -e "\t./\$(NAME)"
        echo ""
        echo "# Valgrind"
        echo "valgrind:"
        echo -e "\tvalgrind --leak-check=summary --show-leak-kinds=all --track-origins=yes --verbose ./\$(NAME)"
        echo ""
        echo "# Cleaning"
        echo "clean:"
        echo -e "\trm -rf \$(BUILD_DIR)"
        echo ""
        echo "clean_all: clean"
        echo -e "\trm -f \$(NAME)"
    end > Makefile

    echo "Makefile generated: binary in root, .o/.a in build/"
end
