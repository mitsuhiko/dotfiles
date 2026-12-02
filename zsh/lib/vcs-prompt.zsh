# Git and Mercurial prompt helpers, extracted from oh-my-zsh's git-prompt
# and mercurial plugins (MIT licensed).  The theme calls these from its
# async prompt worker, so no precmd/chpwd hooks are registered here.

__GIT_PROMPT_DIR="${${(%):-%x}:A:h}"

function update_current_git_vars() {
  unset __CURRENT_GIT_STATUS
  _GIT_STATUS=$(python3 "$__GIT_PROMPT_DIR/gitstatus.py" 2>/dev/null)
  __CURRENT_GIT_STATUS=("${(@s: :)_GIT_STATUS}")
  GIT_BRANCH=$__CURRENT_GIT_STATUS[1]
  GIT_AHEAD=$__CURRENT_GIT_STATUS[2]
  GIT_BEHIND=$__CURRENT_GIT_STATUS[3]
  GIT_STAGED=$__CURRENT_GIT_STATUS[4]
  GIT_CONFLICTS=$__CURRENT_GIT_STATUS[5]
  GIT_CHANGED=$__CURRENT_GIT_STATUS[6]
  GIT_UNTRACKED=$__CURRENT_GIT_STATUS[7]
  GIT_STASHED=$__CURRENT_GIT_STATUS[8]
  GIT_CLEAN=$__CURRENT_GIT_STATUS[9]
  GIT_DELETED=$__CURRENT_GIT_STATUS[10]
}

function git_super_status() {
  [[ -n $ZSH_THEME_GIT_PROMPT_CACHE ]] || update_current_git_vars
  [[ -n $__CURRENT_GIT_STATUS ]] || return
  local s="$ZSH_THEME_GIT_PROMPT_PREFIX$ZSH_THEME_GIT_PROMPT_BRANCH$GIT_BRANCH%{${reset_color}%}"
  (( GIT_BEHIND ))    && s+="$ZSH_THEME_GIT_PROMPT_BEHIND$GIT_BEHIND%{${reset_color}%}"
  (( GIT_AHEAD ))     && s+="$ZSH_THEME_GIT_PROMPT_AHEAD$GIT_AHEAD%{${reset_color}%}"
  s+="$ZSH_THEME_GIT_PROMPT_SEPARATOR"
  (( GIT_STAGED ))    && s+="$ZSH_THEME_GIT_PROMPT_STAGED$GIT_STAGED%{${reset_color}%}"
  (( GIT_CONFLICTS )) && s+="$ZSH_THEME_GIT_PROMPT_CONFLICTS$GIT_CONFLICTS%{${reset_color}%}"
  (( GIT_CHANGED ))   && s+="$ZSH_THEME_GIT_PROMPT_CHANGED$GIT_CHANGED%{${reset_color}%}"
  (( GIT_DELETED ))   && s+="$ZSH_THEME_GIT_PROMPT_DELETED$GIT_DELETED%{${reset_color}%}"
  (( GIT_UNTRACKED )) && s+="$ZSH_THEME_GIT_PROMPT_UNTRACKED$GIT_UNTRACKED%{${reset_color}%}"
  (( GIT_STASHED ))   && s+="$ZSH_THEME_GIT_PROMPT_STASHED$GIT_STASHED%{${reset_color}%}"
  (( GIT_CLEAN == 1 )) && s+="$ZSH_THEME_GIT_PROMPT_CLEAN"
  echo "$s%{${reset_color}%}$ZSH_THEME_GIT_PROMPT_SUFFIX"
}

ZSH_THEME_GIT_PROMPT_STAGED="%{$fg[red]%}%{●%G%}"
ZSH_THEME_GIT_PROMPT_CONFLICTS="%{$fg[red]%}%{✖%G%}"
ZSH_THEME_GIT_PROMPT_DELETED="%{$fg[blue]%}%{-%G%}"
ZSH_THEME_GIT_PROMPT_BEHIND="%{↓%G%}"
ZSH_THEME_GIT_PROMPT_AHEAD="%{↑%G%}"
ZSH_THEME_GIT_PROMPT_STASHED="%{$fg_bold[blue]%}%{⚑%G%}"

function hg_root() {
  local dir=$PWD
  while [[ $dir != / ]]; do
    [[ -d $dir/.hg ]] && { echo $dir; return 0 }
    dir=${dir:h}
  done
  return 1
}

function hg_prompt_info() {
  local dir branch
  dir=$(hg_root) || return
  if [[ -f $dir/.hg/branch ]]; then
    branch=$(<$dir/.hg/branch)
  else
    branch=default
  fi
  local dirty=
  if hg status 2>/dev/null | command grep -Eq '^\s*[ACDIMR!?L]'; then
    dirty=$ZSH_THEME_HG_PROMPT_DIRTY
  fi
  echo "${ZSH_THEME_HG_PROMPT_PREFIX}${branch:gs/%/%%}${dirty}${ZSH_THEME_HG_PROMPT_SUFFIX}"
}
