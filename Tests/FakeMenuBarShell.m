#import "FakeMenuBarShell.h"

@implementation FakeMenuBarShell

- (void)activateAndShowPopover {
    self.activateCount++;
    self.showPopoverCount++;
    self.popoverShown = YES;
}

- (void)hidePopover {
    self.hidePopoverCount++;
    self.popoverShown = NO;
}

- (void)showContextMenu {
    self.showContextMenuCount++;
}

- (void)terminate {
    self.terminateCount++;
}

@end
