{ inputs, ... }:
{
  imports = [ inputs.fft.homeModules.default ];

  programs.fft = {
    enable = true;

    service = {
      enable = true;
      tailscale = true;
    };
  };
}
