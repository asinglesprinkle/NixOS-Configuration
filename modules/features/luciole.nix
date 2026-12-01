{ self, inputs, ... }: {
  # Luciole: Noctalia's native Wayland file manager (C++23, no Qt/GTK).
  # Installed system-wide so every user gets a file manager.

  # Exposed so niri's Mod+E keybind can reference it with lib.getExe.
  perSystem = { pkgs, ... }: {
    packages.myLuciole =
      inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };

  flake.nixosModules.luciole = { pkgs, ... }: {
    imports = [ inputs.luciole.nixosModules.default ];

    programs.luciole = {
      enable = true;
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.myLuciole;
    };

    # The upstream module only installs the package. It does not register
    # Luciole as the folder handler, so "open folder" actions from other apps
    # need this. Trash and network locations rely on services.gvfs.enable
    # (set in modules/nixos/services.nix).
    xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
  };
}
