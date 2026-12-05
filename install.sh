#!/data/data/com.termux/files/usr/bin/bash
# ------------------------------------------------------------------
#  TERMUXAI - install a desktop in Termux with one file
#  Usage:  bash install.sh [xfce|lxqt|mate|openbox]
#  Later:  desktop            open TERMUXAI OS (home screen, apps, desktop)
#          desktop --set lxqt switch to another desktop
# ------------------------------------------------------------------
set -e

DESKTOP="${TERMUXAI_DESKTOP:-xfce}"
FILES_ONLY=0
UPDATE=0
for a in "$@"; do
  case "$a" in
    --files-only) FILES_ONLY=1 ;;
    --update) FILES_ONLY=1; UPDATE=1 ;;
    xfce|lxqt|mate|openbox) DESKTOP="$a" ;;
    *) echo "Unknown option: $a"; echo "Usage: bash install.sh [xfce|lxqt|mate|openbox]"; exit 1 ;;
  esac
done

APP="$HOME/TERMUXAI"
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
step() { printf '\n\033[1;36m==> %s\033[0m\n' "$1"; }

if [ "$UPDATE" = 1 ] && [ -f "$APP/config.py" ]; then
  OLD="$(sed -n 's/^DESKTOP = "\([a-z]*\)".*/\1/p' "$APP/config.py" | head -1)"
  if [ -n "$OLD" ]; then DESKTOP="$OLD"; fi
fi

printf '\033[1;34m\n  TERMUXAI  -  install a desktop in Termux\033[0m\n  desktop: %s\n' "$DESKTOP"

if [ "$FILES_ONLY" = 0 ]; then
  if [ ! -d /data/data/com.termux ]; then
    echo "This installer must be run inside Termux (F-Droid or GitHub build, not Google Play)."
    exit 1
  fi
  export DEBIAN_FRONTEND=noninteractive

  use_mirror() {
    rm -rf "$PREFIX/var/lib/apt/lists/"*
    echo "deb https://$1/apt/termux-main stable main" > "$PREFIX/etc/apt/sources.list"
    if [ -f "$PREFIX/etc/apt/sources.list.d/x11.list" ]; then
      echo "deb https://$1/apt/termux-x11 x11 main" > "$PREFIX/etc/apt/sources.list.d/x11.list"
    fi
  }
  update_repos() {
    pkg update -y && return 0
    for host in packages.termux.dev packages-cf.termux.dev; do
      echo "Repository problem. Switching to https://$host ..."
      use_mirror "$host"
      pkg update -y && return 0
    done
    echo "Could not reach a Termux mirror. Check your internet and run the installer again."
    return 1
  }

  step "Updating Termux packages"
  update_repos
  apt-get -y -o Dpkg::Options::=--force-confnew upgrade
  step "Installing Python"
  pkg install -y python
fi

write_files() {

cat > "$APP/config.py" << 'EOF_CONFIG'
# ===== TERMUXAI settings: edit this file for most changes =====
RES = "1600x720"          # desktop resolution
DPI = "140"
FPS = 24

# ---- desktop (switch with:  desktop --set lxqt) ----
DESKTOP = "xfce"          # xfce | lxqt | mate | openbox
DESKTOPS = {
    "xfce": dict(label="XFCE", pkgs=["xfce4"], session="xfce4-session",
                 procs=["xfce4-session", "xfwm4", "xfdesktop", "xfce4-panel"]),
    "lxqt": dict(label="LXQt", pkgs=["lxqt|lxqt-session", "qterminal?"], session="startlxqt",
                 procs=["lxqt-session", "lxqt-panel", "pcmanfm-qt", "openbox"]),
    "mate": dict(label="MATE", pkgs=["mate-session-manager", "mate-panel", "marco", "caja?",
                                     "mate-terminal?", "mate-settings-daemon?", "mate-control-center?"],
                 session="mate-session", procs=["mate-session", "mate-panel", "marco", "caja"]),
    "openbox": dict(label="Openbox", pkgs=["openbox", "tint2?", "xterm?"], session="openbox-session",
                    procs=["openbox", "tint2"]),
}
OS_NAME = "TERMUXAI OS"
OS_VERSION = "0.1"
TITLE = OS_NAME + " " + OS_VERSION

# ---- what the mascot says ----
MSG = {
    "ask":       "Please choose your Desktop Connect method...",
    "x11":       "You chose X11. Good, it's faster!",
    "vnc":       "You chose VNC. Great for remote access!",
    "stop":      "Stopping all services...",
    "stopped":   "Desktop stopped. Back to the main menu...",
    "status":    "Here is your service status.",
    "bye":       "Goodbye! See you soon.",
    "ready_x11": "Now open your Termux:X11 app.",
    "ready_vnc": "Now open your VNC Viewer app. Address: localhost:5901",
    "logs_x11":  "Here are the X11 logs.",
    "logs_vnc":  "Here are the VNC logs.",
    "fail":      "Something went wrong. Check the logs below.",
    "welcome":   "Hi! I will set up your desktop. Which one do you want?",
    "installing": "Great choice! Installing {name}. Sit back for a moment...",
    "install_ok": "All set! Now install the Termux:X11 app to see your desktop.",
    "install_fail": "Oops, the install stopped. Check the details below.",
    "retry":     "Trying again...",
    "open_app":  "Opening the download page...",
    "boot":      "Booting TERMUXAI OS...",
    "home":      "{greet}! What would you like to open?",
    "files":     "Here are your files.",
    "pkgs":      "Pick an app to install or remove.",
    "set":       "Make it yours. Tap a setting to change it.",
    "sys":       "Here is your system info.",
    "terminal":  "Opening a shell. Type exit to come back.",
    "saved":     "Saved! Here are your settings.",
    "task_ok":   "Done!",
    "task_fail": "That did not work. Check the details below.",
    "opening":   "Opening {name}...",
    "storage":   "Allow the permission, then press Up and come back.",
    "boot_on":   "TERMUXAI OS will open when Termux starts.",
    "boot_off":  "Auto start is off.",
}

# ---- typing effect ----
TYPE_CPS = 36             # characters per second
CURSOR = "block"          # block | bar | under | none

# ---- colors (R, G, B) ----
BLUE = (56, 139, 253)
BUBBLE_BG, BUBBLE_TEXT, BUBBLE_ACCENT, CURSOR_COLOR = (22, 27, 34), (230, 237, 243), BLUE, BLUE
BTN_BG, BTN_BG_HOT = (26, 32, 42), (52, 62, 80)
BTN_NAME, BTN_DESC = (240, 246, 252), (150, 162, 180)

# ---- buttons: key, name, description, accent color ----
BUTTONS = [
    ("1", "Termux:X11",   "Fast \u00b7 Recommended", BLUE),
    ("2", "VNC Server",   "Remote \u00b7 Port 5901", BLUE),
    ("3", "Stop Desktop", "Stop everything",         BLUE),
    ("4", "Status",       "Running services",        BLUE),
    ("0", "Home",         "Back to home screen",     BLUE),
]
GRID = [["1", "2"], ["3", "4"], ["0"]]
TOUCH_PX = 88             # button height in pixels (bigger = easier to tap)

# ---- spacing ----
GAP_X = 2                 # columns between buttons
GAP_Y = 1                 # rows between buttons (try 2 for more space)
SECTION_GAP = 1           # empty rows between the speech bubble and the buttons
BTN_MAX_W = 30            # widest a single button may be (columns)

# ---- buttons on the logs / status screens ----
SUB_BUTTONS = [
    ("b", "Main Menu",    "Back to start",   BLUE),
    ("s", "Stop Desktop", "Stop everything", BLUE),
]

# ---- mascot ----
MASCOT_SCALE = 0.80       # 0.7 smaller, 0.9 bigger
QUAD = True               # True = HD, False = safe mode

# ---- setup screens (first run, or: desktop --setup) ----
PICK_BUTTONS = [
    ("x", "XFCE",    "Recommended \u00b7 tested",   BLUE),
    ("l", "LXQt",    "Light \u00b7 experimental",   BLUE),
    ("m", "MATE",    "Classic \u00b7 experimental", BLUE),
    ("o", "Openbox", "Minimal \u00b7 experimental", BLUE),
]
PICK_GRID = [["x", "l"], ["m", "o"]]
PICK_NAMES = {"x": "xfce", "l": "lxqt", "m": "mate", "o": "openbox"}
ERR_BUTTONS = [("r", "Retry", "Try again", BLUE), ("c", "Change", "Pick a desktop", BLUE)]
DONE_BUTTONS = [("g", "Get X11 app", "Open download page", BLUE), ("k", "Continue", "Go to main menu", BLUE)]
X11_APP_URL = "https://github.com/termux/termux-x11/releases"
ERR2_BUTTONS = [("r", "Retry", "Try again", BLUE), ("h", "Home", "Back to home", BLUE)]

# ---- TERMUXAI OS: home screen and apps ----
HOME_BUTTONS = [
    ("1", "Desktop",  "X11 or VNC",         BLUE),
    ("2", "Files",    "Browse storage",     BLUE),
    ("3", "Packages", "Get more apps",      BLUE),
    ("4", "Terminal", "Open a shell",       BLUE),
    ("5", "Settings", "Look, size, system", BLUE),
    ("0", "Exit",     "Leave TERMUXAI OS",  BLUE),
]
HOME_GRID = [["1", "2"], ["3", "4"], ["5", "0"]]
APP_BARS = {
    "files": [("u", "Up", "Parent folder", BLUE), ("n", "Next", "More items", BLUE), ("h", "Home", "Back to home", BLUE)],
    "pkgs":  [("a", "Update all", "Upgrade packages", BLUE), ("n", "Next", "More items", BLUE), ("h", "Home", "Back to home", BLUE)],
    "set":   [("n", "Next", "More items", BLUE), ("h", "Home", "Back to home", BLUE)],
    "sys":   [("f", "Refresh", "Reload info", BLUE), ("n", "Next", "More items", BLUE), ("h", "Back", "To settings", BLUE)],
}
ITEM_PX = 51              # list item height in pixels (bigger = easier to tap, fewer per page)
EOF_CONFIG

cat > "$APP/term.py" << 'EOF_TERM'
import os, math, struct, fcntl, termios
import config as C

RESET = '\033[0m'

def fgc(c): return '\033[38;2;%d;%d;%dm' % tuple(c)
def bgc(c): return '\033[48;2;%d;%d;%dm' % tuple(c)

def lerp(a, b, t):
    return (int(a[0] + (b[0] - a[0]) * t), int(a[1] + (b[1] - a[1]) * t), int(a[2] + (b[2] - a[2]) * t))

def center(L, plain, styled):
    return ' ' * max(0, (L.cols - len(plain)) // 2) + styled + '\033[K'

class Layout(object):
    pass

def measure(fd, touch_px, ratio=2.15):
    L = Layout()
    try:
        L.cols, L.rows = os.get_terminal_size(fd)
    except OSError:
        L.cols, L.rows = 48, 26
    cp = None
    try:
        h, w, xp, yp = struct.unpack('HHHH', fcntl.ioctl(fd, termios.TIOCGWINSZ, b'\0' * 8))
        if h and w and xp and yp and 1.4 < (yp / float(h)) / (xp / float(w)) < 3.0:
            cp = (xp / float(w), yp / float(h))
    except Exception:
        pass
    L.ys = (cp[1] / cp[0] if cp else ratio) / 2.0
    ch = cp[1] if cp else 29.0
    L.bubble_h = 4 + C.SECTION_GAP
    bh = max(1, min(5, int(math.ceil(touch_px / ch))))
    while True:
        L.g = 3 * bh + 2 * C.GAP_Y
        L.foot = L.bubble_h + L.g + 2
        if L.rows - L.foot - 2 >= 10 or bh == 1:
            break
        bh -= 1
    L.bh = bh
    L.ih = max(2, int(math.ceil(C.ITEM_PX / ch)))
    L.sub = max(3, L.g - bh - C.GAP_Y)
    L.bw = max(12, min(C.BTN_MAX_W, (L.cols - 4 - C.GAP_X) // 2))
    L.gtot = 2 * L.bw + C.GAP_X
    L.lpad = max(0, (L.cols - L.gtot) // 2)
    L.bub_w, L.bpad = L.gtot, L.lpad
    return L
EOF_TERM

cat > "$APP/mascot.py" << 'EOF_MASCOT'
# The blue mascot: body, eyes, blinking, floating. Nothing else lives here.
import math, random
import config as C
from term import fgc, bgc

SX = 2 if C.QUAD else 1
AMP, QS, NK, NS, SMIN = 1.0, 4, 8, 6, 0.35
# ---- eye layout (ratios of the blob radius) ----
E_SEP, E_H, E_W = 0.30, 0.25, 0.085
E_LAT, E_TILT = -0.06, 0.08
LOOK_X, LOOK_Y = 0.42, 0.18
# ---- colors ----
HI, MID, LO = (170, 246, 255), (62, 152, 255), (24, 52, 200)
RIM, GC, EYEC = (130, 215, 255), (55, 120, 255), (248, 252, 255)

_l = (-0.45, -0.55, 0.70)
_n = math.sqrt(sum(v * v for v in _l))
LX, LY, LZ = (v / _n for v in _l)
S0 = math.asin(E_SEP)
CT, ST = math.cos(E_TILT), math.sin(E_TILT)
GLYPH = [' ', '\u2598', '\u259d', '\u2580', '\u2596', '\u258c', '\u259e', '\u259b',
         '\u2597', '\u259a', '\u2590', '\u259c', '\u2584', '\u2599', '\u259f', '\u2588']
PARTS = []
for _m in range(1, 8):
    PARTS.append((_m, [i for i in range(4) if _m >> i & 1], [i for i in range(4) if not (_m >> i & 1)]))

BODY, SPR, FC = {}, {}, {}
R = GLOW = CX = CY = HW = HH = KMIN = 0.0
YS = SPX = SPY = 1.0
PW = PH = GW = GH = PAD = RB = RXS = RY = 0
_st = dict(t0=0.0, last=0.0, ax=0.0, ay=0.0, tx=0.0, ty=0.0, nl=1.5, nb=2.0, bl=[], bob=0.0, key=None, cur=None)

def setup(L, note=None):
    global R, GLOW, CX, CY, PW, PH, GW, GH, PAD, RB, YS, SPX, SPY, HW, HH, KMIN, RXS, RY
    YS = L.ys
    SPX, SPY = 0.5 / SX, 0.5 * YS
    rb0 = max(6, min(L.rows - L.foot - 2, 44))
    rv = rb0 * YS - 3.0 - AMP * YS - 0.5
    rw = (L.cols - 4) / 2.0 - 3.0
    R = max(4.0, min(rw, rv, 30.0) * C.MASCOT_SCALE)
    GLOW = max(2.5, R * 0.28)
    need = int(math.ceil(2 * (R + GLOW) / YS + 2 * AMP + 2))
    RB = max(4, min(rb0, (need + 1) // 2))
    PH = RB * 2
    PW = min(L.cols - 2, int(2 * (R + GLOW)) + 2)
    PW = max(2, PW - PW % 2)
    GW, GH = PW * SX, PH
    CX, CY = PW / 2.0, PH / 2.0
    PAD = max(0, (L.cols - PW) // 2)
    HW = max(0.9, R * E_W)
    HH = max(2.2, R * E_H)
    KMIN = max(0.12, 0.65 / HH)
    RXS = int((HW + HH * abs(ST) + 3) * SX)
    RY = int((HH + HW + 3) / YS) + 1
    BODY.clear(); SPR.clear(); FC.clear()
    _st['key'] = None
    L.rb = RB
    for q in range(2 * QS + 1):
        body(q)

def shade(dx, dy):
    d = math.sqrt(dx * dx + dy * dy)
    if d < R - 1.3:
        cov = 1.0
    elif d > R + 1.3:
        cov = 0.0
    else:
        n, rr = 0, R * R
        for i in range(4):
            sx = dx + (i - 1.5) * SPX
            for j in range(4):
                sy = dy + (j - 1.5) * SPY
                if sx * sx + sy * sy <= rr:
                    n += 1
        cov = n / 16.0
    e = d - R if d > R else 0.0
    gl = 0.0 if e >= GLOW else 0.55 * math.exp(-(e * e) / (2.0 * (GLOW * 0.38) ** 2))
    if cov <= 0.0:
        return (int(GC[0] * gl), int(GC[1] * gl), int(GC[2] * gl))
    nx, ny = (dx / R, dy / R) if d <= R else (dx / d, dy / d)
    nz = math.sqrt(max(0.0, 1.0 - nx * nx - ny * ny))
    dif = max(0.0, nx * LX + ny * LY + nz * LZ)
    t = dif ** 0.8
    if t < 0.5:
        u = t * 2.0
        base = [LO[i] + (MID[i] - LO[i]) * u for i in range(3)]
    else:
        u = (t - 0.5) * 2.0
        base = [MID[i] + (HI[i] - MID[i]) * u for i in range(3)]
    rim = (1.0 - nz) ** 3 * 0.30 * (0.4 + 0.6 * dif)
    spec = dif ** 28 * 0.45
    col = []
    for i in range(3):
        v = base[i] + RIM[i] * rim + 255.0 * spec
        v = v * cov + GC[i] * gl * (1.0 - cov)
        col.append(max(0, min(255, int(v))))
    return tuple(col)

def quad_encode(p):
    p0, p1, p2, p3 = p
    R_, G_, B_ = (p0[0], p1[0], p2[0], p3[0]), (p0[1], p1[1], p2[1], p3[1]), (p0[2], p1[2], p2[2], p3[2])
    if (max(R_) - min(R_)) + (max(G_) - min(G_)) + (max(B_) - min(B_)) < 5:
        return 0, None, (sum(R_) >> 2, sum(G_) >> 2, sum(B_) >> 2)
    SQ = sum(R_[i] * R_[i] + G_[i] * G_[i] + B_[i] * B_[i] for i in range(4))
    tr, tg, tb = sum(R_), sum(G_), sum(B_)
    best, res = 1e18, None
    for m, A, Bp in PARTS:
        na, nb = len(A), len(Bp)
        ar = sum(R_[i] for i in A); ag = sum(G_[i] for i in A); ab = sum(B_[i] for i in A)
        br, bg_, bb = tr - ar, tg - ag, tb - ab
        cost = SQ - (ar * ar + ag * ag + ab * ab) / na - (br * br + bg_ * bg_ + bb * bb) / nb
        if cost < best:
            best = cost
            res = (m, (ar // na, ag // na, ab // na), (br // nb, bg_ // nb, bb // nb))
    return res

def make_line(top, bot):
    s = [' ' * PAD]
    cf = cb = None
    for x in range(0, GW, SX):
        if SX == 2:
            m, fg, bg = quad_encode((top[x], top[x + 1], bot[x], bot[x + 1]))
        else:
            t, b = top[x], bot[x]
            m, fg, bg = (0, None, t) if t == b else (3, t, b)
        if m and fg != cf:
            s.append(fgc(fg)); cf = fg
        if bg != cb:
            s.append(bgc(bg)); cb = bg
        s.append(GLYPH[m])
    s.append('\033[0m\033[K')
    return ''.join(s)

def body(q):
    b = BODY.get(q)
    if b is None:
        cy = CY + (q - QS) / float(QS) * AMP
        grid = [[shade((x + 0.5) / SX - CX, (y + 0.5 - cy) * YS) for x in range(GW)] for y in range(GH)]
        b = (grid, [make_line(grid[2 * r], grid[2 * r + 1]) for r in range(RB)])
        BODY[q] = b
    return b

def sprite(ki, si, fi, gi):
    key = (ki, si, fi, gi)
    s = SPR.get(key)
    if s is None:
        k = KMIN + (1.0 - KMIN) * ki / NK
        sx = SMIN + (1.0 - SMIN) * si / NS
        fx, fy = fi / 4.0, gi / 4.0
        s = []
        for dy in range(-RY, RY + 1):
            py = (dy + 0.5 - fy) * YS
            for dx in range(-RXS, RXS + 1):
                px = (dx + 0.5 - fx) / SX
                lx = (px * CT + py * ST) / sx
                ly = (-px * ST + py * CT) / k
                ay = max(0.0, abs(ly) - (HH - HW))
                c = 0.5 - (math.sqrt(lx * lx + ay * ay) - HW) * 0.8
                if c > 0.0:
                    s.append((dx, dy, min(c, 1.0)))
        SPR[key] = s
    return s

def eye_key(sign, ax, ay, cy, k):
    lon = sign * S0 + ax
    lat = E_LAT + ay
    x = (CX + R * math.sin(lon) * math.cos(lat)) * SX
    y = cy + R * math.sin(lat) / YS
    sx = max(SMIN, math.cos(lon) * math.cos(lat))
    ix, iy = int(math.floor(x)), int(math.floor(y))
    ki = int(round((k - KMIN) / (1.0 - KMIN) * NK))
    si = int(round((sx - SMIN) / (1.0 - SMIN) * NS))
    return (ix, iy, max(0, min(NK, ki)), max(0, min(NS, si)), min(3, int((x - ix) * 4)), min(3, int((y - iy) * 4)))

def get_frame(q, el, er):
    key = (q, el, er)
    res = FC.get(key)
    if res is not None:
        return res
    if len(FC) > 400:
        FC.clear()
    grid, blines = body(q)
    res = list(blines)
    byrow = {}
    for ix, iy, ki, si, fi, gi in (el, er):
        for dx, dy, c in sprite(ki, si, fi, gi):
            x, y = ix + dx, iy + dy
            if 0 <= x < GW and 0 <= y < GH:
                byrow.setdefault(y >> 1, []).append((x, y & 1, c))
    for r, items in byrow.items():
        top, bot = list(grid[2 * r]), list(grid[2 * r + 1])
        for x, half, c in items:
            arr = bot if half else top
            p = arr[x]
            arr[x] = (int(p[0] + (EYEC[0] - p[0]) * c), int(p[1] + (EYEC[1] - p[1]) * c), int(p[2] + (EYEC[2] - p[2]) * c))
        res[r] = make_line(top, bot)
    FC[key] = res
    return res

def frame(now, typing):
    """Advance the animation and return the mascot's lines for this instant."""
    s = _st
    if not s['t0']:
        s['t0'] = s['last'] = now
    t, dt = now - s['t0'], now - s['last']
    s['last'] = now
    if t >= s['nl']:
        if random.random() < 0.35:
            s['tx'] = s['ty'] = 0.0
        else:
            s['tx'] = random.uniform(-1, 1) * LOOK_X
            s['ty'] = random.uniform(-1, 1) * LOOK_Y
        s['nl'] = t + random.uniform(1.3, 3.4)
    a = 1.0 - math.exp(-dt * 6.0)
    s['ax'] += (s['tx'] - s['ax']) * a
    s['ay'] += (s['ty'] - s['ay']) * a
    if t >= s['nb']:
        s['bl'] = [t] + ([t + 0.30] if random.random() < 0.25 else [])
        s['nb'] = t + random.uniform(2.4, 5.8)
    k = 1.0
    for b in s['bl']:
        u = (t - b) / 0.22
        if 0.0 <= u <= 1.0:
            e = u / 0.38 if u < 0.38 else (1.0 - u) / 0.62
            e = e * e * (3.0 - 2.0 * e)
            k = min(k, 1.0 - (1.0 - KMIN) * e)
    s['bob'] += dt * (3.4 if typing else 1.9)
    q = max(0, min(2 * QS, int(round(math.sin(s['bob']) * QS)) + QS))
    cy = CY + (q - QS) / float(QS) * AMP
    key = (q, eye_key(-1, s['ax'], s['ay'], cy, k), eye_key(1, s['ax'], s['ay'], cy, k))
    if key != s['key']:
        s['cur'] = get_frame(*key)
        s['key'] = key
    return s['cur']
EOF_MASCOT

cat > "$APP/bubble.py" << 'EOF_BUBBLE'
# The mascot's speech bubble and typing effect.
import textwrap
import config as C
from term import fgc, bgc, RESET

_s = {'text': '', 't': 0.0}
CUR = {'block': '\u2588', 'bar': '\u258e', 'under': '_', 'none': ''}

def say(text, now):
    _s['text'], _s['t'] = text, now

def lines(L, now):
    """Return (rows, still_typing). Rows = tail + 2 text + pad + gap."""
    inner = L.bub_w - 3
    wrapped = textwrap.wrap(_s['text'], inner - 1)[:2]
    n = int((now - _s['t']) * C.TYPE_CPS)
    total = sum(len(w) for w in wrapped) + max(0, len(wrapped) - 1)
    typing = n < total
    shown, left = [], n
    for w in wrapped:
        shown.append(w[:max(0, left)])
        left -= len(w) + 1
    while len(shown) < 2:
        shown.append('')
    idx = max([i for i, s in enumerate(shown) if s] or [0])
    cur_ch = CUR.get(C.CURSOR, '')
    blink_on = typing or int(now * 2) % 2 == 0
    bg, bar, txt_c = bgc(C.BUBBLE_BG), fgc(C.BUBBLE_ACCENT), fgc(C.BUBBLE_TEXT)
    bp = ' ' * L.bpad
    rows = [' ' * (L.bpad + L.bub_w // 2) + fgc(C.BUBBLE_BG) + '\u25b2' + RESET + '\033[K']
    for i in range(2):
        t = shown[i]
        cell = (fgc(C.CURSOR_COLOR) + cur_ch + txt_c) if (i == idx and cur_ch and blink_on) else ' '
        rows.append(bp + bg + bar + '\u258c' + txt_c + ' ' + t + cell + ' ' * (inner - 1 - len(t)) + ' ' + RESET + '\033[K')
    rows.append(bp + bg + bar + '\u258c' + ' ' * (L.bub_w - 1) + RESET + '\033[K')
    rows += ['\033[K'] * C.SECTION_GAP
    return rows, typing
EOF_BUBBLE

cat > "$APP/menu.py" << 'EOF_MENU'
# Buttons (grids and bars), list cards, and tap detection. Look and labels come from config.py.
import config as C
from term import fgc, bgc, RESET

GRIDS = {'main': (C.GRID, C.BUTTONS), 'pick': (C.PICK_GRID, C.PICK_BUTTONS), 'home': (C.HOME_GRID, C.HOME_BUTTONS)}
BARS = {'sub': C.SUB_BUTTONS, 'err': C.ERR_BUTTONS, 'err2': C.ERR2_BUTTONS, 'done': C.DONE_BUTTONS}
BARS.update(C.APP_BARS)
_zones, _cache = {}, {}

def _rows(L, btn, width, hot):
    k, name, desc, acc = btn
    bg = bgc(C.BTN_BG_HOT if hot == k else C.BTN_BG)
    inner = width - 1
    start = (L.bh - 2) // 2 if L.bh >= 3 else 0
    rows = []
    for r in range(L.bh):
        if r == start:
            nm = name[:max(0, inner - 8)]
            pad = max(0, inner - (1 + len(k) + 2 + len(nm)) - 2)
            txt = (' ' + fgc(acc) + '\033[1m' + k + fgc(C.BTN_NAME) + '  ' + nm + ' ' * pad +
                   '\033[22m' + fgc(C.BTN_DESC) + '\u203a ')
        elif r == start + 1 and L.bh >= 2:
            ds = ('    ' + desc)[:inner]
            txt = fgc(C.BTN_DESC) + ds + ' ' * (inner - len(ds))
        else:
            txt = ' ' * inner
        rows.append(bg + fgc(acc) + '\u258c' + txt + RESET)
    return rows

def lines(L, hot=None, grid='main'):
    """A grid of buttons ('main', 'pick' or 'home'), padded to the content height."""
    if hot is None and grid in _cache:
        return _cache[grid]
    layout, buttons = GRIDS[grid]
    info = dict((b[0], b) for b in buttons)
    out = []
    for gi, row in enumerate(layout):
        if gi:
            out += ['\033[K'] * C.GAP_Y
        if len(row) == 2:
            a, b = _rows(L, info[row[0]], L.bw, hot), _rows(L, info[row[1]], L.bw, hot)
            for x, y in zip(a, b):
                out.append(' ' * L.lpad + x + ' ' * C.GAP_X + y + '\033[K')
        else:
            for x in _rows(L, info[row[0]], L.gtot, hot):
                out.append(' ' * L.lpad + x + '\033[K')
    out += ['\033[K'] * (L.g - len(out))
    if hot is None:
        _cache[grid] = out
    return out

def _bar_w(L, n):
    return (L.gtot - C.GAP_X * (n - 1)) // n

def bar(L, hot=None, name='sub'):
    """2 or 3 buttons in one row at the bottom of the content area."""
    btns = BARS[name]
    w = _bar_w(L, len(btns))
    cols = [_rows(L, b, w, hot) for b in btns]
    return [' ' * L.lpad + (' ' * C.GAP_X).join(c[r] for c in cols) + '\033[K' for r in range(L.bh)]

def card(L, title, sub, acc, hot=False):
    """One list item: L.ih rows with a left accent bar, a title and a sub-title."""
    bg = bgc(C.BTN_BG_HOT if hot else C.BTN_BG)
    inner = L.gtot - 1
    t, s = (' ' + title)[:inner], ('  ' + sub)[:inner]
    start = max(0, (L.ih - 2) // 2)
    rows = []
    for r in range(L.ih):
        if r == start:
            txt = '\033[1m' + fgc(C.BTN_NAME) + t.ljust(inner) + '\033[22m'
        elif r == start + 1:
            txt = fgc(C.BTN_DESC) + s.ljust(inner)
        else:
            txt = ' ' * inner
        rows.append(' ' * L.lpad + bg + fgc(acc) + '\u258c' + txt + RESET + '\033[K')
    return rows

def setup(L):
    _cache.clear()
    _zones.clear()
    base = L.rb + 2 + L.bubble_h
    for name, (layout, buttons) in GRIDS.items():
        z = []
        for gi, row in enumerate(layout):
            r0 = base + gi * (L.bh + C.GAP_Y)
            r1 = r0 + L.bh - 1
            if len(row) == 2:
                for ci, k in enumerate(row):
                    c0 = L.lpad + 1 + ci * (L.bw + C.GAP_X)
                    z.append((k, r0, r1, c0, c0 + L.bw - 1))
            else:
                z.append((row[0], r0, r1, L.lpad + 1, L.lpad + L.gtot))
        _zones[name] = z
    r0 = base + L.g - L.bh
    for name, btns in BARS.items():
        w = _bar_w(L, len(btns))
        _zones[name] = [(b[0], r0, r0 + L.bh - 1, L.lpad + 1 + i * (w + C.GAP_X),
                         L.lpad + i * (w + C.GAP_X) + w) for i, b in enumerate(btns)]
    for name in GRIDS:
        lines(L, None, name)

def hit(x, y, mode='main'):
    for k, r0, r1, c0, c1 in _zones[mode]:
        if r0 <= y <= r1 and c0 <= x <= c1:
            return k
    return None

def flash(L, k, mode='main'):
    base = L.rb + 2 + L.bubble_h
    if mode in BARS:
        return base + L.g - L.bh, bar(L, k, mode)
    return base, lines(L, k, mode)
EOF_MENU

cat > "$APP/views.py" << 'EOF_VIEWS'
# What is shown in the content area during boot, logs and status.
import config as C
import jobs
from term import fgc, RESET, lerp, center

def boot_lines(L, now):
    S = jobs.S
    steps, n = S['steps'], len(S['steps'])
    rows = max(1, L.g - 2)
    cur = n if S['wdone'] else S['cur']
    start = 0 if n <= rows else max(0, min(n - rows, cur - rows + 1))
    spin = '|/-\\'[int(now * 10) % 4]
    out = []
    for i in range(start, min(n, start + rows)):
        if i < S['done']:
            mk = '\033[38;2;46;204;113m[ OK ]'
        elif S['failed'] and i == S['cur']:
            mk = '\033[38;2;235;90;90m[FAIL]'
        elif i == S['cur'] and not S['wdone']:
            mk = '\033[38;2;90;160;255m[ %s  ]' % spin
        else:
            mk = '\033[38;2;90;98;112m[    ]'
        out.append(' ' * L.lpad + mk + RESET + ' \033[38;2;225;232;245m' + steps[i][:max(4, L.gtot - 8)] + RESET + '\033[K')
    while len(out) < rows:
        out.append('\033[K')
    out.append(' ' * L.lpad + fgc((110, 122, 142)) + S['detail'][:L.gtot] + RESET + '\033[K')
    bw = max(8, L.gtot - 16)
    f = int(S['pd'] * bw + 0.5)
    bar = ''.join(fgc(lerp((34, 170, 104), C.BLUE, i / float(bw))) + '\u2588' for i in range(f))
    out.append(' ' * L.lpad + fgc((150, 162, 180)) + 'Loading ' + bar + fgc((52, 60, 76)) + '\u2591' * (bw - f) +
               fgc((150, 162, 180)) + ' %3d%%' % int(S['pd'] * 100) + RESET + '\033[K')
    return out

def log_lines(L, now):
    """Exactly L.sub rows (the buttons are drawn below by desktop.py)."""
    S = jobs.S
    if now - S['t_log'] > 0.4:
        if S['kind'] == 'vnc':
            S['logpath'] = jobs.find_vnc_log() or S['logpath']
        S['log_cache'] = jobs.tail_lines(S['logpath'], L.sub - 1) if S['logpath'] else []
        S['t_log'] = now
    head = '\u2500\u2500 ' + ('VNC' if S['kind'] == 'vnc' else 'X11') + ' LOGS \u00b7 LIVE \u2500\u2500'
    out = [center(L, head, fgc(C.BLUE) + '\033[1m' + head + RESET)]
    for l in (S['log_cache'] or ['(waiting for log output...)'])[-(L.sub - 1):]:
        low = l.lower()
        if 'error' in low or 'fail' in low or 'critical' in low:
            col = (235, 105, 105)
        elif 'warn' in low:
            col = (230, 180, 80)
        else:
            col = (150, 162, 180)
        out.append(' ' * L.lpad + fgc(col) + l[:L.gtot] + RESET + '\033[K')
    while len(out) < L.sub:
        out.append('\033[K')
    return out[:L.sub]

def status_lines(L):
    out = ['\033[K']
    for name, on in jobs.S['status']:
        dot = fgc((46, 204, 113) if on else (230, 180, 80)) + '\u25cf' + RESET
        st = (fgc((46, 204, 113)) + 'RUNNING') if on else (fgc((230, 180, 80)) + 'STOPPED')
        out.append(' ' * L.lpad + dot + ' \033[38;2;225;232;245m' + name.ljust(max(8, L.gtot - 12)) + st + RESET + '\033[K')
        out.append('\033[K')
    while len(out) < L.sub:
        out.append('\033[K')
    return out[:L.sub]

def err_lines(L):
    S = jobs.S
    head = '\u2500\u2500 INSTALL DETAILS \u2500\u2500'
    out = [center(L, head, fgc((235, 105, 105)) + '\033[1m' + head + RESET)]
    if S['steps']:
        t = ('Stopped at: ' + S['steps'][min(S['cur'], len(S['steps']) - 1)])[:L.gtot]
        out.append(' ' * L.lpad + fgc((230, 180, 80)) + t + RESET + '\033[K')
    for l in S['tail'][-(L.sub - len(out)):]:
        out.append(' ' * L.lpad + fgc((150, 162, 180)) + l[:L.gtot] + RESET + '\033[K')
    while len(out) < L.sub:
        out.append('\033[K')
    return out[:L.sub]

def done_lines(L):
    rows = [('', (0, 0, 0)),
            ('Installed: ' + jobs.D['label'] + ' + X11 + VNC', (46, 204, 113)),
            ('', (0, 0, 0)),
            ('Last step: install the Termux:X11 app', (225, 232, 245)),
            ('It is a normal Android app (one manual tap)', (150, 162, 180)),
            (C.X11_APP_URL.replace('https://', ''), C.BLUE)]
    out = []
    for t, col in rows:
        t = t[:L.cols - 2]
        out.append(center(L, t, fgc(col) + t + RESET))
    while len(out) < L.sub:
        out.append('\033[K')
    return out[:L.sub]

def splash_lines(L, now, t0, info):
    frac = min(1.0, (now - t0) / 2.0)
    out = ['\033[K']
    for name, val in info:
        out.append(' ' * L.lpad + fgc((110, 122, 142)) + name.ljust(10) + RESET + fgc((225, 232, 245)) +
                   val[:max(4, L.gtot - 10)] + RESET + '\033[K')
    while len(out) < L.g - 1:
        out.append('\033[K')
    bw = max(8, L.gtot - 16)
    f = int(frac * bw + 0.5)
    bar = ''.join(fgc(lerp((34, 170, 104), C.BLUE, i / float(bw))) + '\u2588' for i in range(f))
    out.append(' ' * L.lpad + fgc((150, 162, 180)) + 'Booting ' + bar + fgc((52, 60, 76)) + '\u2591' * (bw - f) +
               fgc((150, 162, 180)) + ' %3d%%' % int(frac * 100) + RESET + '\033[K')
    return out[:L.g]
EOF_VIEWS

cat > "$APP/jobs.py" << 'EOF_JOBS'
# Installing packages, starting and stopping the desktop (X11 / VNC).
import os, sys, glob, re, time, shlex, shutil, subprocess, threading
import config as C

ROOT = os.path.dirname(os.path.abspath(__file__))
LOGDIR = os.path.join(ROOT, 'logs')
os.makedirs(LOGDIR, exist_ok=True)
HOME = os.path.expanduser('~')
LOG_X11 = os.path.join(LOGDIR, 'x11.log')
LOG_VNC = os.path.join(LOGDIR, 'vnc-start.log')
ANSI_RE = re.compile(r'\x1b\[[0-9;?]*[A-Za-z]')
CTRL_RE = re.compile(r'[\x00-\x1f\x7f]')
DN = subprocess.DEVNULL
VERBOSE = False

D = C.DESKTOPS[C.DESKTOP]
SESSION = shlex.split(D['session'])
ALL_PROCS = sorted(set(p for d in C.DESKTOPS.values() for p in d['procs']))
BASE_PKGS = ['termux-x11-nightly', 'tigervnc', 'dbus']

S = dict(kind='x11', steps=[], cur=0, done=0, pd=0.0, detail='', failed=False, wdone=False,
         need_pass=False, logpath=None, started=False, status=[], log_cache=[], t_log=0.0, tail=[], retry=[])
PASS_EVT = threading.Event()

def sh(cmd, shell=False):
    try:
        p = subprocess.Popen(cmd, shell=shell, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                             stdin=DN, universal_newlines=True, errors='replace')
        for line in p.stdout:
            line = CTRL_RE.sub('', ANSI_RE.sub('', line)).strip()
            if line:
                S['detail'] = line
                S['tail'] = (S['tail'] + [line])[-60:]
                if VERBOSE:
                    print('  ' + line[:100], flush=True)
        return p.wait()
    except Exception as e:
        S['detail'] = str(e)
        S['tail'] = (S['tail'] + [str(e)])[-60:]
        return 1

def alive(args):
    return subprocess.call(['pgrep'] + args, stdout=DN, stderr=DN) == 0

def status():
    return [('Termux:X11 server', alive(['-f', 'termux.x11'])),
            ('VNC server', alive(['-x', 'Xvnc'])),
            (D['label'] + ' session', alive(['-x', D['procs'][0]]))]

def installed(p):
    return subprocess.call(['dpkg', '-s', p], stdout=DN, stderr=DN) == 0

def pkgs(names):
    """names: 'a' required, 'a|b' first one that works, 'a?' optional."""
    todo = []
    for n in names:
        alts = n.rstrip('?').split('|')
        if not any(installed(a) for a in alts):
            todo.append((alts, n.endswith('?')))
    if not todo:
        S['detail'] = 'All packages are ready'
        return True
    sh('pkg install -y x11-repo && pkg update -y', shell=True)
    for alts, optional in todo:
        for a in alts:
            S['detail'] = 'Installing ' + a
            if sh(['pkg', 'install', '-y', a]) == 0:
                break
        else:
            if not optional:
                S['detail'] = 'Could not install ' + '/'.join(alts)
                return False
    return True

def need_pkgs():
    ok = pkgs(BASE_PKGS + D['pkgs'])
    if ok and not shutil.which(SESSION[0]):
        S['detail'] = 'Session command not found: ' + SESSION[0]
        return False
    return ok

def kill_all():
    S['detail'] = 'Stopping old sessions'
    sh('vncserver -kill :1 >/dev/null 2>&1', shell=True)
    for n in ALL_PROCS + ['Xvnc']:
        subprocess.call(['pkill', '-x', n])
    subprocess.call(['pkill', '-f', 'termux.x11'])
    for f in ('/tmp/.X1-lock', '/tmp/.X11-unix/X1'):
        try:
            os.remove(f)
        except OSError:
            pass
    time.sleep(1)

def start_x11():
    lf = open(LOG_X11, 'wb')
    subprocess.Popen(['termux-x11', ':0', '-dpi', C.DPI], stdout=lf, stderr=subprocess.STDOUT,
                     stdin=DN, start_new_session=True)
    S['detail'] = 'Waiting for the X server'
    time.sleep(3)
    S['logpath'] = LOG_X11

def apply_res():
    sh(['termux-x11-preference', 'displayResolutionMode=exact', 'displayResolutionExact=' + C.RES])

def start_session_x11():
    env = dict(os.environ, DISPLAY=':0')
    lf = open(LOG_X11, 'ab')
    subprocess.Popen(['dbus-launch', '--exit-with-session'] + SESSION, env=env, stdout=lf,
                     stderr=subprocess.STDOUT, stdin=DN, start_new_session=True)
    S['detail'] = 'Loading the desktop'
    time.sleep(4)

def has_vnc_pass():
    return os.path.exists(HOME + '/.vnc/passwd') or os.path.exists(HOME + '/.config/tigervnc/passwd')

def prep_vnc():
    xs = '#!/data/data/com.termux/files/usr/bin/bash\ndbus-launch --exit-with-session %s\n' % D['session']
    for d in (HOME + '/.vnc', HOME + '/.config/tigervnc'):
        os.makedirs(d, exist_ok=True)
        p = d + '/xstartup'
        with open(p, 'w') as f:
            f.write(xs)
        os.chmod(p, 0o755)
    if not has_vnc_pass():
        PASS_EVT.clear()
        S['detail'] = 'Waiting for your VNC password'
        S['need_pass'] = True
        PASS_EVT.wait()
        if not has_vnc_pass():
            return False

def find_vnc_log():
    c = []
    for pat in (HOME + '/.vnc/*.log', HOME + '/.local/state/tigervnc/*.log', HOME + '/.config/tigervnc/*.log'):
        c += glob.glob(pat)
    return max(c, key=os.path.getmtime) if c else None

def start_vnc():
    rc = sh('vncserver :1 -geometry %s -depth 24 -dpi %s -localhost no > %s 2>&1' % (C.RES, C.DPI, LOG_VNC), shell=True)
    S['logpath'] = find_vnc_log() or LOG_VNC
    return rc == 0

def wait_vnc_session():
    S['detail'] = 'Loading the desktop'
    time.sleep(3)
    return alive(['-x', 'Xvnc']) or alive(['-f', 'Xvnc'])

def stop_vnc():
    S['detail'] = 'Stopping VNC server'
    sh('vncserver -kill :1 >/dev/null 2>&1', shell=True)
    subprocess.call(['pkill', '-x', 'Xvnc'])
    time.sleep(0.7)

def stop_session():
    S['detail'] = 'Stopping ' + D['label']
    for n in ALL_PROCS:
        subprocess.call(['pkill', '-x', n])
    time.sleep(0.7)

def stop_x11():
    S['detail'] = 'Stopping Termux:X11'
    subprocess.call(['pkill', '-f', 'termux.x11'])
    time.sleep(0.7)

PREFIX = os.environ.get('PREFIX', '/data/data/com.termux/files/usr')

def use_mirror(host):
    for f in glob.glob(PREFIX + '/var/lib/apt/lists/*'):
        try:
            os.remove(f)
        except OSError:
            pass
    with open(PREFIX + '/etc/apt/sources.list', 'w') as f:
        f.write('deb https://%s/apt/termux-main stable main\n' % host)
    x = PREFIX + '/etc/apt/sources.list.d/x11.list'
    if os.path.exists(x):
        with open(x, 'w') as f:
            f.write('deb https://%s/apt/termux-x11 x11 main\n' % host)

def update_repos():
    S['detail'] = 'Updating package lists'
    if sh(['pkg', 'update', '-y']) == 0:
        return True
    for host in ('packages.termux.dev', 'packages-cf.termux.dev'):
        S['detail'] = 'Switching mirror: ' + host
        use_mirror(host)
        if sh(['pkg', 'update', '-y']) == 0:
            return True
    return False

def add_x11():
    if installed('x11-repo'):
        S['detail'] = 'X11 repository already added'
        return True
    if sh(['pkg', 'install', '-y', 'x11-repo']) != 0:
        return False
    return update_repos()

def base_pkgs():
    return pkgs(BASE_PKGS)

def desk_pkgs():
    ok = pkgs(D['pkgs'])
    if ok and not shutil.which(SESSION[0]):
        S['detail'] = 'Session command not found: ' + SESSION[0]
        return False
    return ok

def finish_install():
    if C.DESKTOP == 'openbox':
        d = HOME + '/.config/openbox'
        os.makedirs(d, exist_ok=True)
        if not os.path.exists(d + '/autostart'):
            with open(d + '/autostart', 'w') as f:
                f.write('tint2 &\n')
    with open(os.path.join(ROOT, '.installed'), 'w') as f:
        f.write(C.DESKTOP + '\n')
    S['detail'] = 'Done'

STEPS = {
    'install': [('Updating package lists', update_repos),
                ('Adding the X11 repository', add_x11),
                ('Installing display servers', base_pkgs),
                ('Installing %s' % D['label'], desk_pkgs),
                ('Final checks', finish_install)],
    'x11': [('Checking packages', need_pkgs),
            ('Cleaning previous sessions', kill_all),
            ('Starting Termux:X11 server', start_x11),
            ('Applying resolution ' + C.RES, apply_res),
            ('Starting %s session' % D['label'], start_session_x11)],
    'vnc': [('Checking packages', need_pkgs),
            ('Preparing VNC session', prep_vnc),
            ('Cleaning previous sessions', kill_all),
            ('Starting VNC server', start_vnc),
            ('Starting %s session' % D['label'], wait_vnc_session)],
    'stop': [('Stopping VNC server', stop_vnc),
             ('Stopping %s session' % D['label'], stop_session),
             ('Stopping Termux:X11', stop_x11)],
}

def worker(steps):
    try:
        for i, (label, fn) in enumerate(steps):
            S['cur'] = i
            if fn() is False:
                S['failed'] = True
                break
            S['done'] = i + 1
    except Exception as e:
        S['failed'] = True
        S['detail'] = str(e)
    S['wdone'] = True

def start(kind):
    steps = STEPS[kind]
    S.update(kind=kind, steps=[s[0] for s in steps], cur=0, done=0, pd=0.0, detail='', failed=False, wdone=False, tail=[], retry=steps)
    if kind in ('x11', 'vnc'):
        S['started'] = True
        S['logpath'] = LOG_X11 if kind == 'x11' else None
    if kind == 'stop':
        S['started'] = False
    threading.Thread(target=worker, args=(steps,), daemon=True).start()

def upgrade_all():
    return sh('apt-get -y -o Dpkg::Options::=--force-confnew upgrade', shell=True) == 0

def start_custom(steps, kind='task'):
    """Run any list of (label, function) steps with the boot screen."""
    S.update(kind=kind, steps=[x[0] for x in steps], cur=0, done=0, pd=0.0, detail='', failed=False,
             wdone=False, tail=[], retry=steps)
    threading.Thread(target=worker, args=(steps,), daemon=True).start()

def rerun():
    if S['kind'] in STEPS:
        start(S['kind'])
    else:
        start_custom(S['retry'], S['kind'])

def tail_lines(path, n):
    try:
        with open(path, 'rb') as f:
            f.seek(0, 2)
            size = f.tell()
            f.seek(max(0, size - 6000))
            data = f.read().decode('utf-8', 'replace')
    except (OSError, TypeError):
        return []
    out = []
    for l in data.splitlines():
        l = CTRL_RE.sub('', ANSI_RE.sub('', l)).rstrip()
        if l.strip():
            out.append(l)
    return out[-n:]

# ---- command line: used by the installer and by "desktop --set NAME" ----
def _main(argv):
    global VERBOSE
    VERBOSE = True
    if argv[:1] == ['--list']:
        for k, d in C.DESKTOPS.items():
            print('%-8s %s%s' % (k, d['label'], '   (current)' if k == C.DESKTOP else ''))
        return 0
    if argv[:1] == ['--set']:
        name = argv[1] if len(argv) > 1 else ''
        if name not in C.DESKTOPS:
            print('Unknown desktop. Choose one of: ' + ', '.join(C.DESKTOPS))
            return 1
        p = os.path.join(ROOT, 'config.py')
        s = re.sub(r'^DESKTOP = "[a-z]*"', 'DESKTOP = "%s"' % name, open(p).read(), flags=re.M)
        open(p, 'w').write(s)
        print('Desktop set to %s. Installing its packages...' % name)
        os.execv(sys.executable, [sys.executable, os.path.abspath(__file__), '--install'])
    if argv[:1] == ['--install']:
        ok = need_pkgs()
        print('\n' + ('Packages for %s are ready.' % D['label'] if ok else 'Install failed: ' + S['detail']))
        return 0 if ok else 1
    print('usage: jobs.py --list | --set NAME | --install')
    return 1

if __name__ == '__main__':
    sys.exit(_main(sys.argv[1:]))
EOF_JOBS

cat > "$APP/desktop.py" << 'EOF_DESKTOP'
# TERMUXAI OS: terminal setup, input, state machine, drawing.
import os, sys, math, time, select, shutil, termios, tty, signal, datetime, subprocess, re
import config as C
import term, mascot, bubble, menu, views, jobs, apps
from term import fgc, RESET, center

ARGS = sys.argv[1:]
DN = subprocess.DEVNULL
CSI_RE = re.compile(r'\x1b\[[0-9;<?]*[A-Za-z~]')
MOUSE_RE = re.compile(r'\x1b\[<(\d+);(\d+);(\d+)([Mm])')
KEYS = '0123456789abcdefghijklmnopqrstuvwxyz'
out = open('/dev/tty', 'w')
fd = os.open('/dev/tty', os.O_RDONLY)
old = termios.tcgetattr(fd)
L = None
ST = dict(state='menu', t=0.0, quit=False, shell=False, back='home', info=[])
rs = [False, 0.0, False]
MODES = {'menu': 'main', 'pick': 'pick', 'home': 'home', 'logs': 'sub', 'status': 'sub', 'done': 'done'}
INSTALLED = os.path.exists(os.path.join(jobs.ROOT, '.installed')) or bool(
    shutil.which('termux-x11') and shutil.which(jobs.SESSION[0]))

def say(k, **kw):
    text = C.MSG.get(k, k)
    bubble.say(text.format(**kw) if kw else text, time.monotonic())

def enter(name):
    ST['state'], ST['t'] = name, time.monotonic()

def greeting():
    h = datetime.datetime.now().hour
    return 'Good morning' if h < 12 else ('Good afternoon' if h < 17 else 'Good evening')

def tap_mode(s=None):
    s = s or ST['state']
    if s == 'err':
        return 'err' if jobs.S['kind'] == 'install' else 'err2'
    if s in apps.PAGES:
        return apps.PAGES[s].bar
    return MODES.get(s)

def restore():
    termios.tcsetattr(fd, termios.TCSADRAIN, old)
    out.write('\033[?1000l\033[?1006l\033[0m\033[?7h\033[?25h\033[2J\033[H')
    out.flush()

def resume():
    tty.setcbreak(fd)
    out.write('\033[?25l\033[?7l\033[?1000h\033[?1006h')
    out.flush()

def restart(*args):
    restore()
    os.execv(sys.executable, [sys.executable, os.path.abspath(__file__)] + list(args))

def choose(name):
    p = os.path.join(jobs.ROOT, 'config.py')
    txt = re.sub(r'^DESKTOP = "[a-z]*"', 'DESKTOP = "%s"' % name, open(p).read(), flags=re.M)
    open(p, 'w').write(txt)
    restart('--install')

def prepare():
    global L
    L = term.measure(fd, C.TOUCH_PX)
    out.write('\033[2J\033[H  Loading mascot...')
    out.flush()
    mascot.setup(L)
    menu.setup(L)
    out.write('\033[2J')
    out.flush()
    return [None] * (1 + L.rb + L.foot)

def go_page(name, keep=False):
    pg = apps.PAGES[name]
    if not keep:
        pg.refresh()
    say(name)
    enter(name)

def act(a):
    """Run an action returned by a page: ('home',), ('say', key[, name]), ('page', name), ('job', steps, back, text)..."""
    if not a:
        return
    n = a[0]
    if n == 'home':
        say('home', greet=greeting()); enter('home')
    elif n == 'say':
        say(a[1], **({'name': a[2]} if len(a) > 2 else {}))
    elif n == 'page':
        go_page(a[1])
    elif n == 'job':
        ST['back'] = a[2]
        say(a[3]); jobs.start_custom(a[1]); enter('boot')
    elif n == 'pick':
        say('welcome'); enter('pick')
    elif n == 'restart':
        restart('--open', a[1])

def handle(ev):
    global INSTALLED
    s = ST['state']
    if s in apps.PAGES:
        pg = apps.PAGES[s]
        if ev.startswith('item:'):
            act(pg.tap(int(ev[5:])))
        elif ev == '0':
            act(('home',))
        else:
            act(pg.key(ev))
    elif s == 'home':
        if ev == '1':
            say('ask'); enter('menu')
        elif ev == '2':
            go_page('files')
        elif ev == '3':
            go_page('pkgs')
        elif ev == '4':
            say('terminal'); ST['shell'] = True
        elif ev == '5':
            go_page('set')
        elif ev == '0':
            say('bye'); enter('bye')
    elif s == 'menu':
        if ev == '1':
            say('x11'); jobs.start('x11'); enter('boot')
        elif ev == '2':
            say('vnc'); jobs.start('vnc'); enter('boot')
        elif ev == '3':
            say('stop'); jobs.start('stop'); enter('boot')
        elif ev == '4':
            jobs.S['status'] = jobs.status(); say('status'); enter('status')
        elif ev == '0':
            act(('home',))
    elif s == 'pick':
        if ev in C.PICK_NAMES:
            choose(C.PICK_NAMES[ev])
        elif ev == '0':
            if INSTALLED:
                act(('home',))
            else:
                ST['quit'] = True
    elif s in ('logs', 'status'):
        if ev == 'b':
            say('ask'); enter('menu')
        elif ev == 's':
            say('stop'); jobs.start('stop'); enter('boot')
        elif ev == '0':
            act(('home',))
    elif s == 'err':
        if ev == 'r':
            say('retry'); jobs.rerun(); enter('boot')
        elif ev == 'c':
            say('welcome'); enter('pick')
        elif ev == 'h':
            act(('home',))
        elif ev == '0':
            ST['quit'] = True
    elif s == 'done':
        if ev == 'g':
            try:
                subprocess.Popen(['termux-open-url', C.X11_APP_URL], stdout=DN, stderr=DN)
            except OSError:
                pass
            say('open_app')
        elif ev == 'k':
            INSTALLED = True
            act(('home',))
        elif ev == '0':
            ST['quit'] = True

def step(now):
    s, S = ST['state'], jobs.S
    if s == 'splash' and now - ST['t'] > 2.2:
        act(('home',))
    elif s == 'boot' and S['wdone']:
        k = S['kind']
        if k == 'stop':
            say('stopped'); enter('back')
        elif k == 'install':
            if S['failed']:
                say('install_fail'); enter('err')
            else:
                say('install_ok'); enter('done')
        elif k == 'task':
            if S['failed']:
                say('task_fail'); enter('err')
            else:
                apps.PAGES[ST['back']].refresh()
                say('task_ok'); enter(ST['back'])
        elif S['failed']:
            S['logpath'] = S['logpath'] or jobs.LOG_X11
            say('fail'); enter('logs')
        else:
            say('ready_' + k); enter('ready')
    elif s == 'ready' and now - ST['t'] > 4.2:
        enter('clearing')
    elif s == 'clearing' and now - ST['t'] > 0.6:
        say('logs_' + S['kind']); enter('logs')
    elif s == 'back' and now - ST['t'] > 2.2:
        say('ask'); enter('menu')
    elif s == 'bye' and now - ST['t'] > 1.6:
        ST['quit'] = True

def flash(k, mode):
    row, ls = menu.flash(L, k, mode)
    out.write(''.join('\033[%d;1H%s' % (row + i, s) for i, s in enumerate(ls)))
    out.flush()
    time.sleep(0.12)

def poll(wait):
    if not select.select([fd], [], [], wait)[0]:
        return None
    try:
        data = os.read(fd, 256).decode(errors='ignore')
    except OSError:
        return None
    s, mode = ST['state'], tap_mode()
    for m in MOUSE_RE.finditer(data):
        b, x, y, t = int(m.group(1)), int(m.group(2)), int(m.group(3)), m.group(4)
        if t == 'M' and (b & 99) == 0:
            if mode:
                k = menu.hit(x, y, mode)
                if k:
                    flash(k, mode)
                    return k
            if s in apps.PAGES:
                i = apps.PAGES[s].hit(x, y)
                if i is not None:
                    return 'item:%d' % i
            if mode or s in apps.PAGES:
                continue
            return 'ANY'
    for ch in CSI_RE.sub('', MOUSE_RE.sub('', data)):
        if ch in KEYS:
            return '0' if ch == 'q' else ch
    return None

def tty_call(cmd, note):
    """Leave the UI, run a command on the real terminal, then come back."""
    restore()
    out.write(note)
    out.flush()
    t = os.open('/dev/tty', os.O_RDWR)
    try:
        subprocess.call(cmd, stdin=t, stdout=t, stderr=t, env=dict(os.environ, TERMUXAI_OS='1'))
    finally:
        os.close(t)
    resume()
    return prepare()

def content(now):
    s, gap = ST['state'], ['\033[K'] * C.GAP_Y
    if s == 'menu':
        return menu.lines(L)
    if s == 'home':
        return menu.lines(L, None, 'home')
    if s == 'pick':
        return menu.lines(L, None, 'pick')
    if s == 'splash':
        return views.splash_lines(L, time.monotonic(), ST['t'], ST['info'])
    if s in ('boot', 'ready'):
        return views.boot_lines(L, now)
    if s in apps.PAGES:
        return apps.PAGES[s].lines(L) + gap + menu.bar(L, None, apps.PAGES[s].bar)
    if s in ('logs', 'status'):
        top = views.log_lines(L, now) if s == 'logs' else views.status_lines(L)
        return top + gap + menu.bar(L)
    if s == 'err':
        return views.err_lines(L) + gap + menu.bar(L, None, tap_mode())
    if s == 'done':
        return views.done_lines(L) + gap + menu.bar(L, None, 'done')
    return ['\033[K'] * L.g

def dim(text):
    t = text[:L.cols - 2]
    return center(L, t, fgc((120, 132, 152)) + t + RESET)

HINT = {'menu': 'Tap a button  \u00b7  or press 1 2 3 4 0', 'boot': 'Please wait...',
        'home': 'Tap an app  \u00b7  or press 1-5  \u00b7  q to exit',
        'pick': 'Tap a desktop  \u00b7  or press x l m o',
        'splash': 'Booting...', 'ready': 'Your desktop is ready',
        'logs': 'Tap a button  \u00b7  or press b / s / q',
        'status': 'Tap a button  \u00b7  or press b / s / q',
        'err': 'Tap a button  \u00b7  or press r / c / h',
        'done': 'Tap a button  \u00b7  or press g / k',
        'files': 'Tap an item  \u00b7  or press u n h',
        'pkgs': 'Tap an app  \u00b7  or press a n h',
        'set': 'Tap a setting  \u00b7  or press n h',
        'sys': 'Press f n h'}

def on_winch(sig, frm):
    rs[0], rs[1], rs[2] = True, time.monotonic(), False
signal.signal(signal.SIGWINCH, on_winch)

try:
    try:
        subprocess.Popen(['termux-wake-lock'], stdout=DN, stderr=DN)
    except Exception:
        pass
    resume()
    prev = prepare()
    if '--install' in ARGS:
        say('installing', name=jobs.D['label']); jobs.start('install'); enter('boot')
    elif '--open' in ARGS:
        name, _, pgno = ARGS[ARGS.index('--open') + 1].partition(':')
        go_page(name)
        apps.PAGES[name].page = int(pgno or 0)
        say('saved')
    elif '--setup' in ARGS or not INSTALLED:
        say('welcome'); enter('pick')
    else:
        ST['info'] = apps.sysinfo(fast=True)
        say('boot'); enter('splash')
    last = tick = time.monotonic()
    frame = 1.0 / C.FPS
    while not ST['quit']:
        now = time.monotonic()
        if jobs.S['need_pass']:
            prev = tty_call(['vncpasswd'], 'Set a VNC password. You will type it in your VNC Viewer app.\n'
                                           '(Answer n to the view-only question.)\n\n')
            jobs.S['need_pass'] = False
            jobs.PASS_EVT.set()
            tick = last = time.monotonic()
            continue
        if ST['shell']:
            ST['shell'] = False
            prev = tty_call(['bash'], 'TERMUXAI shell. Type "exit" to return to TERMUXAI OS.\n\n')
            act(('home',))
            tick = last = time.monotonic()
            continue
        if rs[0]:
            if not rs[2]:
                out.write('\033[2J'); out.flush(); rs[2] = True
            if now - rs[1] > 0.3:
                rs[0] = False
                prev = prepare()
                tick = last = time.monotonic()
                continue
            ev = poll(0.05)
            if ev:
                handle(ev)
            continue
        dt, last = now - last, now
        step(now)
        S = jobs.S
        n = max(1, len(S['steps']))
        tgt = 1.0 if (S['wdone'] and not S['failed']) else min(0.98, (S['done'] + (0.55 if not S['wdone'] else 0.0)) / n)
        S['pd'] += (tgt - S['pd']) * (1.0 - math.exp(-dt * 4.0))
        bub, typing = bubble.lines(L, now)
        cur = mascot.frame(now, typing)
        stamp = datetime.datetime.now().strftime('%H:%M:%S')
        title = center(L, C.TITLE + '   ' + stamp,
                       '\033[1;38;2;120;190;255m' + C.TITLE + RESET + '   \033[38;2;230;190;90m' + stamp + RESET)
        lines = [title] + cur + bub + content(now) + [dim(HINT.get(ST['state'], '')),
                                                       dim('%s  \u00b7  DPI %s' % (C.RES, C.DPI))]
        buf = []
        for i, s in enumerate(lines):
            if i < len(prev) and prev[i] != s:
                buf.append('\033[%d;1H%s' % (i + 1, s))
                prev[i] = s
        if buf:
            out.write('\033[?2026h' + ''.join(buf) + '\033[?2026l')
            out.flush()
        tick += frame
        wait = tick - time.monotonic()
        if wait < 0:
            tick, wait = time.monotonic(), 0.001
        ev = poll(wait)
        if ev:
            handle(ev)
except KeyboardInterrupt:
    pass
finally:
    restore()
if jobs.S['started'] and not jobs.S['failed']:
    print('Desktop is running in the background.')
    print('Type "desktop" to open TERMUXAI OS again.')
EOF_DESKTOP

cat > "$APP/apps.py" << 'EOF_APPS'
# TERMUXAI OS apps: Files, Packages, Settings and System info (list pages) plus helpers.
import os, re, json, shutil, platform, subprocess
import config as C
import jobs, menu
from term import fgc, center, RESET

HOME = os.path.expanduser('~')
ROOT = os.path.dirname(os.path.abspath(__file__))
DN = subprocess.DEVNULL
GRAY, GREEN, RED = (110, 122, 142), (46, 204, 113), (235, 105, 105)
MARK_A, MARK_B = '# >>> termuxai >>>', '# <<< termuxai <<<'
ACCENTS = [('Blue', (56, 139, 253)), ('Green', (34, 170, 104)), ('Purple', (168, 85, 247)),
           ('Orange', (249, 115, 22)), ('Pink', (236, 72, 153))]
CYCLES = {'RES': ['1600x720', '1280x720', '1920x1080', '2400x1080', '720x1600'],
          'DPI': ['120', '140', '160', '180', '200'],
          'MASCOT_SCALE': [0.6, 0.7, 0.8, 0.9],
          'TYPE_CPS': [20, 36, 60],
          'CURSOR': ['block', 'bar', 'under', 'none']}

# ---------------- helpers ----------------
def human(n):
    for u in ('B', 'KB', 'MB', 'GB', 'TB'):
        if n < 1024 or u == 'TB':
            return ('%d %s' % (n, u)) if u == 'B' else ('%.1f %s' % (n, u))
        n /= 1024.0

def prop(k):
    try:
        return subprocess.check_output(['getprop', k], stderr=DN).decode().strip()
    except Exception:
        return ''

def mem():
    try:
        d = dict((l.split(':')[0], int(l.split()[1])) for l in open('/proc/meminfo') if ':' in l)
        return '%s free of %s' % (human(d['MemAvailable'] * 1024), human(d['MemTotal'] * 1024))
    except Exception:
        return 'unknown'

def disk():
    try:
        u = shutil.disk_usage(HOME)
        return '%s free of %s' % (human(u.free), human(u.total))
    except Exception:
        return 'unknown'

def battery():
    try:
        r = subprocess.run(['termux-battery-status'], stdout=subprocess.PIPE, stderr=DN, timeout=3)
        j = json.loads(r.stdout.decode())
        return '%s%% \u00b7 %s' % (j.get('percentage', '?'), str(j.get('status', '')).lower())
    except Exception:
        return 'not available (needs Termux:API)'

def uptime():
    try:
        s = int(float(open('/proc/uptime').read().split()[0]))
        return '%dh %02dm' % (s // 3600, s % 3600 // 60)
    except Exception:
        return 'unknown'

def sysinfo(fast=False):
    desk = jobs.D['label'] + (' (ready)' if shutil.which(jobs.SESSION[0]) else ' (not installed)')
    if fast:
        return [('Kernel', platform.release()), ('Memory', mem()), ('Storage', disk()), ('Desktop', desk)]
    dev = (prop('ro.product.manufacturer') + ' ' + prop('ro.product.model')).strip() or platform.node()
    droid = prop('ro.build.version.release')
    return [('Device', dev),
            ('Android', (droid + ' (API ' + prop('ro.build.version.sdk') + ')') if droid else 'not detected'),
            ('Kernel', platform.release()),
            ('CPU', '%s cores \u00b7 %s' % (os.cpu_count() or '?', platform.machine())),
            ('Memory', mem()), ('Storage', disk()), ('Battery', battery()), ('Uptime', uptime()),
            ('Desktop', desk), (C.OS_NAME, C.OS_VERSION)]

def set_cfg(name, value):
    p = os.path.join(ROOT, 'config.py')
    s = open(p).read()
    s = re.sub(r'^(%s = )(.*?)(\s+#.*)?$' % name, lambda m: m.group(1) + repr(value) + (m.group(3) or ''),
               s, count=1, flags=re.M)
    open(p, 'w').write(s)

def boot_enabled():
    try:
        return MARK_A in open(HOME + '/.bashrc').read()
    except OSError:
        return False

def set_boot(on):
    p = HOME + '/.bashrc'
    try:
        s = open(p).read()
    except OSError:
        s = ''
    s = re.sub(r'\n?%s.*?%s\n?' % (re.escape(MARK_A), re.escape(MARK_B)), '\n', s, flags=re.S)
    if on:
        s = s.rstrip('\n') + '\n' + MARK_A + '\nif [ -z "$TERMUXAI_OS" ] && [ -t 0 ] && [ -t 1 ]; then\n' \
            '  export TERMUXAI_OS=1\n  desktop\nfi\n' + MARK_B + '\n'
    open(p, 'w').write(s)

def open_file(path):
    try:
        subprocess.Popen(['termux-open', path], stdout=DN, stderr=DN)
    except OSError:
        pass

# ---------------- pages ----------------
class Page(object):
    """A titled, paged list of cards. Subclasses fill self.items = [(title, sub, accent, payload)]."""
    bar = 'sub'
    title = ''

    def __init__(self):
        self.items, self.page, self.n, self.zones = [], 0, 1, []

    def head(self):
        return self.title

    def refresh(self):
        pass

    def lines(self, L):
        """Exactly L.sub rows; also records tap zones for the cards."""
        per = max(1, (L.sub - 2) // L.ih)
        self.n = max(1, -(-len(self.items) // per))
        self.page = max(0, min(self.page, self.n - 1))
        head = self.head()[:L.cols - 2]
        out = [center(L, head, fgc(C.BLUE) + '\033[1m' + head + RESET)]
        base = L.rb + 2 + L.bubble_h
        self.zones = []
        for j, (title, sub, acc, payload) in enumerate(self.items[self.page * per:(self.page + 1) * per]):
            r0 = base + len(out)
            out += menu.card(L, title, sub, acc)
            self.zones.append((self.page * per + j, r0, r0 + L.ih - 1, L.lpad + 1, L.lpad + L.gtot))
        if not self.items:
            out.append(center(L, '(nothing here)', fgc(GRAY) + '(nothing here)' + RESET))
        while len(out) < L.sub - 1:
            out.append('\033[K')
        ind = 'page %d / %d' % (self.page + 1, self.n)
        out.append(center(L, ind, fgc((120, 132, 152)) + ind + RESET))
        return out[:L.sub]

    def hit(self, x, y):
        for i, r0, r1, c0, c1 in self.zones:
            if r0 <= y <= r1 and c0 <= x <= c1:
                return i
        return None

    def tap(self, i):
        return None

    def key(self, k):
        if k == 'h':
            return ('home',)
        if k == 'n':
            self.page = (self.page + 1) % self.n
        return None

class FilesPage(Page):
    bar = 'files'

    def __init__(self):
        Page.__init__(self)
        self.cwd = HOME

    def head(self):
        p = ('~' + self.cwd[len(HOME):]) if self.cwd.startswith(HOME) else self.cwd
        return 'Files \u00b7 ' + p[-40:]

    def refresh(self):
        items = []
        try:
            names = os.listdir(self.cwd)
        except OSError as e:
            names = []
            items.append(('Cannot open this folder', str(e)[:60], RED, None))
        names = sorted([n for n in names if not n.startswith('.')],
                       key=lambda n: (not os.path.isdir(os.path.join(self.cwd, n)), n.lower()))
        if self.cwd == HOME and not os.path.exists(HOME + '/storage'):
            items.append(('Allow storage access', 'Opens the Android permission prompt', GREEN, ('storage',)))
        for n in names:
            p = os.path.join(self.cwd, n)
            if os.path.isdir(p):
                items.append((n + '/', 'Folder', C.BLUE, ('dir', p)))
            else:
                try:
                    sz = human(os.path.getsize(p))
                except OSError:
                    sz = ''
                items.append((n, sz + ' \u00b7 tap to open', GRAY, ('file', p)))
        self.items, self.page = items, 0

    def tap(self, i):
        p = self.items[i][3]
        if not p:
            return None
        if p[0] == 'dir':
            self.cwd = p[1]
            self.refresh()
        elif p[0] == 'file':
            open_file(p[1])
            return ('say', 'opening', os.path.basename(p[1]))
        elif p[0] == 'storage':
            try:
                subprocess.Popen(['termux-setup-storage'], stdout=DN, stderr=DN)
            except OSError:
                pass
            return ('say', 'storage')
        return None

    def key(self, k):
        if k == 'u':
            parent = os.path.dirname(self.cwd.rstrip('/')) or '/'
            if parent != self.cwd:
                self.cwd = parent
                self.refresh()
            return None
        return Page.key(self, k)

class PkgsPage(Page):
    bar = 'pkgs'
    title = 'Packages \u00b7 tap to install or remove'
    LIST = [('Firefox', 'firefox'), ('Chromium', 'chromium'), ('LibreOffice', 'libreoffice'), ('GIMP', 'gimp'),
            ('Git', 'git'), ('Node.js', 'nodejs'), ('Vim', 'vim'), ('htop', 'htop')]

    def refresh(self):
        self.items = []
        for title, name in self.LIST:
            on = jobs.installed(name)
            self.items.append((title, 'Installed \u00b7 tap to remove' if on else 'Tap to install',
                               GREEN if on else C.BLUE, (name, title, on)))

    def tap(self, i):
        name, title, on = self.items[i][3]
        if on:
            steps = [('Removing ' + title, lambda: jobs.sh(['pkg', 'uninstall', '-y', name]) == 0)]
        else:
            steps = [('Updating package lists', jobs.update_repos),
                     ('Installing ' + title, lambda: jobs.pkgs([name]))]
        return ('job', steps, 'pkgs', ('Working on %s...' % title))

    def key(self, k):
        if k == 'a':
            return ('job', [('Updating package lists', jobs.update_repos),
                            ('Upgrading packages', jobs.upgrade_all)], 'pkgs', 'Upgrading everything...')
        return Page.key(self, k)

def accent_name():
    for n, c in ACCENTS:
        if tuple(c) == tuple(C.BLUE):
            return n
    return 'Custom'

class SetPage(Page):
    bar = 'set'
    title = 'Settings \u00b7 tap to change'

    def refresh(self):
        b = tuple(C.BLUE)
        self.items = [
            ('Desktop', C.DESKTOPS[C.DESKTOP]['label'] + ' \u00b7 tap to change', b, ('pick',)),
            ('Resolution', C.RES, b, ('cycle', 'RES')),
            ('DPI', C.DPI, b, ('cycle', 'DPI')),
            ('Accent color', accent_name(), b, ('accent',)),
            ('Mascot size', '%d%%' % round(C.MASCOT_SCALE * 100), b, ('cycle', 'MASCOT_SCALE')),
            ('Typing speed', '%d characters per second' % C.TYPE_CPS, b, ('cycle', 'TYPE_CPS')),
            ('Cursor', C.CURSOR, b, ('cycle', 'CURSOR')),
            ('Start on boot', ('On' if boot_enabled() else 'Off') + ' \u00b7 open TERMUXAI OS with Termux', b, ('boot',)),
            ('System info', 'Device, memory, storage, battery', b, ('sys',)),
        ]

    def tap(self, i):
        p = self.items[i][3]
        if p[0] == 'pick':
            return ('pick',)
        if p[0] == 'sys':
            return ('page', 'sys')
        if p[0] == 'boot':
            set_boot(not boot_enabled())
            self.refresh()
            return ('say', 'boot_on' if boot_enabled() else 'boot_off')
        if p[0] == 'accent':
            vals, cur = [tuple(c) for _, c in ACCENTS], tuple(C.BLUE)
            key = 'BLUE'
        else:
            key = p[1]
            vals, cur = CYCLES[key], getattr(C, key)
        nxt = vals[(vals.index(cur) + 1) % len(vals)] if cur in vals else vals[0]
        set_cfg(key, nxt)
        return ('restart', 'set:%d' % self.page)

class SysPage(Page):
    bar = 'sys'
    title = 'System info'

    def refresh(self):
        self.items = [(t, v, C.BLUE, None) for t, v in sysinfo()]
        self.page = 0

    def key(self, k):
        if k == 'f':
            self.refresh()
            return ('say', 'sys')
        if k == 'h':
            return ('page', 'set')
        return Page.key(self, k)

PAGES = {'files': FilesPage(), 'pkgs': PkgsPage(), 'set': SetPage(), 'sys': SysPage()}
EOF_APPS

}

step "Writing TERMUXAI to $APP"
mkdir -p "$APP/logs"
write_files
sed -i "s/^DESKTOP = \"[a-z]*\"/DESKTOP = \"$DESKTOP\"/" "$APP/config.py"
python3 -m py_compile "$APP"/*.py

make_cmd() {
cat > "$PREFIX/bin/desktop" << 'EOF_CMD'
#!/data/data/com.termux/files/usr/bin/bash
D="$HOME/TERMUXAI"
case "$1" in
  --set)  shift; exec python3 "$D/jobs.py" --set "$@" ;;
  --list) exec python3 "$D/jobs.py" --list ;;
  *)      exec python3 "$D/desktop.py" "$@" ;;
esac
EOF_CMD
chmod +x "$PREFIX/bin/desktop"
}

if [ "$FILES_ONLY" = 1 ]; then
  if [ "$UPDATE" = 1 ] && [ -d "$PREFIX/bin" ]; then make_cmd; fi
  echo "Files written to $APP"
  exit 0
fi

step "Creating the 'desktop' command"
make_cmd
sed -i '/alias desktop=/d' "$HOME/.bashrc" 2>/dev/null || true

step "Handing over to the TERMUXAI assistant"
echo "The mascot will guide you from here: choose a desktop, install it, and start it."
sleep 2
exec python3 "$APP/desktop.py" --setup
