#import "PADMenuBarAgent.h"

@interface PADMenuBarAgent ()
@property(nonatomic, strong) id<PADMenuBarShell> shell;
@end

@implementation PADMenuBarAgent

- (instancetype)initWithShell:(id<PADMenuBarShell>)shell {
    self = [super init];
    if (self) {
        _shell = shell;
    }
    return self;
}

- (void)statusItemClicked {
    if (self.shell.popoverShown) {
        [self hidePopoverIfShown];
        return;
    }
    [self.shell activateAndShowPopover];
}

- (void)statusItemRightClicked {
    [self hidePopoverIfShown];
    [self.shell showContextMenu];
}

- (void)applicationReopened {
    if (!self.shell.popoverShown) {
        [self.shell activateAndShowPopover];
    }
}

- (void)settingsSelected {
    if (!self.shell.popoverShown) {
        [self.shell activateAndShowPopover];
    }
}

- (void)quitSelected {
    [self.shell terminate];
}

- (void)hidePopoverIfShown {
    if (self.shell.popoverShown) {
        [self.shell hidePopover];
    }
}

@end
