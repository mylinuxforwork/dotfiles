"""Choose supported wallpaper accents from Matugen's candidates and image samples."""
import colorsys
import re
import subprocess
import sys


def color_properties(rgb):
    red, green, blue = (value / 255 for value in rgb)
    hue, lightness, _ = colorsys.rgb_to_hls(red, green, blue)
    return hue, lightness, max(red, green, blue) - min(red, green, blue)


def hue_distance(first, second):
    distance = abs(first - second)
    return min(distance, 1 - distance)


def choose_colors(image, candidates, preferred):
    """Keep a strong dominant accent. Promote a stronger hue when the default is muted."""
    data = subprocess.check_output(
        ['magick', image, '-auto-orient', '-thumbnail', '96x96!',
         '-colorspace', 'sRGB', '-depth', '8', 'rgb:-'], timeout=8)
    pixels = [color_properties(pixel) for pixel in zip(data[::3], data[1::3], data[2::3])]
    if not pixels or not candidates:
        return 0, []

    properties = [color_properties(bytes.fromhex(color[1:])) for color in candidates]
    strength = [
        sum(chroma for hue, _, chroma in pixels if chroma >= .18 and hue_distance(target, hue) < .055)
        / len(pixels)
        for target, _, _ in properties
    ]
    index = preferred if preferred is not None and preferred < len(candidates) else 0
    promoted = False
    if preferred is None and properties[0][2] < .18:
        alternatives = [i for i, (_, _, chroma) in enumerate(properties) if chroma >= .22
                        and strength[i] >= max(.004, 1.25 * strength[0])]
        if alternatives:
            index = max(alternatives, key=strength.__getitem__)
            promoted = True

    hue, _, chroma = properties[index]
    if chroma < .18 or strength[index] < .004:
        return index, []

    primary = candidates[index]
    # A soft dominant hue can support a more vivid accent after promotion.
    if promoted and properties[0][2] >= .10 and strength[0] >= .009:
        return index, [primary, candidates[0]]

    highlights = [(lightness, chroma) for _, lightness, chroma in pixels
                  if lightness >= .72 and chroma <= .20]
    if len(highlights) >= .06 * len(pixels):
        return index, [primary, '#f0f5ff']

    secondary = [i for i, (other_hue, _, saturation) in enumerate(properties)
                 if i != index and saturation >= .22 and strength[i] >= .005
                 and hue_distance(hue, other_hue) >= .055]
    if secondary:
        supporting = max(secondary, key=lambda i: strength[i] * hue_distance(hue, properties[i][0]))
        return index, [primary, candidates[supporting]]
    if promoted:
        return index, [primary, '#f0f2f5']
    return index, []


if __name__ == '__main__':
    candidates = [line for line in sys.stdin.read().splitlines()
                  if re.fullmatch(r'#[0-9a-fA-F]{6}', line)]
    preferred = int(sys.argv[2]) if sys.argv[2].isdigit() else None
    if not candidates:
        sys.exit(1)
    try:
        index, gradient = choose_colors(sys.argv[1], candidates, preferred)
    except (OSError, subprocess.SubprocessError):
        sys.exit(1)
    print(index, *gradient)
