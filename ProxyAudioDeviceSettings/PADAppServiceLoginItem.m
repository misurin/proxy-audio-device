#import "PADAppServiceLoginItem.h"
#import <ServiceManagement/ServiceManagement.h>
#import "PADLaunchAgentLoginItem.h"

@implementation PADAppServiceLoginItem

- (BOOL)enabled {
    if (@available(macOS 13.0, *)) {
        return SMAppService.mainAppService.status == SMAppServiceStatusEnabled;
    }
    return NO;
}

- (BOOL)setEnabled:(BOOL)enabled error:(NSError **)error {
    if (@available(macOS 13.0, *)) {
        SMAppService *service = SMAppService.mainAppService;
        BOOL success = enabled ? [service registerAndReturnError:error] : [service unregisterAndReturnError:error];
        if (success && !enabled) {
            // Turning the toggle off must also clear a plist left by an upgrade from 10.11-12;
            // load-time cleanup alone would not cover the off path.
            [self removeLegacyLaunchAgentIfPresent];
        }
        return success;
    }
    if (error) {
        *error = [NSError errorWithDomain:@"PADLaunchAtLogin"
                                    code:1
                                userInfo:@{NSLocalizedDescriptionKey: NSLocalizedString(@"Launch at login requires macOS 13 or later.", nil)}];
    }
    return NO;
}

- (void)removeLegacyLaunchAgentIfPresent {
    NSURL *plistURL = [PADLaunchAgentLoginItem legacyPlistURLForBundleIdentifier:[[NSBundle mainBundle] bundleIdentifier]];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    if ([fileManager fileExistsAtPath:plistURL.path]) {
        [fileManager removeItemAtURL:plistURL error:NULL];
    }
}

@end
