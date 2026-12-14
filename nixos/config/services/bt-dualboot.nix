{ pkgs, ... }:

{
  # Use @vhrabar's fork since it is maintained and handles BLE devices.
  services.bt-dualboot.package = pkgs.bt-dualboot.overridePythonAttrs (
    finalAttrs: old: {
      version = "0.2.0";
      src = pkgs.fetchFromGitHub {
        owner = "vhrabar";
        repo = "bt-dualboot";
        tag = "v${finalAttrs.version}";
        hash = "sha256-eSyPpMjbgvlfYACD/yIsdzEewVlrhOyQs1Be6GpjPFs=";
      };
      build-system = [ pkgs.python3Packages.hatchling ];
      meta = old.meta // {
        description = "Bidirectional Bluetooth pairing-key sync utility for dual-boot machines";
        homepage = "https://github.com/vhrabar/bt-dualboot";
      };
    }
  );
}
