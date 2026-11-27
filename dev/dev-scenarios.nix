# Extra scenarios for developing and debugging

{ lib, scenarios }:

with lib;
{
  # A node with internet access to test joinmarket-ob-watcher
  jm-ob-watcher = {
    services.joinmarket-ob-watcher.enable = true;
    # Don't download blocks
    services.bitcoind.extraConfig = ''
      connect = 0;
    '';
    test.container.exposeLocalhost = true;
    test.container.enableWAN = true;
  };

  mempool-regtest = {
    imports = [
      scenarios.regtestBase
    ];
    services.mempool = {
      enable = true;
      frontend = {
        address = "0.0.0.0";
      };
    };
    nix-bitcoin.nodeinfo.enable = true;
  };
}
