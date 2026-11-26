# Shared entry point for every host. This repo is cloned at /etc/nixos on each
# machine; the machine's hostname picks hosts/<hostname>/ and the local,
# untracked hardware-configuration.nix supplies the hardware scan.
{ ... }:

let
  hostname = builtins.replaceStrings [ "\n" ] [ "" ] (builtins.readFile /etc/hostname);
  hostDir = ./hosts + "/${hostname}";
in
{
  imports = [
    ./hardware-configuration.nix
    (if builtins.pathExists hostDir
     then hostDir
     else throw "No config for host '${hostname}': expected /etc/nixos/hosts/${hostname}/")
  ];
}
