{ ... }: {
  flake.homeModules.shell = { ... }: {
    programs.bash = {
      enable = true;

      shellAliases = {
        ls = "lsd";
        update = "nix flake update --flake /etc/nixos";
        rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#myMachine";
      };

      initExtra = ''
        export PATH="$HOME/.local/bin:$PATH"
      '';
    };

    # Per-directory environments from a project's .envrc. nix-direnv caches
    # the devShell evaluation and roots it against the garbage collector, so
    # entering a flake directory is fast and survives `nix-collect-garbage`.
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };
}
