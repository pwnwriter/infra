{ inputs }:
(import ../lib.nix { inherit inputs; }).mkDarwin {
  hostName = "whiterose";
  modules = [
    # MacBook-specific: Tailscale client to reach the homelab (dom) from anywhere
    { services.tailscale.enable = true; }
  ];
}
