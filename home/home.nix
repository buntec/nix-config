{ pkgs, ... }:
{

  imports = [
    ./btmux/btmux.nix
    ./castle/castle.nix
    ./fish/fish.nix
    ./git/git.nix
    ./neovim/neovim.nix
    ./stereo/stereo.nix
    ./upstream-tools/upstream-tools.nix
  ];

  home.stateVersion = "22.11";

  # Avoid upstream store-context warnings from the option documentation.
  manual.manpages.enable = false;

  # suppress warnings
  wayland.windowManager.hyprland.configType = "lua";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.bash.enable = true;
  programs.zsh.enable = true;

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"
    "$HOME/.bun/bin"
    "$HOME/.pixi/bin"
    "$HOME/.dotnet/tools"
  ];

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      AddKeysToAgent = "yes";
    };
  };

  programs.readline = {
    enable = true;
    extraConfig = ''
      set editing-mode vi
    '';
  };

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    # enableFishIntegration = true; # fish integration is automatic
    config = {
      global = {
        warn_timeout = "30s";
      };
    };
    nix-direnv.enable = true;
  };

  home.packages =
    let
      linters = with pkgs; [
        cmake-lint
        statix
        stylelint
        vale
      ];
      formatters = with pkgs; [
        gersemi # for cmake
        mdformat
        nixfmt
        prettierd
        ruff
        stylua
        treefmt
        yamlfmt
      ];
      lsps = with pkgs; [
        csharp-ls
        gopls
        jdt-language-server
        haskell-language-server
        lua-language-server
        metals
        neocmakelsp
        nil
        bash-language-server
        typescript-language-server
        protols
        pyrefly
        pyright
        ty
        vscode-langservers-extracted
        zls
      ];
      nix-tools = with pkgs; [
        manix
        nix-output-monitor
      ];
      lang-tools = with pkgs; [
        buf # protobuf tools
        bun
        clang-tools
        cmake
        coursier
        dotnet-sdk_10
        ghc
        go
        harper
        haskellPackages.hoogle
        jdk25
        just-lsp
        ninja
        nodejs
        protobuf
        protoc-gen-doc
        rumdl
        rustup
        sbt
        scala-cli
        stack
        taplo
        texlab
        typescript
        uv
        visualvm
        yarn
        zig
      ];
      git-tools = with pkgs; [
        gh # github cli
        gitea-cli # gitea cli
        glab # gitlab cli
        tig
      ];
      json-tools = with pkgs; [
        fx
        jless
        jq
      ];
      network-tools = with pkgs; [
        curl
        hey
        wget
        xh # faster httpie in rust
      ];
      misc-tools = with pkgs; [
        actionlint # static checker for GitHub Actions workflow files
        amber # search & replace - https://github.com/dalance/amber
        ast-grep # https://github.com/ast-grep/ast-grep
        atool # archive tool - https://www.nongnu.org/atool/
        awscli2
        cargo-flamegraph # https://github.com/flamegraph-rs/flamegraph
        csvlens # https://github.com/YS-L/csvlens
        d2 # https://github.com/terrastruct/d2
        djvulibre
        dust # better du
        fastfetch # like neofetch
        fd # better find - https://github.com/sharkdp/fd
        fdupes # find duplicate files
        ffmpeg
        fzf # https://github.com/junegunn/fzf
        gdu # ncdu breaks often, use gdu instead for now
        gnupg
        hyperfine # https://github.com/sharkdp/hyperfine
        jd-diff-patch # json diff
        just # https://github.com/casey/just
        killall
        libxml2 # provides xml formatter xmllint
        marp-cli # https://github.com/marp-team/marp-cli
        pandoc # https://github.com/jgm/pandoc
        poppler-utils # PDF rendering library
        restic # backup - https://github.com/restic/restic
        ripgrep # better grep - https://github.com/BurntSushi/ripgrep
        samply # sampling profiler - https://github.com/mstange/samply
        sqlite
        tesseract # https://github.com/tesseract-ocr/tesseract
        tinymist # typst lsp
        tldr # https://github.com/tldr-pages/tldr
        tree # https://oldmanprogrammer.net/source.php?dir=projects/tree
        typos # source code spell checker - https://github.com/crate-ci/typos
        typst
        unzip
        vhs # https://github.com/charmbracelet/vhs
        watchexec # https://watchexec.github.io/
      ];
    in
    linters
    ++ formatters
    ++ lsps
    ++ nix-tools
    ++ lang-tools
    ++ git-tools
    ++ json-tools
    ++ network-tools
    ++ misc-tools;

  # smart cd - https://github.com/ajeetdsouza/zoxide
  programs.zoxide.enable = true;

}
