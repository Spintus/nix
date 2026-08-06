{ lib, inputs, ... }:

{
  nix.settings.substituters = [ "https://hyprland.cachix.org" ];
  nix.settings.trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
  nixpkgs.config.allowUnfree = true;
  nix.optimise.automatic = true;
  
  ## Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  
  
  ## Networking
  networking.hostName = "antrum";
  networking.networkmanager.enable = true;
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";
  
  
  ## Localization
  time.timeZone = "America/Denver";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
  LC_ADDRESS = "en_US.UTF-8";
  LC_IDENTIFICATION = "en_US.UTF-8";
  LC_MEASUREMENT = "en_US.UTF-8";
  LC_MONETARY = "en_US.UTF-8";
  LC_NAME = "en_US.UTF-8";
  LC_NUMERIC = "en_US.UTF-8";
  LC_PAPER = "en_US.UTF-8";
  LC_TELEPHONE = "en_US.UTF-8";
  LC_TIME = "en_US.UTF-8";
  };
  
  
  ## X11 Keymap
  services.xserver.xkb = {
  layout = "us";
  variant = "";
  };
  
  
  ## User
  users.users."user" = {
  isNormalUser = true;
  description = "user";
  extraGroups = [ "networkmanager" "wheel" ];
  shell = pkgs.zsh;
  packages = with pkgs; [];
  };
  
  ## Environment variables
  environment.sessionVariables = {
  TERMINAL = "foot";
  };
  
  ## System packages
  environment.systemPackages = with pkgs; [
  git
  vim
  wget
  zsh-powerlevel10k
  meslo-lgs-nf
  
  # Lazyvim reqs: utils, LSPs, linters, etc.
  ripgrep
  fd
  fzf
  lua-language-server
  stylua
  nil
  # fix treesitter health check
  gcc
  tree-sitter
  
  # HyprCursor
  bibata-cursors
  
  # Flake inputs
  inputs.helium.packages.${pkgs.system}.default
  ];
  
  ## Programs
  programs.zsh.enable = true;
  programs.zsh.interactiveShellInit = ''
  source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
  [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
  '';
  programs.foot = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = false;
    vimAlias = false;
    configure = {
      customRC = ''
        luafile ~/.config/nvim/init.lua
        '';
      packages.myVimPackage = with pkgs.vimPlugins; {
        start = [
          lazy-nvim # plugin manager
            LazyVim   # framework
  # core deps
            telescope-nvim
            nvim-treesitter.withAllGrammars
            catppuccin-nvim # theme
            nvim-cmp
            nvim-lspconfig
            neo-tree-nvim
            lualine-nvim
            gitsigns-nvim
            which-key-nvim
            bufferline-nvim
            mini-nvim
        ];
      };
    };
  };
  programs.yazi.enable = true;
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };
  
  # stylix
  stylix = {
    enable = true;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
  };
  
  ## xdg portals
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = [ "hyprland" "gtk" ];
  };
  environment.pathsToLink = [ "/share/xdg-desktop-portal" ];
  
  
  ## SUID wrappers
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };
  
  
  ## Services
  services.openssh.enable = true;
  services.displayManager.sessionPackages = [ pkgs.hyprland ];
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --cmd uwsm start hyprland-uwsm.desktop";
        user = "greeter";
      };
    };
  };
  
  
  ## System I/O
  services.printing.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  # jack.enable = true;
  };
  fonts.packages = with pkgs; [
  # nerd-fonts.jetbrains-mono
    nerd-fonts.iosevka
    nerd-fonts.iosevka-term
    nerd-fonts.symbols-only
  ];
  fonts.fontconfig = {
    enable = true;
    antialias = true;
    subpixel = {
      rgba = "rgb";
      lcdfilter = "default";
    };
    hinting = {
      enable = true;
      style = "slight"; # "medium"
    };
  };
  
  
  ## Firewall
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  
  # networking.firewall.enable = false;
  
  
  ## StateVersion
  # (man configuration.nix || https://nixos.org/nixos/options.html)
  system.stateVersion = "26.05";

  outputs = inputs@{ self, nixpkgs, ... }: {
    nixosConfigurations.antrum = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/antrum/configuration.nix
        # ./noctalia.nix
        inputs.stylix.nixosModules.stylix
      ];
    };
  };
}