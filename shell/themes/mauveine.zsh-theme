# mauveine.zsh-theme
# A custom Oh My Zsh theme in our Catppuccin Mocha palette.
# Minimal two-line prompt: user, python venv, directory and git on the first
# line; the prompt glyph on the second. All text is a shade of purple, with red
# reserved for errors and neutral glyphs.
# Right prompt: command duration (shown when >= 1s).
# Requires a Nerd Font for the icons.

# --- palette ---------------------------------------------------------------
# Catppuccin Mocha, but the accent colours are blended toward `base` so the git
# status accents are softer on the eyes. Raise MOCHA_DIM (0..1) to darken
# further, lower it to brighten.
typeset -gA MOCHA=(
  base     '#1e1e2e'
  mantle   '#181825'
  surface0 '#313244'
  surface1 '#45475a'
  overlay0 '#6c7086'
  overlay1 '#7f849c'
  subtext  '#a6adc8'
  text     '#cdd6f4'
)
typeset -gA MOCHA_ACCENT=(
  blue    '#89b4fa'
  teal    '#94e2d5'
  green   '#a6e3a1'
  yellow  '#f9e2af'
  peach   '#fab387'
  red     '#f38ba8'
  mauve   '#cba6f7'
  pink    '#f5c2e7'
)
typeset -gF MOCHA_DIM=0.15

# Blend hex colour $1 toward hex colour $2 by ratio $3 (0..1) and print hex.
_mocha_mix() {
  local c1=${1#\#} c2=${2#\#}
  local -i r1=$(( 16#${c1[1,2]} )) g1=$(( 16#${c1[3,4]} )) b1=$(( 16#${c1[5,6]} ))
  local -i r2=$(( 16#${c2[1,2]} )) g2=$(( 16#${c2[3,4]} )) b2=$(( 16#${c2[5,6]} ))
  local -F t=$3
  local -i r=$(( r1 + (r2 - r1) * t ))
  local -i g=$(( g1 + (g2 - g1) * t ))
  local -i b=$(( b1 + (b2 - b1) * t ))
  printf '#%02x%02x%02x' $r $g $b
}

for _mocha_key in ${(k)MOCHA_ACCENT}; do
  MOCHA[$_mocha_key]=$(_mocha_mix "${MOCHA_ACCENT[$_mocha_key]}" "${MOCHA[base]}" "$MOCHA_DIM")
done
unset _mocha_key

# Purple ramp: every prompt string uses one of these shades of mauve, from the
# bright prompt glyph down to the dim user/duration text.
MOCHA[purple_bright]=$(_mocha_mix '#cba6f7' '#ffffff' 0.18)
MOCHA[purple_light]=$(_mocha_mix '#cba6f7' "${MOCHA[base]}" 0.08)
MOCHA[purple_mid]=$(_mocha_mix '#cba6f7' "${MOCHA[base]}" 0.18)
MOCHA[purple_dim]=$(_mocha_mix '#cba6f7' "${MOCHA[base]}" 0.30)
# Neutral colour for the icons.
MOCHA[glyph]=${MOCHA[subtext]}

# --- glyphs ----------------------------------------------------------------
# Host icon: use the distro logo from /etc/os-release, falling back to Tux.
typeset -g _m_icon_host=$'\uf31a'   # nf-linux-tux
typeset -g _mocha_os_id=
[[ -r /etc/os-release ]] && _mocha_os_id=$(. /etc/os-release 2>/dev/null; print -r -- "${ID:-}")
case ${_mocha_os_id:l} in
  arch) _m_icon_host=$'\uf303' ;;   # nf-linux-archlinux
esac
unset _mocha_os_id
typeset -g _m_icon_folder=$'\uf07b'
typeset -g _m_icon_branch=$'\ue725'
typeset -g _m_icon_python=$'\ue73c'
typeset -g _m_icon_clock=$'\uf017'
typeset -g _m_icon_error=$'\u2718'
typeset -g _m_icon_clean=$'\u2714'
typeset -g _m_git_added=$'\u271a'
typeset -g _m_git_modified=$'\u272d'
typeset -g _m_git_deleted=$'\u2716'
typeset -g _m_git_renamed=$'\u279c'
typeset -g _m_git_untracked=$'\u2731'
typeset -g _m_git_conflict=$'\u2260'
typeset -g _m_glyph_prompt=$'\u276f'

# --- state -----------------------------------------------------------------
zmodload -F zsh/datetime p:EPOCHREALTIME 2>/dev/null

typeset -g _mocha_status=0
typeset -g _mocha_duration=0
typeset -g _mocha_cmd_start=
typeset -g _mocha_git_text=

_mocha_preexec() {
  _mocha_cmd_start=${EPOCHREALTIME:-}
}

_mocha_precmd() {
  local -i ret=$?
  _mocha_status=$ret

  if [[ -n $_mocha_cmd_start ]]; then
    local -F elapsed=$(( ${EPOCHREALTIME:-$_mocha_cmd_start} - _mocha_cmd_start ))
    _mocha_duration=$elapsed
    _mocha_cmd_start=
  else
    _mocha_duration=0
  fi
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec _mocha_preexec
add-zsh-hook precmd _mocha_precmd

# --- git state -------------------------------------------------------------
# Figure out the git branch and working-tree status. Returns non-zero when not
# inside a work tree. Sets _mocha_git_text on success.
_mocha_git_state() {
  (( $+commands[git] )) || return 1
  [[ $(command git rev-parse --is-inside-work-tree 2>/dev/null) == true ]] || return 1

  local branch
  branch=$(command git symbolic-ref --short -q HEAD 2>/dev/null) ||
    branch=$(command git rev-parse --short HEAD 2>/dev/null) || return 1
  branch=${branch//\%/%%}

  local -A st
  local line a b
  while IFS= read -r line; do
    a=${line[1]} b=${line[2]}
    if [[ $a == '?' ]]; then
      st[untracked]=1
    elif [[ $a == U || $b == U || $a$b == (AA|DD) ]]; then
      st[conflict]=1
    else
      [[ $a == R ]] && st[renamed]=1
      [[ $a == A ]] && st[added]=1
      [[ $a == M || $b == M ]] && st[modified]=1
      [[ $a == D || $b == D ]] && st[deleted]=1
    fi
  done < <(command git status --porcelain 2>/dev/null)

  local text="${_m_icon_branch} ${branch}"
  local reset="%F{${MOCHA[purple_mid]}}"

  if (( ${+st[conflict]} )); then
    text+=" %F{${MOCHA[peach]}}${_m_git_conflict}${reset}"
  fi
  if (( ${+st[deleted]} )); then
    text+=" %F{${MOCHA[red]}}${_m_git_deleted}${reset}"
  fi
  if (( ${+st[modified]} )); then
    text+=" %F{${MOCHA[yellow]}}${_m_git_modified}${reset}"
  fi
  if (( ${+st[added]} )); then
    text+=" %F{${MOCHA[green]}}${_m_git_added}${reset}"
  fi
  if (( ${+st[renamed]} )); then
    text+=" %F{${MOCHA[blue]}}${_m_git_renamed}${reset}"
  fi
  if (( ${+st[untracked]} )); then
    text+=" %F{${MOCHA[subtext]}}${_m_git_untracked}${reset}"
  fi
  if (( ${#st} == 0 )); then
    text+=" %F{${MOCHA[green]}}${_m_icon_clean}${reset}"
  fi

  _mocha_git_text=$text
  return 0
}

# --- prompt builders -------------------------------------------------------
_mocha_build_prompt() {
  local -a parts
  local icon="%F{${MOCHA[glyph]}}"

  # exit status of the last command (the only red element)
  local error=
  if (( _mocha_status != 0 )); then
    error="%F{${MOCHA_ACCENT[red]}}${_m_icon_error} ${_mocha_status}%f  "
  fi

  # user (add host over ssh); the icon shows the host distro
  local user="%n"
  [[ -n $SSH_CONNECTION ]] && user+="@%m"
  parts+=("${icon}${_m_icon_host}%f %F{${MOCHA[purple_dim]}}${user}%f")

  # active python virtualenv
  if [[ -n $VIRTUAL_ENV ]]; then
    local venv=${VIRTUAL_ENV:t}
    venv=${venv//\%/%%}
    parts+=("${icon}${_m_icon_python}%f %F{${MOCHA[purple_mid]}}${venv}%f")
  fi

  # directory (last two components)
  parts+=("${icon}${_m_icon_folder}%f %F{${MOCHA[purple_light]}}%2~%f")

  # git
  if _mocha_git_state; then
    parts+=("%F{${MOCHA[purple_mid]}}${_mocha_git_text}%f")
  fi

  local line1=${(j:  :)parts}
  print -rn -- "${error}${line1}"$'\n'"%F{${MOCHA[purple_bright]}}${_m_glyph_prompt}%f "
}

_mocha_build_rprompt() {
  local -F d=$_mocha_duration
  local -i total=${d%.*}
  (( total >= 1 )) || return 0

  local text
  if (( total >= 60 )); then
    local -i mins=$(( total / 60 )) secs=$(( total % 60 ))
    text="${mins}m ${secs}s"
  else
    text=$(printf '%.1fs' $d)
  fi

  print -rn -- "%F{${MOCHA[glyph]}}${_m_icon_clock}%f %F{${MOCHA[purple_dim]}}${text}%f"
}

PROMPT='$(_mocha_build_prompt)'
RPROMPT='$(_mocha_build_rprompt)'
