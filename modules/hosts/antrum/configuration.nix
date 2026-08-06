{ inputs, ... }@top:
{
  flake.modules.nixos.host_antrum = { config, ... }:
    let
    inherit (config.custom.constants) user;
  in
  {
    imports = with top.config.flake.modules.nixos; [
      gui
        wm

        hardware_linux-firmware
        hardware_bluetooth
        programs_programsblock
        services_servicesblock
    ];

    custom = {
      constants.host = "antrum";
      lock.enable = true;
    };
  };
}