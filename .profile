declare LOCAL=~/.local/bin:~/.cargo/bin:~/.local/python/bin:~/.local/ruby/bin:~/.local/node/bin

declare ORBSTACK=~/.orbstack/bin

declare BREW=/opt/homebrew
declare RUST=$BREW/opt/rustup/bin
declare PYTHON=$BREW/opt/python/bin:$BREW/opt/python/libexec/bin
declare RUBY=$BREW/opt/ruby/bin
declare MAKE=$BREW/opt/make/libexec/gnubin

export PATH=$LOCAL:$ORBSTACK:$RUST:$PYTHON:$RUBY:$MAKE:$PATH

if [[ ! ~/.local/python/brew -ef $BREW/opt/python || ! ~/.local/ruby/brew -ef $BREW/opt/ruby ]]; then
    fix-local.sh
fi

export GEM_HOME=~/.local/ruby

export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_REQUIRE_TAP_TRUST=1

if [[ -d /Library/Developer/CommandLineTools/usr/lib ]]; then
    export DYLD_FALLBACK_LIBRARY_PATH=/Library/Developer/CommandLineTools/usr/lib
fi

export DISPLAY=SHITFUCK
