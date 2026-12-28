#import "SB27Settings.h"

SB27Settings gSB27 = {YES, YES, 1.0};

static NSDictionary *SB27ReadPreferences(void) {
    CFStringRef domain = CFSTR(SB27_DOMAIN);
    CFPreferencesAppSynchronize(domain);
    NSDictionary *prefs = CFBridgingRelease(CFPreferencesCopyMultiple(
        NULL, domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
    if (prefs.count) return prefs;

    // Sandboxed apps cannot query another domain through cfprefsd.
    for (NSString *dir in @[@"/var/jb/var/mobile/Library/Preferences", @"/var/mobile/Library/Preferences"]) {
        NSString *path = [dir stringByAppendingPathComponent:@SB27_DOMAIN ".plist"];
        prefs = [NSDictionary dictionaryWithContentsOfFile:path];
        if (prefs.count) return prefs;
    }
    return nil;
}

static NSNumber *SB27Number(NSDictionary *prefs, NSString *key) {
    id value = prefs[key];
    return [value isKindOfClass:NSNumber.class] ? value : nil;
}

void SB27LoadSettings(void) {
    NSDictionary *prefs = SB27ReadPreferences();
    NSNumber *enabled = SB27Number(prefs, @"enabled");
    NSNumber *legibility = SB27Number(prefs, @"legibility");
    NSNumber *scale = SB27Number(prefs, @"scale");
    gSB27.enabled = enabled ? enabled.boolValue : YES;
    gSB27.legibility = legibility ? legibility.boolValue : YES;
    gSB27.scale = scale ? fmin(1.15, fmax(0.85, scale.doubleValue)) : 1.0;
}
