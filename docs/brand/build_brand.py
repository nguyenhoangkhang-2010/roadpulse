"""Builds the RoadPulse brand assets and the Flutter app icon sources.

Everything is drawn as SVG, then rasterised with headless Microsoft Edge so the
PNGs match the vectors exactly. Run from the repo root on Windows:

    python docs/brand/build_brand.py
    cd apps/mobile && dart run flutter_launcher_icons
"""

import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BRAND = ROOT / "docs" / "brand"
ICON = ROOT / "apps" / "mobile" / "assets" / "icon"
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"

# ---- Palette --------------------------------------------------------------
MIDNIGHT = "#0B1220"  # primary background, wordmark on light
GRAPHITE = "#2A303C"  # secondary dark surface
MIST = "#F4F3F0"      # light surface
WHITE = "#FFFFFF"
SIGNAL = "#F05A0F"    # the pulse node; the only accent

# ---- The symbol: a single-stroke R ----------------------------------------
# One continuous stroke draws the stem, the bowl (a P) and the leg (the road
# leaving the letter). The gap between bowl and stem is the junction. The
# signal node at the end of the leg is the "pulse": a detected event.
STROKE = 10
PATH = "M28 82 V20 H52 A18 18 0 0 1 52 56 H46 L63 75"
NODE = (70.5, 82.5, 8.5)  # cx, cy, r
# Ink bounds of the symbol in its own units (stroke edges included).
BOX = (23, 15, 79, 91)


def symbol(stroke_color: str, node_color: str, x: float, y: float, height: float) -> str:
    """The symbol scaled so its ink is `height` tall, top-left of ink at (x, y)."""
    bx0, by0, bx1, by1 = BOX
    s = height / (by1 - by0)
    cx, cy, r = NODE
    return (
        f'<g transform="translate({x - bx0 * s:.2f} {y - by0 * s:.2f}) scale({s:.4f})">'
        f'<path d="{PATH}" fill="none" stroke="{stroke_color}" stroke-width="{STROKE}" '
        f'stroke-linecap="round" stroke-linejoin="round"/>'
        f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{node_color}"/></g>'
    )


def centred_symbol(size: int, ratio: float, stroke_color: str, node_color: str) -> str:
    """Symbol whose ink height is `ratio` of a square canvas, optically centred."""
    bx0, by0, bx1, by1 = BOX
    h = size * ratio
    w = h * (bx1 - bx0) / (by1 - by0)
    # The R's stem and bowl put most of the ink top-left: its centroid sits
    # 3.5 % left and 3.9 % above the bounding-box centre (of ink height,
    # measured on a render). Shift towards centring that mass; 75 % of the way
    # reads as centred without the bowl looking pushed off to the right.
    dx, dy = 0.035 * h * 0.75, 0.039 * h * 0.75
    return symbol(stroke_color, node_color, (size - w) / 2 + dx, (size - h) / 2 + dy, h)


def svg(width: int, height: int, body: str, background: str | None = None) -> str:
    bg = f'<rect width="{width}" height="{height}" fill="{background}"/>' if background else ""
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}">{bg}{body}</svg>'
    )


WORDMARK_FONT = "font-family:Bahnschrift,'DIN Alternate','Barlow',sans-serif;font-weight:600;font-stretch:normal"


def lockup(fg: str, node: str, background: str | None) -> str:
    """Primary logo: symbol + wordmark, cap height matched to the symbol's stem."""
    w, h = 1600, 480
    sym_h = 240
    body = symbol(fg, node, 120, (h - sym_h) / 2, sym_h)
    body += (
        f'<text x="{120 + sym_h * 56 / 76 + 64:.0f}" y="{h / 2 + 64:.0f}" '
        f'style="{WORDMARK_FONT};font-size:184px;letter-spacing:-2px" fill="{fg}">RoadPulse</text>'
    )
    return svg(w, h, body, background)


# ---- Rasterising ----------------------------------------------------------
def rasterise(svg_text: str, out: Path, width: int, height: int) -> None:
    html = (
        "<!doctype html><html><head><style>html,body{margin:0;padding:0;overflow:hidden;"
        "background:transparent}</style></head><body>" + svg_text + "</body></html>"
    )
    with tempfile.TemporaryDirectory() as tmp:
        page = Path(tmp) / "page.html"
        page.write_text(html, encoding="utf-8")
        subprocess.run(
            [EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars",
             "--default-background-color=00000000", "--force-device-scale-factor=1",
             f"--window-size={width},{height}", f"--screenshot={out}", page.as_uri()],
            check=True, capture_output=True,
        )


def write(name: str, svg_text: str, width: int, height: int, folder: Path = BRAND, keep_svg: bool = True):
    folder.mkdir(parents=True, exist_ok=True)
    if keep_svg:
        (folder / f"{name}.svg").write_text(svg_text, encoding="utf-8")
    rasterise(svg_text, folder / f"{name}.png", width, height)


def board() -> str:
    """One-page guide: logo, palette, typography, clear space, minimum size."""
    w, h = 1600, 1180
    t = "font-family:'Segoe UI',sans-serif"
    label = f"{t};font-size:20px;fill:#63636A"
    head = f"{t};font-size:26px;font-weight:600;fill:{MIDNIGHT}"
    body = f'<rect width="{w}" height="{h}" fill="{WHITE}"/>'
    body += f'<text x="80" y="100" style="{WORDMARK_FONT};font-size:56px" fill="{MIDNIGHT}">RoadPulse brand</text>'
    body += f'<text x="80" y="140" style="{label}">Symbol, colour, type and usage rules. Source: docs/brand/build_brand.py</text>'

    # Logo on light and dark
    body += f'<rect x="80" y="180" width="700" height="220" rx="16" fill="{MIST}"/>'
    body += symbol(MIDNIGHT, SIGNAL, 130, 230, 120)
    body += f'<text x="245" y="320" style="{WORDMARK_FONT};font-size:92px;letter-spacing:-1px" fill="{MIDNIGHT}">RoadPulse</text>'
    body += f'<rect x="820" y="180" width="700" height="220" rx="16" fill="{MIDNIGHT}"/>'
    body += symbol(WHITE, SIGNAL, 870, 230, 120)
    body += f'<text x="985" y="320" style="{WORDMARK_FONT};font-size:92px;letter-spacing:-1px" fill="{WHITE}">RoadPulse</text>'

    # Palette
    body += f'<text x="80" y="470" style="{head}">Colour</text>'
    swatches = [
        ("Midnight", MIDNIGHT, WHITE, "Primary · backgrounds, wordmark"),
        ("Signal", SIGNAL, WHITE, "Accent · the pulse node only"),
        ("Graphite", GRAPHITE, WHITE, "Secondary dark surface"),
        ("Mist", MIST, MIDNIGHT, "Light surface"),
        ("White", WHITE, MIDNIGHT, "Symbol on dark"),
    ]
    for i, (name, hexv, fg, role) in enumerate(swatches):
        x = 80 + i * 292
        body += f'<rect x="{x}" y="495" width="272" height="150" rx="14" fill="{hexv}" stroke="#E4E3DF"/>'
        body += f'<text x="{x + 20}" y="545" style="{t};font-size:24px;font-weight:600;fill:{fg}">{name}</text>'
        body += f'<text x="{x + 20}" y="580" style="{t};font-size:20px;fill:{fg}">{hexv}</text>'
        body += f'<text x="{x}" y="675" style="{t};font-size:17px;fill:#63636A">{role}</text>'

    # Typography
    body += f'<text x="80" y="745" style="{head}">Typography</text>'
    body += f'<text x="80" y="815" style="{WORDMARK_FONT};font-size:60px" fill="{MIDNIGHT}">Bahnschrift SemiBold</text>'
    body += f'<text x="80" y="855" style="{label}">Wordmark and display. DIN-style engineering grotesk; tight tracking (−1%).</text>'
    body += f'<text x="80" y="925" style="{t};font-size:44px;font-weight:600;fill:{MIDNIGHT}">SF Pro · Roboto · Inter</text>'
    body += f'<text x="80" y="965" style="{label}">Interface text: the platform font on iOS/Android, Inter on the web.</text>'

    # Clear space and minimum size
    body += f'<text x="900" y="745" style="{head}">Clear space · minimum size</text>'
    sh = 180
    sx, sy = 960, 830
    bx0, by0, bx1, by1 = BOX
    sw = sh * (bx1 - bx0) / (by1 - by0)
    unit = sh * 0.25  # clear space = a quarter of the symbol height
    body += (f'<rect x="{sx - unit}" y="{sy - unit}" width="{sw + 2 * unit}" height="{sh + 2 * unit}" '
             f'fill="none" stroke="{SIGNAL}" stroke-dasharray="8 6" stroke-width="2"/>')
    body += symbol(MIDNIGHT, SIGNAL, sx, sy, sh)
    body += f'<text x="{sx + sw + unit + 30}" y="{sy + 20}" style="{label}">Keep ¼ of the symbol</text>'
    body += f'<text x="{sx + sw + unit + 30}" y="{sy + 46}" style="{label}">height clear on all sides.</text>'
    body += f'<text x="{sx + sw + unit + 30}" y="{sy + 90}" style="{label}">Minimum: symbol 16 px,</text>'
    body += f'<text x="{sx + sw + unit + 30}" y="{sy + 116}" style="{label}">full logo 96 px wide.</text>'
    for i, px in enumerate((40, 32, 24, 16)):
        x = sx + sw + unit + 30 + sum((40, 32, 24, 16)[:i]) + i * 16
        body += symbol(MIDNIGHT, SIGNAL, x, sy + sh - px, px)  # bottom-aligned with the large symbol

    body += f'<text x="80" y="1100" style="{label}">Don\'t: recolour the symbol stroke, add gradients or shadows, outline it, or put text inside the app icon.</text>'
    return svg(w, h, body)


def main() -> None:
    write("roadpulse-brand-board", board(), 1600, 1180)

    # Symbol only (secondary logo)
    write("roadpulse-symbol", svg(512, 512, centred_symbol(512, 0.8, MIDNIGHT, SIGNAL)), 512, 512)
    write("roadpulse-symbol-white", svg(512, 512, centred_symbol(512, 0.8, WHITE, WHITE)), 512, 512)
    write("roadpulse-symbol-black", svg(512, 512, centred_symbol(512, 0.8, "#000000", "#000000")), 512, 512)

    # Primary logo: light and dark backgrounds, plus monochrome
    write("roadpulse-logo-light", lockup(MIDNIGHT, SIGNAL, MIST), 1600, 480)
    write("roadpulse-logo-dark", lockup(WHITE, SIGNAL, MIDNIGHT), 1600, 480)
    write("roadpulse-logo-black", lockup("#000000", "#000000", None), 1600, 480)
    write("roadpulse-logo-white", lockup(WHITE, WHITE, None), 1600, 480)

    # App icon master: square, unrounded; the platforms apply their own mask.
    icon = svg(1024, 1024, centred_symbol(1024, 0.56, WHITE, SIGNAL), MIDNIGHT)
    write("roadpulse-app-icon", icon, 1024, 1024)
    icon_light = svg(1024, 1024, centred_symbol(1024, 0.56, MIDNIGHT, SIGNAL), WHITE)
    write("roadpulse-app-icon-light", icon_light, 1024, 1024)

    # Flutter launcher icon sources
    write("icon", icon, 1024, 1024, ICON, keep_svg=False)
    # Android adaptive: the 108 dp canvas is cropped to as little as the central
    # 66 %, so the ink stays at 48 % of the canvas.
    write("icon_foreground", svg(1024, 1024, centred_symbol(1024, 0.48, WHITE, SIGNAL)), 1024, 1024, ICON, keep_svg=False)
    write("icon_monochrome", svg(1024, 1024, centred_symbol(1024, 0.48, WHITE, WHITE)), 1024, 1024, ICON, keep_svg=False)

    print("brand assets written to", BRAND)


if __name__ == "__main__":
    main()
