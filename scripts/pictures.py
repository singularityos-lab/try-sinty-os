#!/usr/bin/env python3
"""Write src/pictures.fn: the logo and the letters the window draws.

usage: pictures.py LOGO.png FONT.ttf > try-sinty-os/src/pictures.fn
"""
import base64
import sys

from PIL import Image, ImageDraw, ImageFont

LOGO = 144
SIZE = 19
HEIGHT = 28


def text(data):
    return base64.b64encode(data).decode()


def logo(path):
    picture = Image.open(path).convert("RGBA").resize((LOGO, LOGO), Image.LANCZOS)
    ground = Image.new("RGBA", picture.size, "black")
    return Image.alpha_composite(ground, picture).convert("L").tobytes()


def letters(path):
    font = ImageFont.truetype(path, SIZE)
    widths = [round(font.getlength(chr(code))) for code in range(32, 127)]
    sheet = Image.new("L", (sum(widths), HEIGHT))
    at = 0
    for code, width in zip(range(32, 127), widths):
        cell = Image.new("L", (width, HEIGHT))
        ImageDraw.Draw(cell).text((0, 3), chr(code), font=font, fill=255)
        sheet.paste(cell, (at, 0))
        at += width
    return bytes(widths), sheet.tobytes()


widths, sheet = letters(sys.argv[2])
print(f'''package trysinty

// Written by scripts/pictures.py. Every picture is one byte of light a pixel.

fn logoSize() u64 {{
    {LOGO}
}}

fn logoData() String {{
    "{text(logo(sys.argv[1]))}"
}}

fn letterHeight() u64 {{
    {HEIGHT}
}}

// The width of every character from the space to the tilde.
fn letterWidths() String {{
    "{text(widths)}"
}}

// The characters from the space to the tilde, side by side.
fn letterData() String {{
    "{text(sheet)}"
}}''')
