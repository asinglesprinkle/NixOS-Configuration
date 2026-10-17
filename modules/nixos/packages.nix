{ ... }: {
  flake.nixosModules.packages = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      wget
      vim
      brightnessctl
      nautilus
      loupe # image viewer; fits-to-window, HiDPI-aware, Wayland-native
      # Default terminal (Mod+Return in niri); unfree.
      # waylandSupport=true adds the wayland lib to runtimeDependencies and wraps
      # the launcher with WARP_ENABLE_WAYLAND=1. Without it the binary has no
      # wayland libs in its RPATH at all, so winit's Wayland backend cannot load
      # and Warp silently falls back to X11 no matter what settings.toml says.
      # Pairs with system.force_x11 = false in modules/home/modules/warp.nix.
      (warp-terminal.override { waylandSupport = true; })
      pipewire.jack # provides `pw-jack` wrapper for JACK apps (e.g. qsynth)

      ffmpeg # video/audio encoding (moviepy, whisperx). Also stops python's
             # imageio-ffmpeg from downloading an FHS-linked binary that cannot
             # execute on NixOS.

      # spell checking
      hunspell
      hunspellDicts.en_US

      # icon/cursor theme for noctalia
      nordzy-icon-theme
      nordzy-cursor-theme
    ];

    # nixpkgs defaults EDITOR to nano via `mkOverride 900`; a plain definition
    # here outranks it, so this one line is the whole of the override.
    environment.variables.EDITOR = "vim";

    programs = {
      # nix-ld lets FHS-linked binaries (pip wheels, downloaded toolchains)
      # find an interpreter. Without `libraries` it only supplies a default
      # stub set, so most manylinux wheels still fail on libstdc++.
      nix-ld = {
        enable = true;
        libraries = with pkgs; [
          stdenv.cc.cc.lib # libstdc++.so.6, libgcc_s.so.1, libgomp.so.1
          zlib
          openssl
          curl
          glib
          libGL
          libx11
          libxext
          libxrender
          libsm
          libice
        ];
      };
      steam.enable = true;
      gamescope.enable = true; # micro-compositor; run games with `gamescope -f -- %command%` for true fullscreen under niri

      appimage = {
        enable = true;
        binfmt = true; # run AppImages directly (e.g. Monsters & Memories launcher)
      };
    };
  };
}
