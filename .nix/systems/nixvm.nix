{ pkgs, self, lib, inputs, config, ... }:

{
  imports = [
    ../hardware/nixvm.nix

    ../modules/cachix.nix
    ../modules/nix.nix
    ../modules/linux.nix
    ../modules/cuda.nix
  ];

  # ebpf kernel bs
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages_7_3;

  hardware.nvidia.open = lib.mkForce false;
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.legacy_580;

  services.k3s = {
    enable = true;
    role = "agent";
    serverAddr = "https://helios:6443";
    tokenFile = "/var/lib/k3s-token";
    extraFlags = toString [
      "--node-ip=100.124.135.37"
      "--node-label=topology.kubernetes.io/zone=home"
    ];
  };

  services.tailscale = {
    enable = true;
    disableTaildrop = true;
  };

  networking.firewall = {
    trustedInterfaces = [ "cilium+" "lxc+" ];
    allowedUDPPorts = [ config.services.tailscale.port ];
    interfaces.tailscale0 = {
      allowedTCPPorts = [ 22 ];
    };
  };

  networking.hostName = "nixvm";

  services.qemuGuest.enable = true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  system.stateVersion = "25.11"; # Did you read the comment?
}
