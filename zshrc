# eval "$(ssh-agent -s)"

# COLORS!
autoload -U colors && colors
PROMPT="%F{green}%n@%m%f %F{blue}%~%f %F{red}$%f "
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

# Colored ls: GNU coreutils (Linux) uses --color=auto, BSD/macOS uses -G.
if ls --color=auto >/dev/null 2>&1; then
  alias ls='ls --color=auto'
else
  alias ls='ls -G'
fi

# True color support for Neovim/terminal apps
export TERM=xterm-256color
export COLORTERM=truecolor

# Enable history search with arrow keys
autoload -Uz history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end
bindkey "^[[A" history-beginning-search-backward-end  # Up arrow
bindkey "^[[B" history-beginning-search-forward-end   # Down arrow
bindkey "${terminfo[kcuu1]}" history-beginning-search-backward-end   # Up arrow
bindkey "${terminfo[kcud1]}" history-beginning-search-forward-end  # Down arrow

# History settings
HISTSIZE=999999999
SAVEHIST=999999999
HISTFILE=~/.zsh_history
setopt APPEND_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
# setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY

# Aliases
alias ll='ls -la'
alias b='cd .. && ls'
alias bb='cd ../.. && ls'
alias bbb='cd ../../.. && ls'
alias bbbb='cd ../../../.. && ls'

# alias fnm='~/.fnm/fnm'

# Smart push: sets upstream tracking only if needed
gitpushu() {
  local branch=$(git rev-parse --abbrev-ref HEAD)

  # Check if upstream is already configured
  if [ -z "$(git config branch.$branch.remote)" ] || [ -z "$(git config branch.$branch.merge)" ]; then
    echo "Setting upstream and pushing: origin/$branch"
    git push -u origin $branch
  else
    echo "Upstream already set. Pushing normally."
    git push
  fi
}

# Git
gits(){
    git status
}
gitam(){
    git add -A .
    git commit -m "$*"
}
gitamp(){
    gitam "$*"
    gitpushu
}
gitag(){
    tags=$(git tag)
    regex="^("$1")\.([[:digit:]]+)\.([[:digit:]]+)\.([[:digit:]]+)$"
    major=0
    minor=0
    patch=0

    for tag in $tags
    do
        if [[ $tag =~ $regex ]]; then
            if (( ${BASH_REMATCH[2]} > $major )); then
                major=${BASH_REMATCH[2]}
            fi;
            if (( ${BASH_REMATCH[3]} > $minor )); then
                minor=${BASH_REMATCH[3]}
            fi;
            if (( ${BASH_REMATCH[4]} > $patch )); then
                patch=${BASH_REMATCH[4]}
            fi;
        fi
    done

    git tag -a $1.$major.$minor.$(($patch + 1)) -m $1.$major.$minor.$(($patch + 1))
    git push origin $1.$major.$minor.$(($patch + 1))
}
gitpag(){
    gitamp "$*"
    gitag "$*"
}

# PATH
PATH=~/bin:$PATH
export PATH

# fnm (macOS Homebrew location; guarded so it no-ops on Linux)
FNM_PATH="/opt/homebrew/opt/fnm/bin"
if [ -d "$FNM_PATH" ]; then
  eval "`fnm env`"
fi
export PATH="$HOME/.local/bin:$PATH"

# zsh-syntax-highlighting must be sourced LAST. Source from whichever path
# exists (Linux apt / macOS Homebrew / /usr/local); no-op if not installed.
for _zsh_hl in \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [ -r "$_zsh_hl" ] && source "$_zsh_hl" && break
done
unset _zsh_hl
