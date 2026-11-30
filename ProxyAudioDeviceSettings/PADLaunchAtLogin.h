#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// The mechanism behind the Launch at login toggle. State is read from the mechanism itself so the
// checkbox is never derived from a separately stored boolean.
@protocol PADLaunchAtLoginMechanism <NSObject>
@property(nonatomic, readonly) BOOL enabled;
- (BOOL)setEnabled:(BOOL)enabled error:(NSError **)error;
- (void)removeLegacyLaunchAgentIfPresent;
@end

@interface PADLaunchAtLoginState : NSObject
@property(nonatomic) BOOL enabled;
@property(nonatomic, copy, nullable) NSString *errorMessage;
@end

@interface PADLaunchAtLoginController : NSObject
@property(nonatomic, strong, readonly) PADLaunchAtLoginState *state;
- (instancetype)initWithMechanism:(id<PADLaunchAtLoginMechanism>)mechanism;
- (void)load;
- (void)refresh;
- (void)setEnabled:(BOOL)enabled;
@end

// Picks the mechanism for the running OS: SMAppService on 13+, a per-user LaunchAgent before that.
@interface PADLaunchAtLoginService : NSObject <PADLaunchAtLoginMechanism>
+ (BOOL)usesAppServiceForVersion:(NSOperatingSystemVersion)version;
- (instancetype)initWithMechanism:(id<PADLaunchAtLoginMechanism>)mechanism;
@end

NS_ASSUME_NONNULL_END
