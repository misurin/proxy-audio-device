#import <XCTest/XCTest.h>
#import "PADSettingsController.h"
#import "FakeDeviceGateway.h"

@interface PADSettingsControllerTests : XCTestCase
@property(nonatomic, strong) FakeDeviceGateway *gateway;
@property(nonatomic, strong) PADSettingsController *controller;
@end

@implementation PADSettingsControllerTests

- (void)setUp {
    [super setUp];
    self.gateway = [[FakeDeviceGateway alloc] init];
    self.gateway.proxyAudioDeviceAvailable = YES;
    self.gateway.deviceName = @"Living Room Proxy";
    PADOutputDevice *output = [[PADOutputDevice alloc] initWithName:@"Audio Interface" uid:@"interface-uid"];
    self.gateway.outputDevices = @[ output ];
    self.gateway.selectedOutputDevice = output;
    self.gateway.bufferFrameSize = @"256";
    self.gateway.activeCondition = PADActiveConditionAlways;
    self.gateway.hideWhenUnavailable = YES;
    self.controller = [[PADSettingsController alloc] initWithGateway:self.gateway];
}

- (void)testLoadShowsAllFiveSettings {
    [self.controller loadSettings];

    XCTAssertTrue(self.controller.state.proxyAudioDeviceAvailable);
    XCTAssertEqualObjects(self.controller.state.deviceName, @"Living Room Proxy");
    XCTAssertEqualObjects(self.controller.state.outputDevices, self.gateway.outputDevices);
    XCTAssertEqualObjects(self.controller.state.selectedOutputDevice, self.gateway.selectedOutputDevice);
    XCTAssertEqualObjects(self.controller.state.bufferFrameSize, @"256");
    XCTAssertEqual(self.controller.state.activeCondition, PADActiveConditionAlways);
    XCTAssertTrue(self.controller.state.hideWhenUnavailable);
    XCTAssertEqual(self.gateway.registerAsConfiguratorCount, 1);
}

- (void)testDeviceNameChangeIsWrittenImmediately {
    [self.controller loadSettings];

    [self.controller setDeviceName:@"Studio Proxy"];

    XCTAssertEqualObjects(self.gateway.lastDeviceNameWritten, @"Studio Proxy");
    XCTAssertEqualObjects(self.controller.state.deviceName, @"Studio Proxy");
}

- (void)testPreferredOutputDeviceChangeIsWrittenImmediately {
    [self.controller loadSettings];
    PADOutputDevice *other = [[PADOutputDevice alloc] initWithName:@"Speakers" uid:@"speakers-uid"];
    self.gateway.outputDevices = @[ self.gateway.selectedOutputDevice, other ];

    [self.controller selectOutputDevice:other];

    XCTAssertEqualObjects(self.gateway.lastOutputDeviceWritten, other);
    XCTAssertEqualObjects(self.controller.state.selectedOutputDevice, other);
}

- (void)testBufferSizeChangeIsWrittenImmediately {
    [self.controller loadSettings];

    [self.controller setBufferFrameSize:@"64"];

    XCTAssertEqualObjects(self.gateway.lastBufferFrameSizeWritten, @"64");
    XCTAssertEqualObjects(self.controller.state.bufferFrameSize, @"64");
}

- (void)testEachActiveConditionIsWrittenImmediately {
    [self.controller loadSettings];

    [self.controller setActiveCondition:PADActiveConditionOutputDeviceActive];
    XCTAssertEqual(self.gateway.lastActiveConditionWritten, PADActiveConditionOutputDeviceActive);
    XCTAssertEqual(self.controller.state.activeCondition, PADActiveConditionOutputDeviceActive);

    [self.controller setActiveCondition:PADActiveConditionUserActive];
    XCTAssertEqual(self.gateway.lastActiveConditionWritten, PADActiveConditionUserActive);
    XCTAssertEqual(self.controller.state.activeCondition, PADActiveConditionUserActive);

    [self.controller setActiveCondition:PADActiveConditionAlways];
    XCTAssertEqual(self.gateway.lastActiveConditionWritten, PADActiveConditionAlways);
    XCTAssertEqual(self.controller.state.activeCondition, PADActiveConditionAlways);
}

- (void)testHideWhenUnavailableToggleIsWrittenImmediately {
    [self.controller loadSettings];

    [self.controller setHideWhenUnavailable:NO];

    XCTAssertFalse(self.gateway.lastHideWhenUnavailableWritten);
    XCTAssertFalse(self.controller.state.hideWhenUnavailable);
}

- (void)testAbsentProxyAudioDeviceShowsInstallGuidance {
    self.gateway.proxyAudioDeviceAvailable = NO;

    [self.controller loadSettings];

    XCTAssertFalse(self.controller.state.proxyAudioDeviceAvailable);
    XCTAssertTrue([self.controller.state.emptyStateMessage containsString:@"not installed"]);
}

- (void)testDeviceListChangeRefreshesDevicesAndReRegistersConfigurator {
    [self.controller loadSettings];
    PADOutputDevice *newDevice = [[PADOutputDevice alloc] initWithName:@"New Interface" uid:@"new-uid"];
    self.gateway.outputDevices = @[ newDevice ];
    self.gateway.selectedOutputDevice = nil;

    [self.gateway emitChange:PADDeviceChangeOutputDevices];

    XCTAssertEqual(self.gateway.registerAsConfiguratorCount, 2);
    XCTAssertEqualObjects(self.controller.state.outputDevices, @[ newDevice ]);
    XCTAssertNil(self.controller.state.selectedOutputDevice);
}

- (void)testCoreAudioServiceRestartReRegistersConfigurator {
    [self.controller loadSettings];

    [self.gateway emitChange:PADDeviceChangeServiceRestart];

    XCTAssertEqual(self.gateway.registerAsConfiguratorCount, 2);
}

@end
