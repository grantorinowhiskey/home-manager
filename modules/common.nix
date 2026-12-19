{
  config,
  lib,
  pkgs,
  ...
}: let
  fish = "${config.programs.fish.package}/bin/fish";

  # POSIX-compatible so it can be sourced by bash, dash/sh and zsh alike.
  handOffToFish = login: ''
    case $- in
      *i*)
        if [ -z "''${FISH_NO_AUTO_START-}" ]; then
          exec ${fish}${lib.optionalString login " --login"}
        fi
        ;;
    esac
  '';

  yaziFlavors = pkgs.fetchFromGitHub {
    owner = "yazi-rs";
    repo = "flavors";
    rev = "4c8d7064eabd6b991218845c90e8cdd6b0092c85";
    hash = "sha256-RmFlZbveaR0Z1lBRtj6k2u/zH5M1yGnyyDXw/MRziI0=";
  };

  catppuccinMocha = pkgs.runCommand "catppuccin-mocha-yazi" {} ''
    mkdir -p $out
    cp -r ${yaziFlavors}/catppuccin-mocha.yazi/. $out/
  '';
in {
  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.05"; # Please read the comment before changing.

  nixpkgs.config.allowUnfree = true;

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    age
    alejandra
    aria2
    bash-language-server
    bottom
    # comma # enabled through nix-index
    curl
    docker-compose-language-service
    duf
    dust
    file
    fzf
    git
    gocryptfs
    htop
    lazydocker
    lazygit
    lolcat
    nil
    nh
    nix-search-tv
    ouch
    p7zip
    ripgrep
    wget
    yaml-language-server
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = lib.mkMerge [
    {
      # # Building this configuration will create a copy of 'dotfiles/screenrc' in
      # # the Nix store. Activating the configuration will then make '~/.screenrc' a
      # # symlink to the Nix store copy.
      # ".screenrc".source = dotfiles/screenrc;

      # # You can also set the file content immediately.
      # ".gradle/gradle.properties".text = ''
      #   org.gradle.console=verbose
      #   org.gradle.daemon.idletimeout=3600000
      # '';
    }

    # Same hand-off if zsh happens to be the login shell. Skipped when the zsh
    # module manages ~/.zshrc and ~/.zprofile itself.
    (lib.mkIf (!config.programs.zsh.enable) {
      ".zprofile".text = handOffToFish true;
      ".zshrc".text = handOffToFish false;
    })
  ];

  home.sessionPath = [
    "$HOME/scripts"
  ];

  home.sessionVariables.EDITOR = "hx";

  # garbage collection for home-manager
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # Standard-XDG-mappar med svenska namn (samma som xdg-user-dirs sv-locale).
  # Oanvända kategorier sätts till null så att Home Managers engelska
  # standardvärden inte deklareras ändå. Kommentera bort null för att börja
  # använda dem, t.ex. publicShare = "${config.home.homeDirectory}/Publikt";.
  xdg.userDirs = {
    enable = true;
    createDirectories = true;

    desktop = "${config.home.homeDirectory}/Skrivbord";
    documents = "${config.home.homeDirectory}/Dokument";
    download = "${config.home.homeDirectory}/Hämtningar";
    music = "${config.home.homeDirectory}/Musik";
    pictures = "${config.home.homeDirectory}/Bilder";
    publicShare = null; # ~/Publikt
    templates = null; # ~/Mallar
    videos = "${config.home.homeDirectory}/Video";
    projects = "${config.home.homeDirectory}/Projekt";
  };

  # atuin
  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
  };

  # bat
  programs.bat = {
    enable = true;
    extraPackages = with pkgs.bat-extras; [
      batdiff
      batman
      batgrep
      batpipe
      batwatch
      prettybat
    ];
    config = {
      paging = "never";
    };
  };

  programs.codex = {
    enable = true;
  };

  programs.eza = {
    enable = true;
    enableFishIntegration = true;
    icons = "auto";
  };

  programs.fastfetch = {
    enable = true;
  };

  # Hand every interactive shell over to Fish, regardless of which shell is
  # configured as the login shell for the user. This makes SSH logins, local
  # TTYs and terminal emulators all end up in Fish.
  #
  # ~/.profile is read by login shells (bash via ~/.bash_profile, and POSIX
  # sh/dash directly), while ~/.bashrc is read by interactive non-login bash.
  # Non-interactive shells (scripts, scp, nix builds, etc.) are left alone.
  # Set FISH_NO_AUTO_START=1 to keep the original shell for one session.
  programs.bash = {
    enable = true;
    profileExtra = handOffToFish true;
    bashrcExtra = handOffToFish false;
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      		set fish_greeting
    '';
    shellAbbrs = {
      hm = "home-manager";
      zz = "zellij";
    };
    shellAliases = {
      man = "batman --paging always";
      ls = "eza";
      cd = "z";
      ns = "nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history";
    };
  };

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "jt";
        email = "92628121+grantorinowhiskey@users.noreply.github.com";
      };

      init.defaultBranch = "main";
    };
  };

  programs.helix = {
    enable = true;
    settings = {
      editor.cursor-shape = {
        normal = "block";
        insert = "bar";
        select = "underline";
      };
      editor.indent-guides = {
        render = true;
        character = "╎";
        skip-levers = 1;
      };
      theme = "catppuccin_mocha";
    };
  };

  programs.herdr = {
    enable = true;
  };

  programs.micro = {
    enable = true;
    settings = {
      # colorscheme = "monokai";
      lsp.ignoreMessages = "LS message1 to ignore|LS message 2 to ignore|...";
      lsp.ignoreTriggerCharacters = "completion,signature";
      lsp = {
        autostart = true;
        server = {
          nix = {
            command = "nixd";
            args = [];
          };
        };
      };
    };
  };

  programs.nix-index-database.comma.enable = true;

  programs.nix-your-shell = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.opencode = {
    enable = true;
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      nix_shell = {
        heuristic = true;
      };
    };
  };

  programs.tealdeer = {
    enable = true;
    enableAutoUpdates = true;
  };

  programs.yazi = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    shellWrapperName = "yy";
    plugins.ouch = pkgs.yaziPlugins.ouch;
    flavors.catppuccin-mocha = catppuccinMocha;
    theme.flavor = {
      dark = "catppuccin-mocha";
      light = "catppuccin-mocha";
    };
    settings = {
      plugin.prepend_previewers = [
        {
          mime = "application/{*zip,tar,bzip2,7z*,rar,xz,zstd,java-archive}";
          run = "ouch";
        }
      ];
      opener.extract = [
        {
          run = "ouch d -y %s";
          desc = "Extract here with ouch";
          for = "unix";
        }
      ];
    };
    keymap.mgr.prepend_keymap = [
      {
        on = ["C"];
        run = "plugin ouch";
        desc = "Compress with ouch";
      }
    ];
  };

  programs.zellij = {
    enable = true;
    enableFishIntegration = false; # annoying with terminals in IDE's and such
    settings = {
      default_shell = "fish";
      on_force_close = "detach";
      copy_on_select = true;
      # theme = "default";
      show_startup_tips = false;
    };
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };
}
