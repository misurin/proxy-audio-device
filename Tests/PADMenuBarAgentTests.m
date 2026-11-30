#import <XCTest/XCTest.h>
#import "FakeMenuBarShell.h"
#import "PADMenuBarAgent.h"

@interface PADMenuBarAgentTests : XCTestCase
@property(nonatomic, strong) FakeMenuBarShell *shell;
@property(nonatomic, strong) PADMenuBarAgent *agent;
@end

@implementation PADMenuBarAgentTests

- (void)setUp {
    [super setUp];
    self.shell = [[FakeMenuBarShell alloc] init];
    self.agent = [[PADMenuBarAgent alloc] initWithShell:self.shell];
}

- (void)testLeftClickShowsPopoverAndActivatesApp {
    [self.agent statusItemClicked];

    XCTAssertEqual(self.shell.showPopoverCount, 1);
    XCTAssertEqual(self.shell.activateCount, 1);
}

- (void)testSecondLeftClickHidesPopoverWithoutReactivating {
    self.shell.popoverShown = YES;

    [self.agent statusItemClicked];

    XCTAssertEqual(self.shell.hidePopoverCount, 1);
    XCTAssertEqual(self.shell.showPopoverCount, 0);
    XCTAssertEqual(self.shell.activateCount, 0);
}

- (void)testRightClickShowsContextMenuInsteadOfPopover {
    [self.agent statusItemRightClicked];

    XCTAssertEqual(self.shell.showContextMenuCount, 1);
    XCTAssertEqual(self.shell.showPopoverCount, 0);
}

- (void)testRightClickClosesPopoverBeforeShowingMenu {
    self.shell.popoverShown = YES;

    [self.agent statusItemRightClicked];

    XCTAssertEqual(self.shell.hidePopoverCount, 1);
    XCTAssertEqual(self.shell.showContextMenuCount, 1);
}

- (void)testReopeningTheAppShowsThePopover {
    [self.agent applicationReopened];

    XCTAssertEqual(self.shell.showPopoverCount, 1);
    XCTAssertEqual(self.shell.activateCount, 1);
}

- (void)testReopeningDoesNotDuplicateAnAlreadyVisiblePopover {
    self.shell.popoverShown = YES;

    [self.agent applicationReopened];

    XCTAssertEqual(self.shell.showPopoverCount, 0);
    XCTAssertEqual(self.shell.activateCount, 0);
}

- (void)testSettingsMenuItemShowsThePopover {
    [self.agent settingsSelected];

    XCTAssertEqual(self.shell.showPopoverCount, 1);
    XCTAssertEqual(self.shell.showContextMenuCount, 0);
}

- (void)testQuitMenuItemTerminatesTheApp {
    [self.agent quitSelected];

    XCTAssertEqual(self.shell.terminateCount, 1);
}

@end
