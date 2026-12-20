"""Pack the editable card images and collection emblems for Godot. Requires Pillow."""

from pathlib import Path
from PIL import Image, ImageDraw, ImageOps


ASSETS = Path(__file__).resolve().parent
DESTINATION = ASSETS.parent / "godot" / "assets" / "tarot"
CARD_SIZE = (240, 360)
COLUMNS = 5


def numbered_images(folder, count):
    images = []
    for index in range(count):
        matching = list((ASSETS / folder).glob(f"{index:02d}-*.webp"))
        if len(matching) != 1:
            raise SystemExit(f"Expected one source image for {folder} ID {index:02d}.")
        images.append(matching[0])
    return images


def inventory_art():
    item_size = 96
    badge_size = 64
    items = Image.new("RGB", (10 * item_size, 10 * item_size))
    badges = Image.new("RGBA", (10 * badge_size, 10 * badge_size))
    item_dir = ASSETS / "items"
    award_dir = ASSETS / "achievements"
    item_dir.mkdir(exist_ok=True)
    award_dir.mkdir(exist_ok=True)
    metals = [
        ("#aa714e", "#d5a77c", "#52372c"),
        ("#8b9b9c", "#c9cdba", "#384851"),
        ("#b4914f", "#e7cf8a", "#5c4537"),
        ("#8b4c58", "#de9e96", "#502b3f"),
        ("#578d87", "#a6c4ae", "#233f45"),
    ]
    for group, source in enumerate(numbered_images("relics", 20)):
        with Image.open(source) as original:
            art = original.convert("RGB")
        tone = "#ccaa7a" if group < 10 else "#edc278" if group < 16 else "#df9f8a"
        for step in range(5):
            index = group*5 + step
            hue, shine, shadow = metals[(group + step) % len(metals)]
            padding = 9 + step
            trim = art.crop((padding,padding,256-padding,256-padding))
            # Rank changes the setting and crop without flattening the object.
            picture = ImageOps.fit(trim, (item_size-12,item_size-12), Image.Resampling.LANCZOS)
            item = Image.new("RGB", (item_size,item_size), "#1b1419")
            item.paste(picture, (6,6))
            item_draw = ImageDraw.Draw(item)
            item_draw.rounded_rectangle((1,1,94,94),6,outline=shadow,width=4)
            item_draw.rounded_rectangle((3,3,92,92),5,outline=hue,width=2)
            item_draw.rounded_rectangle((6,6,89,89),2,outline=shine)
            for x,y in [(6,6),(89,6),(6,89),(89,89)]:
                item_draw.rectangle((x-1,y-1,x+1,y+1),fill=shine)
            item.save(item_dir / f"{index:02d}.webp",quality=88,method=6)
            items.paste(item, (index % 10 * item_size, index // 10 * item_size))

            medallion = trim.resize((48, 48), Image.Resampling.LANCZOS)
            mask = Image.new("L", (48, 48))
            ImageDraw.Draw(mask).ellipse((0, 0, 47, 47), fill="white")
            stamp = Image.new("RGBA", (badge_size, badge_size))
            draw = ImageDraw.Draw(stamp)
            draw.rounded_rectangle((0, 0, 63, 63), 6, fill="#1c161e", outline=hue,width=2)
            draw.rounded_rectangle((2, 2, 61, 61), 5, outline=shadow)
            stamp.paste(medallion, (8, 4), mask)
            draw.ellipse((7, 3, 56, 52), outline=tone)
            for pip in range(step+1):
                x = 31 - step*4 + pip*8
                draw.polygon([(x, 55), (x+2, 57), (x, 59), (x-2, 57)], fill=shine)
            stamp.save(award_dir / f"{index:02d}.png",optimize=True)
            badges.paste(stamp, (index % 10 * badge_size, index // 10 * badge_size))
    items.save(DESTINATION / "relics.webp", quality=87, method=6)
    badges.save(ASSETS / "collectible-seals.png", optimize=True)
    badges.save(DESTINATION / "collectible-seals.png", optimize=True)

    prop_size = 112
    props = Image.new("RGB", (4 * prop_size, prop_size))
    for index, path in enumerate(numbered_images("tarot-props", 4)):
        with Image.open(path) as prop:
            props.paste(prop.convert("RGB").resize((prop_size, prop_size), Image.Resampling.LANCZOS),
                        (index * prop_size, 0))
    props.save(DESTINATION / "props.webp", quality=87, method=6)


def main():
    cards = numbered_images("tarot", 22)
    cards.append(ASSETS / "tarot" / "back.webp")

    rows = (len(cards)+COLUMNS-1)//COLUMNS
    deck = Image.new("RGB", (COLUMNS * CARD_SIZE[0], rows * CARD_SIZE[1]))
    for index, card_path in enumerate(cards):
        with Image.open(card_path) as card:
            if card.width * 3 != card.height * 2:
                raise SystemExit(f"{card_path.name} must have a 2:3 aspect ratio.")
            artwork = card.convert("RGB").resize(CARD_SIZE, Image.Resampling.LANCZOS)
        x = index % COLUMNS * CARD_SIZE[0]
        y = index // COLUMNS * CARD_SIZE[1]
        deck.paste(artwork, (x, y))

    DESTINATION.mkdir(parents=True, exist_ok=True)
    deck.save(DESTINATION / "deck.webp", quality=86, method=6)
    inventory_art()


if __name__ == "__main__":
    main()
