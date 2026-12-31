{ pkgs, self, lib, inputs, config, ... }:

{
  imports = [
    ../hardware/helios.nix

    ../modules/linux.nix
  ];

  # ebpf kernel bs
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages_7_3;

  boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 80;

  services.k3s = {
    enable = true;
    role = "server";
    clusterInit = true;
    disable = [ "traefik" "servicelb" ];
    extraFlags = toString [
      "--node-ip=100.112.37.10"
      "--tls-san=helios"
      "--flannel-backend=none"
      "--disable-kube-proxy"
      "--disable-network-policy"
    ];
  };

  services.tailscale = {
    enable = true;
    disableTaildrop = true;
    openFirewall = false;
  };

  services.openssh.openFirewall = false;
  networking.firewall = {
    trustedInterfaces = [ "cilium+" "lxc+" ];
    allowedTCPPorts = [ 80 443 ];
    allowedUDPPorts = [ config.services.tailscale.port ];
    interfaces.tailscale0 = {
      allowedTCPPorts = [ 22 ];
    };
  };

  networking.hostName = "helios";

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";

  system.stateVersion = "27.05"; # Did you read the comment?
}

