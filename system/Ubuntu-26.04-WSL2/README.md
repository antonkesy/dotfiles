# Ubuntu-26.04-WSL2

## Installs

`bootstrap.sh`, in order:

- apt packages, zsh as login shell
- `/etc/wsl.conf`: systemd on, Windows PATH off
- single-user nix
- Docker engine (`docker.io`): service enabled, user added to the `docker`
  group so `docker` runs without sudo; compose/buildx/lazydocker come from
  `home/modules/containers.nix`
- `make home`
- the work git identity (`anton.kesy@intel.com`, signing key
  `2EB6591AC06F0A73C2A2C64B6FE635B16AD26C1C`) in `~/.config/git/local`, which
  `home/modules/git.nix` includes on every machine if present
- `handbrake.sh`, see *HandBrake*

## Run

Re-runnable via `make wsl`. Run `wsl --shutdown` once after the first run; the
`docker` group takes effect after that and a fresh login.

## Shrink

`make shrink` frees space inside the distro and trims it:

- apt cache, orphaned packages
- journal older than 3 days, coredumps, rotated logs
- `/tmp`, `/var/tmp` entries untouched for 2+ days (plus `systemd-tmpfiles --clean`)
- trash, whole `~/.cache/*` entries with no file used for 30+ days (never
  single files: caches like pre-commit and nix break with holes)
- old nix generations and unreferenced store paths
- dangling docker images and build cache (containers and volumes kept)
- npm/pip/go caches, unreachable uv entries, unused pre-commit repos
- `sudo fstrim -av`

Then, from an elevated Windows PowerShell:

```powershell
.\system\Ubuntu-26.04-WSL2\shrink.ps1
```

If script execution is disabled (`running scripts is disabled on this system`),
bypass the execution policy for this one run (from `system\Ubuntu-26.04-WSL2`):

```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\shrink.ps1"
```

It runs `wsl --shutdown` and compacts the `ext4.vhdx` of every registered
distro (found under `HKCU:\...\Lxss`). It uses `Optimize-VHD -Mode Full`
when the Hyper-V module is present, otherwise `diskpart compact vdisk`.

## HandBrake

`handbrake.sh` runs at the end of `bootstrap.sh`, or alone:

```bash
bash system/Ubuntu-26.04-WSL2/handbrake.sh
```

It installs HandBrake build deps (apt, rustup, cargo-c, clang/llvm,
Vulkan/libplacebo, oneVPL) for cross-compiling to Windows:

```bash
scripts/mingw-w64-build x86_64
./configure --cross=x86_64-w64-mingw32 --enable-nvdec --launch-jobs=$(nproc) --launch
```

NVENC is on by default for mingw targets; NVDEC needs `--enable-nvdec` and
clang/llvm (ffmpeg's CUDA-LLVM filters). No CUDA toolkit or driver is needed at
build time.

The Windows GUI (`win/CS`, WPF on `net10.0-windows`) needs the .NET 10 SDK, which
`home/` does not install:

```bash
nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#dotnet-sdk_10 -c \
  dotnet build win/CS/HandBrakeWPF/HandBrakeWPF.csproj -c Release -p:EnableWindowsTargeting=true
```

Then copy `build/libhb/hb.dll` next to `HandBrake.exe` in
`win/CS/HandBrakeWPF/bin/Release`.
