#import <Foundation/Foundation.h>

#define SB27_DOMAIN "com.statusbar27.prefs"
#define SB27_CHANGED "com.statusbar27.prefs/changed"

typedef struct {
    BOOL enabled;
    BOOL legibility;
    double scale; // 0.85 ... 1.15
} SB27Settings;

extern SB27Settings gSB27;
void SB27LoadSettings(void);
