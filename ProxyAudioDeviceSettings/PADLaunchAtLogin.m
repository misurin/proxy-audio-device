#import "PADLaunchAtLogin.h"
#import "PADAppServiceLoginItem.h"
#import "PADLaunchAgentLoginItem.h"

@implementation PADLaunchAtLoginState
@end

@interface PADLaunchAtLoginController ()
@property(nonatomic, strong) id<PADLaunchAtLoginMechanism> mechanism;
@end

@implementation PADLaunchAtLoginController

- (instancetype)initWithMechanism:(id<PADLaunchAtLoginMechanism>)mechanism {
    self = [super init];
    if (self) {
        _mechanism = mechanism;
        _state = [[PADLaunchAtLoginState alloc] init];
    }
    return self;
}

- (void)load {
    self.state.errorMessage = nil;
    [self refresh];
}

- (void)refresh {
    self.state.enabled = self.mechanism.enabled;
}

- (void)setEnabled:(BOOL)enabled {
    NSError *error = nil;
    if ([self.mechanism setEnabled:enabled error:&error]) {
        self.state.errorMessage = nil;
    } else {
        self.state.errorMessage = error.localizedDescription;
    }
    // Reflect the active mechanism, not the requested value: a failed write or a login item
    // awaiting approval must not leave the checkbox claiming a state the system does not have.
    [self refresh];
    if (!error && self.state.enabled != enabled) {
        self.state.errorMessage = NSLocalizedString(@"Approve this app in System Settings › General › Login Items & Extensions to finish enabling Launch at login.", nil);
    }
}

@end

@interface PADLaunchAtLoginService ()
@property(nonatomic, strong) id<PADLaunchAtLoginMechanism> mechanism;
@end

@implementation PADLaunchAtLoginService

+ (BOOL)usesAppServiceForVersion:(NSOperatingSystemVersion)version {
    return version.majorVersion >= 13;
}

- (instancetype)init {
    NSOperatingSystemVersion version = [NSProcessInfo processInfo].operatingSystemVersion;
    id<PADLaunchAtLoginMechanism> mechanism;
    BOOL useAppService = [[self class] usesAppServiceForVersion:version];
    if (useAppService && @available(macOS 13.0, *)) {
        mechanism = [[PADAppServiceLoginItem alloc] init];
    } else {
        NSURL *directory = [PADLaunchAgentLoginItem defaultLaunchAgentsDirectoryURL];
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
        mechanism = [[PADLaunchAgentLoginItem alloc] initWithLaunchAgentsDirectoryURL:directory
                                                                    bundleIdentifier:bundleID
                                                                       executablePath:[[NSBundle mainBundle] executablePath]];
    }
    return [self initWithMechanism:mechanism];
}

- (instancetype)initWithMechanism:(id<PADLaunchAtLoginMechanism>)mechanism {
    self = [super init];
    if (self) {
        _mechanism = mechanism;
        // An upgrade from 10.11-12 can leave a legacy plist alongside the modern login item.
        // Clean it up here, at launch, even if the popover is never opened.
        [_mechanism removeLegacyLaunchAgentIfPresent];
    }
    return self;
}

- (BOOL)enabled {
    return self.mechanism.enabled;
}

- (BOOL)setEnabled:(BOOL)enabled error:(NSError **)error {
    return [self.mechanism setEnabled:enabled error:error];
}

- (void)removeLegacyLaunchAgentIfPresent {
    [self.mechanism removeLegacyLaunchAgentIfPresent];
}

@end
