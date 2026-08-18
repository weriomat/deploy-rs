{
  description = "Deploy simple 'darwinSystem' to a darwin machine";

  inputs = {
    deploy-rs.url = "github:serokell/deploy-rs";
    darwin.url = "github:nix-darwin/nix-darwin/master";
  };

  outputs =
    {
      self,
      deploy-rs,
      darwin,
      ...
    }:
    {
      darwinConfigurations.example = darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        modules = [
          (
            { ... }:
            {
              services.nix-daemon.enable = true;
              nix = {
                settings.trusted-users = [ "rvem" ];
                extraOptions = ''
                  experimental-features = flakes nix-command
                '';
              };
              # nix commands are added to PATH in the zsh config
              programs.zsh.enable = true;
            }
          )
        ];
      };
      deploy = {
        # remoteBuild = true; # Uncomment in case the system you're deploying from is not darwin
        nodes.example = {
          hostname = "localhost";
          profiles.system = {
            user = "root";
            path = deploy-rs.lib.aarch64-darwin.activate.darwin self.darwinConfigurations.example;
          };
        };
      };

      checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) deploy-rs.lib;
    };
}
