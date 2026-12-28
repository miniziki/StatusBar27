// Renders the shipped geometry to HTML: cc tests/preview.c -lm -o p && ./p > preview.html
#include "../SB27Geometry.h"
#include <stdio.h>
#include <string.h>
#define PX 3.0
#define SB27_DIGIT 0.62 // SF Rounded digit advance per point
static void rect(SB27Rect r, const char *c, double a) {
    printf("<rect x='%.4f' y='%.4f' width='%.4f' height='%.4f' rx='%.4f' fill='%s' fill-opacity='%.2f'/>", r.x, r.y, r.w, r.h, fmin(r.r, fmin(r.w, r.h) / 2), c, a);
}
static int id;
static void row(const char *bg, const char *fg, int bars, double level, const char *fill, const char *text, bool bolt, double s) {
    double H = 12, BH = 13;
    printf("<svg viewBox='-3 -3 92 19' style='background:%s'>", bg);
    double W = ceil(H * SB27_CELL_GROW * SB27_CELL_ASPECT * s * PX - 0.01) / PX;
    for (int i = 0; i < 4; i++) rect(SB27CellBar(i, 4, W, H, s, SB27CellHeightRatio(i, 4), PX), fg, i < bars ? 1 : .28);
    double WW = ceil(H * SB27_WIFI_GROW * SB27_WIFI_ASPECT * s * PX - 0.01) / PX;
    SB27Wifi g = SB27WifiGeometry(WW, H, s, PX);
    printf("<g transform='translate(%.4f 0)'>", W + 6.3);
    for (int i = 0; i < 3; i++) {
        double r = i ? g.radius[i - 1] : g.dotRadius, h = i ? g.half[i - 1] : g.dotHalf;
        double x0 = g.cx - r * sin(h), x1 = g.cx + r * sin(h), cy = i ? g.cy[i - 1] : g.dotY, y = cy - r * cos(h);
        printf("<path d='%s%.4f %.4f A%.4f %.4f 0 0 1 %.4f %.4f%s' fill='%s' stroke='%s' stroke-width='%.4f' stroke-linecap='round' stroke-linejoin='round'/>",
               i ? "M" : "M", x0, y, r, r, x1, y, "", i ? "none" : fg, fg, i ? g.line : g.dotJoin);
        if (!i) printf("<path d='M%.4f %.4fL%.4f %.4fL%.4f %.4fZ' fill='%s' stroke='%s' stroke-width='%.4f' stroke-linejoin='round'/>", g.cx, g.dotY, x0, y, x1, y, fg, fg, g.dotJoin);
    }
    printf("</g><g transform='translate(%.4f -0.5)'>", W + 6.3 + WW + 6.3);
    double BW = ceil(13 * SB27_BATT_GROW * SB27_BATT_TOTAL_ASPECT * s * PX - .01) / PX;
    SB27Battery b = SB27BatteryGeometry(BW, BH, s, PX);
    double ta = !strcmp(fg, "#fff") ? .5 : (bolt || (text && level < .8)) ? .42 : .3;
    if (level < 1) rect(b.body, fg, ta);
    printf("<clipPath id='c%d'>", ++id); rect(b.body, "#000", 1); printf("</clipPath><g clip-path='url(#c%d)'>", id);
    SB27Rect f = b.body; f.w = SB27BatteryFillWidth(b.body, level, PX); f.r = 0; rect(f, fill, 1); printf("</g>");
    double R = SB27NubRadius(b.nub);
    printf("<path d='M%.4f %.4fA%.4f %.4f 0 0 1 %.4f %.4fZ' fill='%s' fill-opacity='%.2f'/>", b.nub.x, b.nub.y, R, R, b.nub.x, b.nub.y + b.nub.h, level < 1 ? fg : fill, level < 1 ? ta : 1);
    const char *ink = (!strcmp(fill, "#000") || !strcmp(fill, "#ff3b30") || !strcmp(fill, "#34c759")) ? "#fff" : "#000";
    SB27Content c = SB27ContentLayout(b.body, text ? SB27_DIGIT * strlen(text) : 0, bolt);
    double mid = b.body.y + b.body.h / 2;
    if (text) printf("<text text-anchor='middle' x='%.3f' y='%.3f' font-family='SF Pro Rounded,PreviewRounded' font-weight='600' font-size='%.3f' fill='%s'>%s</text>", c.textX + SB27_DIGIT * strlen(text) * c.fontSize / 2, mid + c.fontSize * .355, c.fontSize, ink, text);
    if (bolt) { printf("<path fill='%s' d='", ink); for (int i = 0; i < 6; i++) printf("%c%.3f %.3f", i ? 'L' : 'M', c.boltX + SB27Bolt[i][0] * c.boltH, mid + (SB27Bolt[i][1] - .5) * c.boltH); printf("Z'/>"); }
    printf("</g></svg>");
}
int main(void) {
    int bad = 0;
    for (int k = 85; k <= 115; k++) { // drawing stays inside the width it asks for; edges sit on pixels
        double s = k / 100.0, H = 12, W = ceil(H * SB27_CELL_GROW * SB27_CELL_ASPECT * s * PX - .01) / PX;
        for (int i = 0; i < 4; i++) { SB27Rect r = SB27CellBar(i, 4, W, H, s, SB27CellHeightRatio(i, 4), PX);
            if (r.x < -1 / PX - 1e-6 || r.x + r.w > W + 1 / PX + 1e-6 || fabs(r.x * PX - round(r.x * PX)) > 1e-6 || fabs(r.w * PX - round(r.w * PX)) > 1e-6 || fabs(r.y * PX - round(r.y * PX)) > 1e-6) { bad++; fprintf(stderr, "bar %d scale %.2f\n", i, s); } }
        double BW = ceil(13 * SB27_BATT_GROW * SB27_BATT_TOTAL_ASPECT * s * PX - .01) / PX; SB27Battery b = SB27BatteryGeometry(BW, 13, s, PX);
        if (b.body.x < -1 / PX - 1e-6 || b.nub.x + b.nub.w > BW + 1 / PX + 1e-6) { bad++; fprintf(stderr, "battery scale %.2f\n", s); }
        for (int n = 1; n <= 3; n++) for (int bolt = 0; bolt < 2; bolt++) { SB27Content c = SB27ContentLayout(b.body, .66 * n, bolt);
            double end = bolt ? c.boltX + c.boltH * SB27_BOLT_W : c.textX + .66 * n * c.fontSize;
            if (c.textX < b.body.x || end > b.body.x + b.body.w) { bad++; fprintf(stderr, "content scale %.2f\n", s); } }
        SB27Wifi g = SB27WifiGeometry(ceil(H * SB27_WIFI_GROW * SB27_WIFI_ASPECT * s * PX - .01) / PX, H, s, PX);
        double reach = g.radius[1] * sin(g.half[1]) + g.line / 2; if (reach > g.cx + .34) { bad++; fprintf(stderr, "wifi scale %.2f\n", s); }
    }
    fprintf(stderr, "geometry problems: %d\n", bad);
    printf("<!doctype html><style>body{margin:12px;display:grid;grid-template-columns:repeat(3,1fr);gap:10px;background:#888}svg{width:100%%;border-radius:8px}</style>");
    row("#f0eff5", "#000", 4, 1, "#000", 0, 0, 1);      row("#f0eff5", "#000", 2, .55, "#000", 0, 0, 1);    row("#f0eff5", "#000", 3, .72, "#000", "72", 0, 1);
    row("#111", "#fff", 4, 1, "#fff", 0, 0, 1);          row("#111", "#fff", 1, .55, "#fff", 0, 0, 1);       row("#111", "#fff", 3, .72, "#fff", "72", 0, 1);
    row("#f0eff5", "#000", 4, .6, "#34c759", 0, 1, 1);   row("#111", "#fff", 4, .6, "#34c759", "60", 1, 1);  row("#111", "#fff", 4, 1, "#34c759", "100", 1, 1);
    row("#f0eff5", "#000", 4, .4, "#ffcc00", "40", 0, 1); row("#111", "#fff", 4, .4, "#ffcc00", 0, 0, 1);     row("#f0eff5", "#000", 4, .08, "#ff3b30", "8", 0, 1);
    row("#111", "#fff", 4, .8, "#fff", "80", 0, .85);     row("#111", "#fff", 4, .8, "#fff", "80", 0, 1.15);  row("#f0eff5", "#000", 0, .03, "#ff3b30", 0, 0, 1);
    return bad != 0;
}
