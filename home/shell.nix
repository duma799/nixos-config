{ pkgs, ... }:
let
  fastfetchApple = "fastfetch -c config.jsonc --logo-type kitty-direct --logo-width 34 --logo-height 17 --logo ${./dotfiles/fastfetch/nix-apple.png}";
in
{
  programs = {
    zsh = {
      enable = true;
      defaultKeymap = "emacs";
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting = {
        enable = true;
        styles = {
          arg0 = "fg=green";
          command = "fg=green";
          builtin = "fg=green";
          function = "fg=green";
          alias = "fg=green";
          hashed-command = "fg=green";
          precommand = "fg=green";
        };
      };
      history = {
        path = "$HOME/.zsh_history";
        size = 10000;
        save = 10000;
        append = true;
        ignoreDups = true;
      };
      shellAliases = {
        fastfetch1 = "fastfetch -c minimal.jsonc";
        fastfetch2 = "fastfetch -c config.jsonc";
        fastfetch3 = "fastfetch -c config.jsonc --logo-type kitty-direct --logo-width 34 --logo-height 17 --logo ${pkgs.nixos-icons}/share/icons/hicolor/512x512/apps/nix-snowflake.png";
        fastfetch4 = fastfetchApple;
        update = "rebuild";
        upgrade = "sudo aurora-update";
      };
      initContent = ''
        zstyle ':completion:*' menu select

        accept-suggestion-or-complete() {
          if [[ -n $POSTDISPLAY ]]; then
            zle autosuggest-accept
          else
            zle fzf-completion
          fi
        }
        zle -N accept-suggestion-or-complete
        ZSH_AUTOSUGGEST_IGNORE_WIDGETS+=(accept-suggestion-or-complete)
        bindkey '^I' accept-suggestion-or-complete

        fastfetch() {
          local accent
          accent=$(sed -n 's/^active_border_color[[:space:]]*\(#[[:xdigit:]]\{6\}\).*/\1/p' \
            "$HOME/.config/kitty/theme.conf" 2>/dev/null | head -1)
          if [[ $accent =~ '^#[[:xdigit:]]{6}$' ]]; then
            command fastfetch --logo-color-1 "$accent" --logo-color-2 "$accent" --color "$accent" "$@"
          else
            command fastfetch "$@"
          fi
        }

        if [[ -o interactive && -z $TMUX ]]; then
          if [[ -n $KITTY_WINDOW_ID || $TERM_PROGRAM == ghostty ]]; then
            ${fastfetchApple}
          else
            fastfetch -c minimal.jsonc
          fi
        fi
      '';
    };

    bash.enable = true;

    starship.enable = true;

    zoxide.enable = true;

    fzf.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    git = {
      enable = true;
      settings = {
        user = {
          name = "duma799";
          email = "84445850+duma799@users.noreply.github.com";
        };
        alias = {
          co = "checkout";
          br = "branch";
          ci = "commit";
          st = "status";
        };
        init.defaultBranch = "master";
        pull.rebase = true;
        push.autoSetupRemote = true;
        diff = {
          algorithm = "histogram";
          colorMoved = "plain";
          mnemonicPrefix = true;
        };
        commit.verbose = true;
        column.ui = "auto";
        branch.sort = "-committerdate";
        tag.sort = "-version:refname";
        rerere = {
          enabled = true;
          autoupdate = true;
        };
      };
    };

    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
      settings = {
        git_protocol = "https";
        clipboard = "enabled";
        aliases.co = "pr checkout";
      };
    };
  };

  xdg.configFile = {
    "starship.toml".source = ./dotfiles/starship.toml;
    "tmux/tmux.conf".source = ./dotfiles/tmux/tmux.conf;
    "fastfetch".source = ./dotfiles/fastfetch;
  };

  home.packages = with pkgs; [
    fastfetch
    tmux
    lazygit
    eza
    bat
    ripgrep
    fd
    jq
    btop
    cava
    yt-dlp
    tldr
    herdr
    cliamp
  ];
}
