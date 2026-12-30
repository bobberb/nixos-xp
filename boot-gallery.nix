{self}: {
  name = "xp-boot-gallery";
  node.pkgsReadOnly = false;
  enableOCR = true;
  nodes.desktop = {pkgs, ...}: {
    imports = [self.nixosModules.default];
    virtualisation = { memorySize = 3072; cores = 4; };
    # Match the native size of the Luna artwork rather than cropping it.
    boot.kernelParams = ["quiet" "plymouth.ignore-serial-consoles" "video=1920x1080"];
    boot.initrd.kernelModules = ["virtio_gpu" "bochs"];
    users.users.demo.isNormalUser = true;

    # Keep the real boot splash on screen until the test driver captures it.
    systemd.services.hold-splash = {
      wantedBy = ["multi-user.target"];
      before = ["plymouth-quit.service" "display-manager.service"];
      serviceConfig = { Type = "oneshot"; TimeoutStartSec = 120; };
      script = ''
        ${pkgs.plymouth}/bin/plymouth --ping
        touch /run/splash-ready
        until test -e /run/splash-captured; do sleep 0.2; done
      '';
    };
  };
  testScript = ''
    desktop.start()
    desktop.wait_until_succeeds("test -e /run/splash-ready", timeout=90)
    desktop.sleep(3)
    desktop.screenshot("boot")
    desktop.succeed("touch /run/splash-captured")
    desktop.wait_for_unit("display-manager.service")
    desktop.wait_until_succeeds("pgrep -af '^/.*sddm-greeter.*themes/luna-sddm'", timeout=90)
    desktop.wait_for_text("Welcome|Turn off computer|Willkommen|demo", timeout=180)
    desktop.fail("journalctl -b -u display-manager | grep -F 'Fallback to embedded theme'")
    desktop.sleep(3)  # Let the sign-in animation finish.
    desktop.screenshot("login")
  '';
}
