{ self, inputs, ... }: {
  # Umbriel: Noctalia's own wlroots compositor (TOML config, live reload).
  # Ported from niri.nix. niri stays installed as a fallback session in the
  # greeter; the greeter defaults to Umbriel (see modules/nixos/desktop.nix).
  #
  # The flake input tracks the `cachix` branch and does NOT follow our nixpkgs,
  # so builds come from noctalia.cachix.org (already in nix.nix).
  # Docs: https://docs.noctalia.dev/umbriel/

  # Installs Umbriel, registers the "umbriel" greeter session, and sets up
  # xdg-desktop-portal-umbriel for screen sharing.
  flake.nixosModules.umbriel = { ... }: {
    imports = [ inputs.umbriel.nixosModules.default ];
    programs.umbriel.enable = true;
  };

  # Writes ~/.config/umbriel/config.toml. Defining [keybinds] replaces
  # Umbriel's built-in binds, so every bind lives here.
  flake.homeModules.umbriel = { config, pkgs, lib, ... }: let
    system = pkgs.stdenv.hostPlatform.system;
    noctalia = lib.getExe self.packages.${system}.myNoctalia;
    jq = lib.getExe pkgs.jq;

    # Laptop panel uses the kernel backlight; the HDMI monitor uses DDC/CI.
    # `umbriel outputs --json` marks the focused output with "focused": true.
    focusedIsLaptop = ''[ "$(umbriel outputs --json | ${jq} -r 'if type == "array" then . else (.ok // .data) end | .[] | select(.focused) | .name')" = "eDP-1" ]'';
    brightness = dir:
      "if ${focusedIsLaptop}; then ${lib.getExe pkgs.brightnessctl} set 5%${dir}; else ${lib.getExe pkgs.ddcutil} setvcp 10 ${dir} 5; fi";
  in {
    imports = [ inputs.umbriel.homeModules.default ];

    programs.umbriel = {
      enable = true;
      # The NixOS module installs the package; skip a second copy in home.packages.
      package = null;

      settings = {
        # Noctalia renders its theme here when the Umbriel template is on
        # (theme.templates.builtin_ids in noctalia-full-config.toml). The config
        # is a read-only store symlink, so Noctalia cannot add this itself.
        include.optional.files = [ "${config.xdg.configHome}/umbriel/noctalia.toml" ];

        general = {
          autostart = [
            noctalia
            (lib.getExe pkgs.lxqt.lxqt-policykit)
            "/run/current-system/sw/bin/fcitx5"
          ];
          show_cheatsheet = false;
        };

        environment = {
          QS_ICON_THEME = "Nordzy";
          XMODIFIERS = "@im=fcitx";
          QT_IM_MODULE = "fcitx";
          NIXOS_OZONE_WL = "1";
        };

        input = {
          keyboard = {
            layout = "us";
            repeat_rate = 40;
            repeat_delay = 250;
          };
          cursor = {
            theme = "Nordzy-cursors";
            size = 24;
            hide_timeout_ms = 10000;
          };
        };

        output = {
          "eDP-1" = {
            mode = "1920x1200@240.002";
            scale = 1.25;
            position = [ 0 0 ];
          };
          "HDMI-A-1" = {
            mode = "1920x1080@100";
            position = [ (-1920) 0 ];
            focus_at_startup = true;
          };
        };

        layout = {
          mode = "dwindle";
          gap = 10;
        };

        # Border colors come from Noctalia's Umbriel template. Umbriel has no
        # gradient borders, so niri's blue→purple focus ring has no equivalent.
        appearance = {
          prefer_no_csd = true;
          border_width = 4;
          corner_radius = 15;
        };

        # Off by default in Umbriel; the packaged example config enables it.
        hot_corners.top_left = {
          enabled = true;
          delay_ms = 500;
          action = "overview-open";
        };

        window_rule = [
          {
            match = { app_id = "fcitx"; title = "^Fcitx5 Input Window$"; };
            default_floating = true;
          }
          {
            match.app_id = "^steam_app_1623730$";
            default_fullscreen = true;
          }
          {
            match.app_id = "^dev.noctalia.Noctalia$";
            default_floating = true;
            default_floating_size_px = { width = 1020; height = 900; };
          }
          {
            match.is_focused = false;
            opacity = 0.80;
          }
          {
            match.is_focused = true;
            opacity = 0.90;
          }
        ];

        keybinds = {
          "Mod+S" = "spawn ${noctalia} msg panel-toggle launcher";
          "Mod+Return" = { action = "spawn /run/current-system/sw/bin/warp-terminal"; repeat = false; };
          "Mod+E" = "spawn ${lib.getExe self.packages.${system}.myLuciole}";
          "Mod+D" = "spawn ${self.mkWhichKeyExe pkgs [
            { key = "b"; desc = "LibreWolf"; cmd = lib.getExe pkgs.librewolf; }
            { key = "d"; desc = "Vesktop"; cmd = lib.getExe pkgs.vesktop; }
            { key = "z"; desc = "Zed"; cmd = lib.getExe pkgs.zed-editor; }
          ]}";
          "Mod+T" = "spawn PST=$(TZ=America/Los_Angeles date +'%a %H:%M %Z') KST=$(TZ=Asia/Seoul date +'%a %H:%M %Z') && ${noctalia} msg notification-show '{\"summary\":\"Time Zones\",\"body\":\"'\"$KST  |  $PST\"'\",\"timeout_ms\":3000,\"icon\":\"clock\"}'";

          "Mod+Q" = { action = "window-close"; repeat = false; };
          "Mod+F" = { action = "window-toggle-maximize"; repeat = false; };
          "Mod+G" = { action = "window-toggle-fullscreen"; repeat = false; };
          "Mod+Shift+F" = { action = "window-toggle-floating"; repeat = false; };

          "Mod+H" = "window-focus-left";
          "Mod+L" = "window-focus-right";
          "Mod+K" = "window-focus-up";
          "Mod+J" = "window-focus-down";

          "Mod+Shift+H" = "window-swap-left";
          "Mod+Shift+L" = "window-swap-right";
          "Mod+Shift+K" = "window-swap-up";
          "Mod+Shift+J" = "window-swap-down";

          "Mod+Ctrl+K" = "workspace-previous";
          "Mod+Ctrl+J" = "workspace-next";

          "Mod+Ctrl+H" = "output-focus-left";
          "Mod+Ctrl+L" = "output-focus-right";
          "Mod+Ctrl+Shift+H" = "window-move-to-output-left";
          "Mod+Ctrl+Shift+L" = "window-move-to-output-right";
          "Mod+Ctrl+Shift+K" = "window-move-to-workspace-previous";
          "Mod+Ctrl+Shift+J" = "window-move-to-workspace-next";

          # Umbriel has no built-in screenshot action; Noctalia takes them.
          # Save location: [shell.screenshot] in noctalia-full-config.toml.
          "Mod+Shift+S" = "spawn ${noctalia} msg screenshot-region";
          "Mod+Ctrl+S" = "spawn ${noctalia} msg screenshot-fullscreen";
          "Mod+Alt+S" = "spawn ${noctalia} msg screenshot-window";

          # New in Umbriel (niri had no equivalents bound).
          "Mod+O" = { action = "overview-toggle"; repeat = false; };
          "Mod+Escape" = "session-quit";

          "XF86AudioRaiseVolume" = "spawn ${pkgs.wireplumber}/bin/wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
          "XF86AudioLowerVolume" = "spawn ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
          "XF86AudioMute" = { action = "spawn ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"; repeat = false; };
          "XF86MonBrightnessUp" = "spawn ${brightness "+"}";
          "XF86MonBrightnessDown" = "spawn ${brightness "-"}";
        };
      };
    };
  };
}
