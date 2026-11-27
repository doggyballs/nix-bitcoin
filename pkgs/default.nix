let
  nixpkgsPinned = import ./nixpkgs-pinned.nix;
in
# Set default values for use without flakes
{ pkgs ? import <nixpkgs> { config = {}; overlays = []; }
, pkgsUnstable ? import nixpkgsPinned.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config = {};
    overlays = [];
  }
, pkgs-25_05 ? import nixpkgsPinned.nixpkgs-25_05 {
    inherit (pkgs.stdenv.hostPlatform) system;
    config = {};
    overlays = [];
  }
}:
let self = {
  joinmarket = pkgs.callPackage ./joinmarket { inherit (self) nbPython3PackagesJoinmarket; };
  inherit (pkgs.callPackage ./mempool { inherit (self) fetchNodeModules; })
    mempool-backend
    mempool-frontend
    mempool-rust-gbt
    mempool-nginx-conf;

  bitcoind_29 = pkgs.callPackage ./bitcoind_29 {};

  pyPkgs = import ./python-packages self pkgs.python3;
  inherit (self.pyPkgs)
    nbPython3PackagesJoinmarket;

  fetchNodeModules = pkgs.callPackage ./build-support/fetch-node-modules.nix { };

  # Internal pkgs
  netns-exec = pkgs.callPackage ./netns-exec { };

  pinned = import ./pinned.nix pkgs pkgsUnstable pkgs-25_05;

  modulesPkgs = self // self.pinned;
}; in self
