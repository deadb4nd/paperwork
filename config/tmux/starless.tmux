# Starless — 0xSxtrless terminal identity
# OneDark-rooted graphite, cobalt signature, calm professional contrast.

# ── Core ───────────────────────────────────────────────────────────────
set -g default-terminal "tmux-256color"
set -as terminal-features ",alacritty*:RGB"
set -as terminal-features ",xterm-ghostty*:RGB"
set -as terminal-features ",ghostty*:RGB"
set -as terminal-features ",xterm-256color:RGB"
set -s escape-time 0
set -g history-limit 100000
set -g focus-events on
set -g set-clipboard on
set -g base-index 1
setw -g pane-base-index 1
set -g renumber-windows on
set -g set-titles on
set -g set-titles-string "#S · #I:#W · #T"

# ── Prefix ─────────────────────────────────────────────────────────────
unbind C-b
set -g prefix C-a
bind C-a send-prefix

# ── Behavior ───────────────────────────────────────────────────────────
setw -g mode-keys vi
set -g mouse on
set -g status-interval 3
set -g display-time 1500
set -g allow-rename off
setw -g automatic-rename off
setw -g monitor-activity off
set -g visual-activity off
set -g bell-action none

# ── Navigation / workflow ──────────────────────────────────────────────
bind r source-file ~/.tmux.conf \; display-message " starless reloaded "
bind -r h select-pane -L
bind -r j select-pane -D
bind -r k select-pane -U
bind -r l select-pane -R
bind -r H resize-pane -L 5
bind -r J resize-pane -D 5
bind -r K resize-pane -U 5
bind -r L resize-pane -R 5
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"
bind c new-window -c "#{pane_current_path}"
bind a last-window
bind x kill-pane
bind X kill-window
bind z resize-pane -Z
bind s choose-tree -Zs
bind R command-prompt -I "#S" -p "rename session:" "rename-session -- '%%'"
bind e command-prompt -I "#W" -p "rename window:" "rename-window -- '%%'"

bind -n M-1 select-window -t :1
bind -n M-2 select-window -t :2
bind -n M-3 select-window -t :3
bind -n M-4 select-window -t :4
bind -n M-5 select-window -t :5
bind -n M-6 select-window -t :6
bind -n M-7 select-window -t :7
bind -n M-8 select-window -t :8
bind -n M-9 select-window -t :9

# ── Copy mode ──────────────────────────────────────────────────────────
bind -T copy-mode-vi v send -X begin-selection
bind -T copy-mode-vi r send -X rectangle-toggle
bind -T copy-mode-vi q send -X cancel
if-shell -b 'command -v wl-copy >/dev/null' \
  "bind -T copy-mode-vi y send -X copy-pipe-and-cancel 'wl-copy'; bind -T copy-mode-vi Enter send -X copy-pipe-and-cancel 'wl-copy'" \
  "bind -T copy-mode-vi y send -X copy-pipe-and-cancel 'xclip -in -selection clipboard'; bind -T copy-mode-vi Enter send -X copy-pipe-and-cancel 'xclip -in -selection clipboard'"

# ── Starless palette ───────────────────────────────────────────────────
# bg0 #1D2129  bg1 #232A35  bg2 #2A3342  bg3 #343F52
# fg  #EAF0FA  dim #B8C4D6  mute #6C7A92
# cobalt #64B5FF  ice #79D7E3  sage #97D4A6  amber #EBCB8B  lavender #C7A6FF  rose #FF869A

set -g pane-border-lines single
set -g pane-border-style "fg=#343F52"
set -g pane-active-border-style "fg=#64B5FF"
set -g pane-border-indicators colour
set -g display-panes-colour "#343F52"
set -g display-panes-active-colour "#64B5FF"

set -g status on
set -g status-position bottom
set -g status-justify left
set -g status-left-length 80
set -g status-right-length 120
set -g status-style "fg=#B8C4D6,bg=#1D2129"
set -g message-style "fg=#1D2129,bg=#64B5FF,bold"
set -g message-command-style "fg=#EBCB8B,bg=#232A35"
set -g mode-style "fg=#EAF0FA,bg=#334056"
set -g clock-mode-colour "#64B5FF"
set -g popup-border-style "fg=#343F52"
set -g popup-style "fg=#EAF0FA,bg=#232A35"

set -g status-left "#[fg=#64B5FF,bold]▸ #[fg=#EAF0FA,bold]0xSxtrless #[fg=#343F52]│ #[fg=#64B5FF]#S #[fg=#343F52]│ "
set -g window-status-separator ""
set -g window-status-format "#[fg=#6C7A92,bg=#1D2129] #I #[fg=#B8C4D6]#W "
set -g window-status-current-format "#[fg=#1D2129,bg=#64B5FF,bold] #I #[fg=#1D2129,bg=#64B5FF,bold]#W #[fg=#64B5FF,bg=#1D2129]"
set -g status-right "#[fg=#343F52]│ #[fg=#6C7A92]#{pane_current_path} #[fg=#343F52]│ #[fg=#6C7A92]%a #[fg=#B8C4D6]%d %b #[fg=#EAF0FA,bold]%H:%M "

# Prefix indicator
set -g @prefix_highlight_fg "#1D2129"
set -g @prefix_highlight_bg "#EBCB8B"
set -g @prefix_highlight_show_copy_mode on
set -g @prefix_highlight_copy_mode_attr "fg=#1D2129,bg=#79D7E3,bold"
set -g @prefix_highlight_prefix_prompt "CMD"
set -g @prefix_highlight_copy_prompt "COPY"

# ── Plugins ────────────────────────────────────────────────────────────
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-sensible'
set -g @plugin 'tmux-plugins/tmux-yank'
set -g @plugin 'tmux-plugins/tmux-prefix-highlight'
run '~/.tmux/plugins/tpm/tpm'
