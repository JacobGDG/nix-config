{
  flake.modules.homeManager.tmux = {
    config,
    pkgs,
    ...
  }: let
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

      plugins = with pkgs; [
        {
          plugin = tmuxPlugins.gruvbox;
          extraConfig = "set -g @tmux-gruvbox 'dark'";
        }
      ];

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

        # Popup listing every Claude pane with its state; enter jumps to it.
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

        # Mirrors the gruvbox theme's inactive window format (which loads before
        # this extraConfig) but adds a  driven by the @attention window option.
        set-window-option -g window-status-format "#[bg=#${config.colorScheme.palette.base02},fg=#${config.colorScheme.palette.base01},noitalics]#[bg=#${config.colorScheme.palette.base02},fg=#${config.colorScheme.palette.base05}] #I #[bg=#${config.colorScheme.palette.base02},fg=#${config.colorScheme.palette.base05}] #W#{?@attention,  ,} #[bg=#${config.colorScheme.palette.base01}]#[fg=#${config.colorScheme.palette.base02},noitalics]"
        set-option -g status-left "#[bg=#${config.colorScheme.palette.base02},fg=#${config.colorScheme.palette.base05}] #S #[fg=#${config.colorScheme.palette.base02},bg=#${config.colorScheme.palette.base01},nobold,noitalics,nounderscore]"
        # Leads with Claude agent counts per state (e.g. ⏳1 ✅2 💤3), empty
        # when there are none; refreshed every status-interval.
        set-option -g status-right "#(${pkgs.tmux-agents}/bin/tmux-agents --summary) #[fg=#${config.colorScheme.palette.base03}, nobold, nounderscore, noitalics]#[bg=#${config.colorScheme.palette.base03},fg=#${config.colorScheme.palette.base05}] %Y-%m-%d  %H:%M #[fg=#${config.colorScheme.palette.base02},bg=#${config.colorScheme.palette.base03},nobold,noitalics,nounderscore]#[bg=#${config.colorScheme.palette.base02},fg=#${config.colorScheme.palette.base05}] #h"
        set-window-option -g mode-style "fg=#${config.colorScheme.palette.base05},bg=#${config.colorScheme.palette.base02}"
      '';
    };
  };
}
