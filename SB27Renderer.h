#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, SB27Kind) { SB27KindCellular, SB27KindWifi, SB27KindBattery };

// Wrap every stock method that edits the view's layers in Begin/End. The stock
// signal views may address sublayers by index, so our layer is taken out while
// their code runs. Calls nest; End redraws once the outermost call finishes.
void SB27Begin(UIView *view);
void SB27End(UIView *view, SB27Kind kind);

CGSize SB27IntrinsicSize(UIView *view, SB27Kind kind, CGSize stock);

// Redraws or restores every live icon after a settings change.
void SB27RefreshAll(void);
