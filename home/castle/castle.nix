{ inputs, ... }:
{
  imports = [ inputs.castle.homeManagerModules.default ];

  programs.castle = {
    enable = true;

    service = {
      enable = true;
      tailscale = true;
    };
  };
}
