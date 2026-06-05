# ~/.zshrc — interactive shell: prompt, aliases, functions, tool init.
# Environment and PATH setup live in ~/.zprofile.

# Version managers
eval "$(rbenv init -)"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                     # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # nvm bash completion

# Docker Desktop
source "$HOME/.docker/init-zsh.sh" || true

# Prompt: yellow cwd, cyan git branch, a random emoji
EMOJI=(🐦 🚀 🐞 🎨 🍕 🐭 👽 ☕️ 🔬 💀 🐷 🐼 🐶 🐸 🐧 🐳 🍔 🍣 🍻 🔮 💰 💎 🍪 🌞 🌍 🐌 🐓 🍄 )

function random_emoji {
  echo -n "$EMOJI[$RANDOM%$#EMOJI+1]"
}

function parse_git_branch() {
  git branch 2> /dev/null | sed -n -e 's/^\* \(.*\)/ [\1]/p'
}

setopt PROMPT_SUBST
export PROMPT='%F{yellow}%~%F{cyan}$(parse_git_branch)%F{white} $(random_emoji) '

# Aliases
# alias vim='nvim'
alias be='bundle exec'
alias weather='curl wttr.in/leeds'
alias ll='ls -lhra'
alias gti='git'

# Rails console in a preview env.  Usage: pconsole <preview-branch>
pconsole() {
  [ -z "$1" ] && { echo "usage: pconsole <preview-branch>"; return 1; }
  porter app run website --project 18662 --cluster 5586 -x "$1" -e --interactive \
    -- /cnb/lifecycle/launcher rails console
}

# Run a rake task in a preview env.  Usage: prake <preview-branch> <rake-task>
prake() {
  [ -z "$1" ] && { echo "usage: prake <preview-branch> <rake-task>"; return 1; }
  local target="$1"; shift
  porter app run website --project 18662 --cluster 5586 -x "$target" -e \
    -- /cnb/lifecycle/launcher rake "$@"
}

alias prodconsole='f() { porter run worker-production --cluster 2203 -e -- /cnb/lifecycle/launcher rails c };f'
alias prodrake='f() { porter run worker-production --cluster 2203 -e -- /cnb/lifecycle/launcher rake $1 };f'

# Interactive git branch selector (most-recent first, via fzf)
branchhistory() {
  local branch
  branch=$(git branch --sort=-committerdate | fzf --height 40% --border --prompt="Select branch: " --pointer="▶" --marker="✓" --no-multi | sed 's/^[ *]*//')

  if [ -n "$branch" ]; then
    git checkout "$branch"
  fi
}
