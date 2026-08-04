{
  stdenv,
  lib,
  rustPlatform,
  installShellFiles,
  sops,
}:
rustPlatform.buildRustPackage {
  pname = "deploy-rs";
  version = "0.1.0";

  src = lib.sourceByRegex ./. [
    "Cargo.lock"
    "Cargo.toml"
    "src"
    "src/bin"
    ".*.rs$"
    "nix"
    "nix/.*.nix"
  ];

  runtimeInputs = [ sops ];

  cargoLock.lockFile = ./Cargo.lock;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    for shell in bash fish zsh; do
      installShellCompletion --cmd deploy --$shell <($out/bin/deploy --generate-completion $shell)
    done
  '';

  nativeBuildInputs = [ installShellFiles ];

  meta = {
    description = "A simple multi-profile Nix-flake deploy tool";
    homepage = "https://github.com/serokell/deploy-rs";
    license = lib.licenses.mpl20;
    mainProgram = "deploy";
  };
}
