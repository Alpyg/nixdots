{inputs, ...}: let
  lib = inputs.nixpkgs.lib;
  systems = ["x86_64-linux" "aarch64-linux"];
  forAllSystems = f: lib.genAttrs systems (system: f system);

  version =
    lib.removePrefix "v"
    (
      builtins.fromJSON (builtins.readFile ../flake.lock)
    ).nodes."strata-src".original.ref;

  perSystem = {system}: let
    pkgs = inputs.nixpkgs.legacyPackages.${system};
    lib = pkgs.lib;

    pythonEnv = pkgs.python3.withPackages (ps: [
      ps.numpy
      ps.jinja2
      ps.regex
      ps.pyyaml
      ps.tqdm
      ps.requests
      ps.pillow
      ps.psutil
      ps.zstandard
      ps.truststore
      ps.rich
      ps.textual
    ]);

    cacheLink = pkgs.writeText "cache-link.py" ''
      """Link the Qwen4-35B-A3B Unsloth files that are already in the Hugging Face cache into
      Strata's own model folder, so `strata launch` finds them and downloads nothing.

      Strata never writes inside the Hugging Face cache (a file added beside a snapshot's links
      confuses the hub library), and it wants the PLE table under the local name of its table
      (qwen4_family.GGUF_PLE_SHARDS), not under the quant's own shard 2 name.  Symlinks give it
      both: the bytes stay in the cache, the names are Strata's.

          strata-cache-link --quant UD-IQ3_XXS
          strata-cache-link --quant UD-IQ4_XS --data-dir /mnt/models
          strata-cache-link --quant UD-IQ3_XXS --copy

      The file names, sizes and SHA-256 are qwen4_family's own tables (the same ones setup checks
      after a download), so a linked file is verified exactly as a downloaded one is.
      """

      from __future__ import annotations

      import argparse
      import hashlib
      import os
      import sys
      from pathlib import Path

      from strata_control import qwen4_family


      def hub_roots(environ=None) -> list[Path]:
          environ = os.environ if environ is None else environ
          out = []
          for name in ("HF_HUB_CACHE", "HUGGINGFACE_HUB_CACHE"):
              if environ.get(name):
                  out.append(Path(environ[name]).expanduser())
          if environ.get("HF_HOME"):
              out.append(Path(environ["HF_HOME"]).expanduser() / "hub")
          out.append(Path("~/.cache/huggingface/hub").expanduser())
          return out


      def candidates(repo: str, roots: list[Path]):
          """Every file of the repo's snapshots, links followed (newest snapshot first)."""
          for root in roots:
              folder = Path(root) / ("models--" + repo.replace("/", "--"))
              snaps = folder / "snapshots"
              if not snaps.is_dir():
                  continue
              for snap in sorted(
                  snaps.iterdir(), key=lambda p: p.stat().st_mtime, reverse=True
              ):
                  for path in sorted(snap.rglob("*.gguf")):
                      if path.is_file():
                          yield path


      def sha256(path: Path) -> str:
          h = hashlib.sha256()
          with open(path, "rb") as f:
              for block in iter(lambda: f.read(1 << 24), b""):
                  h.update(block)
          return h.hexdigest()


      def blob_digest(path: Path) -> str | None:
          """The cache's own name for a file's bytes: the hub stores LFS files as blobs/<sha256>, so a
          symlink's target basename is the published SHA-256 (no read of tens of GB)."""
          try:
              target = Path(os.path.realpath(path))
          except OSError:
              return None
          name = target.name
          return (
              name
              if len(name) == 64 and all(c in "0123456789abcdef" for c in name.lower())
              else None
          )


      def find(
          files: list[Path], name: str, size: int | None, digest: str | None
      ) -> Path | None:
          """The cache file that holds `name` or, when the name differs per quant (shard 2 is published
          once and shared), the one whose bytes are the published ones."""
          exact = [f for f in files if f.name == name]
          if exact:
              return exact[0]
          if digest:
              same = [f for f in files if (blob_digest(f) or "").lower() == digest.lower()]
              if same:
                  return same[0]
          if size:
              same = [f for f in files if f.stat().st_size == size]
              if same:
                  return same[0]
          return None


      def link(target: Path, source: Path, *, hard: bool) -> None:
          if target.is_symlink() or target.exists():
              if target.is_symlink() and Path(os.readlink(target)) == source:
                  return
              target.unlink()
          if hard:
              os.link(source, target)
          else:
              target.symlink_to(source)


      def main(argv=None) -> int:
          ap = argparse.ArgumentParser(
              description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
          )
          ap.add_argument(
              "--quant",
              default=qwen4_family.GGUF_BUILD,
              metavar="NAME",
              help=", ".join(qwen4_family.GGUF_BUILDS)
              + f" (default: {qwen4_family.GGUF_BUILD})",
          )
          ap.add_argument(
              "--data-dir",
              metavar="DIR",
              help="Strata's data folder (default: $STRATA_DATA_DIR, else ~/Strata-data)",
          )
          ap.add_argument(
              "--copy",
              action="store_true",
              help="hard-link the files instead of symlinking them",
          )
          ap.add_argument(
              "--verify",
              action="store_true",
              help="also hash every file (slow: reads tens of GB)",
          )
          a = ap.parse_args(argv)

          by_short = {b.lower().replace("-", ""): b for b in qwen4_family.GGUF_BUILDS}
          quant = (
              a.quant
              if a.quant in qwen4_family.GGUF_QUANTS
              else by_short.get(a.quant.lower().replace("-", ""))
          )
          if quant is None:
              print(
                  f"'{a.quant}' is not a quant Strata offers. Choose one of: {', '.join(qwen4_family.GGUF_BUILDS)}.",
                  file=sys.stderr,
              )
              return 2

          if a.data_dir:
              data = Path(a.data_dir).expanduser()
          else:
              data = Path(
                  os.environ.get("STRATA_DATA_DIR") or (Path.home() / "Strata-data")
              ).expanduser()
          folder = data / "models" / qwen4_family.FAMILY
          folder.mkdir(parents=True, exist_ok=True)

          files = list(candidates(qwen4_family.GGUF_REPO, hub_roots()))
          if not files:
              print(
                  f"Nothing from {qwen4_family.GGUF_REPO} is in the Hugging Face cache "
                  f"({', '.join(str(p) for p in hub_roots())}); download it once with huggingface-cli.",
                  file=sys.stderr,
              )
              return 1

          wanted = {
              qwen4_family.gguf_files(quant)["shard1"][0]: qwen4_family.gguf_files(quant)[
                  "shard1"
              ],
              qwen4_family.gguf_files(quant)["shard2"][0]: qwen4_family.gguf_files(quant)[
                  "shard2"
              ],
          }
          wanted[qwen4_family.GGUF_FILES["mmproj"][0]] = qwen4_family.GGUF_FILES["mmproj"]

          missing: list[str] = []
          optional: list[str] = []
          linked: list[str] = []
          for local, (remote_name, size, digest) in wanted.items():
              source = find(files, remote_name, size, digest)
              where = optional if local == qwen4_family.GGUF_FILES["mmproj"][0] else missing
              if source is None:
                  where.append(f"{remote_name} ({size / 1e9:.1f} GB)")
                  continue
              if size and source.stat().st_size != size:
                  where.append(
                      f"{remote_name} (the cache copy is {source.stat().st_size} B, Strata expects {size} B)"
                  )
                  continue
              if a.verify and digest and sha256(source) != digest:
                  where.append(
                      f"{remote_name} (the cache copy's SHA-256 is not the published one)"
                  )
                  continue
              target = folder / local
              link(target, source, hard=a.copy)
              linked.append(
                  f"{target}" + ("" if target.name == source.name else f"  (as {local})")
              )

          for line in linked:
              print(f"linked {line}")
          print(f"\n{quant} in {folder}")
          if optional:
              print(
                  "not in the cache (pictures only; `--vision off` skips it):",
                  file=sys.stderr,
              )
              for line in optional:
                  print(f"  {line}", file=sys.stderr)
          if missing:
              print("not in the cache:", file=sys.stderr)
              for line in missing:
                  print(f"  {line}", file=sys.stderr)
              print(
                  "`strata launch --family qwen4-35b-a3b --model "
                  + quant.lower()
                  + "` downloads those files itself.",
                  file=sys.stderr,
              )
              return 1
          print(
              f"The model files are here: `strata launch --family qwen4-35b-a3b --model {quant.lower()}"
              + f" --data-dir {data}` has nothing to download for them."
          )
          return 0


      if __name__ == "__main__":
          sys.exit(main())
    '';

    strataCli = pkgs.stdenvNoCC.mkDerivation {
      pname = "strata-terminal-cli";
      inherit version;
      src = "${inputs.strata-src}/terminal";

      nativeBuildInputs = [pythonEnv pkgs.makeWrapper];

      installPhase = ''
        runHook preInstall

        dir="$out/lib/strata/terminal"
        mkdir -p "$dir" "$out/bin"
        cp -r strata.py setup.py strata_cli strata_control serve data tools "$dir/"
        chmod +x "$dir/setup.py" "$dir/strata.py"
        find "$dir" -name __pycache__ -type d -exec rm -rf {} +

        makeWrapper ${pythonEnv}/bin/python3 "$out/bin/strata" \
          --add-flags "$dir/strata.py" \
          --prefix PYTHONPATH : "$dir" \
          --set STRATA_PYTHON ${pythonEnv}/bin/python3 \
          --run 'export PYTHONNOUSERSITE=1; unset PYTHONHOME PYTHONPATH'

        install -Dm755 ${cacheLink} "$dir/cache-link.py"
        makeWrapper ${pythonEnv}/bin/python3 "$out/bin/strata-cache-link" \
          --add-flags "$dir/cache-link.py" \
          --prefix PYTHONPATH : "$dir" \
          --set STRATA_PYTHON ${pythonEnv}/bin/python3

        runHook postInstall
      '';

      passthru.python = pythonEnv;

      meta = with lib; {
        description = "Strata Terminal, without the FHS wrapper — the strata command (setup, launch, serve, monitor)";
        homepage = "https://github.com/Niko1221/Strata";
        license = licenses.mit;
        mainProgram = "strata";
        platforms = systems;
      };
    };

    strataFhsEnv = pkgs.buildFHSEnv {
      pname = "strata-fhs";
      inherit version;
      executableName = "strata-fhs";
      targetPkgs = ps: [pythonEnv ps.zlib ps.stdenv.cc.cc.lib];
      # buildFHSEnv's /init is `source /etc/profile` + `exec <runScript> "$@"`,
      # so runScript must stay a single command; the environment goes in the
      # profile, which the init sources before the exec.
      profile = ''
        # libcuda is not a Nix package; it comes through the bind
        export LD_LIBRARY_PATH="/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
        # Unwrapped commands first on PATH: a process started inside the root
        # never re-enters the sandbox
        export PATH="${strataInner}/bin:$PATH"
      '';
      # Literal shell parameter expansion (''${ in an '' string), not a Nix
      # interpolation.
      runScript = ''''${STRATA_FHS_ENTRY:-strata}'';
    };

    strataInner = pkgs.runCommand "strata-inner-${version}" {} ''
      mkdir -p $out/bin
      ln -s ${strataCli}/bin/strata $out/bin/strata
      ln -s ${strataCli}/bin/strata-cache-link $out/bin/strata-cache-link
      ln -s ${strataHostCli}/bin/strata-host $out/bin/strata-host
    '';

    fhsEntry = name:
      pkgs.writeShellScriptBin name ''
        loader="$(${lib.getExe' pkgs.coreutils "readlink"} -f /lib64/ld-linux-x86-64.so.2 2>/dev/null || true)"
        case "$loader" in
          "" | *stub-ld*)
            export STRATA_FHS_ENTRY=${name}
            exec ${strataFhsEnv}/bin/strata-fhs "$@" ;;
        esac
        exec ${strataInner}/bin/${name} "$@"
      '';

    strataHostCli = pkgs.buildNpmPackage {
      pname = "strata-host-cli";
      inherit version;

      src = "${inputs.strata-src}/app/host";

      npmDepsHash = "sha256-4oy7YPkbJTSGxyLO2vVtanVZFH1y2te9JvpuBJ0irBo=";
      npmBuildScript = "build";

      postInstall = ''
        dir="$out/lib/node_modules/strata"
        mkdir -p "$out/bin"
        makeWrapper ${lib.getExe pkgs.nodejs} "$out/bin/strata-host" \
          --add-flags "$dir/server/index.mjs" \
          --add-flags "--dist" \
          --add-flags "$dir/dist" \
          --prefix PATH : "${lib.makeBinPath [strataCli pythonEnv]}"
      '';

      meta = with lib; {
        description = "Strata App Host, without the FHS wrapper — Node server: hardware detection, model library, inference API, web UI";
        homepage = "https://github.com/Niko1221/Strata";
        license = licenses.mit;
        mainProgram = "strata-host";
        platforms = systems;
      };
    };

    strataTerminal = pkgs.symlinkJoin {
      name = "strata-terminal-${version}";
      paths = [(fhsEntry "strata") (fhsEntry "strata-cache-link")];
      meta =
        strataCli.meta
        // {
          description = "Strata Terminal — the strata command (setup, launch, serve, monitor), in the FHS root";
        };
    };

    strataHost = fhsEntry "strata-host";

    strata = pkgs.symlinkJoin {
      name = "strata-${version}";
      paths = [strataTerminal strataHost];
      meta =
        strataCli.meta
        // {
          description = "Strata bundle — terminal CLI and App Host, in the FHS root";
        };
    };
  in {
    inherit strata strataTerminal strataHost strataCli strataHostCli pythonEnv;

    packages = {
      default = strata;
      inherit strata strataTerminal strataHost strataCli strataHostCli;
    };
  };

  packages = forAllSystems (system: (perSystem {inherit system;}).packages);

  homeModule = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.programs.strata;

    system = pkgs.stdenv.hostPlatform.system;

    missing = name: throw "programs.strata.${name}: set it explicitly (e.g. from the packages this file exports) when importing this module outside a flake";

    defaultPackage =
      if lib.hasAttr system packages
      then packages.${system}.strata
      else missing "package";

    defaultHostPackage =
      if lib.hasAttr system packages
      then
        if cfg.engineSupport
        then packages.${system}.strataHost
        else packages.${system}.strataHostCli
      else missing "hostPackage";
  in {
    options.programs.strata = {
      enable = lib.mkEnableOption "the Strata App Host (local inference API and web UI)";

      package = lib.mkOption {
        type = lib.types.package;
        default = defaultPackage;
        defaultText = lib.literalExpression "the Strata bundle from this flake";
        description = ''
          The bundle for `home.packages`: terminal CLI and App Host,
          each entered through the flake's FHS root. The service uses
          `programs.strata.hostPackage`.
        '';
      };

      hostPackage = lib.mkOption {
        type = lib.types.package;
        default = defaultHostPackage;
        defaultText = lib.literalExpression "this flake's strataHostCli";
        description = ''
          The App Host the service runs. By default this is the flake's
          `strataHost` with `engineSupport` on: the host enters the flake's FHS
          root, where the downloaded engine finds the libraries it expects.
          With `engineSupport` off, or when set explicitly, the bare
          `strataHostCli` runs instead.
        '';
      };

      engineSupport = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Make the engine Strata downloads at the first launch run on NixOS.

          The engine is a prebuilt binary for a generic Linux: it asks for
          /lib64/ld-linux-x86-64.so.2 and libstdc++, which NixOS does not have.
          The flake's commands handle this in an FHS root themselves, so with
          this on the service runs the host through that same FHS root (which
          also puts the NVIDIA driver's library folder on the library path).
          Turn it off on a machine that already handles prebuilt binaries
          itself.
        '';
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8791;
        description = "Port the App Host listens on (STRATA_PORT).";
      };

      bind = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = ''
          Address the host binds to (STRATA_BIND). Keep it on loopback unless
          you know why you need more. Note that opening a non-loopback port in
          the firewall is a NixOS-level setting, not something this module can
          do.
        '';
      };

      stateDir = lib.mkOption {
        type = lib.types.path;
        default = "${config.home.homeDirectory}/.cache/strata";
        defaultText = lib.literalExpression "config.home.homeDirectory + \"/.cache/strata\"";
        description = ''
          State directory (STRATA_HOME): model library, profiles, serving log.
          Created by the service before it starts.
        '';
      };

      environment = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = {};
        example = lib.literalExpression ''{ STRATA_API_KEY = "..."; }'';
        description = "Extra environment variables for the host process.";
      };

      startService = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Start the App Host as a systemd user service.";
      };
    };

    config = lib.mkIf cfg.enable {
      home.packages = [cfg.package];

      systemd.user.services.strata-host = lib.mkIf cfg.startService {
        Unit = {
          Description = "Strata App Host (local inference API + web UI)";
          After = ["network.target"];
        };

        Service = {
          Type = "simple";
          ExecStartPre = "${lib.getExe' pkgs.coreutils "mkdir"} -p ${toString cfg.stateDir}";
          ExecStart = "${cfg.hostPackage}/bin/strata-host";
          Restart = "on-failure";
          RestartSec = 5;

          Environment =
            [
              "STRATA_PORT=${toString cfg.port}"
              "STRATA_BIND=${cfg.bind}"
              "STRATA_HOME=${toString cfg.stateDir}"
              "SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt"
            ]
            ++ lib.mapAttrsToList (name: value: "${name}=${value}") cfg.environment;
        };

        Install.WantedBy = ["default.target"];
      };
    };

    meta.maintainers = [];
  };
in {
  inherit packages homeModule;
}
