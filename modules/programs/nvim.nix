{ inputs, ... } :
{
  perSystem = { pkgs, ... }: {
    packages.nevoim-nvf = inputs.nvf.lib.neovimConfiguration {
      pkgs = customPkgs;
      modules = [ ./neovim-config.nix ];
    }.neovim;
  };

  flake.modules.nixos.programs_nvim = { configs, pkgs, ... }: {
    environment.systemPackages = [
      config.packages.neovim-nvf
    ];

    custom.persist.home.directories = [ ".local/share/nvim" ];
  };
}
