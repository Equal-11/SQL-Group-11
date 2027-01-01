from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "screenshots"
DST_DIR = ROOT / "screenshots_clean"

SCALE = 1.5
PADDING = 12
SEPARATOR = 8
SEPARATOR_COLOR = (200, 200, 200)
WHITE = (255, 255, 255)
CONTENT_THRESHOLD = 242


def strip_width(gray, width, height):
    pixels = gray.tobytes()
    limit = min(80, width)
    strip = 0
    for x in range(limit):
        dark = sum(1 for y in range(height) if pixels[y * width + x] < 100)
        if dark / height <= 0.5:
            break
        strip += 1
    return strip


def find_sections(gray, width, height):
    pixels = gray.tobytes()
    nonwhite = [value < CONTENT_THRESHOLD for value in pixels]

    # Ignore full-height vertical gutter and border rails so the blank band is detected as empty.
    col_fraction = [
        sum(nonwhite[y * width + x] for y in range(height)) / height
        for x in range(width)
    ]
    keep_col = [fraction <= 0.6 for fraction in col_fraction]

    row_counts = []
    for y in range(height):
        offset = y * width
        count = 0
        for x in range(width):
            if keep_col[x] and nonwhite[offset + x]:
                count += 1
        row_counts.append(count)

    blocks = []
    for y, count in enumerate(row_counts):
        if count < 4:
            continue
        if blocks and y - blocks[-1][1] <= 2:
            blocks[-1][1] = y
        else:
            blocks.append([y, y])

    if not blocks:
        return []

    if len(blocks) > 1:
        gap, index = max(
            (blocks[i + 1][0] - blocks[i][1] - 1, i)
            for i in range(len(blocks) - 1)
        )
    else:
        gap, index = 0, 0

    min_gap = max(20, int(height * 0.05))
    if gap >= min_gap:
        return [(blocks[0][0], blocks[index][1]), (blocks[index + 1][0], blocks[-1][1])]
    return [(blocks[0][0], blocks[-1][1])]


def trim_right_and_bottom(image):
    gray = image.convert("L")
    width, height = gray.size
    pixels = gray.tobytes()

    right = width - 1
    while right >= 0:
        if any(pixels[y * width + right] < CONTENT_THRESHOLD for y in range(height)):
            break
        right -= 1

    bottom = height - 1
    while bottom >= 0:
        row = pixels[bottom * width:(bottom + 1) * width]
        if any(value < CONTENT_THRESHOLD for value in row):
            break
        bottom -= 1

    if right < 0 or bottom < 0:
        return image
    return image.crop((0, 0, right + 1, bottom + 1))


def add_padding(image, padding):
    padded = Image.new(
        "RGB",
        (image.width + padding * 2, image.height + padding * 2),
        WHITE,
    )
    padded.paste(image, (padding, padding))
    return padded


def process(source, destination):
    original = Image.open(source).convert("RGB")
    width, height = original.size
    gray = original.convert("L")

    left = strip_width(gray, width, height)
    if left:
        original = original.crop((left, 0, width, height))
        width -= left
        gray = original.convert("L")

    sections = find_sections(gray, width, height)
    if not sections:
        return None

    panes = [original.crop((0, top, width, bottom + 1)) for top, bottom in sections]
    stacked_height = sum(pane.height for pane in panes) + SEPARATOR * (len(panes) - 1)
    stacked = Image.new("RGB", (width, stacked_height), WHITE)

    y = 0
    for index, pane in enumerate(panes):
        stacked.paste(pane, (0, y))
        y += pane.height
        if index < len(panes) - 1:
            stacked.paste(Image.new("RGB", (width, SEPARATOR), SEPARATOR_COLOR), (0, y))
            y += SEPARATOR

    stacked = trim_right_and_bottom(stacked)
    padded = add_padding(stacked, PADDING)

    size = (round(padded.width * SCALE), round(padded.height * SCALE))
    result = padded.resize(size, Image.Resampling.LANCZOS)
    destination.parent.mkdir(parents=True, exist_ok=True)
    result.save(destination, optimize=True)
    return result.size


def main():
    for source in sorted(SRC_DIR.glob("truy_van_*.png")):
        destination = DST_DIR / source.name
        size = process(source, destination)
        print(f"{source.name}: {size}")


if __name__ == "__main__":
    main()
