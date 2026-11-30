#import "PADLaunchAgentLoginItem.h"

@interface PADLaunchAgentLoginItem ()
@property(nonatomic, copy) NSString *label;
@property(nonatomic, copy) NSString *executablePath;
@property(nonatomic, strong) NSURL *plistURL;
@end

@implementation PADLaunchAgentLoginItem

+ (NSURL *)defaultLaunchAgentsDirectoryURL {
    return [NSURL fileURLWithPath:[NSHomeDirectory() stringByAppendingPathComponent:@"Library/LaunchAgents"]];
}

+ (NSString *)labelForBundleIdentifier:(NSString *)bundleIdentifier {
    return [bundleIdentifier stringByAppendingString:@".LaunchAtLogin"];
}

+ (NSURL *)plistURLForBundleIdentifier:(NSString *)bundleIdentifier inDirectoryURL:(NSURL *)directoryURL {
    NSString *name = [[self labelForBundleIdentifier:bundleIdentifier] stringByAppendingPathExtension:@"plist"];
    return [directoryURL URLByAppendingPathComponent:name];
}

+ (NSURL *)legacyPlistURLForBundleIdentifier:(NSString *)bundleIdentifier {
    return [self plistURLForBundleIdentifier:bundleIdentifier inDirectoryURL:[self defaultLaunchAgentsDirectoryURL]];
}

- (instancetype)initWithLaunchAgentsDirectoryURL:(NSURL *)directoryURL
                                bundleIdentifier:(NSString *)bundleIdentifier
                                   executablePath:(NSString *)executablePath {
    self = [super init];
    if (self) {
        _label = [[self class] labelForBundleIdentifier:bundleIdentifier];
        _executablePath = [executablePath copy];
        _plistURL = [[self class] plistURLForBundleIdentifier:bundleIdentifier inDirectoryURL:directoryURL];
    }
    return self;
}

- (BOOL)enabled {
    NSDictionary *plist = [NSDictionary dictionaryWithContentsOfURL:self.plistURL];
    return [plist[@"Label"] isEqualToString:self.label] &&
           [plist[@"RunAtLoad"] boolValue] &&
           [plist[@"ProgramArguments"] isEqualToArray:@[ self.executablePath ]];
}

- (BOOL)setEnabled:(BOOL)enabled error:(NSError **)error {
    NSFileManager *fileManager = [NSFileManager defaultManager];
    if (!enabled) {
        if (![fileManager fileExistsAtPath:self.plistURL.path]) {
            return YES;
        }
        return [fileManager removeItemAtURL:self.plistURL error:error];
    }

    if (![fileManager createDirectoryAtURL:self.plistURL.URLByDeletingLastPathComponent
              withIntermediateDirectories:YES
                               attributes:nil
                                    error:error]) {
        return NO;
    }
    NSDictionary *plist = @{
        @"Label": self.label,
        @"ProgramArguments": @[ self.executablePath ],
        @"RunAtLoad": @YES,
    };
    return [plist writeToURL:self.plistURL atomically:YES];
}

// This mechanism is the legacy plist itself; removing it here would switch Launch at login off
// every time the popover loads. Only the modern mechanism cleans it up.
- (void)removeLegacyLaunchAgentIfPresent {
}

@end
