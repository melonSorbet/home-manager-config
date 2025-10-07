{ config, pkgs, ... }:

{
  home.stateVersion = "25.05";
  home.username = "user";
  home.homeDirectory = "/home/user";

  # Install zoxide and other tools
  home.packages = with pkgs; [
    fzf
    zoxide
    zsh-autocomplete
    kubectl
    minikube

    # Compiler 

    nodejs_24
    gcc
    clang
    cargo

    # Neovim 
    wl-clipboard
    neovim

  ];
  programs.zoxide.enable = true;
  programs.zoxide.enableZshIntegration = true;
  programs.zoxide.options = [ "--cmd cd" ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ll = "ls -l";
      update = "sudo nixos-rebuild switch";
    };

    oh-my-zsh = {
      enable = true;
      theme = "agnoster";
      plugins = [ "git" ];
    };

    history.size = 10000;
  };
  programs.tmux = {
    enable = true;
    plugins = with pkgs; [
      tmuxPlugins.sensible
      {
        plugin = tmuxPlugins.resurrect;
        extraConfig = ''
          set -g @resurrect-strategy-vim 'session'
          set -g @resurrect-strategy-nvim 'session'
          set -g @resurrect-capture-pane-contents 'on'
        '';
      }
      {
        plugin = tmuxPlugins.continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-boot 'on'
          set -g @continuum-save-interval '10'
        '';
      }
      {
        plugin = tmuxPlugins.kanagawa;
        extraConfig = ''
          setw -g clock-mode-colour default
          set -g @kanagawa-ignore-window-colors true

        '';
      }
      tmuxPlugins.yank
      tmuxPlugins.prefix-highlight
    ];
    extraConfig = ''
      unbind C-b
      set-option -g prefix C-a
      bind-key C-a send-prefix

      bind | split-window -h
      bind - split-window -v
      unbind '"'
      unbind %
      set -g base-index 1
      setw -g pane-base-index 1

      # Ensure window index numbers get reordered on delete.
      set-option -g renumber-windows on
      bind r source-file /home/user/.config/tmux/tmux.conf \; display-message "Config reloaded!"

      # tmux plugins.
      bind -n M-Left select-pane -L
      bind -n M-Right select-pane -R
      bind -n M-Up select-pane -U
      bind -n M-Down select-pane -D

      set -g mouse on

      set-option -g allow-rename off
      bind-key -T copy-mode-vi y send -X copy-pipe-and-cancel "wl-copy"

      set -g default-terminal "tmux-256color"
      set -ag terminal-overrides ",xterm-256color:RGB"
    '';
  };
  home.sessionVariables = { TERM = "xterm-256color"; };
}
