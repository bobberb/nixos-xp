{stdenvNoCC, luna, python3, librsvg, xcursorgen, imagemagick, lib}:
stdenvNoCC.mkDerivation {
  pname = "plasma-xp-luna";
  version = "0.8-${builtins.substring 0 7 luna.rev}";
  src = luna;
  nativeBuildInputs = [python3 librsvg xcursorgen imagemagick];
  buildPhase = ''
    export HOME=$TMPDIR
    bash tools/build.sh
    export FONTCONFIG_FILE=$TMPDIR/fonts.conf
    echo "<fontconfig><dir>$PWD/src/fonts/wine-tahoma</dir><cachedir>$TMPDIR</cachedir></fontconfig>" > "$FONTCONFIG_FILE"
    rsvg-convert ${./boot.svg} -o logo.png
    magick -size 252x30 xc:black -stroke '#cccccc' -strokewidth 2 -fill none -draw 'roundrectangle 1,1 250,28 6,6' track.png
    magick -size 15x20 gradient:'#92c6ff-#114ed9' block.png
  '';
  installPhase = ''
    mkdir -p $out/share
    cp -r build/. $out/share/
    mkdir -p $out/share/sddm/themes $out/share/doc/luna
    mv $out/share/sddm/luna-sddm $out/share/sddm/themes/
    cp -r LICENSES CREDITS.md $out/share/doc/luna/
    dir=$out/share/plymouth/themes/luna
    mkdir -p "$dir"
    cp logo.png track.png block.png "$dir"
    cp ${./luna.script} "$dir/luna.script"
    cat > "$dir/luna.plymouth" <<EOF
    [Plymouth Theme]
    Name=NixOS Luna
    ModuleName=script
    [script]
    ImageDir=$dir
    ScriptFile=$dir/luna.script
    EOF
  '';
  meta = {
    description = "Luna assets, XP Meadow, login screen and NixOS boot animation";
    homepage = "https://github.com/jeyjey12347/plasma-xp-overlay";
    license = with lib.licenses; [gpl3Only gpl2Plus lgpl21Plus cc-by-sa-40];
  };
}
