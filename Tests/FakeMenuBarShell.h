#import <Foundation/Foundation.h>
#import "PADMenuBarAgent.h"

NS_ASSUME_NONNULL_BEGIN

@interface FakeMenuBarShell : NSObject <PADMenuBarShell>
@property(nonatomic) BOOL popoverShown;
@property(nonatomic) NSInteger activateCount;
@property(nonatomic) NSInteger showPopoverCount;
@property(nonatomic) NSInteger hidePopoverCount;
@property(nonatomic) NSInteger showContextMenuCount;
@property(nonatomic) NSInteger terminateCount;
@end

NS_ASSUME_NONNULL_END
