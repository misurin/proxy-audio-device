#import <Foundation/Foundation.h>
#import "PADLaunchAtLogin.h"

NS_ASSUME_NONNULL_BEGIN

// Modern mechanism: the app's SMAppService login item, available on macOS 13 and later.
@interface PADAppServiceLoginItem : NSObject <PADLaunchAtLoginMechanism>
@end

NS_ASSUME_NONNULL_END
