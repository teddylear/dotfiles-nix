{
  git-username,
  git-email,
  jjPkg,
  herdrPkg,
  lumenPkg,
  personalMachine,
  unstablePkgs,
}: {
  config,
  pkgs,
  ...
}: let
  inherit (pkgs) lib;

  enableOpenCode = git-username == "teddylear";
in {
  home.packages = with pkgs;
    [
      rustup
      ripgrep
      scooter
      bat
      jq
      tree
      delta
      sd
      fd
      gh
      awscli2
      unzip
      _1password-cli
      pipenv
      fzf
      just
      nodejs_24
      ansible
      stow
      hyperfine
      jira-cli-go
      httpstat
      bottom
      luajit
      luajitPackages.luarocks
      eza
      uv
      unstablePkgs.tree-sitter
      jjPkg
      jjui
      # switching between the two depending on when neovim updates
      unstablePkgs.neovim
      # neovim
      hurl
      atuin

      gopls
      terraform-ls
      lua-language-server
      bash-language-server

      alejandra
      stylua

      delve
      llvmPackages.lldb

      bacon
      air
      lumenPkg
      (pkgs.callPackage ./packages/hunk.nix {})
    ]
    ++ lib.optionals personalMachine [
      herdrPkg
    ];

  home.file.".ssh/config".source = ././config/ssh-agent-config;
  home.file."tmux-session.fish" = {
    source = ././scripts/tmux-session.fish;
    executable = true;
  };
  home.file.".local/bin/tui_tmux_window.sh" = {
    source = ././scripts/tui_tmux_window.sh;
    executable = true;
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    LANG = "en_US.UTF-8";
    LC_ALL = "en_US.UTF-8";
    LC_CTYPE = "en_US.UTF-8";
    MCFLY_KEY_SCHEME = "vim";
    MCFLY_RESULTS = "20";
    FZF_DEFAULT_COMMAND = "rg --files --follow --hidden --glob=!.git";
    TMUX_WIN_PATH = "$HOME/code";
    VISUAL = "nvim";
    MANPAGER = "nvim +Man!";
    MANWIDTH = "999";
    PYENV_ROOT = "$HOME/.pyenv";
    SSH_AUTH_SOCK = "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock";
    PIPENV_SHELL = "${pkgs.fish}/bin/fish";
    HOMEBREW_NO_AUTO_UPDATE = "1";
  };

  home.sessionPath =
    [
      "$HOME/.local/bin"
      "$HOME/.cargo/bin"
      "$PYENV_ROOT/bin"
      "$HOME/.pkenv/bin"
      "$HOME/.tfenv/bin"
      "/opt/homebrew/bin/"
      "$HOME/development/language/go/bin"
    ]
    ++ lib.optionals enableOpenCode [
      "$HOME/.opencode/bin"
    ];

  home.stateVersion = "23.11";

  programs.git = {
    enable = true;

    settings = {
      color.ui = true;
      diff.colorMoved = "zebra";
      fetch.prune = true;
      init.defaultBranch = "main";
      merge.conflictstyle = "diff3";
      push.autoSetupRemote = true;
      rebase.autoStash = true;
      bash.showDirtyState = true;
      branch.sort = "-committerdate";
      github.user = git-username;

      user = {
        name = git-username;
        email = git-email;
      };
    };
  };

  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      update_check = false;
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;

    options = {
      chameleon = {
        dark = true;
        line-numbers = true;
        side-by-side = true;
        keep-plus-minus-markers = true;
        syntax-theme = "Nord";
        file-style = "#434C5E bold";
        file-decoration-style = "#434C5E ul";
        file-added-label = "[+]";
        file-copied-label = "[==]";
        file-modified-label = "[*]";
        file-removed-label = "[-]";
        file-renamed-label = "[->]";
        hunk-header-style = "omit";
        line-numbers-left-format = " {nm:>1} │";
        line-numbers-left-style = "red";
        line-numbers-right-format = " {np:>1} │";
        line-numbers-right-style = "green";
        line-numbers-minus-style = "red italic black";
        line-numbers-plus-style = "green italic black";
        line-numbers-zero-style = "#434C5E italic";
        minus-style = "bold red";
        minus-emph-style = "bold red";
        plus-style = "bold green";
        plus-emph-style = "bold green";
        zero-style = "syntax";
        blame-code-style = "syntax";
        blame-format = "{author:<18} ({commit:>7}) {timestamp:^12} ";
        blame-palette = "#2E3440 #3B4252 #434C5E #4C566A";
      };

      features = "chameleon";
      side-by-side = true;
    };
  };

  # Keep Fish's branch/status prompt, but use its short-SHA fallback rather
  # than searching tags on detached HEAD (common in Jujutsu workspaces).
  home.file.".config/fish/functions/fish_git_prompt.fish".source = pkgs.runCommand "fish-git-prompt-short-sha.fish" {} ''
    prompt=${pkgs.fish}/share/fish/functions/fish_git_prompt.fish
    if [ -f "$prompt" ]; then
      cat "$prompt" > "$out"
    else
      ${pkgs.fish}/bin/fish --no-config -c 'status get-file functions/fish_git_prompt.fish' > "$out"
    fi
    substituteInPlace "$out" \
      --replace-fail 'command git describe --tags --exact-match HEAD' 'false'
  '';

  programs.fish = {
    enable = true;

    shellInit = ''
      set fish_greeting

      if test -f "$HOME/local_fish_config.fish";
        source $HOME/local_fish_config.fish
      end
    '';

    # Nix resets PATH during shell startup; preserve Rex's matching CLI first.
    interactiveShellInit = ''
      if set -q REX_BIN_DIR
        fish_add_path --path --prepend --move $REX_BIN_DIR
      end
    '';

    functions = {
      gb = ''
        set target_branch (git branch | fzf --reverse | tr -d '[:space:]')
        git switch $target_branch
      '';

      p = ''
        set file (fzf --reverse --preview='bat --color always {}')
        nvim $file
      '';

      create_tmux_session = ''
        if not set -q argv[1]; or not set -q argv[2]
            echo "usage: create_tmux_session <dir> <session>" >&2
            return 2
        end

        set -l ws_dir $argv[1]
        set -l tmux_session_name $argv[2]

        if not tmux has-session -t "$tmux_session_name" 2>/dev/null
            tmux new-session -d -s "$tmux_session_name" -c "$ws_dir"
            tmux move-window -s "$tmux_session_name:0" -t "$tmux_session_name:1"
            tmux rename-window -t "$tmux_session_name:1" "editor"
            # tmux send-keys -t "$tmux_session_name:1" "nvim ." C-m
            tmux new-window -t "$tmux_session_name:0" -n "Documents" -c "$HOME/Documents/"
            tmux new-window -t "$tmux_session_name:2" -n "shell" -c "$ws_dir"
            tmux new-window -t "$tmux_session_name:3" -n "AI" -c "$ws_dir"
            tmux new-window -t "$tmux_session_name:9" -n "DOTFILES" -c "$HOME/dotfiles-nix/"
            echo "✅ Created tmux session: $tmux_session_name"
        else
            echo "ℹ️ tmux session already exists: $tmux_session_name"
        end
      '';

      tsesh = ''
        if not set -q argv[1]
            echo "usage: tsesh <name>" >&2
            return 2
        end

        set -l cwd_name (basename (pwd))
        set -l cwd_dir (pwd)
        set -l session_name "$cwd_name~$argv[1]"

        create_tmux_session "$cwd_dir" "$session_name"
        or return 1

        if set -q TMUX
            tmux switch-client -t "$session_name"
        else
            tmux attach-session -t "$session_name"
        end
      '';

      jjws = ''
        if not set -q argv[1]
            echo "usage: jjws <workspace-name>" >&2
            return 2
        end

        set -l workspace $argv[1]
        set -l cwd_name (basename (pwd))
        set -l ws_dir "../$cwd_name:$workspace"
        set -l tmux_session "$cwd_name~$workspace"

        echo "🚀 Preparing JJ workspace: $workspace"

        # Force JJ to print only workspace names, one per line.
        set -l workspaces (jj workspace list -T 'name ++ "\n"' | string trim)

        if contains -- "$workspace" $workspaces
            echo "ℹ️ Workspace already exists: $workspace"
        else
            echo "📁 Creating workspace at: $ws_dir"

            jj workspace add "$ws_dir" --name "$workspace"
            or begin
                echo "❌ Failed to create workspace: $workspace" >&2
                return 1
            end
        end

        create_tmux_session "$ws_dir" "$tmux_session"
        or return 1

        if set -q TMUX
            tmux switch-client -t "$tmux_session"
        else
            tmux attach-session -t "$tmux_session"
        end
      '';

      jjcl = ''
        if not set -q argv[1]
            echo "usage: jjcl <bookmark-name>" >&2
            return 2
        end

        set -l bookmark $argv[1]
        set -l cwd_name (basename (pwd))
        set -l ws_dir "../$cwd_name:$bookmark"

        echo "🧹 Cleaning up JJ workspace for: $bookmark"
        echo "📁 Target directory: $ws_dir"
        echo ""

        # Check directory exists
        if not test -d "$ws_dir"
            echo "❌ Directory does not exist: $ws_dir" >&2
            return 1
        end

        # Forget workspace
        if not jj workspace forget "$bookmark"
            echo "❌ Failed to forget workspace: $bookmark" >&2
            return 1
        end

        # Delete directory
        rm -rf "$ws_dir"

        echo "✅ Workspace removed: $bookmark and directory deleted: $ws_dir"
        tmux kill-session -t "$cwd_name~$bookmark"
        echo "✅ Tmux session `$cwd_name~$bookmark` removed"
      '';

      ts = ''
        set -l session (tmux list-sessions -F '#S' 2>/dev/null | fzf --reverse)
        or return

        if set -q TMUX
            tmux switch-client -t "$session"
        else
            tmux attach -t "$session"
        end
      '';

      tw = ''
        if not set -q TMUX
            echo "tw: must be run inside tmux" >&2
            return 1
        end

        set -l window (tmux list-windows -F '#I:#W' 2>/dev/null | fzf --reverse)
        or return

        set -l window_index (string split -m1 ':' -- "$window")[1]
        tmux select-window -t "$window_index"
      '';

      fish_prompt = ''
        if set -q VIRTUAL_ENV; and not set -q PIPENV_ACTIVE
          set_color yellow
          printf '(venv) '
          set_color normal
        end

        printf '%s%s%s%s%s\n > ' (set_color 50fa7b) (prompt_pwd --full-length-dirs 2) (set_color bd93f9) (fish_git_prompt) (set_color normal)
      '';

      fish_user_key_bindings = "fish_vi_key_bindings";

      propen = ''
        set git_commit_text (git log -1 --pretty=%B)
        gh pr create --draft --title "$git_commit_text" --body "$git_commit_text"
        gh pr view -w
      '';

      tfclean = ''
        rm -rf .terraform
        rm plan.out
      '';

      tfsetup = ''
        echo "==> Cleaning up directory"
        tfclean
        echo "==> Running init"
        terraform init
        echo "==> Running plan"
        terraform plan -out=plan.out
      '';
    };

    shellAbbrs = {
      jf = "jj git fetch";
      jn = "jj new";
      js = "jj st";
      ld = "tui_tmux_window.sh 'lumen diff'";
      hd = "hunk diff";
      gsw = "git switch";
      gsc = "git switch -c";
      gd = "git diff";
      gs = "git status";
      gp = "git pull";
      gps = "git push";
      gcm = "git commit -m";
      tsplit = "tmux split-window -h -p";
      vim = "nvim";
      gre = "git reset --hard HEAD";
      oldvim = "\\vim";
      cat = "bat";
      ll = "eza -l -g -a --icons";
      tmuxhome = "fish $HOME/tmux-session.fish";
      tuiw = "tui_tmux_window.sh";
      jd = "jj diff --git | delta --features=chameleon";
      jp = "jj git push --bookmark";
      jbs = {
        expansion = "jj bookmark set % -r @";
        setCursor = true;
      };
      jbc = {
        expansion = "jj bookmark create % -r @";
        setCursor = true;
      };
      jba = {
        expansion = "jj bookmark advance %";
        setCursor = true;
      };
    };
  };

  programs.direnv = {
    enable = false;
    nix-direnv.enable = false;
  };

  programs.go = {
    enable = true;
    env = {
      GOPATH = "development/language/go";
    };
  };

  programs.tmux = {
    enable = true;
    extraConfig = ''
      unbind C-b
      set-option -g prefix C-w
      bind-key C-w send-prefix

      bind s split-window -v -c "#{pane_current_path}"
      bind v split-window -h -c "#{pane_current_path}"
      bind '"' new-window -c $TMUX_WIN_PATH

      bind t choose-tree

      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      bind-key -r J resize-pane -D 5
      bind-key -r K resize-pane -U 5
      bind-key -r H resize-pane -L 5
      bind-key -r L resize-pane -R 5

      set-window-option -g mode-keys vi
      bind-key -T copy-mode-vi 'v' send -X begin-selection
      bind-key -T copy-mode-vi 'y' send -X copy-selection

      set-option -g status-interval 15
      # set-option -g automatic-rename on
      # set-option -g automatic-rename-format '#(basename "#{pane_current_path}")'
      set -g automatic-rename off
      set -g allow-rename off

      set-option -sg escape-time 10

      set -g default-terminal "screen-256color"
      set -g mouse on

      set -g update-environment "SSH_ASKPASS SSH_AUTH_SOCK SSH_AGENT_PID SSH_CONNECTION"
      set-option -sa terminal-overrides ',xterm-256color:RGB'

      set -g default-command fish
      set -g status-left-length 100

      set -g @catppuccin_flavor "mocha"
      set -g allow-set-title off
      set -g window-status-format "#[fg=#11111b,bg=#{@thm_overlay_2}] #I "
      set -g window-status-current-format "#[fg=#11111b,bg=#{@thm_mauve}] #I "
      set -g status-position top
    '';

    plugins = with pkgs; [
      tmuxPlugins.vim-tmux-navigator
      tmuxPlugins.catppuccin
      tmuxPlugins.resurrect
    ];

    shell = "${pkgs.fish}/bin/fish";
    terminal = "screen-256color";
  };

  home.file.".jjconfig.toml".text = ''
    [user]
    name = "${git-username}"
    email = "${git-email}"

    [ui]
    paginate = "never"
    default-command = "shortlog"

    [aliases]
    shortlog = ["log", "-n", "5"]
    rebaseall = ["jj", "rebase", "-s", "'all:roots(trunk..@)'", "-d", "trunk"]

    [git]
    default-remote = "origin"

    [remotes.origin]
    auto-track-bookmarks = "*"
  '';
}
