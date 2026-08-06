{ config, inputs, ... }:
let
mkNixos =
host:
{
  system ? "x86_64-linux",
  isVm ? false,
  user ? "user",
  extraconfig ? { },
}:
inputs.nixpkgs-patcher.lib.nixosSystem {
  inherit system;

  nixpkgsPatcher.inputs = inputs; # for nixpkgs-patcher

    specialArgs = {
      inherit inputs isVm user;
      outputs = config.flake;
    };
  modules = [
  {
    nixpkgs.config.allowUnfree = true;
  }
  {
    config.custom.constants = rec {
      inherit host isVm user;
      home = "/home/${user}";
      isLaptop = true;
      dots = "${home}/nix/nix-config";
      projects = "${home}/Projects";
    };
  }
  config.flake.modules.nixos."host_${host}"
    config.flake.modules.nixos.core
    inputs.nix-index-database.nixosModules.nix-index
    inputs.noctalia.nixosModules.default
    extraConfig
  ];
};
mkVm = host: mkNixosArgs: mkNixos host (mkNixosArgs // { isVm = true; });
in 
{
  flake.nixosConfigurations = {
    antrum = mkNixos "antrum" { };
    antrum-vm = mkVm "antrum" { };
    vm = mkVm "vm" { };
  };
}
