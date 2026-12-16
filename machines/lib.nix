{ inputs }:
let
  inherit (inputs)
    nixpkgs
    home-manager
    darwin
    agenix
    determinate
    ;

  # Agent packages (codex, codex-acp, chatgpt, ...) built against our own
  # nixpkgs, so they share its dependencies and honour allowUnfree.
  overlays = [ inputs.llm-agents.overlays.shared-nixpkgs ];

  # Every host passes its own name, so modules/hosts.nix can be looked up
  # without guessing: nix-darwin leaves networking.hostName null, so the system
  # config is not a reliable source for it.
  hmModule =
    { username, hostName }:
    {
      home-manager = {
        useUserPackages = true;
        useGlobalPkgs = true;
        extraSpecialArgs = { inherit inputs hostName; };
        users.${username}.imports = [
          ../modules/home
          agenix.homeManagerModules.default
          inputs.eyo.homeModules.default
        ];
      };
    };

  # nixpkgs settings every host shares.
  nixpkgsModule = {
    nixpkgs.config.allowUnfree = true;
    nixpkgs.overlays = overlays;
  };
in
{
  # nix-darwin host (macs). networking.hostName is deliberately left alone:
  # setting it renames the Mac through scutil, which is not this flake's call.
  mkDarwin =
    {
      hostName,
      system ? "aarch64-darwin",
      username ? "pwnwriter",
      modules ? [ ],
    }:
    darwin.lib.darwinSystem {
      inherit system;
      modules = [
        nixpkgsModule
        ../modules/darwin
        home-manager.darwinModules.home-manager
        (hmModule { inherit username hostName; })
      ]
      ++ modules;
    };

  # NixOS host. The hostname is owned here rather than in each system.nix, so
  # the name the prompt marks and the name the machine answers to cannot drift.
  mkNixos =
    {
      hostName,
      system ? "x86_64-linux",
      username ? "pwn",
      modules ? [ ],
    }:
    nixpkgs.lib.nixosSystem {
      inherit system;
      # Machine modules reach flake inputs through this (see
      # machines/elliot/desktop.nix, which uses the llm-agents overlay).
      specialArgs = { inherit inputs; };
      modules = [
        nixpkgsModule
        { networking.hostName = hostName; }
        determinate.nixosModules.default
        { determinate.enable = true; }
        home-manager.nixosModules.home-manager
        (hmModule { inherit username hostName; })
      ]
      ++ modules;
    };

  # Standalone home-manager host (linux server)
  mkHome =
    {
      hostName,
      username,
      homeDirectory,
      system ? "x86_64-linux",
    }:
    home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs {
        inherit system;
        inherit overlays;
        config.allowUnfree = true;
      };
      extraSpecialArgs = { inherit inputs hostName; };
      modules = [
        ../modules/home
        agenix.homeManagerModules.default
        inputs.eyo.homeModules.default
        { home = { inherit username homeDirectory; }; }
      ];
    };
}
