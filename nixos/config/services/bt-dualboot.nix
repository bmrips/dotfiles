{ pkgs, ... }:

{
  # Use @vhrabar's fork since it is maintained and handles BLE devices.
  services.bt-dualboot.package = pkgs.bt-dualboot.overridePythonAttrs (
    finalAttrs: old: {
      version = "0.1.5";
      src = pkgs.fetchFromGitHub {
        owner = "vhrabar";
        repo = "bt-dualboot";
        tag = "v${finalAttrs.version}";
        hash = "sha256-u1RevKtgbWAoTh8Nx7Hyr5sJdiPkYN261DyCIRBdpmQ=";
      };
      build-system = [ pkgs.python3Packages.hatchling ];
      meta = old.meta // {
        description = "Bidirectional Bluetooth pairing-key sync utility for dual-boot machines";
        homepage = "https://github.com/vhrabar/bt-dualboot";
      };
    }
  );
}
