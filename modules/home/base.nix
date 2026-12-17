#===============================================================================
# Shared home-manager configuration (user brodrigues)
#
# Everything below applies identically to both hosts. Platform-specific
# home-manager entries (waybar layout, per-host aliases) live in
# modules/desktop and modules/apple-silicon; nothing here references them.
#===============================================================================

{ pkgs, ... }:
{
  home-manager.users.brodrigues =
    { pkgs, lib, ... }:
    let
      # Solarized Dark palette (modules/home/theme.nix) - single source of
      # truth for the theme colors used below and by the host waybar CSS.
      theme = import ./theme.nix;
      hex = theme.hex; # 6-digit solarized codes; CSS-style consumers add '#'
      rgb = theme.rgb; # "R,G,B" triplet form consumed by kdeglobals
    in
    {
      # home.stateVersion is set in platform-specific modules

      qt = {
        enable = true;
        platformTheme.name = "kde";
        style.name = "breeze";
      };

      # Install Breeze themes and icons for Qt apps
      home.packages = with pkgs; [
        kdePackages.breeze
        kdePackages.breeze-icons
      ];

      # Solarized Dark color scheme for KDE/Qt apps
      xdg.configFile."kdeglobals" = {
        force = true;
        text = ''
          [ColorEffects:Disabled]
          Color=${rgb.base03}
          ColorAmount=0
          ColorEffect=0
          ContrastAmount=0.65
          ContrastEffect=1
          IntensityAmount=0.1
          IntensityEffect=2

          [ColorEffects:Inactive]
          ChangeSelectionColor=true
          Color=${rgb.base01}
          ColorAmount=0.025
          ColorEffect=2
          ContrastAmount=0.1
          ContrastEffect=2
          Enable=false
          IntensityAmount=0
          IntensityEffect=0

          [Colors:Button]
          BackgroundAlternate=${rgb.base03}
          BackgroundNormal=${rgb.base02}
          DecorationFocus=${rgb.magenta}
          DecorationHover=${rgb.magenta}
          ForegroundActive=${rgb.magenta}
          ForegroundInactive=${rgb.base01}
          ForegroundLink=${rgb.magenta}
          ForegroundNegative=${rgb.red}
          ForegroundNeutral=${rgb.orange}
          ForegroundNormal=${rgb.base0}
          ForegroundPositive=${rgb.green}
          ForegroundVisited=${rgb.violet}

          [Colors:Complementary]
          BackgroundAlternate=${rgb.base03}
          BackgroundNormal=${rgb.base02}
          DecorationFocus=${rgb.magenta}
          DecorationHover=${rgb.magenta}
          ForegroundActive=${rgb.magenta}
          ForegroundInactive=${rgb.base01}
          ForegroundLink=${rgb.magenta}
          ForegroundNegative=${rgb.red}
          ForegroundNeutral=${rgb.orange}
          ForegroundNormal=${rgb.base0}
          ForegroundPositive=${rgb.green}
          ForegroundVisited=${rgb.violet}

          [Colors:Header]
          BackgroundAlternate=${rgb.base02}
          BackgroundNormal=${rgb.base02}
          DecorationFocus=${rgb.magenta}
          DecorationHover=${rgb.magenta}
          ForegroundActive=${rgb.magenta}
          ForegroundInactive=${rgb.base01}
          ForegroundLink=${rgb.magenta}
          ForegroundNegative=${rgb.red}
          ForegroundNeutral=${rgb.orange}
          ForegroundNormal=${rgb.base0}
          ForegroundPositive=${rgb.green}
          ForegroundVisited=${rgb.violet}

          [Colors:Header][Inactive]
          BackgroundAlternate=${rgb.base02}
          BackgroundNormal=${rgb.base02}
          DecorationFocus=${rgb.magenta}
          DecorationHover=${rgb.magenta}
          ForegroundActive=${rgb.magenta}
          ForegroundInactive=${rgb.base01}
          ForegroundLink=${rgb.magenta}
          ForegroundNegative=${rgb.red}
          ForegroundNeutral=${rgb.orange}
          ForegroundNormal=${rgb.base0}
          ForegroundPositive=${rgb.green}
          ForegroundVisited=${rgb.violet}

          [Colors:Selection]
          BackgroundAlternate=${rgb.base03}
          BackgroundNormal=${rgb.magenta}
          DecorationFocus=${rgb.magenta}
          DecorationHover=${rgb.magenta}
          ForegroundActive=0,0,0
          ForegroundInactive=${rgb.base01}
          ForegroundLink=0,0,0
          ForegroundNegative=${rgb.red}
          ForegroundNeutral=${rgb.orange}
          ForegroundNormal=0,0,0
          ForegroundPositive=${rgb.green}
          ForegroundVisited=${rgb.violet}

          [Colors:Tooltip]
          BackgroundAlternate=${rgb.base02}
          BackgroundNormal=${rgb.base02}
          DecorationFocus=${rgb.magenta}
          DecorationHover=${rgb.magenta}
          ForegroundActive=${rgb.magenta}
          ForegroundInactive=${rgb.base01}
          ForegroundLink=${rgb.magenta}
          ForegroundNegative=${rgb.red}
          ForegroundNeutral=${rgb.orange}
          ForegroundNormal=${rgb.base0}
          ForegroundPositive=${rgb.green}
          ForegroundVisited=${rgb.violet}

          [Colors:View]
          BackgroundAlternate=${rgb.base02}
          BackgroundNormal=${rgb.base03}
          DecorationFocus=${rgb.magenta}
          DecorationHover=${rgb.magenta}
          ForegroundActive=${rgb.magenta}
          ForegroundInactive=${rgb.base01}
          ForegroundLink=${rgb.magenta}
          ForegroundNegative=${rgb.red}
          ForegroundNeutral=${rgb.orange}
          ForegroundNormal=${rgb.base0}
          ForegroundPositive=${rgb.green}
          ForegroundVisited=${rgb.violet}

          [Colors:Window]
          BackgroundAlternate=${rgb.base02}
          BackgroundNormal=${rgb.base02}
          DecorationFocus=${rgb.magenta}
          DecorationHover=${rgb.magenta}
          ForegroundActive=${rgb.magenta}
          ForegroundInactive=${rgb.base01}
          ForegroundLink=${rgb.magenta}
          ForegroundNegative=${rgb.red}
          ForegroundNeutral=${rgb.orange}
          ForegroundNormal=${rgb.base0}
          ForegroundPositive=${rgb.green}
          ForegroundVisited=${rgb.violet}

          [General]
          ColorScheme=SolarizedDark
          Name=Breeze Solarized Dark
          shadeSortColumn=true

          [Icons]
          Theme=Papirus-Dark
          Panel=22
          Desktop=32
          Dialog=22
          MainToolbar=16
          Small=16
          Toolbar=16

          [KDE]
          contrast=4
          ShowDeleteCommand=false
          SingleClick=false

          [Toolbar style]
          ToolButtonStyle=IconOnly
          ToolButtonStyleOtherToolbars=IconOnly

          [WM]
          activeBackground=${rgb.base02}
          activeBlend=${rgb.base0}
          activeForeground=${rgb.base0}
          inactiveBackground=${rgb.base02}
          inactiveBlend=${rgb.base01}
          inactiveForeground=${rgb.base01}
        '';
      };

      gtk = {
        enable = true;

        iconTheme = {
          name = "Papirus-Dark";
          package = pkgs.papirus-icon-theme;
        };
      };

      xresources.properties = {
        "Xft.dpi" = "144";
      };

      #---------------------------------------------------------------------------
      # Hypridle service configuration
      #---------------------------------------------------------------------------
      services.hypridle = {
        enable = true;
        settings = {
          general = {
            ignore_dbus_inhibit = false;
          };

          listener = [
            {
              timeout = 300;
              on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"disable\" })'";
              on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
            }
          ];
        };
      };

      #---------------------------------------------------------------------------
      # NOTIFICATION SYSTEM
      #---------------------------------------------------------------------------
      services.dunst = {
        enable = true;
        settings = {
          global = {
            monitor = 0;
            follow = "mouse";
            geometry = "300x60-20+20";
            indicate_hidden = "yes";
            shrink = "no";
            transparency = 10;
            notification_height = 0;
            separator_height = 2;
            padding = 8;
            horizontal_padding = 8;
            frame_width = 2;
            frame_color = "#${hex.magenta}";
            separator_color = "frame";
            sort = "yes";
            idle_threshold = 120;
            font = "Iosevka Custom 12";
            line_height = 0;
            markup = "full";
            format = "<b>%s</b>\n%b";
            alignment = "left";
            show_age_threshold = 60;
            word_wrap = "yes";
            ellipsize = "middle";
            ignore_newline = "no";
            stack_duplicates = true;
            hide_duplicate_count = false;
            show_indicators = "yes";
            icon_position = "left";
            max_icon_size = 32;
            sticky_history = "yes";
            history_length = 20;
            browser = "brave";
            always_run_script = true;
            title = "Dunst";
            class = "Dunst";
            startup_notification = false;
            verbosity = "mesg";
            corner_radius = 5;
          };

          experimental = {
            per_monitor_dpi = false;
          };

          urgency_low = {
            background = "#${hex.base03}";
            foreground = "#${hex.base0}";
            timeout = 10;
          };

          urgency_normal = {
            background = "#${hex.base02}";
            foreground = "#${hex.base0}";
            timeout = 10;
          };

          urgency_critical = {
            background = "#${hex.red}";
            foreground = "#${hex.base3}";
            frame_color = "#${hex.red}";
            timeout = 0;
          };
        };
      };

      #---------------------------------------------------------------------------
      # Nix-direnv
      #---------------------------------------------------------------------------
      programs.direnv = {
        enable = true;
        enableBashIntegration = true;
        nix-direnv.enable = true;
      };

      #---------------------------------------------------------------------------
      # SHELL ENVIRONMENT
      #---------------------------------------------------------------------------
      programs.bash = {
        enable = true;

        shellAliases = {
          ll = "ls -alF";
          la = "ls -A";
          l = "ls -CF";
          ".." = "cd ..";
          "..." = "cd ../..";

          grep = "grep --color=auto";
          fgrep = "fgrep --color=auto";
          egrep = "egrep --color=auto";

          # NixOS system management - Platform-agnostic using hostname
          rebuild = "sudo nixos-rebuild switch --flake /home/brodrigues/Documents/repos/nixos-configuration#$(hostname)";
          upgrade = "cd /home/brodrigues/Documents/repos/nixos-configuration && nix flake update && sudo nixos-rebuild switch --flake .#$(hostname)";
          rebuild-test = "sudo nixos-rebuild test --flake /home/brodrigues/Documents/repos/nixos-configuration#$(hostname)";
          rebuild-dry = "sudo nixos-rebuild dry-build --flake /home/brodrigues/Documents/repos/nixos-configuration#$(hostname)";
          rollback = "sudo nixos-rebuild switch --rollback";
          gc = "sudo nix-collect-garbage -d && nix-collect-garbage -d";

        };

        bashrcExtra = ''
          #=====================================================================
          # HISTORY CONFIGURATION
          #=====================================================================
          export HISTSIZE=10000
          export HISTFILESIZE=20000
          export HISTCONTROL=ignoreboth:erasedups
          shopt -s histappend

          #=====================================================================
          # SOLARIZED DARK COLOR SCHEME FOR LS
          #=====================================================================

          export LS_COLORS='di=34:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43'

          #=====================================================================
          # UTILITY FUNCTIONS
          #=====================================================================

          mkcd() {
            mkdir -p "$1" && cd "$1"
          }

          gst() {
            git status --short --branch
          }

          keys() {
            echo ""
            echo -e "\033[1;33m╭──────────────────────────────────────────────────────╮\033[0m"
            echo -e "\033[1;33m│\033[0m \033[1;36m Terminal Shortcuts (fzf)\033[0m                          \033[1;33m│\033[0m"
            echo -e "\033[1;33m├──────────────────────────────────────────────────────┤\033[0m"
            echo -e "\033[1;33m│\033[0m  \033[1;32mCtrl+G\033[0m     Fuzzy find file, insert cd command      \033[1;33m│\033[0m"
            echo -e "\033[1;33m│\033[0m  \033[1;32mCtrl+F\033[0m     Fuzzy find file (insert path)           \033[1;33m│\033[0m"
            echo -e "\033[1;33m│\033[0m  \033[1;32mCtrl+Y\033[0m     Fuzzy find file (copy to clipboard)     \033[1;33m│\033[0m"
            echo -e "\033[1;33m│\033[0m  \033[1;32mCtrl+R\033[0m     Fuzzy search command history            \033[1;33m│\033[0m"
            echo -e "\033[1;33m╰──────────────────────────────────────────────────────╯\033[0m"
            echo ""
            echo -e "\033[1;35m╭──────────────────────────────────────────────────────╮\033[0m"
            echo -e "\033[1;35m│\033[0m \033[1;36m Hyprland Shortcuts\033[0m                                 \033[1;35m│\033[0m"
            echo -e "\033[1;35m├──────────────────────────────────────────────────────┤\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+O\033[0m    Find files (rofi)                       \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+G\033[0m    Search text in files (rofi+grep)        \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+V\033[0m    Clipboard history                       \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+P\033[0m    Screenshot menu                         \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+Space\033[0m Application launcher (rofi)            \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+L\033[0m    Window switcher (rofi)                  \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+F\033[0m    File manager (Krusader)                 \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+Return\033[0m Terminal (Ghostty)                    \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+D\033[0m    Kill window                             \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+Y\033[0m    Fullscreen                              \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;32mSuper+A\033[0m    Toggle floating                         \033[1;35m│\033[0m"
            echo -e "\033[1;35m├──────────────────────────────────────────────────────┤\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;34mSuper+C/T/S/R\033[0m  Move focus (BÉPO: left/down/up/right)\033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;34mSuper+Shift+C/T/S/R\033[0m  Move window                    \033[1;35m│\033[0m"
            echo -e "\033[1;35m│\033[0m  \033[1;34mSuper+\" « » ( ) @ +\033[0m  Workspaces 1-7                 \033[1;35m│\033[0m"
            echo -e "\033[1;35m╰──────────────────────────────────────────────────────╯\033[0m"
            echo ""
            echo -e "\033[1;32m╭──────────────────────────────────────────────────────╮\033[0m"
            echo -e "\033[1;32m│\033[0m \033[1;36m NixOS Commands\033[0m                                     \033[1;32m│\033[0m"
            echo -e "\033[1;32m├──────────────────────────────────────────────────────┤\033[0m"
            echo -e "\033[1;32m│\033[0m  \033[1;33mrebuild\033[0m    Rebuild NixOS configuration              \033[1;32m│\033[0m"
            echo -e "\033[1;32m│\033[0m  \033[1;33mupgrade\033[0m    Update flake and rebuild                 \033[1;32m│\033[0m"
            echo -e "\033[1;32m│\033[0m  \033[1;33mrollback\033[0m   Rollback to previous generation         \033[1;32m│\033[0m"
            echo -e "\033[1;32m│\033[0m  \033[1;33mgc\033[0m         Garbage collect old generations         \033[1;32m│\033[0m"
            echo -e "\033[1;32m╰──────────────────────────────────────────────────────╯\033[0m"
            echo ""
          }

          #=====================================================================
          # CUSTOM FZF FILE FINDER (Ctrl+F inserts file path)
          #=====================================================================
          __fzf_file_widget() {
            local selected
            selected=$(fd --type f --hidden --follow --exclude .git | fzf --height 40% --reverse)
            if [ -n "$selected" ]; then
              READLINE_LINE="''${READLINE_LINE:0:$READLINE_POINT}$selected''${READLINE_LINE:$READLINE_POINT}"
              READLINE_POINT=$((READLINE_POINT + ''${#selected}))
            fi
          }
          bind -x '"\\C-f": __fzf_file_widget'

          # Ctrl+Y: Fuzzy find file and copy path to clipboard
          __fzf_copy_widget() {
            local selected
            selected=$(fd --type f --hidden --follow --exclude .git | fzf --height 40% --reverse)
            if [ -n "$selected" ]; then
              echo -n "$selected" | wl-copy
              echo "Copied: $selected"
            fi
          }
          bind -x '"\\C-y": __fzf_copy_widget'


          #=====================================================================
          # BASH COMPLETION
          #=====================================================================
          if ! shopt -oq posix; then
            if [ -f /usr/share/bash-completion/bash_completion ]; then
              . /usr/share/bash-completion/bash_completion
            elif [ -f /etc/bash_completion ]; then
              . /etc/bash_completion
            fi
          fi
        '';

        # initExtra runs AFTER bashrcExtra - all custom fzf keybindings go here
        initExtra = ''
          # Set fzf default options with solarized colors
          export FZF_DEFAULT_OPTS="--height 40% --reverse --color=bg+:#${hex.base02},bg:#${hex.base03},spinner:#${hex.cyan},hl:#${hex.blue},fg:#${hex.base0},header:#${hex.blue},info:#${hex.yellow},pointer:#${hex.cyan},marker:#${hex.cyan},fg+:#${hex.base2},prompt:#${hex.yellow},hl+:#${hex.blue}"
          export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"

          # Ctrl+G: Fuzzy find file and insert cd command to its parent directory
          __fzf_cd_to_file_dir() {
            local selected
            selected=$(fd --type f --hidden --follow --exclude .git | fzf)
            if [ -n "$selected" ]; then
              local dir
              dir=$(dirname "$selected")
              READLINE_LINE="cd \"$dir\""
              READLINE_POINT=''${#READLINE_LINE}
            fi
          }
          bind -x '"\\C-g": __fzf_cd_to_file_dir'

          # Ctrl+R: Fuzzy search command history
          __fzf_history_widget() {
            local selected
            selected=$(HISTTIMEFORMAT= history | fzf --tac --no-sort | sed 's/^[ ]*[0-9]*[ ]*//')
            if [ -n "$selected" ]; then
              READLINE_LINE="$selected"
              READLINE_POINT=''${#selected}
            fi
          }
          bind -x '"\\C-r": __fzf_history_widget'
        '';

        profileExtra = ''
          export EDITOR=emacs
          export BROWSER=brave

          if [ -d "$HOME/bin" ] ; then
            PATH="$HOME/bin:$PATH"
          fi

          if [ -d "$HOME/.cargo/bin" ] ; then
            PATH="$HOME/.cargo/bin:$PATH"
          fi

        '';

        sessionVariables = {
          EDITOR = "emacs";
          BROWSER = "brave";
          TERMINAL = "ghostty";
        };

        historySize = 10000;
        historyFileSize = 20000;
        historyControl = [
          "ignoreboth"
          "erasedups"
        ];
        historyIgnore = [
          "ls"
          "cd"
          "exit"
        ];
      };

      programs.autojump = {
        enable = true;
        enableBashIntegration = true;
      };

      programs.tmux = {
        enable = true;
        clock24 = true;
      };
     

      programs.fzf = {
        enable = true;
        # Disable fzf's bash integration - we set up our own keybindings in initExtra
        enableBashIntegration = false;
        defaultCommand = "fd --type f --hidden --follow --exclude .git";
        changeDirWidget.command = "fd --type d --hidden --follow --exclude .git";
        # NOTE: the live colors are FZF_DEFAULT_OPTS in initExtra below (this
        # integration is disabled). Both surfaces read the same theme.hex
        # values so they stay in sync; change colors in theme.nix only.
        colors = {
          "bg+" = "#${hex.base02}";
          bg = "#${hex.base03}";
          spinner = "#${hex.cyan}";
          hl = "#${hex.blue}";
          fg = "#${hex.base0}";
          header = "#${hex.blue}";
          info = "#${hex.yellow}";
          pointer = "#${hex.cyan}";
          marker = "#${hex.cyan}";
          "fg+" = "#${hex.base2}";
          prompt = "#${hex.yellow}";
          "hl+" = "#${hex.blue}";
        };
      };

      programs.starship = {
        enable = true;
        enableBashIntegration = true;
        settings = {
          # Solarized Dark color palette
          palette = "solarized_dark";
          palettes.solarized_dark = {
            base03 = "#${hex.base03}";
            base02 = "#${hex.base02}";
            base01 = "#${hex.base01}";
            base00 = "#${hex.base00}";
            base0 = "#${hex.base0}";
            base1 = "#${hex.base1}";
            base2 = "#${hex.base2}";
            base3 = "#${hex.base3}";
            yellow = "#${hex.yellow}";
            orange = "#${hex.orange}";
            red = "#${hex.red}";
            magenta = "#${hex.magenta}";
            violet = "#${hex.violet}";
            blue = "#${hex.blue}";
            cyan = "#${hex.cyan}";
            green = "#${hex.green}";
          };

          format = "$username$hostname$rlang$python$rust$jobs$cmd_duration$status$time$line_break$nix_shell$directory$git_branch$git_status$character";

          character = {
            success_symbol = "[\\$](green)";
            error_symbol = "[\\$](red)";
          };

          username = {
            style_user = "green bold";
            style_root = "red bold";
            format = "[$user]($style)";
            show_always = true;
          };

          hostname = {
            ssh_only = false;
            format = "[@$hostname](base0):";
            disabled = false;
          };

          directory = {
            style = "blue bold";
            truncation_length = 100;
            truncate_to_repo = false;
            fish_style_pwd_dir_length = 1;
            truncation_symbol = "";
          };

          git_branch = {
            symbol = "";
            style = "green";
            format = " [($branch)]($style)";
          };

          git_status = {
            style = "red bold";
            format = "[$all_status$ahead_behind]($style)";
            conflicted = "=";
            ahead = "↑$count";
            behind = "↓$count";
            diverged = "↕";
            untracked = "?";
            stashed = "≡";
            modified = "*";
            staged = "+";
            renamed = "»";
            deleted = "✘";
          };

          nix_shell = {
            symbol = "";
            style = "red bold";
            format = "[nix-shell ]($style)";
          };

          cmd_duration = {
            min_time = 2000;
            style = "yellow";
            format = " [$duration]($style)";
          };

          time = {
            disabled = false;
            style = "base01";
            format = " [$time]($style)";
            time_format = "%H:%M";
          };

          status = {
            disabled = false;
            style = "red";
            format = " [$status]($style)";
          };

          jobs = {
            symbol = "⚙";
            style = "cyan";
            format = " [$symbol$number]($style)";
          };

          rlang = {
            symbol = "R ";
            style = "blue";
            format = " [$symbol$version]($style)";
          };

          python = {
            symbol = "py ";
            style = "yellow";
            format = " [$symbol$version]($style)";
          };

          rust = {
            symbol = "rs ";
            style = "orange";
            format = " [$symbol$version]($style)";
          };

          aws.disabled = true;
          gcloud.disabled = true;
          kubernetes.disabled = true;
        };
      };

      #---------------------------------------------------------------------------
      # DEVELOPMENT ENVIRONMENT
      #---------------------------------------------------------------------------

      programs.emacs = {
        enable = true;
        package = pkgs.emacs-pgtk;
        extraPackages = epkgs: [ epkgs.vterm ];
      };

      services.emacs = {
        enable = true;
        client.enable = true;
      };

      #---------------------------------------------------------------------------
      # HYPRLAND WINDOW MANAGER - Base config (waybar and touchpad in platform modules)
      #---------------------------------------------------------------------------

      wayland.windowManager.hyprland =
        let
          lua = lib.generators.mkLuaInline;
          mod = "SUPER";
          mkBind = keys: dsp: { _args = [ keys (lua dsp) ]; };
          mkBindOpts = keys: dsp: opts: { _args = [ keys (lua dsp) opts ]; };
          mkSilentWorkspaceRule = name: class: workspace: {
            inherit name;
            match = {
              inherit class;
            };
            workspace = "${toString workspace} silent";
            no_initial_focus = true;
            suppress_event = "activatefocus";
          };
        in
        {
          enable = true;
          configType = "lua";

          settings = {
            monitor = {
              output = "";
              mode = "preferred";
              position = "auto";
              scale = "auto";
            };

            config = {
              input = {
                kb_layout = "fr";
                kb_variant = "bepo";
                kb_options = "caps:escape";
                follow_mouse = 1;
                repeat_delay = 300;
                repeat_rate = 50;
                touchpad = {
                  natural_scroll = false;
                  disable_while_typing = true;
                };
              };

              general = {
                gaps_in = 0;
                gaps_out = 0;
                border_size = 1;
                col = {
                  active_border = "rgb(${hex.magenta})";
                  inactive_border = "rgb(${hex.base01})";
                };
                layout = "master";
                allow_tearing = false;
              };

              animations = {
                enabled = true;
              };

              misc = {
                force_default_wallpaper = 0;
                disable_hyprland_logo = true;
                vrr = 0;
              };
            };

            curve = {
              _args = [
                "myBezier"
                {
                  type = "bezier";
                  points = [
                    [ 0.05 0.9 ]
                    [ 0.1 1.05 ]
                  ];
                }
              ];
            };

            animation = [
              {
                leaf = "windows";
                enabled = true;
                speed = 3;
                bezier = "myBezier";
              }
              {
                leaf = "windowsOut";
                enabled = true;
                speed = 3;
                bezier = "default";
                style = "popin 80%";
              }
              {
                leaf = "border";
                enabled = true;
                speed = 4;
                bezier = "default";
              }
              {
                leaf = "borderangle";
                enabled = true;
                speed = 3;
                bezier = "default";
              }
              {
                leaf = "fade";
                enabled = true;
                speed = 3;
                bezier = "default";
              }
              {
                leaf = "workspaces";
                enabled = true;
                speed = 2;
                bezier = "default";
              }
            ];

            bind = [
              (mkBind "${mod} + Return" ''hl.dsp.exec_cmd("ghostty")'')
              (mkBind "${mod} + D" "hl.dsp.window.close()")
              (mkBind "${mod} + SHIFT + Q" "hl.dsp.exit()")
              (mkBind "${mod} + F" ''hl.dsp.exec_cmd("krusader")'')
              (mkBind "${mod} + Y" ''hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })'')
              (mkBind "${mod} + A" ''hl.dsp.window.float({ action = "toggle" })'')
              (mkBind "${mod} + Space" ''hl.dsp.exec_cmd("rofi -show drun")'')
              (mkBind "${mod} + L" ''hl.dsp.exec_cmd("rofi -show window")'')
              (mkBind "${mod} + P" ''hl.dsp.exec_cmd("grimshot-menu")'')
              (mkBind "${mod} + SHIFT + P" "hl.dsp.window.pseudo()")

              (mkBind "${mod} + V" ''hl.dsp.exec_cmd("clipboard-menu")'')
              (mkBind "${mod} + SHIFT + V" ''hl.dsp.exec_cmd("clipboard-clear")'')

              (mkBind "${mod} + O" ''hl.dsp.exec_cmd("rofi-files")'')
              (mkBind "${mod} + G" ''hl.dsp.exec_cmd("rofi-grep")'')

              (mkBind "${mod} + SHIFT + Return" ''hl.dsp.layout("swapwithmaster master")'')

              (mkBind "${mod} + C" ''hl.dsp.focus({ direction = "left" })'')
              (mkBind "${mod} + S" ''hl.dsp.focus({ direction = "up" })'')
              (mkBind "${mod} + T" ''hl.dsp.focus({ direction = "down" })'')
              (mkBind "${mod} + R" ''hl.dsp.focus({ direction = "right" })'')

              (mkBind "${mod} + SHIFT + C" ''hl.dsp.window.move({ direction = "left" })'')
              (mkBind "${mod} + SHIFT + S" ''hl.dsp.window.move({ direction = "up" })'')
              (mkBind "${mod} + SHIFT + T" ''hl.dsp.window.move({ direction = "down" })'')
              (mkBind "${mod} + SHIFT + R" ''hl.dsp.window.move({ direction = "right" })'')

              (mkBind "${mod} + quotedbl" "hl.dsp.focus({ workspace = 1 })")
              (mkBind "${mod} + guillemotleft" "hl.dsp.focus({ workspace = 2 })")
              (mkBind "${mod} + guillemotright" "hl.dsp.focus({ workspace = 3 })")
              (mkBind "${mod} + parenleft" "hl.dsp.focus({ workspace = 4 })")
              (mkBind "${mod} + parenright" "hl.dsp.focus({ workspace = 5 })")
              (mkBind "${mod} + at" "hl.dsp.focus({ workspace = 6 })")
              (mkBind "${mod} + plus" "hl.dsp.focus({ workspace = 7 })")

              (mkBind "${mod} + SHIFT + quotedbl" "hl.dsp.window.move({ workspace = 1 })")
              (mkBind "${mod} + SHIFT + guillemotleft" "hl.dsp.window.move({ workspace = 2 })")
              (mkBind "${mod} + SHIFT + guillemotright" "hl.dsp.window.move({ workspace = 3 })")
              (mkBind "${mod} + SHIFT + parenleft" "hl.dsp.window.move({ workspace = 4 })")
              (mkBind "${mod} + SHIFT + parenright" "hl.dsp.window.move({ workspace = 5 })")
              (mkBind "${mod} + SHIFT + at" "hl.dsp.window.move({ workspace = 6 })")
              (mkBind "${mod} + SHIFT + plus" "hl.dsp.window.move({ workspace = 7 })")

              (mkBind "${mod} + grave" ''hl.dsp.workspace.toggle_special("magic")'')
              (mkBind "${mod} + SHIFT + grave" ''hl.dsp.window.move({ workspace = "special:magic" })'')

              (mkBind "${mod} + mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'')
              (mkBind "${mod} + mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'')

              (mkBindOpts "${mod} + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
              (mkBindOpts "${mod} + mouse:273" "hl.dsp.window.resize()" { mouse = true; })

              (mkBindOpts "XF86AudioRaiseVolume" ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+")'' { locked = true; })
              (mkBindOpts "XF86AudioLowerVolume" ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")'' { locked = true; })
              (mkBindOpts "XF86AudioMute" ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'' { locked = true; })
              (mkBindOpts "XF86MonBrightnessUp" ''hl.dsp.exec_cmd("brightnessctl set +5%")'' { locked = true; })
              (mkBindOpts "XF86MonBrightnessDown" ''hl.dsp.exec_cmd("brightnessctl set 5%-")'' { locked = true; })
            ];

            window_rule = [
              {
                name = "suppress-maximize";
                match = {
                  class = ".*";
                };
                suppress_event = "maximize";
              }

              (mkSilentWorkspaceRule "brave-workspace-1" "^(brave-browser)$" 1)
              (mkSilentWorkspaceRule "emacs-workspace-3" "^(emacs)$" 3)
              (mkSilentWorkspaceRule "gimp-workspace-5" "^(gimp-3.0)$" 5)

              # Game Boy emulator windows (make run / make screenshot) go
              # to the quiet desktop 6 and never steal focus.  The classes
              # cover the nix-wrapped binaries (SameBoy, mGBA-Qt) as well
              # as plain sameboy/mgba-sdl.  The automated harness itself
              # runs headless under xvfb, so it never reaches the
              # compositor -- these rules only catch visible emulator use.
              (mkSilentWorkspaceRule "sameboy-workspace-6" ".*[Ss]ame[Bb]oy.*" 6)
              (mkSilentWorkspaceRule "mgba-workspace-6" ".*[Mm][Gg][Bb][Aa].*" 6)
            ];
          };

          # Registered after Home Manager's own hyprland.start hook (which imports
          # the session environment into D-Bus/systemd).
          extraConfig = ''
            hl.on("hyprland.start", function()
              hl.exec_cmd("awww-daemon & sleep 1 && awww clear ${hex.base02}")
              hl.exec_cmd("waybar")
              hl.exec_cmd("nm-applet --indicator")
              hl.exec_cmd("wl-paste --watch cliphist store")
              hl.exec_cmd("lxqt-policykit-agent")
            end)
          '';
        };

      #---------------------------------------------------------------------------
      # APPLICATION CONFIGURATIONS
      #---------------------------------------------------------------------------

      programs.ghostty = {
        enable = true;

        themes.solarized-dark = {
          background = hex.base03;
          foreground = hex.base0;
          cursor-color = hex.base1;
          selection-background = hex.base02;
          selection-foreground = hex.base2;

          palette = [
            "0=#${hex.base02}"
            "1=#${hex.red}"
            "2=#${hex.green}"
            "3=#${hex.yellow}"
            "4=#${hex.blue}"
            "5=#${hex.magenta}"
            "6=#${hex.cyan}"
            "7=#${hex.base2}"
            "8=#${hex.base03}"
            "9=#${hex.orange}"
            "10=#${hex.base01}"
            "11=#${hex.base00}"
            "12=#${hex.base0}"
            "13=#${hex.violet}"
            "14=#${hex.base1}"
            "15=#${hex.base3}"
          ];
        };

        settings = {
          theme = "solarized-dark";
          font-family = "Iosevka Custom";
          font-size = 16;
        };
      };

      programs.rofi = {
        enable = true;
        theme = "solarized_alternate";
      };

      programs.vim = {
        enable = true;
        settings = {
          number = true;
          relativenumber = false;
        };
        extraConfig = ''
          " BÉPO navigation (ctsr instead of hjkl)
          noremap c h
          noremap t j
          noremap s k
          noremap r l

          " Remap original functions
          noremap h c
          noremap j t
          noremap k s
          noremap l r

          " Capital versions
          noremap C H
          noremap T J
          noremap S K
          noremap R L
          noremap H C
          noremap J T
          noremap K S
          noremap L R
        '';
      };

    };

}
