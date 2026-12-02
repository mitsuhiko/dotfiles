# Core shell setup.  This replaces the parts of oh-my-zsh's lib/ that
# were actually in use (history, completion, key bindings, colors,
# directory options and terminal title).

autoload -U colors && colors
setopt prompt_subst

# -- History ---------------------------------------------------------------
HISTFILE=${HISTFILE:-$HOME/.zsh_history}
HISTSIZE=50000
SAVEHIST=10000
setopt extended_history hist_expire_dups_first hist_ignore_dups \
       hist_ignore_space hist_verify
alias history='fc -il 1'

# -- Directories -----------------------------------------------------------
setopt auto_cd auto_pushd pushd_ignore_dups pushdminus
alias -g ...='../..'
alias -g ....='../../..'
alias -g .....='../../../..'
alias -- -='cd -'
alias md='mkdir -p'
alias l='ls -lah'
alias ll='ls -lh'
alias la='ls -lAh'

# -- Misc ------------------------------------------------------------------
setopt multios long_list_jobs interactivecomments
export PAGER=${PAGER:-less}
export LESS=${LESS:--R}
autoload -Uz bracketed-paste-magic url-quote-magic
zle -N bracketed-paste bracketed-paste-magic
zle -N self-insert url-quote-magic

# -- Colors ----------------------------------------------------------------
export CLICOLOR=1
alias ls='ls -G'
diff --color /dev/null /dev/null &>/dev/null && alias diff='diff --color'

# -- Completion ------------------------------------------------------------
zmodload -i zsh/complist
WORDCHARS=''
unsetopt menu_complete flowcontrol
setopt auto_menu complete_in_word always_to_end
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' list-colors ''
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'
zstyle ':completion:*:*:*:*:processes' command "ps -u $USERNAME -o pid,user,comm -w -w"
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
zstyle '*' single-ignored show
bindkey -M menuselect '^o' accept-and-infer-next-history

autoload -Uz compinit
# Only do the (slow) security check once a day.
() {
  setopt local_options extended_glob
  local dump=${ZDOTDIR:-$HOME}/.zcompdump
  if [[ ! -f $dump || -n $dump(#qN.mh+24) ]]; then
    compinit -i
  else
    compinit -C
  fi
}
autoload -U +X bashcompinit && bashcompinit

# -- Key bindings ----------------------------------------------------------
bindkey -e
if (( ${+terminfo[smkx]} && ${+terminfo[rmkx]} )); then
  function zle-line-init() { echoti smkx }
  function zle-line-finish() { echoti rmkx }
  zle -N zle-line-init
  zle -N zle-line-finish
fi
autoload -U up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
[[ -n ${terminfo[kcuu1]} ]] && bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
[[ -n ${terminfo[kcud1]} ]] && bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
[[ -n ${terminfo[kpp]} ]]   && bindkey "${terminfo[kpp]}" up-line-or-history
[[ -n ${terminfo[knp]} ]]   && bindkey "${terminfo[knp]}" down-line-or-history
[[ -n ${terminfo[khome]} ]] && bindkey "${terminfo[khome]}" beginning-of-line
[[ -n ${terminfo[kend]} ]]  && bindkey "${terminfo[kend]}" end-of-line
[[ -n ${terminfo[kcbt]} ]]  && bindkey "${terminfo[kcbt]}" reverse-menu-complete
[[ -n ${terminfo[kdch1]} ]] && bindkey "${terminfo[kdch1]}" delete-char || bindkey '^[[3~' delete-char
bindkey '^?' backward-delete-char
bindkey '^[[3;5~' kill-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '\ew' kill-region
bindkey '^r' history-incremental-search-backward
bindkey ' ' magic-space
bindkey '\C-x\C-e' edit-command-line
bindkey '^[m' copy-prev-shell-word

# -- Terminal title --------------------------------------------------------
# Window title: "user@host: dir" at the prompt, the command while running.
function _title_precmd() {
  print -Pn '\e]2;%n@%m: %~\a\e]1;%15<..<%~%<<\a'
}
function _title_preexec() {
  local cmd=${1[(wr)^(*=*|sudo|ssh|-*)]:gs/%/%%}
  print -Pn "\e]2;%100>...>${2:gs/%/%%}%<<\a\e]1;%20>...>$cmd%<<\a"
}
autoload -U add-zsh-hook
add-zsh-hook precmd _title_precmd
add-zsh-hook preexec _title_preexec
