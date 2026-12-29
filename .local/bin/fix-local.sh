#!/bin/zsh

set -euo pipefail -o nullglob

function main {
    zmodload zsh/system
    zsystem flock $self

    fix-local python || :
    fix-local ruby || :
}

function fix-local {
    declare lang=$1

    case $lang in
        python|ruby) : ;;

        *)
            echo "Unknown language '$lang'" >&2
            return 1
        ;;
    esac

    declare dir=~/.local/$lang
    declare prefix=/opt/homebrew/opt/$lang

    if [[ $dir/brew -ef $prefix ]]; then
        return 0
    fi

    echo "Upgrading local ${(C)lang} directory ${dir/$HOME/~}"

    declare version=${prefix:A:t:r}
    declare pinned=$prefix@$version

    if [[ ! $prefix -ef $pinned ]]; then
        echo "$prefix and $pinned don't point to the same directory" >&2
        return 1
    fi

    backup $dir

    case $lang in
        python)
            - $pinned/bin/python3 -m venv $dir
            - rm -f $dir/bin/[Aa]ctivate*
        ;;

        ruby)
            - mkdir -p $dir
        ;;
    esac

    - ln -s $pinned $dir/brew
}

function backup {
    declare dir=$1

    if [[ ! -d $dir ]]; then
        return 0
    fi

    echo "Moving ${dir/$HOME/~} to ${dir/$HOME/~}~ and replacing previous backup"

    if [[ -d $dir~ ]]; then
        - rm -r $dir~
    fi

    - mv $dir $dir~
}

function - {
    ${DRY_RUN:+echo} $@
}

self=$0 main $@
