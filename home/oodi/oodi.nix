{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.oodi.homeManagerModules.default ];

  programs.oodi = {
    enable = true;
    # Built from the locked oodi commit rather than the latest release.
    # package = inputs.oodi.packages.${pkgs.stdenv.hostPlatform.system}.source;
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
