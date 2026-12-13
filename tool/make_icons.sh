#!/bin/sh
# Renders every platform icon from assets/icon/*.svg. Needs rsvg-convert.
set -eu
cd "$(dirname "$0")/.."
render() { rsvg-convert -w "$2" -h "$2" "assets/icon/$1.svg" -o "$3"; }

res=android/app/src/main/res
# density, launcher size, adaptive layer size
for d in mdpi:48:108 hdpi:72:162 xhdpi:96:216 xxhdpi:144:324 xxxhdpi:192:432; do
  name=${d%%:*}; rest=${d#*:}
  render icon "${rest%:*}" "$res/mipmap-$name/ic_launcher.png"
  render icon_foreground "${rest#*:}" "$res/mipmap-$name/ic_launcher_foreground.png"
  render icon_background "${rest#*:}" "$res/mipmap-$name/ic_launcher_background.png"
done

render icon 32 web/favicon.png
for size in 192 512; do
  render icon $size web/icons/Icon-$size.png
  render icon_maskable $size web/icons/Icon-maskable-$size.png
done
render icon 256 linux/packaging/org.dataghar.dataghar.png
render icon 256 assets/icon/icon.png
