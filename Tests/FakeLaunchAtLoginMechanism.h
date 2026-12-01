#import <Foundation/Foundation.h>
#import "PADLaunchAtLogin.h"

NS_ASSUME_NONNULL_BEGIN

@interface FakeLaunchAtLoginMechanism : NSObject <PADLaunchAtLoginMechanism>
@property(nonatomic) BOOL enabled;
@property(nonatomic) BOOL setEnabledSucceeds;
@property(nonatomic) NSInteger setEnabledCount;
@property(nonatomic) BOOL lastSetEnabled;
@property(nonatomic) NSInteger removeLegacyCount;
@end

NS_ASSUME_NONNULL_END
