#!/bin/zsh

set -euo pipefail

function main {
    for target in ${@:-min}; do
        $target
    done
}

function all {
    zed
    sublime
    zcomet
    dev
}

function dev {
    sccache
    cargo
    npm
    pip
    uv
    gem
    bundle
    zsh
}

function min {
    npm
    zsh
}

function sublime {
    sublime-text
    sublime-merge
}

function sublime-text {
    - rm -rf ~/Library/Caches/Sublime\ Text
}

function sublime-merge {
    - rm -rf ~/Library/Caches/Sublime\ Merge
}

function zed {
    - rm -rf \
        ~/Library/Application\ Support/Zed/{db,languages,node,prettier} \
        ~/Library/Application\ Support/Zed/extensions/work \
        ~/Library/Caches/Zed \
        ~/.cache/zed
}

function sccache {
    - rm -rf ~/Library/Caches/Mozilla.sccache
}

function cargo {
    - rm -rf \
        ~/.cargo/registry \
        ~/.cargo/git
}

function npm {
    - rm -rf ~/.npm
}

function pip {
    - rm -rf ~/Library/Caches/pip
}

function uv {
    - command uv cache clean
}

function gem {
    - rm -rf \
        ~/.cache/gem \
        ~/.local/ruby/cache
}

function bundle {
    - rm -rf ~/.bundle/cache
}

function zcomet {
    - rm -rf ~/.zcomet
}

function zsh {
    - rm -rf \
        ~/.zcompdump \
        ~/.zcompdump.zwc \
        ~/.zcompcache \
        ~/.cache/fsh
}

function - {
    ${DRY_RUN:+echo} $@
}

main $@
