#import "AppDelegate.h"
#import "SettingsViewController.h"

@interface AppDelegate () <NSPopoverDelegate>
@property(nonatomic, strong) NSStatusItem *statusItem;
@property(nonatomic, strong) NSPopover *popover;
@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
#pragma unused(notification)
    self.statusItem = [[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
    NSButton *button = [self.statusItem button];
    button.image = [self statusIcon];
    button.image.template = YES;
    button.accessibilityLabel = NSLocalizedString(@"Proxy Audio Device Settings", nil);
    button.target = self;
    button.action = @selector(togglePopover:);

    self.popover = [[NSPopover alloc] init];
    self.popover.contentViewController = [[SettingsViewController alloc] init];
    self.popover.behavior = NSPopoverBehaviorTransient;
    self.popover.delegate = self;

    // Load the controller at launch so Configurator re-registration is active even before the
    // popover is opened for the first time.
    (void)self.popover.contentViewController.view;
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

- (void)togglePopover:(id)sender {
#pragma unused(sender)
    if (self.popover.isShown) {
        [self.popover close];
        return;
    }
    [NSApp activateIgnoringOtherApps:YES];
    [self.popover showRelativeToRect:NSZeroRect
                              ofView:[self.statusItem button]
                       preferredEdge:NSMinYEdge];
}

@end
