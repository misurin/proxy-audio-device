#import <XCTest/XCTest.h>
#import "FakeLaunchAtLoginMechanism.h"
#import "PADLaunchAtLogin.h"

@interface PADLaunchAtLoginTests : XCTestCase
@property(nonatomic, strong) FakeLaunchAtLoginMechanism *mechanism;
@property(nonatomic, strong) PADLaunchAtLoginController *controller;
@end

@implementation PADLaunchAtLoginTests

- (void)setUp {
    [super setUp];
    self.mechanism = [[FakeLaunchAtLoginMechanism alloc] init];
    self.controller = [[PADLaunchAtLoginController alloc] initWithMechanism:self.mechanism];
}

- (void)testLoadReflectsTheActiveMechanism {
    self.mechanism.enabled = YES;

    [self.controller load];

    XCTAssertTrue(self.controller.state.enabled);
}

- (void)testFreshInstallIsOff {
    [self.controller load];

    XCTAssertFalse(self.controller.state.enabled);
}

- (void)testEnablingWritesThroughTheMechanism {
    [self.controller load];

    [self.controller setEnabled:YES];

    XCTAssertEqual(self.mechanism.setEnabledCount, 1);
    XCTAssertTrue(self.mechanism.lastSetEnabled);
    XCTAssertTrue(self.controller.state.enabled);
}

- (void)testDisablingWritesThroughTheMechanism {
    self.mechanism.enabled = YES;
    [self.controller load];

    [self.controller setEnabled:NO];

    XCTAssertEqual(self.mechanism.setEnabledCount, 1);
    XCTAssertFalse(self.mechanism.lastSetEnabled);
    XCTAssertFalse(self.controller.state.enabled);
}

- (void)testFailedWriteDoesNotPretendTheToggleChanged {
    self.mechanism.setEnabledSucceeds = NO;
    [self.controller load];

    [self.controller setEnabled:YES];

    XCTAssertFalse(self.controller.state.enabled);
    XCTAssertNotNil(self.controller.state.errorMessage);
}

- (void)testServiceRemovesTheLegacyLaunchAgentAtLaunch {
    (void)[[PADLaunchAtLoginService alloc] initWithMechanism:self.mechanism];

    XCTAssertEqual(self.mechanism.removeLegacyCount, 1);
}

- (void)testRefreshTracksAnExternalMechanismChange {
    [self.controller load];

    self.mechanism.enabled = YES;
    [self.controller refresh];

    XCTAssertTrue(self.controller.state.enabled);
}

- (void)testAppServiceIsUsedOnThirteenAndLater {
    NSOperatingSystemVersion v13 = { 13, 0, 0 };
    NSOperatingSystemVersion v14 = { 14, 4, 0 };

    XCTAssertTrue([PADLaunchAtLoginService usesAppServiceForVersion:v13]);
    XCTAssertTrue([PADLaunchAtLoginService usesAppServiceForVersion:v14]);
}

- (void)testLaunchAgentIsUsedBeforeThirteen {
    NSOperatingSystemVersion v10_11 = { 10, 11, 0 };
    NSOperatingSystemVersion v12 = { 12, 6, 0 };

    XCTAssertFalse([PADLaunchAtLoginService usesAppServiceForVersion:v10_11]);
    XCTAssertFalse([PADLaunchAtLoginService usesAppServiceForVersion:v12]);
}

@end
