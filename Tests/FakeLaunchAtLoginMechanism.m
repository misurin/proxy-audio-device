#import "FakeLaunchAtLoginMechanism.h"

@implementation FakeLaunchAtLoginMechanism

- (instancetype)init {
    self = [super init];
    if (self) {
        _setEnabledSucceeds = YES;
    }
    return self;
}

- (BOOL)setEnabled:(BOOL)enabled error:(NSError **)error {
    self.setEnabledCount++;
    self.lastSetEnabled = enabled;
    if (self.setEnabledSucceeds) {
        self.enabled = enabled;
        return YES;
    }
    if (error) {
        *error = [NSError errorWithDomain:@"FakeLaunchAtLogin"
                                    code:1
                                userInfo:@{NSLocalizedDescriptionKey: @"Launch at login could not be changed."}];
    }
    return NO;
}

- (void)removeLegacyLaunchAgentIfPresent {
    self.removeLegacyCount++;
}

@end
