{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.btmux.homeManagerModules.default ];

  programs.btmux = {
    enable = true;
    service.enable = true;
    service.tailscale = true;
    desktop.enable = lib.mkDefault true;
    enableFishIntegration = true;
    fishPickMenus = true;
    settings = {
      shell = "${pkgs.fish}/bin/fish";
      native-editor = {
        vim = true;
        virtual-text = true;
      };
      # Fetch missing flake inputs without asking.
      language-server.nil = {
        command = "nil";
        config.nil.nix.flake.autoArchive = true;
      };
    };
  };
}
