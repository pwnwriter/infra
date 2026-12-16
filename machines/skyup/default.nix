{ inputs }:
(import ../lib.nix { inherit inputs; }).mkNixos {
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
