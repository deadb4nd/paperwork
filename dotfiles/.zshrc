
# ── Locale ───────────────────────────────────────────────────────
# Keep shell messages, git output, and tooling in English.
export LANG=en_US.UTF-8
export LANGUAGE=en_US:en
export LC_ALL=en_US.UTF-8

export FZF_BASE="${FZF_BASE:-/usr}"
export ZSH="$HOME/.oh-my-zsh"
export PATH="$HOME/.nimble/bin:$HOME/bin:/usr/local/bin:$PATH"
export PATH="$PATH:$HOME/.cargo/bin"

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

ZSH_THEME="agnoster"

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
fzf
)
# These three are NOT bundled with oh-my-zsh — they must be cloned into
# $ZSH_CUSTOM/plugins/. Only enable them if they're actually present,
# otherwise oh-my-zsh throws a "plugin not found" error on every new shell.

_zsh_custom_dir="${ZSH_CUSTOM:-$ZSH/custom}"
for _optional_plugin in zsh-completions zsh-autosuggestions zsh-syntax-highlighting; do
if [[ -d "$_zsh_custom_dir/plugins/$_optional_plugin" ]]; then
plugins+=("$_optional_plugin")
fi
done
unset _optional_plugin _zsh_custom_dir

source $ZSH/oh-my-zsh.sh

# Starless palette (from ~/.config/nvim/lua/starless.lua)
_h_bg0="#1D2129"
_h_bg1="#232A35"
_h_bg2="#2A3342"
_h_bg3="#343F52"
_h_bg4="#262F3D"
_h_bg5="#313C4F"
_h_bg6="#334056"
_h_fg="#EAF0FA"
_h_fg_dim="#B8C4D6"
_h_red="#FF869A"
_h_green="#97D4A6"
_h_green2="#97D4A6"
_h_yellow="#EBCB8B"
_h_blue="#64B5FF"
_h_pink="#C7A6FF"
_h_aqua="#79D7E3"
_h_orange="#F5C46F"
_h_gray="#B8C4D6"
_h_ash="#6C7A92"
_h_violet="#C7A6FF"
_h_gold="#64B5FF"
_h_amber="#EBCB8B"
_h_ember="#97D4A6"
_h_fire="#FF869A"
_h_sun="#F5C46F"
_h_moss="#97D4A6"
_h_lagoon="#79D7E3"
_h_slate="#8FBCE6"
_h_plum="#C7A6FF"
_h_rose="#FF869A"
_h_comment="#6C7A92"
_h_hover="#313C4F"
_h_raised="#232A35"
_h_sel="#334056"
_h_cobalt="#64B5FF"
_h_ice="#89dceb"
_h_sage="#a6e3a1"
_h_fn="#F5C46F"

export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=$_h_comment"
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
bindkey '^ ' autosuggest-accept 2>/dev/null

autoload -Uz vcs_info
autoload -Uz add-zsh-hook
add-zsh-hook precmd vcs_info

zstyle ':vcs_info:' enable git
zstyle ':vcs_info:git:' check-for-changes true
zstyle ':vcs_info:git:' stagedstr '+'
zstyle ':vcs_info:git:' unstagedstr '!'
zstyle ':vcs_info:git:' formats "%F{$_h_gold}%b%f%F{$_h_comment}%m%f%F{$_h_ember}%u%f%F{$_h_moss}%c%f"
zstyle ':vcs_info:git:' actionformats "%F{$_h_gold}%b%f|%F{$_h_fire}%a%f%F{$_h_comment}%m%f%F{$_h_ember}%u%f%F{$_h_moss}%c%f"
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

PROMPT='%F{$_h_bg3}╭─%f ${_ssh_indicator}%F{$_h_fg}0xSxtrless%f %F{$_h_bg3}│%f %F{$_h_cobalt}${ICO_DIR}%~%f${_mission_seg}${_git_segment}
%F{$_h_bg3}╰─%f %(?.%F{$_h_cobalt}${ICO_ARROW}%f.%F{$_h_rose}${ICO_ARROW}%f) '

RPROMPT='%F{$_h_sage}${VIRTUAL_ENV:+${ICO_VENV}${VIRTUAL_ENV:t} }%f%(1j.%F{$_h_amber}${ICO_JOBS}%j%f .)%F{$_h_cobalt}${ICO_HEART}%f %F{$_h_comment}%D{%H:%M}%f'

if command -v fzf &>/dev/null; then
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export FZF_DEFAULT_OPTS="--height=70% --layout=reverse --border=rounded --margin=0,1 --info=inline --prompt='▸ ' --pointer='◆' --marker='✓' --separator='─' --scrollbar='│' \
  --color=bg+:#2A3342,bg:#1D2129,spinner:#F5C46F,hl:#64B5FF \
  --color=fg:#EAF0FA,header:#64B5FF,info:#6C7A92,pointer:#64B5FF \
  --color=marker:#97D4A6,fg+:#EAF0FA,prompt:#64B5FF,hl+:#82C4FF \
  --color=border:#343F52,label:#B8C4D6"
if command -v fd &>/dev/null; then
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi
# Preview panes — additive, keeps the palette above intact.
export FZF_CTRL_T_OPTS="--preview 'if [ -d {} ]; then eza -lah --group-directories-first --icons {} 2>/dev/null; else bat --color=always --style=numbers --line-range=:80 {} 2>/dev/null; fi'"
export FZF_ALT_C_OPTS="--preview 'eza -lah --group-directories-first --icons {} 2>/dev/null'"
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window hidden:wrap"

# ── KEY REROUTE ────────────────────────────────────────────────────
# fzf's own key-bindings put ^T (files) and Alt-C (cd) on the widgets;
# this session prefers ^F / Alt-F (the widget env var names stay
# FZF_CTRL_T_* / FZF_ALT_C_* because the widgets read those by name).
for _km in emacs viins vicmd; do
    bindkey -M "$_km" -r '^T' 2>/dev/null
    bindkey -M "$_km" -r '\ec' 2>/dev/null
    bindkey -M "$_km" '^F' fzf-file-widget
    bindkey -M "$_km" '\ef' fzf-cd-widget
done
unset _km

# ── CHEATSHEET ───────────────────────────────────────────────────
# Alt-H → cheatsheet in less (also bound in tmux :prefix ?)
zle -N _show_cheatsheet
_show_cheatsheet() {
    zle -K main
    less -R -X "$HOME/.config/starless-cheatsheet"
    zle reset-prompt
}
for _km in emacs viins; do
    bindkey -M "$_km" '\eh' _show_cheatsheet
done
unset _km

fi

if command -v zoxide &>/dev/null; then
eval "$(zoxide init zsh --cmd cd)"
fi

export BAT_THEME="Starless"
export BAT_STYLE="numbers,changes,header"
export EZA_COLORS='di=38;2;100;181;255:ln=38;2;121;215;227:ex=38;2;151;212;166:fi=38;2;234;240;250:pi=38;2;235;203;139:so=38;2;199;166;255:bd=38;2;245;198;111:cd=38;2;245;198;111:or=38;2;255;134;154:*.md=38;2;121;215;227:*.py=38;2;245;198;111:*.go=38;2;121;215;227:*.json=38;2;199;166;255:*.toml=38;2;199;166;255:*.yaml=38;2;199;166;255:*.yml=38;2;199;166;255:*.lua=38;2;100;181;255:*.ex=38;2;199;166;255:*.exs=38;2;199;166;255:*.heex=38;2;121;215;227'
export LS_COLORS="$EZA_COLORS"
export MANPAGER="sh -c 'col -bx | bat -l man -p --theme=\"Starless\" 2>/dev/null || col -bx'"
export MANROFFOPT="-c"

if command -v eza &>/dev/null; then
alias l='eza -lah --group-directories-first --icons --git'
alias ll='eza -lh --group-directories-first --icons --git'
alias lt='eza -lah --sort=modified --group-directories-first --icons --git'
alias lS='eza -lah --sort=size --group-directories-first --icons --git'
alias tree='eza --tree --level=2 --icons --git'
else
alias l='ls -lah --group-directories-first'
alias ll='ls -lh --group-directories-first'
alias lt='ls -lahrt --group-directories-first'
alias lS='ls -lahS --group-directories-first'
fi

if command -v batcat &>/dev/null; then
alias cat='batcat --paging=never --theme="Catppuccin Mocha" --style=plain'
elif command -v bat &>/dev/null; then
alias cat='bat --paging=never --theme="Catppuccin Mocha" --style=plain'
fi

alias velo="cd /home/itz_4ura/Documents/PlatformIO/Projects/velo_box && vim ."

alias ..='cd ..'
alias ...='cd ../..'
alias mkdir='mkdir -pv'

alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -Iv'
alias ln='ln -iv'

alias ports='ss -tulanp'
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
alias gc='git commit -v'
alias gp='git push'
alias gl='git log --oneline --graph --decorate -20'
alias gd='git diff'
alias gds='git diff --staged'

alias bbemu='VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.x86_64.json emulator -avd bugbounty -writable-system -snapshot bugbounty_burp -no-snapshot-save -skin 720x1280'
alias bbemu-headless='emulator -avd bugbounty -writable-system -snapshot bugbounty_clean -no-snapshot-save -gpu swiftshader_indirect -no-window -no-boot-anim & sleep 15 && scrcpy -s emulator-5554'

if command -v nmap &>/dev/null; then
alias scan-quick='nmap -T4 -F -Pn --open' # fast sweep, common ports
alias scan-top='nmap -T4 --top-ports 100 -Pn -sV' # services on the usual
alias scan-all='nmap -T4 -p- -Pn -sV' # every single port
alias scan-ping='nmap -sn' # host discovery
fi

if command -v nc &>/dev/null; then
listen() { nc -lvnp "${1:-4444}"; } # reverse-shell catcher
fi

if command -v openssl &>/dev/null; then
cert() { echo | openssl s_client -connect "${1:?usage: cert HOST [PORT]}":${2:-443} 2>/dev/null | openssl x509 -noout -text 2>/dev/null; }
fi

alias ns='ss -tulpn'
alias ipa='ip -br -c a'
alias myroutes='ip route'

b64e() { printf '%s' "$1" | base64; }
b64d() { printf '%s' "$1" | base64 -d; printf '\n'; }
urlenc() { python3 -c 'import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))' "$1"; }
urldec() { python3 -c 'import urllib.parse,sys; print(urllib.parse.unquote(sys.argv[1]))' "$1"; }
mkhash() { printf '%s' "$1" | sha256sum | cut -d' ' -f1; }
lhost() { ip route get 1.1.1.1 2>/dev/null | awk '{print $7; exit}'; }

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

mkcd() { mkdir -p "$1" && cd "$1"; }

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
export PATH="/home/itz_4ura/.local/bin:$PATH"
# opam (OCaml package manager)

[[ ! -r '/home/itz_4ura/.opam/opam-init/init.zsh' ]] || source '/home/itz_4ura/.opam/opam-init/init.zsh' > /dev/null 2> /dev/null
if command -v fnm &>/dev/null; then
eval "$(fnm env --use-on-cd)"
fi
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv &>/dev/null; then
eval "$(pyenv init -)"
fi

# Created by pipx on 2026-10-19 19:28:51
export PATH="$PATH:$HOME/.local/bin"

# opencode
export PATH=/home/itz_4ura/.opencode/bin:$PATH

# >>> starship >>>
if command -v starship &>/dev/null; then
  eval "$(starship init zsh)"
fi
# <<< starship <<<
