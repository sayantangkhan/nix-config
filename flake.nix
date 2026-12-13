{
  description = "Configuration for my macOS machines";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # Separate nixpkgs pin used only for texlive, which is huge. all-update and
    # nix-update skip this input; run all-update --texlive to bump it.
    nixpkgs-texlive.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # emacs-overlay.url = "github:nix-community/emacs-overlay";
  };

  # Overlay notes
  # https://fasterthanli.me/series/building-a-rust-service-with-nix has an example of how to do overlays with flakes

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager, nixpkgs-texlive }: {
    darwinConfigurations."Sayantans-Mac-mini" = nix-darwin.lib.darwinSystem {
      modules = [
        ./darwin.nix
        {
          homebrew.masApps = {
            "Tailscale" = 1475387142;
            # Current App Store IDs
            "Keynote" = 361285480;
            "Numbers" = 361304891;
          };
        }
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = { inherit nixpkgs-texlive; };
          home-manager.users.sayantan = {
            imports = [ ./home-darwin.nix ./neovim.nix ];
          };
        }
      ];
    };
    darwinConfigurations."Sayantans-MacBook-Pro" = nix-darwin.lib.darwinSystem {
      modules = [
        ./darwin.nix
        {
          homebrew.masApps = {
            # Legacy IDs of the copies installed here; the App Store now
            # lists these apps as Keynote 361285480, Numbers 361304891,
            # Pages 361309726
            "Keynote" = 409183694;
            "Numbers" = 409203825;
            "Pages" = 409201541;
            "UTM" = 1538878817;
          };
        }
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = { inherit nixpkgs-texlive; };
          home-manager.users.sayantan = {
            imports = [ ./home-darwin.nix ./neovim.nix ];
          };
        }
      ];
    };
    # Home config for my linux systems
    homeConfigurations = let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      "sayantan@xps13" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ ./home-linux-xps13.nix ./emacs.nix ./neovim.nix ];
      };
      "sayantan@tumbleweed-nas" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ ./home-linux-tumbleweed-nas.nix ./emacs.nix ./neovim.nix ];
      };
    };
  };
}
