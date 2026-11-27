nbPkgs: python3:
rec {
  pyPkgsOverrides = self: super: let
    inherit (self) callPackage;
  in
    {
      # Packages only used by joinmarket
      bencoderpyx = callPackage ./bencoderpyx {};
      chromalog = callPackage ./chromalog {};
      python-bitcointx = callPackage ./python-bitcointx { inherit (self.pkgs) secp256k1; };

      joinmarket = callPackage ./joinmarket { inherit (nbPkgs.joinmarket) version src; };
    };

  # joinmarket requires cython 3.0 via pkg bencoder.pyx.
  # The python pkgs from nixpkgs-25.11 default to cython 3.1.
  # Downgrading to 3.0 causes mass rebuilds, so we use python pkgs from nixpkgs-25.05 for joinmarket.
  # The nixpkgs-25.05 dependency will be removed with the next joinmarket update.
  # https://github.com/JoinMarket-Org/joinmarket-clientserver/issues/1787
  nbPython3PackagesJoinmarket =
    (nbPkgs.pinned.pkgs-25_05.python3.override {
      packageOverrides = self: super:
        (pyPkgsOverrides self super) // {
          ## Specific versions of packages that already exist in nixpkgs

          # autobahn 20.12.3, required by joinmarketclient
          autobahn = self.callPackage ./specific-versions/autobahn.nix {};
        };
    }).pkgs;

}
