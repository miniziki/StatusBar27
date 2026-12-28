#import "SB27Renderer.h"
#import "SB27Geometry.h"
#import "SB27Headers.h"
#import "SB27Settings.h"
#import <CoreText/CoreText.h>
#import <objc/runtime.h>

@interface SB27State : NSObject
@property (nonatomic) SB27Kind kind;
@property (nonatomic) NSInteger depth;
@property (nonatomic, strong) CALayer *host;
@property (nonatomic, strong) NSMutableArray<CAShapeLayer *> *shapes;
@property (nonatomic, strong) CAShapeLayer *fillMask;
@end
@implementation SB27State
@end

static const void *kStateKey = &kStateKey;
static const void *kHiddenKey = &kHiddenKey;

static NSHashTable<UIView *> *SB27Views(void) {
    static NSHashTable *views;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ views = [NSHashTable weakObjectsHashTable]; });
    return views;
}

static SB27State *SB27StateFor(UIView *view) {
    SB27State *state = objc_getAssociatedObject(view, kStateKey);
    if (!state) {
        state = [SB27State new];
        state.shapes = [NSMutableArray array];
        objc_setAssociatedObject(view, kStateKey, state, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [SB27Views() addObject:view];
    }
    return state;
}

#pragma mark - Helpers

static double SB27PixelScale(UIView *view) {
    double scale = view.traitCollection.displayScale;
    return scale > 0 ? scale : UIScreen.mainScreen.scale;
}

static UIColor *SB27Resolve(UIView *view, UIColor *color) {
    return [(color ?: UIColor.labelColor) resolvedColorWithTraitCollection:view.traitCollection];
}

static BOOL SB27IsLight(UIColor *color) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![color getRed:&r green:&g blue:&b alpha:&a]) return NO;
    return 0.299 * r + 0.587 * g + 0.114 * b > 0.65; // system green counts as dark: iOS 27 puts white on it
}

static CGPathRef SB27CreateRoundedRect(SB27Rect r) CF_RETURNS_RETAINED {
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(r.x, r.y, r.w, r.h)
                                                    cornerRadius:r.r];
    return CGPathRetain(path.CGPath);
}

static CGPathRef SB27CreateNub(SB27Rect r) CF_RETURNS_RETAINED {
    double radius = SB27NubRadius(r), half = asin(fmin(1, r.h / 2 / radius));
    CGMutablePathRef path = CGPathCreateMutable();
    CGPathAddArc(path, NULL, r.x + r.w - radius, r.y + r.h / 2, radius, -half, half, false);
    CGPathCloseSubpath(path);
    return path;
}

static void SB27SetPath(CAShapeLayer *layer, CGPathRef path CF_CONSUMED) {
    layer.path = path;
    CGPathRelease(path);
}

// Path changes are immediate; colours follow the system's own fade.
static void SB27SetFill(CAShapeLayer *layer, UIColor *color) {
    if (!CGColorEqualToColor(layer.fillColor, color.CGColor)) layer.fillColor = color.CGColor;
}

static void SB27SetStroke(CAShapeLayer *layer, UIColor *color) {
    if (!CGColorEqualToColor(layer.strokeColor, color.CGColor)) layer.strokeColor = color.CGColor;
}

static void SB27PrepareShapes(SB27State *state, NSUInteger count, double px) {
    while (state.shapes.count > count) {
        [state.shapes.lastObject removeFromSuperlayer];
        [state.shapes removeLastObject];
    }
    while (state.shapes.count < count) {
        CAShapeLayer *layer = [CAShapeLayer layer];
        layer.actions = @{@"path": NSNull.null, @"position": NSNull.null, @"bounds": NSNull.null,
                          @"hidden": NSNull.null, @"lineWidth": NSNull.null};
        layer.fillColor = UIColor.clearColor.CGColor;
        [state.host addSublayer:layer];
        [state.shapes addObject:layer];
    }
    for (CAShapeLayer *layer in state.shapes) {
        layer.contentsScale = px;
        layer.frame = state.host.bounds;
    }
}

static void SB27HideStock(UIView *view, CALayer *host) {
    for (CALayer *layer in view.layer.sublayers) {
        if (layer == host || layer.hidden) continue;
        layer.hidden = YES;
        objc_setAssociatedObject(layer, kHiddenKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

static void SB27RestoreStock(UIView *view) {
    for (CALayer *layer in view.layer.sublayers) {
        if (!objc_getAssociatedObject(layer, kHiddenKey)) continue;
        layer.hidden = NO;
        objc_setAssociatedObject(layer, kHiddenKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

#pragma mark - Signal icons

static UIColor *SB27InactiveColor(UIView<SB27SignalView> *view, UIColor *active) {
    UIColor *inactive = SB27Resolve(view, view.inactiveColor ?: [active colorWithAlphaComponent:0.3]);
    CGFloat alpha = CGColorGetAlpha(inactive.CGColor);
    // The bolder shapes need slightly stronger empty segments to stay readable.
    if (gSB27.legibility && alpha > 0 && alpha < 0.28) return [inactive colorWithAlphaComponent:0.28];
    return inactive;
}

// The stock view collapses bars to dots when searching or without service. Those
// states keep the system drawing, including its animation.
static BOOL SB27CellularIsNormal(UIView<SB27CellularView> *view) {
    long long last = view.numberOfBars - 1;
    if (last < 0) return NO;
    double normal = [(id)view.class _heightForNormalBarAtIndex:last iconSize:view.iconSize];
    return normal <= 0 || [view _heightForBarAtIndex:last] > normal * 0.6;
}

// Dual SIM uses a flat variant whose bars all have the same height.
static BOOL SB27CellularIsFlat(UIView<SB27CellularView> *view) {
    long long last = view.numberOfBars - 1;
    if (last < 1) return NO;
    double first = [(id)view.class _heightForNormalBarAtIndex:0 iconSize:view.iconSize];
    double end = [(id)view.class _heightForNormalBarAtIndex:last iconSize:view.iconSize];
    return end > 0 && first / end > 0.9;
}

static void SB27DrawCellular(UIView<SB27CellularView> *view, SB27State *state, double px) {
    CGSize size = view.bounds.size;
    int count = (int)view.numberOfBars;
    BOOL flat = SB27CellularIsFlat(view);
    UIColor *active = SB27Resolve(view, view.activeColor);
    UIColor *inactive = SB27InactiveColor(view, active);

    SB27PrepareShapes(state, count, px);
    for (int i = 0; i < count; i++) {
        double ratio = flat ? 1.0 : SB27CellHeightRatio(i, count);
        SB27Rect bar = SB27CellBar(i, count, size.width, size.height, gSB27.scale, ratio, px);
        SB27SetPath(state.shapes[i], SB27CreateRoundedRect(bar));
        SB27SetFill(state.shapes[i], i < view.numberOfActiveBars ? active : inactive);
    }
}

static void SB27DrawWifi(UIView<SB27SignalView> *view, SB27State *state, double px) {
    CGSize size = view.bounds.size;
    SB27Wifi g = SB27WifiGeometry(size.width, size.height, gSB27.scale, px);
    UIColor *active = SB27Resolve(view, view.activeColor);
    UIColor *inactive = SB27InactiveColor(view, active);

    SB27PrepareShapes(state, 3, px);
    for (int i = 0; i < 3; i++) {
        CAShapeLayer *layer = state.shapes[i];
        UIColor *color = i < view.numberOfActiveBars ? active : inactive;
        UIBezierPath *path = [UIBezierPath bezierPath];
        double half = i == 0 ? g.dotHalf : g.half[i - 1];
        double radius = i == 0 ? g.dotRadius : g.radius[i - 1];
        CGPoint centre = CGPointMake(g.cx, i == 0 ? g.dotY : g.cy[i - 1]);
        if (i == 0) [path moveToPoint:centre];
        [path addArcWithCenter:centre radius:radius startAngle:-M_PI_2 - half
                      endAngle:-M_PI_2 + half clockwise:YES];
        if (i == 0) {
            // Stroke and fill overlap, so the dot is outlined into one shape to
            // keep a translucent colour even.
            [path closePath];
            CGPathRef edge = CGPathCreateCopyByStrokingPath(path.CGPath, NULL, g.dotJoin,
                                                            kCGLineCapRound, kCGLineJoinRound, 10);
            CGPathRef solid = CGPathCreateCopyByUnioningPath(path.CGPath, edge, false);
            CGPathRelease(edge);
            SB27SetPath(layer, solid);
            layer.lineWidth = 0;
            SB27SetFill(layer, color);
        } else {
            layer.path = path.CGPath;
            layer.lineWidth = g.line;
            layer.lineCap = kCALineCapRound;
            SB27SetFill(layer, UIColor.clearColor);
            SB27SetStroke(layer, color);
        }
    }
}

#pragma mark - Battery

static NSString *SB27PercentText(UIView<SB27BatteryView> *view, double level) {
    NSString *text = [view.percentageLabel.text stringByReplacingOccurrencesOfString:@"%" withString:@""];
    text = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    return text.length ? text : [NSString stringWithFormat:@"%.0f", level * 100];
}

static UIFont *SB27Font(double size) {
    UIFontDescriptor *base = [UIFont systemFontOfSize:size weight:UIFontWeightSemibold].fontDescriptor;
    UIFontDescriptor *rounded = [base fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded];
    return [UIFont fontWithDescriptor:rounded ?: base size:size];
}

static CTLineRef SB27CreateLine(NSString *text, double size) CF_RETURNS_RETAINED {
    NSAttributedString *string = [[NSAttributedString alloc] initWithString:text
                                                                 attributes:@{NSFontAttributeName: SB27Font(size)}];
    return CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)string);
}

static void SB27AppendText(CGMutablePathRef path, NSString *text, double size, double x, double midY) {
    CTLineRef line = SB27CreateLine(text, size);
    double baseline = midY + SB27Font(size).capHeight / 2;
    for (id item in (__bridge NSArray *)CTLineGetGlyphRuns(line)) {
        CTRunRef run = (__bridge CTRunRef)item;
        CTFontRef font = CFDictionaryGetValue(CTRunGetAttributes(run), kCTFontAttributeName);
        for (CFIndex i = 0; i < CTRunGetGlyphCount(run); i++) {
            CGGlyph glyph;
            CGPoint position;
            CTRunGetGlyphs(run, CFRangeMake(i, 1), &glyph);
            CTRunGetPositions(run, CFRangeMake(i, 1), &position);
            CGAffineTransform t = CGAffineTransformMake(1, 0, 0, -1, x + position.x, baseline - position.y);
            CGPathRef outline = CTFontCreatePathForGlyph(font, glyph, &t);
            if (outline) {
                CGPathAddPath(path, NULL, outline);
                CGPathRelease(outline);
            }
        }
    }
    CFRelease(line);
}

static void SB27AppendBolt(CGMutablePathRef path, double x, double midY, double height) {
    for (int i = 0; i < 6; i++) {
        double px = x + SB27Bolt[i][0] * height;
        double py = midY + (SB27Bolt[i][1] - 0.5) * height;
        if (i == 0) CGPathMoveToPoint(path, NULL, px, py);
        else CGPathAddLineToPoint(path, NULL, px, py);
    }
    CGPathCloseSubpath(path);
}

static void SB27DrawBattery(UIView<SB27BatteryView> *view, SB27State *state, double px) {
    CGSize size = view.bounds.size;
    double level = view.chargePercent;
    if (level > 1.0) level /= 100.0;
    level = fmin(1.0, fmax(0.0, level));

    BOOL bolt = [view _shouldShowBolt];
    NSString *text = view.showsPercentage ? SB27PercentText(view, level) : nil;
    BOOL hasContent = bolt || text;

    UIColor *neutral = [SB27Resolve(view, view.bodyColor ?: view.fillColor) colorWithAlphaComponent:1];
    UIColor *fill = SB27Resolve(view, [view _batteryFillColor] ?: view.fillColor);
    // iOS 27 uses 0.5 on dark backgrounds and 0.3 on light ones. Where white
    // digits or the bolt overlap a light-background track, it is darkened.
    BOOL overlaps = bolt || (text && level < 0.8);
    double trackAlpha = SB27IsLight(neutral) ? 0.5 : (overlaps && gSB27.legibility ? 0.42 : 0.3);
    UIColor *track = [neutral colorWithAlphaComponent:trackAlpha];
    UIColor *ink = SB27IsLight(fill) ? UIColor.blackColor : UIColor.whiteColor;

    SB27Battery g = SB27BatteryGeometry(size.width, size.height, gSB27.scale, px);
    SB27PrepareShapes(state, 4, px); // track, fill, nub, content

    // The track only covers the empty part so it never darkens the fill's edge.
    double filled = SB27BatteryFillWidth(g.body, level, px);
    CGPathRef body = SB27CreateRoundedRect(g.body);
    if (!state.fillMask) {
        state.fillMask = [CAShapeLayer layer];
        state.fillMask.actions = @{@"path": NSNull.null};
        state.shapes[1].mask = state.fillMask;
    }
    state.fillMask.contentsScale = px;
    state.fillMask.frame = state.host.bounds;
    state.fillMask.path = body;
    SB27SetPath(state.shapes[0], body);
    SB27SetFill(state.shapes[0], level >= 1 ? UIColor.clearColor : track);

    CGPathRef fillRect = CGPathCreateWithRect(CGRectMake(g.body.x, g.body.y, filled, g.body.h), NULL);
    SB27SetPath(state.shapes[1], fillRect);
    SB27SetFill(state.shapes[1], fill);

    SB27SetPath(state.shapes[2], SB27CreateNub(g.nub));
    SB27SetFill(state.shapes[2], level >= 1 ? fill : track);

    CGMutablePathRef content = CGPathCreateMutable();
    if (hasContent) {
        double unit = 0;
        if (text) {
            // Measured near the final size because SF's tracking depends on size.
            double probe = g.body.h * 0.87;
            CTLineRef line = SB27CreateLine(text, probe);
            unit = CTLineGetTypographicBounds(line, NULL, NULL, NULL) / probe;
            CFRelease(line);
        }
        SB27Content c = SB27ContentLayout(g.body, unit, bolt);
        double midY = g.body.y + g.body.h / 2;
        if (text) SB27AppendText(content, text, c.fontSize, c.textX, midY);
        if (bolt) SB27AppendBolt(content, c.boltX, midY, c.boltH);
    }
    SB27SetPath(state.shapes[3], content);
    SB27SetFill(state.shapes[3], ink);
}

#pragma mark - Redraw

static void SB27ApplyHalo(CALayer *host, UIColor *color) {
    BOOL light = SB27IsLight(color);
    host.shadowColor = (light ? UIColor.blackColor : UIColor.whiteColor).CGColor;
    host.shadowOffset = CGSizeZero;
    host.shadowRadius = 0.8;
    host.shadowOpacity = gSB27.legibility ? (light ? 0.22 : 0.16) : 0;
}

static void SB27Redraw(UIView *view, SB27State *state) {
    BOOL draw = gSB27.enabled && !CGRectIsEmpty(view.bounds);
    if (draw && state.kind == SB27KindCellular) draw = SB27CellularIsNormal((id)view);
    if (!draw) {
        [state.host removeFromSuperlayer];
        SB27RestoreStock(view);
        return;
    }

    BOOL fresh = state.host == nil;
    [CATransaction begin];
    [CATransaction setDisableActions:fresh || !UIView.areAnimationsEnabled];
    double px = SB27PixelScale(view);
    if (fresh) {
        state.host = [CALayer layer];
        state.host.actions = @{@"position": NSNull.null, @"bounds": NSNull.null, @"onOrderIn": NSNull.null,
                               @"onOrderOut": NSNull.null};
    }
    state.host.contentsScale = px;
    state.host.frame = view.bounds;

    UIColor *tint = nil;
    switch (state.kind) {
        case SB27KindCellular:
            SB27DrawCellular((id)view, state, px);
            tint = ((id<SB27SignalView>)view).activeColor;
            break;
        case SB27KindWifi:
            SB27DrawWifi((id)view, state, px);
            tint = ((id<SB27SignalView>)view).activeColor;
            break;
        case SB27KindBattery:
            SB27DrawBattery((id)view, state, px);
            tint = ((id<SB27BatteryView>)view).bodyColor;
            break;
    }
    SB27ApplyHalo(state.host, SB27Resolve(view, tint));
    [CATransaction commit];

    // Swapping stock and custom layers must never fade.
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    if (state.host.superlayer != view.layer) [view.layer addSublayer:state.host];
    SB27HideStock(view, state.host);
    [CATransaction commit];
}

void SB27Begin(UIView *view) {
    SB27State *state = SB27StateFor(view);
    if (state.depth++ == 0 && state.kind != SB27KindBattery && state.host.superlayer) {
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        [state.host removeFromSuperlayer];
        [CATransaction commit];
    }
}

void SB27End(UIView *view, SB27Kind kind) {
    SB27State *state = SB27StateFor(view);
    state.kind = kind;
    if (--state.depth == 0) SB27Redraw(view, state);
}

CGSize SB27IntrinsicSize(UIView *view, SB27Kind kind, CGSize stock) {
    if (!gSB27.enabled || stock.width <= 0 || stock.height <= 0) return stock;
    // Height stays stock so the system's baseline alignment is untouched; scaled
    // icons grow evenly around the same centre line.
    double px = SB27PixelScale(view), width = stock.width;
    if (kind == SB27KindCellular && !SB27CellularIsFlat((id)view)) width = stock.height * SB27_CELL_GROW * SB27_CELL_ASPECT;
    if (kind == SB27KindWifi) width = stock.height * SB27_WIFI_GROW * SB27_WIFI_ASPECT;
    if (kind == SB27KindBattery) width = stock.height * SB27_BATT_GROW * SB27_BATT_TOTAL_ASPECT;
    return CGSizeMake(ceil(width * gSB27.scale * px - 0.01) / px, stock.height);
}

void SB27RefreshAll(void) {
    for (UIView *view in SB27Views().allObjects) {
        SB27State *state = SB27StateFor(view);
        [view invalidateIntrinsicContentSize];
        [view.superview setNeedsLayout];
        if (state.depth == 0) SB27Redraw(view, state);
    }
}
