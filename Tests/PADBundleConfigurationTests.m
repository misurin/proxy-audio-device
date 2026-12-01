#import <XCTest/XCTest.h>

@interface PADBundleConfigurationTests : XCTestCase
@property(nonatomic, strong, readonly) NSBundle *appBundle;
@end

@implementation PADBundleConfigurationTests

- (NSBundle *)appBundle {
    NSBundle *testBundle = [NSBundle bundleForClass:[self class]];
    NSURL *builtProducts = [[testBundle bundleURL] URLByDeletingLastPathComponent];
    NSURL *appURL = [builtProducts URLByAppendingPathComponent:@"Proxy Audio Device Settings.app"];
    return [NSBundle bundleWithURL:appURL];
}

// The runtime activation policy is verified by launching the app, not through a test seam.
- (void)testAppBundleDeclaresTheAccessoryAgentFlag {
    XCTAssertNotNil(self.appBundle);
    XCTAssertTrue([[self.appBundle objectForInfoDictionaryKey:@"LSUIElement"] boolValue]);
}

- (void)testDeploymentTargetRemainsTenEleven {
    XCTAssertEqualObjects([self.appBundle objectForInfoDictionaryKey:@"LSMinimumSystemVersion"], @"10.11");
}

@end
