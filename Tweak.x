// StatusBar27: iOS 27 style status icons for iOS 18.
//
// iOS 18 ships two copies of the status bar. SpringBoard draws the visible one
// with SystemStatusUI (STUI*), while UIKitCore keeps the older _UI* classes for
// bars that a process draws itself. Both are hooked. STUI battery views inherit
// from _UIBatteryView and _UIStaticBatteryView, so those hooks cover them too.
#import "SB27Headers.h"
#import "SB27Renderer.h"
#import "SB27Settings.h"
#import <notify.h>

%group SystemStatusUI

%hook STUIStatusBarCellularSignalView
- (void)_updateBars {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_updateActiveBars {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_colorsDidChange {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_iconSizeDidChange {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_updateCycleAnimationNow {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)layoutSubviews {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_updateFromMode:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (CGSize)intrinsicContentSize {
    return SB27IntrinsicSize(self, SB27KindCellular, %orig);
}
%end

%hook STUIStatusBarWifiSignalView
- (void)_updateBars {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_updateActiveBars {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_colorsDidChange {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_iconSizeDidChange {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_updateCycleAnimationNow {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)layoutSubviews {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_updateFromMode:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (CGSize)intrinsicContentSize {
    return SB27IntrinsicSize(self, SB27KindWifi, %orig);
}
%end

%end

%group UIKitCore

%hook _UIStatusBarCellularSignalView
- (void)_updateBars {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_updateActiveBars {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_colorsDidChange {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_iconSizeDidChange {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_updateCycleAnimationNow {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)layoutSubviews {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (void)_updateFromMode:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindCellular);
}
- (CGSize)intrinsicContentSize {
    return SB27IntrinsicSize(self, SB27KindCellular, %orig);
}
%end

%hook _UIStatusBarWifiSignalView
- (void)_updateBars {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_updateActiveBars {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_colorsDidChange {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_iconSizeDidChange {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_updateCycleAnimationNow {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)layoutSubviews {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (void)_updateFromMode:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindWifi);
}
- (CGSize)intrinsicContentSize {
    return SB27IntrinsicSize(self, SB27KindWifi, %orig);
}
%end

%hook _UIBatteryView
- (void)layoutSubviews {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setChargePercent:(double)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setChargingState:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setSaverModeActive:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setLowBatteryMode:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setShowsPercentage:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setShowsInlineChargingIndicator:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setBodyColor:(UIColor *)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setFillColor:(UIColor *)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setIconSize:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)_didFinishAnimatingBoltToVisible:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)_updateForObservedTraitChange {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (CGSize)intrinsicContentSize {
    return SB27IntrinsicSize(self, SB27KindBattery, %orig);
}
%end

// Only the methods this subclass overrides.
%hook _UIStaticBatteryView
- (void)setShowsPercentage:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setLowBatteryMode:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)_didFinishAnimatingBoltToVisible:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
%end

%hook _UIStatusBarBatteryView
- (void)layoutSubviews {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setChargePercent:(double)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setChargingState:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setSaverModeActive:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setLowBatteryMode:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setShowsPercentage:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setShowsInlineChargingIndicator:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setBodyColor:(UIColor *)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setFillColor:(UIColor *)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)setIconSize:(long long)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)_didFinishAnimatingBoltToVisible:(BOOL)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (void)traitCollectionDidChange:(UITraitCollection *)value {
    SB27Begin(self);
    %orig;
    SB27End(self, SB27KindBattery);
}
- (CGSize)intrinsicContentSize {
    return SB27IntrinsicSize(self, SB27KindBattery, %orig);
}
%end

%end

static void SB27InitSystemStatusUI(void) {
    static BOOL done;
    if (done || !objc_getClass("STUIStatusBarCellularSignalView")) return;
    done = YES;
    %init(SystemStatusUI);
}

%ctor {
    @autoreleasepool {
        SB27LoadSettings();
        %init(UIKitCore);
        SB27InitSystemStatusUI();
        // Retry once in case the framework is loaded during launch.
        dispatch_async(dispatch_get_main_queue(), ^{ SB27InitSystemStatusUI(); });

        int token;
        notify_register_dispatch(SB27_CHANGED, &token, dispatch_get_main_queue(), ^(int unused) {
            SB27LoadSettings();
            SB27RefreshAll();
        });
    }
}
