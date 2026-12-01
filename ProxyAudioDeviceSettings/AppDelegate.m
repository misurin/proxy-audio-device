#import "AppDelegate.h"
#import "SettingsViewController.h"
#import "PADMenuBarAgent.h"

@interface AppDelegate () <NSPopoverDelegate, PADMenuBarShell>
@property(nonatomic, strong) NSStatusItem *statusItem;
@property(nonatomic, strong) NSPopover *popover;
@property(nonatomic, strong) PADMenuBarAgent *agent;
@property(nonatomic) BOOL initialPopoverPresented;
@end

@implementation AppDelegate

- (void)applicationWillFinishLaunching:(NSNotification *)notification {
#pragma unused(notification)
    [self configureActivationPolicy];
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
#pragma unused(notification)
    self.statusItem = [[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
    NSStatusBarButton *button = [self.statusItem button];
    button.image = [self statusIcon];
    button.image.template = YES;
    button.accessibilityLabel = NSLocalizedString(@"Proxy Audio Device Settings", nil);
    button.target = self;
    button.action = @selector(statusItemClicked:);
    // The same button reports both buttons, so the agent can decide between the popover and
    // the context menu from the current event instead of monitoring global mouse clicks.
    [button sendActionOn:NSEventMaskLeftMouseUp | NSEventMaskRightMouseUp];

    self.popover = [[NSPopover alloc] init];
    self.popover.contentViewController = [[SettingsViewController alloc] init];
    self.popover.behavior = NSPopoverBehaviorTransient;
    self.popover.delegate = self;
    self.agent = [[PADMenuBarAgent alloc] initWithShell:self];

    // Load the controller at launch so Configurator re-registration is active even before the
    // popover is opened for the first time.
    (void)self.popover.contentViewController.view;

    // An agent has no window to reopen, so a cold launch presents the popover. The status item's
    // window is moved into the menu bar shortly after launch; anchoring before that displays the
    // popover at the bottom of the screen instead of under the icon.
    [self presentInitialPopover];
}

// Before AppKit moves the status window into the menu bar its frame is {{0, -24}, {34, 24}};
// presenting the popover then anchors it at the bottom of the screen.
- (BOOL)statusWindowIsPositioned:(NSWindow *)window {
    return window.frame.origin.y > 0;
}

- (void)presentInitialPopover {
    NSWindow *statusWindow = self.statusItem.button.window;
    if ([self statusWindowIsPositioned:statusWindow]) {
        [self commitInitialPopover];
        return;
    }
    if (statusWindow) {
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(statusWindowDidMove:)
                                                     name:NSWindowDidMoveNotification
                                                   object:statusWindow];
    }
    // Last resort for an OS version that never posts the move; without it the cold-launch
    // popover would never appear.
    __weak AppDelegate *weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weakSelf commitInitialPopover];
    });
}

- (void)statusWindowDidMove:(NSNotification *)notification {
    if ([self statusWindowIsPositioned:notification.object]) {
        [self commitInitialPopover];
    }
}

- (void)commitInitialPopover {
    if (self.initialPopoverPresented) {
        return;
    }
    self.initialPopoverPresented = YES;
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:NSWindowDidMoveNotification
                                                  object:self.statusItem.button.window];
    [self.agent applicationReopened];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

// The spec requires both the bundle flag and the runtime policy. Setting it before the app's UI
// loads avoids a brief Dock icon; AppKit reports NO when the policy is already accessory.
- (void)configureActivationPolicy {
    if ([NSApp activationPolicy] != NSApplicationActivationPolicyAccessory &&
        ![NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory]) {
        NSLog(@"Could not set the accessory activation policy; the app may show a Dock icon.");
    }
}

- (NSImage *)statusIcon {
    return [NSImage imageWithSize:NSMakeSize(18, 18) flipped:NO drawingHandler:^BOOL(NSRect rect) {
#pragma unused(rect)
        NSBezierPath *body = [NSBezierPath bezierPathWithRect:NSMakeRect(2, 6, 4, 6)];
        NSBezierPath *cone = [NSBezierPath bezierPath];
        [cone moveToPoint:NSMakePoint(5, 6)];
        [cone lineToPoint:NSMakePoint(9, 3)];
        [cone lineToPoint:NSMakePoint(9, 15)];
        [cone lineToPoint:NSMakePoint(5, 12)];
        [cone closePath];
        [[NSColor blackColor] setFill];
        [body fill];
        [cone fill];
        NSBezierPath *wave = [NSBezierPath bezierPath];
        [wave moveToPoint:NSMakePoint(11, 6)];
        [wave lineToPoint:NSMakePoint(13, 4)];
        [wave moveToPoint:NSMakePoint(11, 9)];
        [wave lineToPoint:NSMakePoint(15, 9)];
        [wave moveToPoint:NSMakePoint(11, 12)];
        [wave lineToPoint:NSMakePoint(13, 14)];
        [wave setLineWidth:1.2];
        [[NSColor blackColor] setStroke];
        [wave stroke];
        return YES;
    }];
}

- (void)statusItemClicked:(id)sender {
#pragma unused(sender)
    // A user action cancels a pending cold-launch presentation so it cannot reopen the popover
    // after the user has just dismissed it.
    self.initialPopoverPresented = YES;
    if (NSApp.currentEvent.type == NSEventTypeRightMouseUp) {
        [self.agent statusItemRightClicked];
    } else {
        [self.agent statusItemClicked];
    }
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)flag {
#pragma unused(sender, flag)
    self.initialPopoverPresented = YES;
    [self.agent applicationReopened];
    return YES;
}

#pragma mark - PADMenuBarShell

- (BOOL)popoverShown {
    return self.popover.isShown;
}

- (void)activateAndShowPopover {
    [NSApp activateIgnoringOtherApps:YES];
    [self.popover showRelativeToRect:NSZeroRect
                          ofView:[self.statusItem button]
                   preferredEdge:NSMinYEdge];
}

- (void)hidePopover {
    [self.popover close];
}

- (void)showContextMenu {
    NSMenu *menu = [[NSMenu alloc] init];

    NSMenuItem *settings = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Settings", nil)
                                                     action:@selector(settingsSelected)
                                              keyEquivalent:@""];
    settings.target = self.agent;
    [menu addItem:settings];

    NSMenuItem *quit = [[NSMenuItem alloc] initWithTitle:NSLocalizedString(@"Quit", nil)
                                                 action:@selector(quitSelected)
                                          keyEquivalent:@""];
    quit.target = self.agent;
    [menu addItem:quit];

    NSButton *button = [self.statusItem button];
    [menu popUpMenuPositioningItem:nil
                        atLocation:NSMakePoint(NSMidX(button.bounds), NSMinY(button.bounds))
                            inView:button];
}

- (void)terminate {
    [NSApp terminate:nil];
}

@end
