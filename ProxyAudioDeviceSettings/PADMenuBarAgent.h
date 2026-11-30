#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// The AppKit shell the agent commands. Injected so menu-bar decisions can be tested without a
// real status item, popover, or menu.
@protocol PADMenuBarShell <NSObject>
@property(nonatomic, readonly) BOOL popoverShown;
- (void)activateAndShowPopover;
- (void)hidePopover;
- (void)showContextMenu;
- (void)terminate;
@end

@interface PADMenuBarAgent : NSObject
- (instancetype)initWithShell:(id<PADMenuBarShell>)shell;
- (void)statusItemClicked;
- (void)statusItemRightClicked;
- (void)applicationReopened;
- (void)settingsSelected;
- (void)quitSelected;
@end

NS_ASSUME_NONNULL_END
