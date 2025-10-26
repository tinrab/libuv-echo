{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:

      let
        pkgs = import nixpkgs { inherit system; };

      in
      {
        devShell = pkgs.mkShell {
          packages = [ pkgs.libuv ];
          nativeBuildInputs = [
            pkgs.pkg-config
            pkgs.gcc
          ];
        };

        apps = {
          format = {
            type = "app";
            program = "${pkgs.writeShellScript "format-nix" ''
              find . -name "*.nix" -exec ${pkgs.nixfmt-rfc-style}/bin/nixfmt {} +
              find . -regex '.*\.\(c\|h\)' -not -regex '.*\(target\).*' -exec clang-format -style=file -i {} \;
            ''}";
          };

          compile = {
            type = "app";
            program = "${pkgs.writeShellScript "compile" ''
              mkdir -p target
              gcc main.c -o target/server -luv
            ''}";
          };
        };
      }
    );
}
