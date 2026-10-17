{ ... }: {
  flake.homeModules.git = { pkgs, ... }: {
    programs.git = {
      enable = true;
      settings = {
        user = {
          name = "Cole Michaels";
          email = "cmichaelsd@gmail.com";
        };
        safe.directory = "/etc/nixos";
        # HTTPS pushes to GitHub authenticate with the gh login. The empty
        # entry clears any helper set earlier in the config.
        credential."https://github.com".helper = [ "" "!${pkgs.gh}/bin/gh auth git-credential" ];
        credential."https://gist.github.com".helper = [ "" "!${pkgs.gh}/bin/gh auth git-credential" ];
      };
    };
  };
}
