#import <Foundation/Foundation.h>
#import "PADLaunchAtLogin.h"

NS_ASSUME_NONNULL_BEGIN

// Legacy mechanism: a per-user LaunchAgent plist. The directory is injectable so tests never touch
// the real ~/Library/LaunchAgents.
@interface PADLaunchAgentLoginItem : NSObject <PADLaunchAtLoginMechanism>
- (instancetype)initWithLaunchAgentsDirectoryURL:(NSURL *)directoryURL
                                bundleIdentifier:(NSString *)bundleIdentifier
                                   executablePath:(NSString *)executablePath;
+ (NSURL *)defaultLaunchAgentsDirectoryURL;
+ (NSString *)labelForBundleIdentifier:(NSString *)bundleIdentifier;
+ (NSURL *)legacyPlistURLForBundleIdentifier:(NSString *)bundleIdentifier;
+ (NSURL *)plistURLForBundleIdentifier:(NSString *)bundleIdentifier inDirectoryURL:(NSURL *)directoryURL;
@end

NS_ASSUME_NONNULL_END
