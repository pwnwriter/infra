{ inputs }:
(import ../lib.nix { inherit inputs; }).mkHome {
  username = "eipi";
  hostName = "dom";
  homeDirectory = "/home/eipi";
}
