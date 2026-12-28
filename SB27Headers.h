// Members taken from iOS 18.2 runtime headers. The SystemStatusUI (STUI*) and
// UIKitCore (_UI*) families expose the same API.
#import <UIKit/UIKit.h>

@protocol SB27SignalView
@property (nonatomic, copy) UIColor *activeColor;
@property (nonatomic, copy) UIColor *inactiveColor;
@property (nonatomic) long long iconSize;
@property (nonatomic) long long numberOfActiveBars;
@property (nonatomic) long long numberOfBars;
@end

@protocol SB27CellularView <SB27SignalView>
+ (double)_heightForNormalBarAtIndex:(long long)index iconSize:(long long)size;
- (double)_heightForBarAtIndex:(long long)index;
@end

@protocol SB27BatteryView
@property (nonatomic, copy) UIColor *bodyColor;
@property (nonatomic, copy) UIColor *fillColor;
@property (nonatomic) double chargePercent;
@property (nonatomic) BOOL showsPercentage;
@property (nonatomic, retain) UILabel *percentageLabel;
- (UIColor *)_batteryFillColor;
- (BOOL)_shouldShowBolt;
@end

@interface STUIStatusBarCellularSignalView : UIView <SB27CellularView>
@end
@interface _UIStatusBarCellularSignalView : UIView <SB27CellularView>
@end
@interface STUIStatusBarWifiSignalView : UIView <SB27SignalView>
@end
@interface _UIStatusBarWifiSignalView : UIView <SB27SignalView>
@end
@interface _UIBatteryView : UIView <SB27BatteryView>
@end
@interface _UIStaticBatteryView : _UIBatteryView
@end
@interface _UIStatusBarBatteryView : UIView <SB27BatteryView>
@end
