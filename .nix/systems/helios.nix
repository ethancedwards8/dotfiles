{ pkgs, self, lib, inputs, ... }:

{
  imports = [
    ../hardware/helios.nix

    ../modules/nix.nix
    ../modules/linux.nix
  ];

  home-manager.users.ece.imports = [
    ../home-manager/common.nix
  ];

  services.tailscale.enable = true;

  networking.hostName = "helios";

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";

  system.stateVersion = "27.05"; # Did you read the comment?
}

