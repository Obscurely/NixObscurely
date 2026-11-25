{
  config,
  lib,
  ...
}:
with lib;
with lib.my; let
  cfg = config.modules.hardware.zram;
in {
  options.modules.hardware.zram = {
    enable = mkBoolOpt false;
  };

  config = mkIf cfg.enable {
    # Compressed swap in RAM, filled first. Disk swap partitions should get a
    # lower priority (see hardware-configuration.nix) so they only take over
    # once zram is full.
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 150; # uncompressed ceiling (~48G on 32G); real RAM used is this / compression ratio
      priority = 100;
    };

    # zswap in front of zram would compress pages twice
    boot.kernelParams = ["zswap.enabled=0"];

    # Swapping to zram is far cheaper than to disk, so tune for it
    # (values from the ArchWiki / Pop!_OS zram recommendations)
    boot.kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0; # no readahead; zram reads are random-access anyway
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
    };

    # NOTE: systemd.oomd.enableRootSlice/enableUserSlices are deliberately off.
    # oomd kills whole cgroups, and sway + everything it launches share one
    # session-N.scope, so a pressure kill would take down the entire session.
    # The kernel OOM killer (one process) stays the backstop.
  };
}
