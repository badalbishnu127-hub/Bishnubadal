#!/bin/sh
# Renders the EG logo into every icon and splash size.
set -e; cd "$(dirname "$0")/.."; R=android/app/src/main/res
for x in mdpi:48:108 hdpi:72:162 xhdpi:96:216 xxhdpi:144:324 xxxhdpi:192:432; do IFS=: read d a b <<X
$x
X
rsvg-convert -w $a brand/logo.svg -o $R/mipmap-$d/ic_launcher.png
convert brand/icon.png -resize ${a}x$a \( -size ${a}x$a xc:none -fill white -draw "circle $((a/2)),$((a/2)) $((a/2)),0" \) -alpha set -compose DstIn -composite $R/mipmap-$d/ic_launcher_round.png
rsvg-convert -w $b brand/foreground.svg -o $R/mipmap-$d/ic_launcher_foreground.png; done
sed -i.bak 's/#[0-9A-Fa-f]\{6\}/#1747C9/' $R/values/ic_launcher_background.xml; rm -f $R/values/*.bak
for f in $R/drawable*/splash.png ios/App/App/Assets.xcassets/Splash.imageset/*.png; do s=$(identify -format '%wx%h' "$f"); m=$(identify -format '%[fx:int(min(w,h)*0.75)]' "$f"); convert -size $s xc:'#1747c9' \( brand/foreground.png -resize ${m}x$m \) -gravity center -composite "$f"; done
convert brand/icon.png -resize 1024x1024 -alpha off ios/App/App/Assets.xcassets/AppIcon.appiconset/AppIcon-512@2x.png
