#!/usr/bin/env python3
"""يولّد أيقونات التطبيق من الشعار اللي جوه التطبيق نفسه.

المصدر الوحيد هو assets/images/chiperpix_logo.png، وده نفس الملف اللي
شاشة البداية بتعرضه، فأيقونة التطبيق والشعار اللي جوه بيبقوا حاجة واحدة.

الشعار ملف SVG من التصميم، فبنعمله rasterise بمقاس كل أيقونة (بـ ImageMagick)
وبنحطه على خلفية AppColors.background (#18191A)،
فبنكمّل الصورة لمربع بنفس اللون من غير أي حدود أو وصلات باينة.

الاستخدام:
    python3 tool/generate_icons.py

محتاج Pillow (مش جزء من التطبيق، السكربت ده بيشتغل مرة واحدة وقت
تغيير الشعار).
"""

import subprocess
import tempfile
from functools import lru_cache
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
LOGO = ROOT / "assets" / "images" / "chiperpix_logo.svg"

# خلفية الشعار، وهي نفس خلفية التطبيق في AppColors.background.
BACKGROUND = (24, 25, 26)

# نسبة الشعار من مقاس الأيقونة في كل حالة. الشعار مش مربع (307x239)
# والنسبة دي بتتقاس على أطول ضلع، والباقي بيتحوّل لخلفية بنفس اللون.
# - الأيقونات القديمة (أندرويد 7 وأقل) مش بتتقص، فنسبة كبيرة.
# - أيقونة أندرويد التكيّفية بتتقص لدايرة قطرها 66% من المقاس،
#   فالشعار لازم يفضل جواها.
# - iOS بيقص الأركان بس، فنسبة كبيرة برضه.
# - maskable على الويب زي الأيقونة التكيّفية بالظبط.
FILL = 0.92
SAFE = 0.62
PLATFORM = 0.86


@lru_cache(maxsize=1)
def _mark() -> Image.Image:
    """الشعار الـ SVG كصورة نقطية كبيرة، عشان نكبّر/نصغّر منها من غير فقد."""
    out = Path(tempfile.mkdtemp()) / "mark.png"
    subprocess.run(
        [
            "convert",
            "-background",
            "none",
            "-density",
            "400",
            str(LOGO),
            "-resize",
            "1200x",
            str(out),
        ],
        check=True,
    )
    return Image.open(out).convert("RGBA")


def render(size: int, fill: float) -> Image.Image:
    """أيقونة مربعة بمقاس `size`، الشعار فيها بنسبة `fill`."""
    logo = _mark()

    scale = (fill * size) / max(logo.size)
    target = (
        max(1, round(logo.width * scale)),
        max(1, round(logo.height * scale)),
    )
    logo = logo.resize(target, Image.LANCZOS)

    icon = Image.new("RGB", (size, size), BACKGROUND)
    icon.paste(
        logo,
        ((size - logo.width) // 2, (size - logo.height) // 2),
        logo,
    )
    return icon


def write(path: Path, image: Image.Image) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, "PNG", optimize=True)
    print(f"{path.relative_to(ROOT)}  {image.width}x{image.height}")


def main() -> None:
    # أندرويد: الأيقونة العادية لكل كثافة.
    android = {
        "mdpi": 48,
        "hdpi": 72,
        "xhdpi": 96,
        "xxhdpi": 144,
        "xxxhdpi": 192,
    }
    for density, size in android.items():
        write(
            ROOT / "android/app/src/main/res" / f"mipmap-{density}" / "ic_launcher.png",
            render(size, FILL),
        )

    # أندرويد: طبقة الشعار للأيقونة التكيّفية، على قماش 108dp.
    for density, size in android.items():
        write(
            ROOT / "android/app/src/main/res" / f"mipmap-{density}" / "ic_launcher_foreground.png",
            render(round(size * 108 / 48), SAFE),
        )

    # iOS: نفس أسماء الملفات اللي في Contents.json.
    ios = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for size, scale, name in _ios_icons():
        write(ios / name, render(round(size * scale), PLATFORM))

    # الويب: الأيقونات العادية والـ maskable والـ favicon.
    web = ROOT / "web"
    write(web / "icons" / "Icon-192.png", render(192, PLATFORM))
    write(web / "icons" / "Icon-512.png", render(512, PLATFORM))
    write(web / "icons" / "Icon-maskable-192.png", render(192, SAFE))
    write(web / "icons" / "Icon-maskable-512.png", render(512, SAFE))
    write(web / "favicon.png", render(32, FILL))


def _ios_icons():
    """(المقاس بالـ pt، التكبير، اسم الملف) لكل أيقونة في Contents.json."""
    import json

    contents = json.loads(
        (ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json").read_text()
    )

    seen = {}
    for entry in contents["images"]:
        name = entry["filename"]
        if name in seen:
            continue
        size = float(entry["size"].split("x")[0])
        scale = int(entry["scale"].rstrip("x"))
        seen[name] = (size, scale, name)

    return list(seen.values())


if __name__ == "__main__":
    main()
