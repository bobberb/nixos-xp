{pkgs, assets}: {
  boot.plymouth = {
    enable = true;
    theme = "luna";
    themePackages = [assets];
  };
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = true;
    theme = "luna-sddm";
  };
  fonts.packages = [assets];
  environment.systemPackages = [assets pkgs.kdePackages.qtstyleplugin-kvantum pkgs.libreoffice-qt];
  environment.pathsToLink = ["/share/aurorae" "/share/kvantum" "/share/wallpapers" "/share/kwin" "/share/plasma" "/share/sddm" "/share/color-schemes"];
  # Kvantum reads its own user directory rather than KDE's XDG defaults.
  # Seed missing files only; never replace a user's style selection.
  systemd.user.tmpfiles.rules = [
    "d %h/.config/Kvantum 0700 - - -"
    "L %h/.config/Kvantum/Luna - - - - /run/current-system/sw/share/kvantum/Luna"
    "C %h/.config/Kvantum/kvantum.kvconfig 0600 - - - /etc/xdg/Kvantum/kvantum.kvconfig"
  ];
  environment.etc = {
    "xdg/kdeglobals".text = ''
      [KDE]
      LookAndFeelPackage=org.xpoverlay.luna
      widgetStyle=kvantum
      [General]
      ColorScheme=LunaBlue
      font=Tahoma,9
      menuFont=Tahoma,9
      toolBarFont=Tahoma,9
      [Icons]
      Theme=luna-icons
    '';
    "xdg/Kvantum/kvantum.kvconfig".text = "[General]\ntheme=Luna\n";
    "xdg/kwinrc".text = ''
      [org.kde.kdecoration2]
      library=org.kde.kwin.aurorae.v2
      theme=__aurorae__svg__LunaBlue
      BorderSize=Tiny
      BorderSizeAuto=false
    '';
    "xdg/plasmarc".text = "[Theme]\nname=luna-blue\n";
    "xdg/kcminputrc".text = "[Mouse]\ncursorTheme=luna-cursors\n";
    "xdg/ksplashrc".text = "[KSplash]\nTheme=org.xpoverlay.luna\nEngine=KSplashQML\n";
  };
}
