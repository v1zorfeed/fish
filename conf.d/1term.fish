function to_pdf
    libreoffice --headless --convert-to pdf $argv
end

function reload
    source ~/.config/fish/config.fish
end

function c
    cd ..
end

function cc
    cd ../..
end

function ccc
    cd ../../..
end

function cccc
    cd ../../../..
end

function clr 
    clear
    for i in (seq 10)
        echo
    end
end

function clrs
    clear
    for i in (seq 10)
        echo
    end
    ls
end

function cdl
    cd $argv
    clear
    for i in (seq 10)
        echo 
    end
end

function cdls
    cd $argv
    clear
    for i in (seq 10)
        echo
    end
    ls
end

function nekobox
    exec ~/nekoray/nekobox
end

function h!
    if not set -q argv[1]
        echo "Использование: h! <часть команды>"
        return 1
    end
    set -l cmd (history search --prefix $argv[1] | head -n1)
    if test -n "$cmd"
        eval $cmd
    else
        echo "Нет совпадений в истории для: $argv[1]"
    end
end

