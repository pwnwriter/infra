{ inputs }:
(import ../lib.nix { inherit inputs; }).mkNixos {
  hostName = "tyrell";
  modules = [
    ./hardware.nix
    ./system.nix
    ./nix.nix
    ./services.nix
    ./desktop.nix
    ./gpu.nix
    ./power.nix
  ];
}
