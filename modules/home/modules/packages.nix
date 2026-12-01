{ ... }: {
  flake.homeModules.packages = { pkgs, ... }: {
    home.packages = with pkgs; [
      # dev tools
      terraform
      terraform-local
      jdk
      kotlin
      kotlin-language-server
      python3
      pyright
      nodejs
      bun
      typescript
      typescript-language-server
      # Rust from nixpkgs, not rustup: rustup's downloaded toolchains get
      # patchelf'd to a specific glibc store path, which dies on the next
      # rebuild + GC and leaves every cargo/rustc binary unexecutable.
      cargo
      rustc
      clippy
      rustfmt
      rust-analyzer
      go
      tectonic # LaTeX engine; career-ops latex CV modes prefer it over pdflatex
      gcc
      awscli2
      docker-compose
      jq
      zip
      gnumake
      gh
      ansible
      qemu
      ipxe
      dig
      protontricks

      # editors
      neovim
      jetbrains.idea
      jetbrains.pycharm
      zed-editor

      # gui apps
      kdePackages.kdenlive
      qsynth
      vesktop
      protonmail-desktop
      libreoffice
      mpv
      obsidian
      umu-launcher
      lutris

      # cli enhancements
      sox # audio recording; required by Claude Code voice mode
      lsd
      bat

      # terminal recording
      asciinema
      asciinema-agg # .cast -> GIF
      svg-term # .cast -> animated SVG
    ];
  };
}
