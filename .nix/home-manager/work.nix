{ lib, pkgs, inputs, ... }:

{
  imports = [
    ./cloud.nix
  ];

  home.packages = with pkgs; [
    opencode
    antigravity-cli
    devin-cli
    pi-coding-agent
    codex
    claude-code
  ];
}
