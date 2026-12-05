{
  description = "Zenoh monorepo — Rust + C++ nodes, multi-device";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, rust-overlay }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f:
        nixpkgs.lib.genAttrs systems (system:
          f (import nixpkgs {
            inherit system;
            overlays = [ rust-overlay.overlays.default ];
          }));
    in
    {
      devShells = forAllSystems (pkgs:
        let
          # Pin the Rust `zenoh` crate in rust/Cargo.toml to this same version.
          zenohVersion = pkgs.zenoh-c.version;

          rust = pkgs.rust-bin.stable.latest.default.override {
            extensions = [ "rust-src" "rust-analyzer" "clippy" "rustfmt" ];
            targets = [
              "x86_64-unknown-linux-gnu"
              "aarch64-unknown-linux-gnu"
            ];
          };

          common = with pkgs; [
            # Interfaces / codegen
            protobuf # protoc + libprotobuf for C++; prost finds protoc via $PROTOC
            buf # lint/breaking-change checks for interfaces/msgs

            # Zenoh
            zenoh # zenohd router + CLI examples (z_sub, z_pub, ...)

            # Task runner / misc
            just
            jq
          ];

          rustTools = with pkgs; [
            rust
            cargo-nextest
            cargo-zigbuild # rust cross: cargo zigbuild --target aarch64-unknown-linux-gnu
            zig
          ];

          cppTools = with pkgs; [
            cmake
            ninja
            pkg-config
            clang-tools # clangd, clang-format, clang-tidy
            gdb
          ];

          shellHook = ''
            export PROTOC="${pkgs.protobuf}/bin/protoc"
            export CMAKE_EXPORT_COMPILE_COMMANDS=1
            export CMAKE_GENERATOR=Ninja
            export ZENOH_VERSION="${zenohVersion}"
            echo "zenoh ${zenohVersion} | $(rustc --version 2>/dev/null) | cmake $(cmake --version | head -1 | cut -d' ' -f3)"
          '';
        in
        {
          # Everything: Rust + C++ + router
          default = pkgs.mkShell {
            packages = common ++ rustTools ++ cppTools;
            buildInputs = [ pkgs.zenoh-cpp ]; # pulls zenoh-c in via propagation
            inherit shellHook;
          };

          # Slimmer shells (e.g. for CI jobs or on-device builds)
          rust = pkgs.mkShell {
            packages = common ++ rustTools;
            inherit shellHook;
          };

          cpp = pkgs.mkShell {
            packages = common ++ cppTools;
            buildInputs = [ pkgs.zenoh-cpp ];
            inherit shellHook;
          };

          # C++ cross to aarch64 (Pi 5 / Jetson). Builds zenoh-c for aarch64
          # on first use, so the first entry is slow.
          cross-aarch64 =
            let cross = pkgs.pkgsCross.aarch64-multiplatform;
            in cross.mkShell {
              nativeBuildInputs = (with pkgs; [ cmake ninja pkg-config protobuf ]);
              buildInputs = [ cross.zenoh-cpp cross.protobuf ];
              shellHook = shellHook + ''
                echo "cross: CC=$CC CXX=$CXX"
              '';
            };
        });

      formatter = forAllSystems (pkgs: pkgs.nixpkgs-fmt);
    };
}
