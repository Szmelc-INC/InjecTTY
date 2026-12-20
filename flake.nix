{
  description = "Inject commands into another terminal's input buffer via TIOCSTI";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        injectty = pkgs.stdenv.mkDerivation {
          pname = "injectty";
          version = "1.0.0-unstable-${self.shortRev or self.dirtyShortRev or "dirty"}";
          src = ./.;
          nativeBuildInputs = [ pkgs.gcc ];
          buildPhase = ''
            runHook preBuild
            gcc -O2 -Wall -o injectty injectty.c
            runHook postBuild
          '';
          installPhase = ''
            runHook preInstall
            install -Dm755 injectty $out/bin/injectty
            install -Dm644 LICENSE $out/share/licenses/injectty/LICENSE
            runHook postInstall
          '';
          meta = {
            description = "Inject commands into another terminal via TIOCSTI";
            homepage = "https://github.com/Szmelc-INC/InjecTTY";
            license = pkgs.lib.licenses.mit;
            mainProgram = "injectty";
            platforms = pkgs.lib.platforms.linux;
          };
        };
        default = injectty;
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/injectty";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell { packages = with pkgs; [ gcc ]; };
      });
    };
}
