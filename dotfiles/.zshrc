
# ── Locale ───────────────────────────────────────────────────────
# Keep shell messages, git output, and tooling in English.
export LANG=en_US.UTF-8
export LANGUAGE=en_US:en
export LC_ALL=en_US.UTF-8

export FZF_BASE="${FZF_BASE:-/usr}"
export ZSH="$HOME/.oh-my-zsh"
export PATH="$HOME/.nimble/bin:$HOME/bin:/usr/local/bin:$PATH"
export PATH="$PATH:$HOME/.cargo/bin"
typeset -U path  # keep PATH unique when the same tools exist in several places
_is_mac() { [[ "$OSTYPE" == darwin* ]]; }

export ANDROID_HOME="$HOME/Android/sdk"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator"
export ANDROID_AVD_HOME="$HOME/.config/.android/avd"
# NOTE: Do not force QT_QPA_PLATFORM here. Forcing xcb breaks Qt apps under
# Wayland (OBS: "could not connect to display"). Qt auto-detects correctly.
# Terminal capability fixes

if [[ -n "$TMUX" ]]; then
export TERM="tmux-256color"
fi
export COLORTERM="truecolor"
# Editor (fall back to vim if nvim isn't installed, and only alias vim->nvim if it exists)

if command -v nvim &>/dev/null; then
export EDITOR='nvim'
alias vim='nvim'
else
export EDITOR='vim'
fi
export PATH="$PATH:$HOME/.platformio/penv/bin"
# Go binaries (only if go is actually installed)

if command -v go &>/dev/null; then
export PATH=$PATH:$(go env GOPATH)/bin
fi
# ============================================
# OH-MY-ZSH CORE
# ============================================

# Custom prompt is built below; don't let an oh-my-zsh theme paint over it.
# Set ZSH_USE_STARSHIP=1 to opt into starship instead.
ZSH_THEME=""

CASE_SENSITIVE="false"
HYPHEN_INSENSITIVE="true"
DISABLE_AUTO_UPDATE="false"
zstyle ':omz:update' mode auto
zstyle ':omz:update' frequency 7
ENABLE_CORRECTION="false"
COMPLETION_WAITING_DOTS="true"
DISABLE_UNTRACKED_FILES_DIRTY="true"
HIST_STAMPS="yyyy-mm-dd"
HISTSIZE=100000
SAVEHIST=100000
# History behavior

setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt SHARE_HISTORY
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt INTERACTIVE_COMMENTS
setopt PROMPT_SUBST
# ============================================
# PLUGINS
# ============================================
# Core plugins bundled with oh-my-zsh itself.

plugins=(
git
colored-man-pages
command-not-found
sudo
history
extract
z
)
# These are NOT bundled with oh-my-zsh — only enable if present.
_zsh_custom_dir="${ZSH_CUSTOM:-$ZSH/custom}"
for _optional_plugin in zsh-completions zsh-autosuggestions zsh-syntax-highlighting you-should-use; do
if [[ -d "$_zsh_custom_dir/plugins/$_optional_plugin" ]]; then
plugins+=("$_optional_plugin")
fi
done
unset _optional_plugin _zsh_custom_dir

# you-should-use: only nag for aliases you actually have
export YSU_MESSAGE_POSITION="after"
export YSU_HARDCORE=0
export YSU_MODE=BESTMATCH

source $ZSH/oh-my-zsh.sh

# Hybrid palette (w0ng hybrid / HoNamDuong hybrid.nvim)
_h_bg0="#1d1f21"
_h_bg1="#24272a"
_h_bg2="#2b2e32"
_h_bg3="#373b41"
_h_bg4="#212426"
_h_bg5="#2e3237"
_h_bg6="#373b41"
_h_fg="#c5c8c6"
_h_fg_dim="#a3a6a4"
_h_red="#cc6666"
_h_green="#b5bd68"
_h_green2="#b9ca4a"
_h_yellow="#f0c674"
_h_blue="#81a2be"
_h_pink="#b294bb"
_h_aqua="#8abeb7"
_h_orange="#de935f"
_h_gray="#a3a6a4"
_h_ash="#707880"
_h_violet="#b294bb"
_h_gold="#f0c674"
_h_amber="#f0c674"
_h_ember="#b5bd68"
_h_fire="#cc6666"
_h_sun="#de935f"
_h_moss="#b5bd68"
_h_lagoon="#8abeb7"
_h_slate="#81a2be"
_h_plum="#b294bb"
_h_rose="#cc6666"
_h_comment="#707880"
_h_hover="#2e3237"
_h_raised="#24272a"
_h_sel="#373b41"
_h_cobalt="#81a2be"
_h_ice="#8abeb7"
_h_sage="#b5bd68"
_h_fn="#f0c674"

export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=$_h_comment"
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
bindkey '^ ' autosuggest-accept 2>/dev/null

autoload -Uz vcs_info
autoload -Uz add-zsh-hook
add-zsh-hook precmd vcs_info

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' unstagedstr '!'
zstyle ':vcs_info:git:*' formats "%F{$_h_gold}%b%f%F{$_h_comment}%m%f%F{$_h_ember}%u%f%F{$_h_moss}%c%f"
zstyle ':vcs_info:git:*' actionformats "%F{$_h_gold}%b%f|%F{$_h_fire}%a%f%F{$_h_comment}%m%f%F{$_h_ember}%u%f%F{$_h_moss}%c%f"
zstyle ':vcs_info:git*+set-message:*' hooks git-untracked

+vi-git-untracked() {
if [[ $(git rev-parse --is-inside-work-tree 2>/dev/null) == 'true' ]] &&
git status --porcelain | grep -q '^??' 2>/dev/null; then
hook_com[misc]='?'
fi
}
# Build the git prompt segment as a plain variable (avoids nesting %F{...}
# inside ${var:+...}, which is what was producing the stray "}").

_build_git_segment() {
if [[ -n "$vcs_info_msg_0" ]]; then
_git_segment=" %F{$_h_gold}${ICO_GIT}%f${vcs_info_msg_0}"
else
_git_segment=""
fi
}

add-zsh-hook precmd _build_git_segment

_MISSION_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/zsh_mission"

mission() {
if [[ -z "$1" ]]; then
rm -f "$_MISSION_FILE"
print "mission terminated, target released"
else
echo "$1" > "$_MISSION_FILE"
print "target locked: $1"
fi
}

_precmd_mission() {
if [[ -s "$_MISSION_FILE" ]]; then
_mission_seg=" %F{$_h_sun}${ICO_TARGET}$(<"$_MISSION_FILE")%f"
else
_mission_seg=""
fi
}
add-zsh-hook precmd _precmd_mission

: "${ZSH_ICONS:=1}"

if [[ "$ZSH_ICONS" == "1" ]]; then
ICO_SSH="󰣀 "
ICO_DIR="󰉋 "
ICO_GIT="󰊢 "
ICO_ARROW="❯"
ICO_VENV="󰌘 "
ICO_JOBS="󰁫 "
ICO_TARGET="◆ "
ICO_HEART="◇"
else
ICO_SSH="[ssh] "
ICO_DIR=""
ICO_GIT="git:"
ICO_ARROW=">"
ICO_VENV="venv:"
ICO_JOBS="jobs:"
ICO_TARGET="[target] "
ICO_HEART=""
fi

if [[ -n "$SSH_CLIENT" || -n "$SSH_TTY" ]]; then
_ssh_indicator="%F{$_h_fire}${ICO_SSH}%f"
else
_ssh_indicator=""
fi

PROMPT='%F{$_h_bg3}╭%f ${_ssh_indicator}%F{$_h_fg}0xSxtrless%f %F{$_h_bg3}·%f %F{$_h_cobalt}${ICO_DIR}%~%f${_mission_seg}${_git_segment}
%F{$_h_bg3}╰%f %(?.%F{$_h_sage}${ICO_ARROW}%f.%F{$_h_rose}${ICO_ARROW}%f) '

RPROMPT='%F{$_h_sage}${VIRTUAL_ENV:+${ICO_VENV}${VIRTUAL_ENV:t} }%f%(1j.%F{$_h_amber}${ICO_JOBS}%j%f .)%F{$_h_cobalt}${ICO_HEART}%f %F{$_h_comment}%D{%H:%M}%f'

if command -v fzf &>/dev/null; then
  # Load completions + keybindings (Debian/Parrot paths, then common fallbacks)
  [ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && source /usr/share/doc/fzf/examples/key-bindings.zsh
  [ -f /usr/share/doc/fzf/examples/completion.zsh ] && source /usr/share/doc/fzf/examples/completion.zsh
  [ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

  export FZF_DEFAULT_OPTS="--height=70% --layout=reverse --border=rounded --margin=0,1 --info=inline --prompt='▸ ' --pointer='◆' --marker='✓' --separator='─' --scrollbar='│' \
    --color=bg+:#2b2e32,bg:#1d1f21,spinner:#de935f,hl:#81a2be \
    --color=fg:#c5c8c6,header:#81a2be,info:#707880,pointer:#81a2be \
    --color=marker:#b5bd68,fg+:#eaeaea,prompt:#81a2be,hl+:#7aa6da \
    --color=border:#373b41,label:#a3a6a4,gutter:#1d1f21"
  if command -v fd &>/dev/null; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  fi
  # Preview panes
  export FZF_CTRL_T_OPTS="--preview 'if [ -d {} ]; then eza -lah --group-directories-first --icons --color=always {} 2>/dev/null | head -200; else bat --color=always --style=numbers --line-range=:120 {} 2>/dev/null; fi' --preview-window=right:55%:wrap"
  export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons --color=always {} 2>/dev/null | head -120' --preview-window=right:55%"
  export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window=down:3:wrap:hidden --bind ?:toggle-preview"

  # Key reroute: ^F (files) / Alt-F (cd)
  for _km in emacs viins vicmd; do
    bindkey -M "$_km" -r '^T' 2>/dev/null
    bindkey -M "$_km" -r '\ef' 2>/dev/null
    bindkey -M "$_km" '^F' fzf-file-widget
    bindkey -M "$_km" '\ef' fzf-cd-widget
  done
  unset _km
fi

if command -v zoxide &>/dev/null; then
eval "$(zoxide init zsh --cmd cd)"
fi

export BAT_THEME="Hybrid"
export BAT_STYLE="numbers,changes,header"
export EZA_COLORS='di=38;2;129;162;190:ln=38;2;138;190;183:ex=38;2;181;189;104:fi=38;2;197;200;198:pi=38;2;240;198;116:so=38;2;178;148;187:bd=38;2;222;147;95:cd=38;2;222;147;95:or=38;2;204;102;102:*.md=38;2;138;190;183:*.py=38;2;222;147;95:*.go=38;2;138;190;183:*.json=38;2;178;148;187:*.toml=38;2;178;148;187:*.yaml=38;2;178;148;187:*.yml=38;2;178;148;187:*.lua=38;2;129;162;190:*.ex=38;2;178;148;187:*.exs=38;2;178;148;187:*.heex=38;2;138;190;183'
export LS_COLORS="$EZA_COLORS"
export MANPAGER="sh -c 'col -bx | bat -l man -p --theme=\"Hybrid\" 2>/dev/null || less -R'"
export MANROFFOPT="-c"
export LESS='-R --mouse --wheel-lines=3'
export PAGER='less -R'

# ripgrep defaults
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/config"

if command -v eza &>/dev/null; then
alias ls='eza --group-directories-first --icons'
alias l='eza -lah --group-directories-first --icons --git'
alias ll='eza -lh --group-directories-first --icons --git'
alias la='eza -a --group-directories-first --icons'
alias lt='eza -lah --sort=modified --group-directories-first --icons --git'
alias lS='eza -lah --sort=size --group-directories-first --icons --git'
alias tree='eza --tree --level=2 --icons --git'
alias t2='eza --tree --level=2 --icons --git'
alias t3='eza --tree --level=3 --icons --git'
else
alias l='ls -lah --group-directories-first'
alias ll='ls -lh --group-directories-first'
alias lt='ls -lahrt --group-directories-first'
alias lS='ls -lahS --group-directories-first'
fi

if command -v batcat &>/dev/null; then
alias cat='batcat --paging=never --theme="Hybrid" --style=plain'
elif command -v bat &>/dev/null; then
alias cat='bat --paging=never --theme="Hybrid" --style=plain'
fi

if [[ -d "$HOME/Documents/PlatformIO/Projects/velo_box" ]]; then
  alias velo="cd $HOME/Documents/PlatformIO/Projects/velo_box && vim ."
fi

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias mkdir='mkdir -pv'
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -Iv'
alias ln='ln -iv'

# quick edits / nav
if command -v xdg-open &>/dev/null; then alias o='xdg-open'
elif command -v open &>/dev/null; then alias o='open'
fi
alias cls='clear'
alias h='history 1'
alias j='jobs -l'
alias path='echo -e ${PATH//:/\\n}'
alias now='date +"%Y-%m-%d %H:%M:%S"'
alias week='date +%V'

if command -v ss &>/dev/null; then
  alias ports='ss -tulanp'
  alias ns='ss -tulpn'
elif command -v lsof &>/dev/null; then
  alias ports='lsof -nP -iTCP -sTCP:LISTEN'
  alias ns='lsof -nP -i -P'
fi
alias portsl='lsof -i -P -n'
alias myip='curl -s https://ipinfo.io/ip'
alias digx='dig +short'
alias headers='curl -I -s -L'

alias psg='ps aux | grep -v grep | grep -i'
alias mem='ps aux --sort=-%mem | head -20'
alias cpu='ps aux --sort=-%cpu | head -20'

alias zshrc='$EDITOR ~/.zshrc'
alias reload='source ~/.zshrc'
alias c="clear"
alias rec='scene-rec toggle'
alias hud='(starless-hud &>/dev/null &)'
# Git — these intentionally override the oh-my-zsh git plugin's defaults
# (e.g. its gl='git pull') since they're sourced after the plugin.

alias gs='git status -sb'
alias ga='git add'
alias gaa='git add -A'
alias gc='git commit -v'
alias gcm='git commit -m'
alias gp='git push'
alias gpl='git pull --rebase'
alias gl='git log --oneline --graph --decorate -20'
alias gll='git log --graph --pretty=format:"%C(#81a2be)%h%Creset %C(#b5bd68)%s%Creset %C(#707880)%cr %an%Creset" -20'
alias gd='git diff'
alias gds='git diff --staged'
alias gb='git branch -vv'
alias gco='git checkout'
alias gsw='git switch'
alias lg='lazygit'

alias bbemu='VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.x86_64.json emulator -avd bugbounty -writable-system -snapshot bugbounty_burp -no-snapshot-save -skin 720x1280'
alias bbemu-headless='emulator -avd bugbounty -writable-system -snapshot bugbounty_clean -no-snapshot-save -gpu swiftshader_indirect -no-window -no-boot-anim & sleep 15 && scrcpy -s emulator-5554'

if command -v nmap &>/dev/null; then
alias scan-quick='nmap -T4 -F -Pn --open' # fast sweep, common ports
alias scan-top='nmap -T4 --top-ports 100 -Pn -sV' # services on the usual
alias scan-all='nmap -T4 -p- -Pn -sV' # every single port
alias scan-ping='nmap -sn' # host discovery
fi

if command -v nc &>/dev/null; then
listen() { # reverse-shell catcher (BSD nc has no -p with -l)
  if _is_mac; then nc -lv "${1:-4444}"; else nc -lvnp "${1:-4444}"; fi
}
fi

if command -v openssl &>/dev/null; then
cert() { echo | openssl s_client -connect "${1:?usage: cert HOST [PORT]}":${2:-443} 2>/dev/null | openssl x509 -noout -text 2>/dev/null; }
fi

if command -v ip &>/dev/null; then
  alias ipa='ip -br -c a'
  alias myroutes='ip route'
else
  alias ipa='ifconfig'
  alias myroutes='netstat -rn -f inet'
fi

b64e() { printf '%s' "$1" | base64; }
b64d() { printf '%s' "$1" | base64 -d; printf '\n'; }
urlenc() { python3 -c 'import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))' "$1"; }
urldec() { python3 -c 'import urllib.parse,sys; print(urllib.parse.unquote(sys.argv[1]))' "$1"; }
mkhash() {
  if command -v sha256sum &>/dev/null; then printf '%s' "$1" | sha256sum | cut -d' ' -f1
  else printf '%s' "$1" | shasum -a 256 | cut -d' ' -f1
  fi
}
if command -v ip &>/dev/null; then
  lhost() { ip route get 1.1.1.1 2>/dev/null | awk '{print $7; exit}'; }
else
  lhost() { route -n get default 2>/dev/null | awk '/gateway/{print $2; exit}'; }
fi

_mantras=(
"enumerate slowly. the box keeps its secrets in the details."
"a quiet shell is a fast shell."
"read the response twice; it already told you."
"one port at a time, one flag at a time."
"the target is patient. be more patient."
"notes now, writeup later."
"measure twice, pwn once."
"the answer is usually in /etc."
)
_random_mantra() { print -n "$_mantras[$((RANDOM % ${#_mantras} + 1))]"; }

motivate() {
print -P "%F{$_h_sun}${ICO_TARGET}%f%F{$_h_fg_dim}$(_random_mantra)%f"
}

if [[ "$ZSH_MANTRA" != "0" ]]; then
_mantra_file="${XDG_CACHE_HOME:-$HOME/.cache}/zsh_mantra"
_mantra_today="$(date +%F)"
if [[ -f "$_mantra_file" && "$(<"$_mantra_file")" == "$_mantra_today" ]]; then
: # already said it today
else
echo "$_mantra_today" > "$_mantra_file"
print -P ""
print -P "%F{$_h_cobalt}▸%f %F{$_h_fg}STARLESS%f %F{$_h_bg3}│%f %F{$_h_comment}%m · %D{%A %d %b}%f"
print -P "%F{$_h_bg3}─────────────────────────────────────%f"
if command -v fastfetch &>/dev/null && [[ "$ZSH_FASTFETCH" != "0" ]]; then
fastfetch
print -P ""
fi
fi
unset _mantra_file _mantra_today
fi

xtract() {
if [ -f "$1" ]; then
case "$1" in
*.tar.bz2) tar xjf "$1" ;;
*.tar.gz) tar xzf "$1" ;;
*.tar.xz) tar xf "$1" ;;
*.bz2) bunzip2 "$1" ;;
*.rar) unrar x "$1" ;;
*.gz) gunzip "$1" ;;
*.tar) tar xf "$1" ;;
*.tbz2) tar xjf "$1" ;;
*.tgz) tar xzf "$1" ;;
*.zip) unzip "$1" ;;
*.xz) unxz "$1" ;;
*.Z) uncompress "$1";;
*.7z) 7z x "$1" ;;
*.deb) dpkg-deb -x "$1" . ;;
*) echo "Unknown: '$1'" ;;
esac
else
echo "Not a file: '$1'"
fi
}

hex() { xxd "$1" | head -20; }
serve() { python3 -m http.server "${1:-8080}"; }
ff() { find . -type f -iname "${1}" 2>/dev/null; }
fstr() { grep -rIin "$1" . 2>/dev/null | head -30; }
weather() { curl -s "wttr.in/${1:-}"; }
gcom() { git add -A && git commit -m "$1"; }
backup() { cp -v "$1" "$1.bak.$(date +%Y%m%d_%H%M%S)"; }

venv() {
local name="${1:-.venv}"
[ -d "$name" ] || python3 -m venv "$name"
source "$name/bin/activate"
}

hr() {
local cols=$(tput cols)
printf "%b" "\033[38;2;52;63;82m"
printf '%*s\n' "$cols" '' | tr ' ' '─'
printf "%b" "\033[0m"
}

pioreset() {
local env="${1:-$(basename $(pwd))}"
rm -rf ".pio/build/$env"
pio run -e "$env" && pio run -e "$env" -t compiledb
}

zstyle ':completion:' menu select
zstyle ':completion:' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=' 'l:|= r:|='
zstyle ':completion:' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:' rehash true
zstyle ':completion:' group-name ''
zstyle ':completion::descriptions' format "%F{$_h_gold}-- %d --%f"
zstyle ':completion::warnings' format "%F{$_h_fire}-- no matches --%f"

bindkey '^[[A' up-line-or-search
bindkey '^[[B' down-line-or-search
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
# Word-jump on xterm/kitty-style sequences (additive; palette untouched)

bindkey '^[[1;5C' forward-word # Ctrl+Right
bindkey '^[[1;5D' backward-word # Ctrl+Left
bindkey '^[[1;3C' forward-word # Alt+Right
bindkey '^[[1;3D' backward-word # Alt+Left
bindkey '^[[C' forward-char
bindkey '^[[D' backward-char
bindkey '^W' backward-kill-word
bindkey '^[[3;5~' kill-word # Ctrl+Del
bindkey '^H' backward-delete-char
bindkey '^[[Z' reverse-menu-complete
# NOTE: ^R is handled by fzf (sourced in TOOLING section)

[ -f ~/.zshrc.local ] && source ~/.zshrc.local
# opam (OCaml package manager)

[[ ! -r "$HOME/.opam/opam-init/init.zsh" ]] || source "$HOME/.opam/opam-init/init.zsh" > /dev/null 2> /dev/null
if command -v fnm &>/dev/null; then
eval "$(fnm env --use-on-cd)"
fi
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv &>/dev/null; then
eval "$(pyenv init -)"
fi

# Local tools (pipx/opencode). `typeset -U path` above removes duplicates.
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"

# Quick system helpers
sysinfo() { fastfetch; }
please() { sudo $(fc -ln -1); }  # rerun last command with sudo
extract_here() { extract "$1"; }

# Project jump (fzf) - searches common code locations
proj() {
  local base dirs hit
  dirs=("$HOME/coding" "$HOME/Documents" "$HOME" "$HOME/.config")
  hit=$(fd -H -t d -d 3 '^\.git$' "${dirs[@]}" 2>/dev/null | sed 's|/\.git/$||' | sort -u | fzf --prompt='proj ▸ ' --height=60% --reverse --preview 'eza --tree --level=2 --icons --color=always {} 2>/dev/null | head -120')
  [ -n "$hit" ] && cd "$hit"
}

# C quick workflow (rawdog mode)
_cpu_count() {
  if command -v nproc &>/dev/null; then nproc
  elif command -v sysctl &>/dev/null; then sysctl -n hw.ncpu 2>/dev/null
  else getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2
  fi
}
cb() { make -j"$(_cpu_count)" "$@"; }
cr() { make run "$@"; }
cdb() { 
  if [ -f platformio.ini ]; then
    pio run -t compiledb
  elif [ -f CMakeLists.txt ]; then
    cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON && ln -sf build/compile_commands.json .
  else
    echo "No platformio.ini or CMakeLists.txt found. For raw C, run: cref && cinit"
  fi
}


# >>> starship >>>
# Opt-in only: by default the hybrid prompt above is used. Set
# ZSH_USE_STARSHIP=1 in ~/.zshrc.local (or your environment) to switch.
: "${ZSH_USE_STARSHIP:=0}"
if [[ "$ZSH_USE_STARSHIP" == "1" ]] && command -v starship &>/dev/null; then
  eval "$(starship init zsh)"
fi
# <<< starship <<<

# >>> white-room >>>
# Compact accountability line on new interactive shells, at most every 15 minutes.
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac
_wr_mtime() {
  if _is_mac; then stat -f %m "$1" 2>/dev/null || echo 0
  else stat -c %Y "$1" 2>/dev/null || echo 0
  fi
}
if [[ $- == *i* ]] && command -v wr >/dev/null 2>&1; then
  _wr_stamp="${XDG_RUNTIME_DIR:-/tmp}/wr-last-status-$(id -u)"
  _wr_last=0
  [[ -f "$_wr_stamp" ]] && _wr_last=$(_wr_mtime "$_wr_stamp")
  if (( $(date +%s) - _wr_last > 900 )); then
    _wr_line=$(wr status --short 2>/dev/null || true)
    if [[ -n "$_wr_line" && "$_wr_line" != *"not initialized"* ]]; then
      wr checkin 2>/dev/null || true
      : > "$_wr_stamp" 2>/dev/null || true
    fi
  fi
  unset _wr_stamp _wr_last _wr_line
fi
# <<< white-room <<<
