{
  flake.modules.homeManager.tmux = {
    config,
    lib,
    pkgs,
    ...
  }: let
    p = config.colorScheme.palette;
    tmuxThemeColours = {
      black = p.base00;
      dark-grey = p.base01;
      light-grey = p.base04;
      white = p.base05;
      red = p.base08;
      yellow = p.base0A;
      green = p.base0B;
      cyan = p.base0C;
      blue = p.base0D;
      magenta = p.base0E;
    };
    tmux-other-pane = pkgs.writeScriptBin "tmux-other-pane" ''
      #!/usr/bin/env bash
      if [ -z "$TMUX" ]; then
        echo "Not inside a tmux session"
        exit 1
      fi
      current_pane=$(tmux display-message -p "#{pane_index}")
      all_panes=($(tmux list-panes -F "#{pane_index}"))
      if [ "''${#all_panes[@]}" -ne 2 ]; then
        echo "Error: This script only works when there are exactly 2 panes in the window" >&2
        exit 2
      fi
      for pane in "''${all_panes[@]}"; do
        if [[ "$pane" != "$current_pane" ]]; then
          echo "$pane"
          exit 0
        fi
      done
      echo "UNKNOWN ERROR"
      exit 3
    '';
  in {
    home.packages = [tmux-other-pane];

    programs.tmux = {
      enable = true;
      keyMode = "vi";
      mouse = true;
      clock24 = true;
      baseIndex = 1;
      prefix = "C-a";
      escapeTime = 10;
      historyLimit = 50000;
      focusEvents = true;
      terminal = "tmux-256color";
      shell = "${pkgs.zsh}/bin/zsh";

      extraConfig = ''
        set -gu default-command
        set -g detach-on-destroy off
        set -g set-titles on
        set -g set-titles-string '#S'

        # Persistent "needs attention" marker. tmux-notify sets the @attention
        # window option when it alerts (see modules/shell/scripts/tmux-notify.sh);
        # the window-status-format below shows a  while it's set, and this hook
        # clears it as soon as you focus the window. tmux-notify also sets a
        # pane-level @attention (read by tmux-agents), cleared here likewise.
        set-hook -g pane-focus-in {
          set-option -uw @attention
          set-option -up @attention
        }

        # Popup listing every agent pane with its state; enter jumps to it.
        # run-shell (unlike display-popup) expands #{client_name}, so the
        # picker knows which terminal to open on and jump with.
        bind-key a run-shell -b "${pkgs.tmux-agents}/bin/tmux-agents --open-popup '#{client_name}'"

        # Popup to start work on a Jira ticket (or untracked work): picks the
        # ticket, branch and repo, then `bark add` opens <repo>/<branch>.
        bind-key b run-shell -b "${pkgs.start-work}/bin/start-work --open-popup '#{client_name}'"

        bind-key -n C-h if -F "#{@pane-is-vim}" 'send-keys C-h' 'select-pane -L'
        bind-key -n C-j if -F "#{@pane-is-vim}" 'send-keys C-j' 'select-pane -D'
        bind-key -n C-k if -F "#{@pane-is-vim}" 'send-keys C-k' 'select-pane -U'
        bind-key -n C-l if -F "#{@pane-is-vim}" 'send-keys C-l' 'select-pane -R'

        bind C-l send-keys 'C-l'

        unbind C-b
        unbind '"'
        unbind %
        unbind C-z

        unbind o
        bind-key o run-shell open-last-url
        unbind g
        bind-key g split-window -h -c "#{pane_current_path}"
        unbind h
        bind-key h split-window -c "#{pane_current_path}"
        unbind r
        bind-key r source ~/.config/tmux/tmux.conf

        set-option -g status-style "bg=#${p.base01},fg=#${p.base05}"
        set-option -g status-justify left
        set-option -g status-left-style none
        set-option -g status-left-length 80
        set-option -g status-right-style none
        set-option -g status-right-length 80
        set-option -g pane-border-style "fg=#${p.base01}"
        set-option -g pane-active-border-style "fg=#${p.base05}"
        set-option -g message-style "bg=#${p.base02},fg=#${p.base05}"
        set-option -g message-command-style "bg=#${p.base04},fg=#${p.base01}"
        set-option -g display-panes-colour "#${p.base01}"
        set-option -g display-panes-active-colour "#${p.base05}"
        set-window-option -g clock-mode-colour "#${p.base16}"
        set-window-option -g window-status-separator ""
        set-window-option -g window-status-style "bg=#${p.base0A},fg=#${p.base01}"
        set-window-option -g window-status-activity-style "bg=#${p.base01},fg=#${p.base04}"
        set-window-option -g window-status-current-style "bg=#${p.base0A},fg=#${p.base01}"
        set-window-option -g window-status-bell-style "bg=#${p.base12},fg=#${p.base00}"

        set-window-option -g window-status-current-format "#[bg=#${p.base0A},fg=#${p.base01},nobold,noitalics,nounderscore]#[bg=#${p.base0A},fg=#${p.base02}] #I #[bg=#${p.base0A},fg=#${p.base02},bold] #W#{?window_zoomed_flag,*Z,} #[bg=#${p.base01}]#[fg=#${p.base0A},nobold,noitalics,nounderscore]"
        # Inactive windows show a  while the @attention window option is set.
        set-window-option -g window-status-format "#[bg=#${p.base02},fg=#${p.base01},noitalics]#[bg=#${p.base02},fg=#${p.base05}] #I #[bg=#${p.base02},fg=#${p.base05}] #W#{?@attention,  ,} #[bg=#${p.base01}]#[fg=#${p.base02},noitalics]"
        set-option -g status-left "#[bg=#${p.base02},fg=#${p.base05}] #S #[fg=#${p.base02},bg=#${p.base01},nobold,noitalics,nounderscore]"
        # Leads with Claude agent counts per state (e.g. ⏳1 ✅2 💤3), empty
        # when there are none; refreshed every status-interval.
        set-option -g status-right "#(${pkgs.tmux-agents}/bin/tmux-agents --summary) #[fg=#${p.base03}, nobold, nounderscore, noitalics]#[bg=#${p.base03},fg=#${p.base05}] %Y-%m-%d  %H:%M #[fg=#${p.base02},bg=#${p.base03},nobold,noitalics,nounderscore]#[bg=#${p.base02},fg=#${p.base05}] #h"
        set-window-option -g mode-style "fg=#${p.base05},bg=#${p.base02}"

        ${lib.concatStrings (lib.mapAttrsToList (name: colour: ''
            set-option -g ${config.colorScheme.variant}-theme-${name} "#${colour}"
          '')
          tmuxThemeColours)}
        # fzf's built-in theme uses fixed 256-colour indices that ignore the terminal palette.
        set-environment -g FZF_DEFAULT_OPTS "--color=16"
      '';
    };
  };
}
