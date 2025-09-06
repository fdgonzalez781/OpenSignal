{
  description = "Rust + GTK4 + SQLCipher dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay.url = "github:oxalica/rust-overlay";
  };

  outputs = { self, nixpkgs, flake-utils, rust-overlay }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        overlays = [ (import rust-overlay) ];
        pkgs = import nixpkgs {
          inherit system overlays;
        };

        rust = pkgs.rust-bin.stable.latest.default;

        nativeBuildInputs = with pkgs; [
          pkg-config
          glib
          blueprint-compiler
          librsvg
          makeWrapper
          wrapGAppsHook
          xorg.libX11
          xorg.libXext
          xorg.libXcursor
          xorg.libXrandr
          xorg.libXrender
          xorg.libXi
          xorg.libXcomposite
          xorg.libXdamage
        ];

        buildInputs = with pkgs; [
          rust
          gtk4
          sqlcipher
          glib
          cairo
          gdk-pixbuf
          pango
          atk
          libsoup_3
          webkitgtk_6_0
          libshumate
          libadwaita
          openssl
          blueprint-compiler
          librsvg
          gsettings-desktop-schemas
          adwaita-icon-theme
          hicolor-icon-theme
          fontconfig
        ];

        rustBuild = pkgs.rustPlatform.buildRustPackage (finalAttrs: {
          inherit nativeBuildInputs buildInputs;
          pname = "opensignal";
          version = "1.0.0";
          src = ./.;
          cargoHash = "sha256-S6MYT/qJ29BuJWJjrf6LHdGSngOWJeJJBlghEzd5pFU=";
          buildFeatures = [ "binary" ];
          cargoBuildFlags = [ "--bin" "opensignal" ];
          cargoInstallFlags = [ "--bin" "opensignal" ];
          doCheck = false;
          postInstall = ''
            cp -r $src/icons $out/bin/icons
          '';
          hooks = [ pkgs.wrapGAppsHook ];
        });

        dockerImage = pkgs.dockerTools.buildImage {
          name = "opensignal";
          tag = "1.0.0";
          contents = [
            rustBuild
            pkgs.gsettings-desktop-schemas
            pkgs.gtk4
            pkgs.libadwaita
            pkgs.adwaita-icon-theme
            pkgs.hicolor-icon-theme
            pkgs.librsvg
            pkgs.fontconfig
            pkgs.signal-cli
            pkgs.xorg.libX11
            pkgs.xorg.libXcomposite
            pkgs.xorg.libXcursor
            pkgs.xorg.libXdamage
            pkgs.xorg.libXext
            pkgs.xorg.libXi
            pkgs.xorg.libXrandr
            pkgs.xorg.libXrender
          ];
          config = { 
            Cmd = [ "${rustBuild}/bin/opensignal" ]; 
          };
        };
      in {
        devShells.default = pkgs.mkShell {
          inherit nativeBuildInputs buildInputs;
          shellHook = ''
            echo ${pkgs.librsvg}
          '';
        };
        packages.default = dockerImage;        
      }
    );
}
