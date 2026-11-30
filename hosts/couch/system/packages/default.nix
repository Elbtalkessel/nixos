{ pkgs, ... }:
let
  retroarch = pkgs.retroarch.withCores (
    cores: with cores; [
      swanstation
      genesis-plus-gx
    ]
  );
  coreDir = "${retroarch}/lib/retroarch/cores";
in
{
  nixpkgs.config.allowUnfreePackages = [ "libretro-genesis-plus-gx" ];

  # Operator tools over SSH + the streaming/emulation clients. Kodi itself is
  # pulled in by the desktop session (kodi-gbm). Apps and plugins beyond this
  # are configured interactively inside Kodi.
  environment.systemPackages = [
    pkgs.git
    pkgs.home-manager
    pkgs.neovim
    pkgs.curl

    # Game streaming client (native, VA-API decode). Lighter than a full Steam
    # install and the recommended client for Sunshine/GeForce hosts.
    pkgs.moonlight-qt

    # Emulation front-end; libretro cores are added later from romm.x.home.arpa.
    retroarch
    pkgs.es-de
    pkgs.pcsx2

    # Power measurement / debugging.
    pkgs.powertop
    pkgs.lm_sensors
  ];

  systemd.tmpfiles.rules = [
    "d /var/lib/retroarch/cores 0755 root root -"
  ];

  system.activationScripts.retroarchCores = ''
    mkdir -p /var/lib/retroarch/cores

    for core in ${coreDir}/*_libretro.so; do
      [ -e "$core" ] || continue
      ln -sfn "$core" "/var/lib/retroarch/cores/$(basename "$core")"
    done
  '';
}
