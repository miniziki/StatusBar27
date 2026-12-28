#import "SB27RootListController.h"
#import <Preferences/PSSpecifier.h>
#import <spawn.h>

extern char **environ;

@implementation SB27RootListController

- (NSArray *)specifiers {
    if (!_specifiers) _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    return _specifiers;
}

- (void)respring {
    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:@"Respring?"
                                            message:@"The screen will go black for a few seconds."
                                     preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Respring"
                                              style:UIAlertActionStyleDestructive
                                            handler:^(UIAlertAction *action) { [self runSbreload]; }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)runSbreload {
    const char *path = "/var/jb/usr/bin/sbreload";
    char *const args[] = {(char *)path, NULL};
    pid_t pid;
    int error = posix_spawn(&pid, path, NULL, NULL, args, environ);
    if (error == 0) return;

    NSString *message = [NSString stringWithFormat:@"sbreload could not start: %s", strerror(error)];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Respring failed"
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
