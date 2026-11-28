{ pkgs, ... }:
{
  # Coding agents.
  #
  # codex + codex-acp come from nixpkgs, not the llm-agents overlay: Hydra
  # builds them and pushes to cache.nixos.org, so they install as prebuilt
  # binaries. The llm-agents overlay is `shared-nixpkgs`, which rebuilds every
  # agent against our own nixpkgs — that changes the output hash away from what
  # numtide cached, so those paths miss the cache and get built locally on each
  # input bump. Run `nix flake update nixpkgs` to move codex forward; it stays a
  # cache hit. (codex-acp is the Agent Client Protocol adapter that fronts the
  # Codex App Server so GUI clients like t3code can drive the same agent.)
  home.packages = [
    pkgs.claude-code
    pkgs.antigravity-cli
    pkgs.codex
    pkgs.codex-acp
  ];
}
