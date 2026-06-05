# ~/.zprofile — login shell: environment and PATH setup.
# Interactive things (prompt, aliases, functions) live in ~/.zshrc.

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

# Homebrew keg-only formulae
export PATH="/opt/homebrew/opt/imagemagick@6/bin:$PATH"
export PATH="/opt/homebrew/opt/qt@5/bin:$PATH"
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"

# MacPorts
export PATH="/opt/local/bin:/opt/local/sbin:$PATH"
export MANPATH="/opt/local/share/man:$MANPATH"

# Language toolchains and user binaries
export PATH="$HOME/.rbenv/bin:$PATH"   # `rbenv init` runs in ~/.zshrc
export PATH="$HOME/.local/bin:$PATH"
export PATH="$PATH:$(yarn global bin)"

export SDKROOT="$(xcrun --show-sdk-path)"

ulimit -n 10240

# OrbStack — command-line tools and integration
source ~/.orbstack/shell/init.zsh 2>/dev/null || :
