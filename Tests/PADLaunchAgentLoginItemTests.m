#import <XCTest/XCTest.h>
#import "PADLaunchAgentLoginItem.h"

@interface PADLaunchAgentLoginItemTests : XCTestCase
@property(nonatomic, strong) NSURL *directoryURL;
@property(nonatomic, strong) PADLaunchAgentLoginItem *item;
@end

@implementation PADLaunchAgentLoginItemTests

- (void)setUp {
    [super setUp];
    NSString *name = [NSString stringWithFormat:@"PADLaunchAgentTests-%@", [NSUUID UUID].UUIDString];
    self.directoryURL = [[NSURL fileURLWithPath:NSTemporaryDirectory()] URLByAppendingPathComponent:name];
    [[NSFileManager defaultManager] createDirectoryAtURL:self.directoryURL
                             withIntermediateDirectories:YES
                                              attributes:nil
                                                   error:NULL];
    self.item = [[PADLaunchAgentLoginItem alloc] initWithLaunchAgentsDirectoryURL:self.directoryURL
                                                                bundleIdentifier:@"net.briankendall.test.Settings"
                                                                   executablePath:@"/Applications/Test.app/Contents/MacOS/Test"];
}

- (void)tearDown {
    [[NSFileManager defaultManager] removeItemAtURL:self.directoryURL error:NULL];
    [super tearDown];
}

- (void)testFreshInstallIsOff {
    XCTAssertFalse(self.item.enabled);
}

- (void)testEnablingWritesAPerUserLaunchAgent {
    NSError *error = nil;

    XCTAssertTrue([self.item setEnabled:YES error:&error]);
    XCTAssertNil(error);
    XCTAssertTrue(self.item.enabled);

    NSDictionary *plist = [NSDictionary dictionaryWithContentsOfURL:[PADLaunchAgentLoginItem plistURLForBundleIdentifier:@"net.briankendall.test.Settings" inDirectoryURL:self.directoryURL]];
    XCTAssertEqualObjects(plist[@"Label"], @"net.briankendall.test.Settings.LaunchAtLogin");
    XCTAssertEqualObjects(plist[@"ProgramArguments"], @[ @"/Applications/Test.app/Contents/MacOS/Test" ]);
    XCTAssertTrue([plist[@"RunAtLoad"] boolValue]);
}

- (void)testDisablingRemovesTheLaunchAgent {
    [self.item setEnabled:YES error:NULL];

    NSError *error = nil;
    XCTAssertTrue([self.item setEnabled:NO error:&error]);
    XCTAssertNil(error);
    XCTAssertFalse(self.item.enabled);
    XCTAssertFalse([[NSFileManager defaultManager] fileExistsAtPath:[PADLaunchAgentLoginItem plistURLForBundleIdentifier:@"net.briankendall.test.Settings" inDirectoryURL:self.directoryURL].path]);
}

- (void)testStateComesFromThePlistRatherThanAStoredBoolean {
    NSDictionary *plist = @{
        @"Label": @"net.briankendall.test.Settings.LaunchAtLogin",
        @"ProgramArguments": @[ @"/Applications/Test.app/Contents/MacOS/Test" ],
        @"RunAtLoad": @YES,
    };
    [plist writeToURL:[PADLaunchAgentLoginItem plistURLForBundleIdentifier:@"net.briankendall.test.Settings" inDirectoryURL:self.directoryURL] atomically:YES];
    PADLaunchAgentLoginItem *freshItem = [[PADLaunchAgentLoginItem alloc] initWithLaunchAgentsDirectoryURL:self.directoryURL
                                                                                       bundleIdentifier:@"net.briankendall.test.Settings"
                                                                                          executablePath:@"/Applications/Test.app/Contents/MacOS/Test"];

    XCTAssertTrue(freshItem.enabled);
}

- (void)testLegacyCleanupDoesNotDisableTheActiveLegacyMechanism {
    [self.item setEnabled:YES error:NULL];

    [self.item removeLegacyLaunchAgentIfPresent];

    XCTAssertTrue(self.item.enabled);
}

@end
