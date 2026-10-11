{
  lib,
  stdenvNoCC,
  imagemagick,
  plymouth,
}: let
  # The cat logo is rendered to fit this bounding box (logical pixels).
  catSize = 360;

  # The wordmark is rendered at this width (height follows the aspect ratio).
  textWidth = 260;

  # Scale factor (in percent) applied to the stock 32x32 spinner frames.
  spinnerScale = 150;

  # Password entry field (rounded border) and the lock icon drawn inside it.
  entryWidth = 360;
  entryHeight = 44;
  entryBorder = 2;
  entryRadius = 5;

  lockWidth = 20;
  lockHeight = 22;
in
  stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "plymouth-theme-fymyte";
    version = "1.3.0";

    src = ./.;

    nativeBuildInputs = [imagemagick];

    dontBuild = true;

    installPhase = ''
      runHook preInstall

      themeDir="$out/share/plymouth/themes/fymyte"
      spinnerDir="${plymouth}/share/plymouth/themes/spinner"
      mkdir -p "$themeDir"

      # Logos.
      magick "$src/fymyte-cat.png" -strip -resize ${toString catSize}x${toString catSize} \
        "$themeDir/cat.png"
      magick "$src/fymyte-text.png" -strip -resize ${toString textWidth}x \
        "$themeDir/wordmark.png"

      # Spinner frames, scaled up 1.5x and renumbered so the script can build
      # the file names with a simple counter.
      i=0
      for f in "$spinnerDir"/throbber-*.png; do
        magick "$f" -strip -filter Lanczos -resize ${toString spinnerScale}% \
          "$themeDir/spin-$i.png"
        i=$((i + 1))
      done

      # White bullet for the typed characters.
      cp "$spinnerDir/bullet.png" "$themeDir/bullet.png"

      # Rounded border for the password entry field.
      magick -size ${toString entryWidth}x${toString entryHeight} xc:none \
        -stroke white -strokewidth ${toString entryBorder} -fill none \
        -draw "roundrectangle 1,1 $(( ${toString entryWidth} - 2 )),$(( ${toString entryHeight} - 2 )) ${toString entryRadius},${toString entryRadius}" \
        "$themeDir/entry.png"

      # Small, filled white lock icon.
      magick -size ${toString lockWidth}x${toString lockHeight} xc:none \
        -fill white -draw "roundrectangle 3,9 17,21 3,3" \
        -stroke white -strokewidth 3 -fill none -draw "arc 5,2 15,12 180,360" \
        "$themeDir/lock.png"

      # Theme logic.
      cp "$src/fymyte.script" "$themeDir/fymyte.script"

      cat > "$themeDir/fymyte.plymouth" <<EOF
      [Plymouth Theme]
      Name=Fymyte
      Description=The Fymyte logo combined with the default plymouth spinner.
      ModuleName=script

      [script]
      ImageDir=$themeDir
      ScriptFile=$themeDir/fymyte.script
      EOF

      runHook postInstall
    '';

    meta = with lib; {
      description = "Plymouth boot theme featuring the Fymyte logo and the default spinner";
      license = licenses.mit;
      platforms = platforms.all;
    };
  })
