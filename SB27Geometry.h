// Pure C icon geometry in points, y pointing down. It has no Apple
// dependencies so tests/preview.c can render the same numbers off-device.
#pragma once
#include <math.h>
#include <stdbool.h>

typedef struct { double x, y, w, h, r; } SB27Rect;

static inline double SB27Snap(double v, double px) { return round(v * px) / px; }

// Proportions are measured from iOS 27 screenshots (3x) and vector artwork.
// iOS 27 draws all three icons at nearly one height, taller than iOS 18, so each
// has a growth factor relative to its stock height.

// ---- Cellular -------------------------------------------------------------
#define SB27_CELL_GROW 1.139
#define SB27_CELL_ASPECT 1.582

static inline double SB27CellHeightRatio(int i, int n) {
    static const double four[4] = {0.376, 0.564, 0.782, 1.0};
    if (n == 4) return four[i];
    return n > 1 ? 0.376 + 0.624 * i / (n - 1) : 1.0;
}

static inline SB27Rect SB27CellBar(int i, int n, double W, double H, double scale,
                                   double ratio, double px) {
    // Whole-pixel bar and pitch keep every gap identical.
    double unit = W / (n + (n - 1) * 0.61);
    double b = fmax(floor(unit * px + 0.3) / px, 1 / px);
    double pitch = n > 1 ? floor((W - b) / (n - 1) * px + 1e-6) / px : 0;
    double left = floor((W - b - pitch * (n - 1)) / 2 * px + 1e-6) / px;
    double h = H * scale * SB27_CELL_GROW;
    double bottom = SB27Snap((H + h) / 2, px);
    SB27Rect r;
    r.w = b;
    r.h = fmax(SB27Snap(h * ratio, px), 1 / px);
    r.x = left + i * pitch;
    r.y = bottom - r.h;
    r.r = fmin(r.w, r.h) / 2;
    return r;
}

// ---- Wi-Fi ----------------------------------------------------------------
#define SB27_WIFI_GROW 1.111
#define SB27_WIFI_ASPECT 1.331

typedef struct {
    double cx;
    double line;         // arc stroke width
    double cy[2];        // arc centres: inner, outer
    double radius[2];
    double half[2];      // half sweep from vertical, radians
    double dotY;         // apex of the wedge-shaped dot
    double dotRadius;
    double dotHalf;
    double dotJoin;      // round-join stroke that softens the dot
} SB27Wifi;

static inline SB27Wifi SB27WifiGeometry(double W, double H, double scale, double px) {
    double h = fmin(H * scale * SB27_WIFI_GROW, W / SB27_WIFI_ASPECT);
    double bottom = (H + h) / 2;
    SB27Wifi g;
    g.cx = W / 2;
    g.line = h * 0.2166;
    g.cy[1] = bottom + h * 0.0143;
    g.radius[1] = h * 0.906;
    g.half[1] = 37.9 * M_PI / 180;
    g.cy[0] = bottom - h * 0.032;
    g.radius[0] = h * 0.522;
    g.half[0] = 37.6 * M_PI / 180;
    g.dotJoin = h * 0.127;
    g.dotY = bottom - g.dotJoin / 2;
    g.dotRadius = h * 0.187;
    g.dotHalf = 43.7 * M_PI / 180;
    return g;
}

// ---- Battery --------------------------------------------------------------
#define SB27_BATT_GROW 1.05
#define SB27_BATT_BODY_ASPECT 1.83
#define SB27_BATT_TOTAL_ASPECT 2.05

// The nub is a half-moon: flat on the left, a circular arc on the right.
typedef struct { SB27Rect body, nub; } SB27Battery;

static inline double SB27NubRadius(SB27Rect nub) {
    return (nub.h * nub.h / 4 + nub.w * nub.w) / (2 * nub.w);
}

static inline SB27Battery SB27BatteryGeometry(double W, double H, double scale, double px) {
    double h = SB27Snap(fmin(H * scale * SB27_BATT_GROW, W / SB27_BATT_TOTAL_ASPECT), px);
    double bw = SB27Snap(h * SB27_BATT_BODY_ASPECT, px);
    double gap = fmax(SB27Snap(h * 0.075, px), 1 / px);
    double nw = fmax(SB27Snap(h * 0.146, px), 1 / px);
    double x = floor((W - bw - gap - nw) / 2 * px + 1e-6) / px;
    double y = SB27Snap((H - h) / 2, px);
    SB27Battery b;
    b.body = (SB27Rect){x, y, bw, h, h * 0.305};
    double nh = h * 0.34;
    b.nub = (SB27Rect){x + bw + gap, y + (h - nh) / 2, nw, nh, 0};
    return b;
}

// Width of the filled part. Any charge above zero stays visible.
static inline double SB27BatteryFillWidth(SB27Rect body, double level, double px) {
    if (!(level > 0)) return 0;
    if (level >= 1) return body.w;
    return fmin(body.w, fmax(SB27Snap(body.w * level, px), SB27Snap(body.h * 0.2, px)));
}

// Bolt outline in a unit box (width 0.62, height 1).
#define SB27_BOLT_W 0.62
static const double SB27Bolt[6][2] = {
    {0.40, 0.00}, {0.00, 0.57}, {0.27, 0.57}, {0.22, 1.00}, {0.62, 0.41}, {0.35, 0.41},
};

// Places optional text (measured at size 1.0) and bolt centred in the body.
typedef struct { double fontSize, textX, boltX, boltH; } SB27Content;

static inline SB27Content SB27ContentLayout(SB27Rect body, double textWidthPerPoint, bool bolt) {
    SB27Content c = {0, 0, 0, 0};
    bool text = textWidthPerPoint > 0;
    double k = 1, size = body.h * 0.87, boltH = bolt ? body.h * (text ? 0.64 : 0.76) : 0;
    double gap = (text && bolt) ? body.h * 0.05 : 0;
    double total = (text ? textWidthPerPoint * size : 0) + gap + boltH * SB27_BOLT_W;
    double room = body.w - body.h * 0.30;
    if (total > room) k = room / total;
    c.fontSize = text ? size * k : 0;
    c.boltH = boltH * k;
    c.textX = body.x + (body.w - total * k) / 2;
    c.boltX = c.textX + (text ? textWidthPerPoint * c.fontSize : 0) + gap * k;
    return c;
}
