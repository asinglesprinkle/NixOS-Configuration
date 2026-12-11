{ self, lib, ... }: {
  flake.nixosModules.desktop = { config, pkgs, ... }: let
    cfg = config.services.displayManager.noctalia-greeter;
  in {
    programs.dconf.enable = true;

    # Noctalia Greeter from nixpkgs (same 1.6.0 as the upstream flake, but built
    # by Hydra, so no extra input or local compile). It runs its own bundled
    # wlroots compositor, so the old niri-wrapped regreet setup is gone.
    services.displayManager.noctalia-greeter = {
      enable = true;

      # Lets Noctalia's Settings → Security → Noctalia Greeter → Sync push the
      # palette, font, and monitor layout to the login screen without a password.
      passwordlessSyncUsers = [ "cole" ];

      settings = {
        session.default = "umbriel"; # niri stays as a fallback session
        user.default = "cole";

        # Pin the prompt to the laptop panel: it is always present, docked or not.
        output.name = "eDP-1";

        appearance = {
          theme_mode = "dark";
          font_family = "Noto Sans";
          # Declarative wallpaper wins over a synced one.
          wallpaper = {
            path = "${self}/wallpapers/grainy-ocean.jpeg";
            fill_mode = "crop";
          };
        };

        cursor = {
          theme = "Nordzy-cursors";
          size = 24;
          path = pkgs.nordzy-cursor-theme;
        };
      };
    };

    # The nixpkgs module leaves XDG_DATA_DIRS unset. Point it at the generated
    # session list so the picker finds umbriel.desktop and niri.desktop, as the upstream flake does.
    services.greetd.settings.default_session.command =
      "${lib.getExe' pkgs.coreutils "env"} "
      + "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share "
      + "${lib.getExe' cfg.package "noctalia-greeter-session"} ${lib.escapeShellArgs cfg.extraArgs}";
  };
}
