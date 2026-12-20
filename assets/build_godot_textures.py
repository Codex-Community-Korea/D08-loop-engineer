"""Pack the editable card images and collection emblems for Godot. Requires Pillow."""

from pathlib import Path
from shutil import copyfile

from PIL import Image


ASSETS = Path(__file__).resolve().parent
DESTINATION = ASSETS.parent / "godot" / "assets" / "tarot"
CARD_SIZE = (240, 360)
COLUMNS = 5


def main():
    cards = []
    for arcana in range(24):
        matching = list((ASSETS / "tarot").glob(f"{arcana:02d}-*.webp"))
        if len(matching) != 1:
            raise SystemExit(f"Expected one source image for arcana {arcana:02d}.")
        cards.append(matching[0])
    cards.append(ASSETS / "tarot" / "back.webp")

    deck = Image.new("RGB", (COLUMNS * CARD_SIZE[0], 5 * CARD_SIZE[1]))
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
    copyfile(ASSETS / "collectible-seals.png", DESTINATION / "collectible-seals.png")


if __name__ == "__main__":
    main()
