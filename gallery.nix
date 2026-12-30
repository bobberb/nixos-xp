{self}: {
  name = "xp-gallery";
  node.pkgsReadOnly = false;
  enableOCR = true;
  nodes.desktop = {pkgs, ...}: {
    imports = [self.nixosModules.default];
    virtualisation = { memorySize = 5120; cores = 4; };
    programs.ydotool.enable = true;
    services.displayManager.autoLogin = { enable = true; user = "demo"; };
    users.users.demo = { isNormalUser = true; uid = 1000; };
    environment.systemPackages = with pkgs.kdePackages; [dolphin kate kcalc];
    environment.etc."xdg/kscreenlockerrc".text = "[Daemon]\nAutolock=false\n";
  };
  testScript = ''
    desktop.start()
    desktop.wait_for_unit("graphical.target")
    desktop.wait_until_succeeds("pgrep -u demo plasmashell", timeout=180)
    def launch(command: str) -> None:
        desktop.succeed("runuser -u demo -- env XDG_RUNTIME_DIR=/run/user/1000 systemd-run --user --collect /run/current-system/sw/bin/" + command)

    def capture(name: str, text: str) -> None:
        desktop.wait_for_text(text, timeout=180)
        desktop.sleep(4)
        desktop.screenshot(name)

    desktop.wait_until_succeeds("grep -q org.xpoverlay.startmenu /home/demo/.config/plasma-org.kde.plasma.desktop-appletsrc", timeout=300)
    desktop.sleep(15)
    launch("dolphin")
    capture("files", "Documents|Downloads")
    desktop.send_key("alt-f4")
    desktop.sleep(15)
    desktop.screenshot("desktop")
    # Clamp the relative pointer to the bottom left, then aim inside the orb.
    desktop.succeed("ydotool mousemove -- -3000 3000")
    desktop.sleep(2)
    desktop.succeed("ydotool mousemove -- 10 -10")
    desktop.sleep(2)
    desktop.succeed("ydotool click 0xC0")
    desktop.sleep(20)
    desktop.screenshot("start")
    desktop.send_key("esc")
    desktop.sleep(4)
    launch("libreoffice --writer --nologo")
    capture("writer", "Page Style|characters|Styles Table")
    desktop.send_key("alt-f4")
    desktop.sleep(5)
    desktop.succeed("runuser -u demo -- sh -c 'printf \"Welcome to NixOS XP\\n\\nDesktop notes\\n\\n- Plasma 6\\n- Luna Blue\\n- Meadow wallpaper\\n\" > /home/demo/Notes.txt'")
    launch("kwrite /home/demo/Notes.txt")
    desktop.wait_for_text("Desktop notes|Meadow wallpaper|Welcome to NixOS", timeout=180)
    desktop.send_key("meta_l-left")
    desktop.sleep(2)
    launch("kcalc")
    desktop.wait_until_succeeds("pgrep -u demo kcalc", timeout=90)
    desktop.sleep(15)
    desktop.send_key("meta_l-right")
    desktop.sleep(3)
    desktop.send_chars("2001")
    desktop.sleep(12)
    desktop.screenshot("apps")
  '';
}
