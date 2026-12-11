{ ... }: {
  # Warp terminal (the niri Mod+Return default; the package itself is a system
  # package in modules/nixos/packages.nix).
  #
  # settings.toml is managed declaratively for the same reason noctalia.nix
  # commits its full TOML: Warp rewrites it at runtime and it was getting reset.
  # Home-manager symlinks it read-only into the store, so the on-disk state can
  # no longer drift. GUI edits in Warp's settings panel do NOT persist — edit
  # this file and rebuild instead.
  flake.homeModules.warp = { ... }: {
    # Full settings file. Mirrors what Warp had on disk, with two changes:
    #   - account.is_settings_sync_enabled is off: Warp's cloud sync writes this
    #     file on startup, which fights a read-only store symlink and is the most
    #     likely cause of settings being reset across reboots.
    #   - system.force_x11 is off, so Warp runs natively on Wayland under niri.
    #     This setting alone is NOT enough: it only takes effect because
    #     packages.nix builds warp-terminal with waylandSupport = true, which is
    #     what actually puts libwayland on the binary's RPATH.
    home.file.".config/warp-terminal/settings.toml" = {
      force = true;
      text = ''
        [appearance]

        [appearance.themes]
        system_theme = false
        theme = "cyber_wave"

        [appearance.vertical_tabs]
        enabled = false

        [appearance.text]
        font_size = 15.0
        notebook_font_size = 14.0
        match_ai_font = false
        ai_font_name = "Hack"
        font_name = "JetBrainsMono Nerd Font"

        [appearance.window]
        zoom_level = 100

        [terminal]
        osc52_clipboard_access = "read_write"

        [terminal.input]
        input_box_type_setting = "universal"

        [agents]
        cloud_conversation_storage_enabled = true

        [agents.warp_agent]
        is_any_ai_enabled = false

        [agents.warp_agent.input]
        nld_in_terminal_enabled = false

        [agents.warp_agent.other]
        show_agent_notifications = false

        [agents.third_party]
        should_render_cli_agent_toolbar = true

        [account]
        is_settings_sync_enabled = false

        [code]

        [code.editor]
        show_code_review_button = true
        show_project_explorer = true
        show_global_search = true

        [warp_drive]
        enabled = true

        [privacy]
        telemetry_enabled = true
        crash_reporting_enabled = true

        [general]
        show_warning_before_quitting = false

        [system]
        force_x11 = false
        linux_selection_clipboard = true

        [notifications]

        [notifications.preferences]
        is_agent_task_completed_enabled = true
        is_long_running_enabled = true
        is_needs_attention_enabled = true
        is_password_prompt_enabled = true
        long_running_threshold = 30
        mode = "dismissed"
        play_notification_sound = true
      '';
    };
  };
}
