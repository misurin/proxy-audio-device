#import "PADSettingsController.h"

@interface PADSettingsController ()
@property(nonatomic, strong) id<PADDeviceGateway> gateway;
@property(nonatomic) NSTimeInterval retryInterval;
@property(nonatomic, strong) NSTimer *retryTimer;
@end

@implementation PADSettingsState
@end

@implementation PADSettingsController

- (instancetype)initWithGateway:(id<PADDeviceGateway>)gateway {
    self = [super init];
    if (self) {
        _gateway = gateway;
        _state = [[PADSettingsState alloc] init];
        _retryInterval = 3;
    }
    return self;
}

- (void)loadSettings {
    self.state.loading = YES;
    __weak PADSettingsController *weakSelf = self;
    [self.gateway setChangeHandler:^(PADDeviceChange change) {
#pragma unused(change)
        [weakSelf handleDeviceChange];
    }];
    if ([self registerConfigurator]) {
        [self readAllSettings];
    }
}

// Right after boot CoreAudio can hand back incomplete device data. Back off between attempts so
// repeated queries don't destabilize the audio server. The same backoff covers a failed attempt
// to reclaim the Configurator role after a device-list change or an AudioServer restart.
- (BOOL)registerConfigurator {
    if ([self.gateway registerAsConfigurator]) {
        [self.retryTimer invalidate];
        self.retryTimer = nil;
        return YES;
    }
    if (!self.retryTimer) {
        self.retryTimer = [NSTimer scheduledTimerWithTimeInterval:self.retryInterval
                                                           target:self
                                                         selector:@selector(retryLoad:)
                                                         userInfo:nil
                                                          repeats:NO];
        self.retryInterval += 2;
    }
    return NO;
}

- (void)retryLoad:(NSTimer *)timer {
#pragma unused(timer)
    self.retryTimer = nil;
    [self loadSettings];
}

- (void)readAllSettings {
    BOOL available = self.gateway.proxyAudioDeviceAvailable;
    self.state.proxyAudioDeviceAvailable = available;

    if (!available) {
        self.state.deviceName = @"";
        self.state.outputDevices = @[];
        self.state.selectedOutputDevice = nil;
        self.state.bufferFrameSize = @"";
        self.state.emptyStateMessage =
            NSLocalizedString(@"The Proxy Audio Device is not installed. Install the audio driver to change its settings.", nil);
        self.state.loading = NO;
        [self notifyDelegate];
        return;
    }

    self.state.deviceName = self.gateway.deviceName ?: @"";
    self.state.outputDevices = self.gateway.outputDevices ?: @[];
    self.state.selectedOutputDevice = self.gateway.selectedOutputDevice;
    self.state.bufferFrameSize = self.gateway.bufferFrameSize ?: @"";
    self.state.activeCondition = self.gateway.activeCondition;
    self.state.hideWhenUnavailable = self.gateway.hideWhenUnavailable;
    self.state.emptyStateMessage = nil;
    self.state.loading = NO;
    [self notifyDelegate];
}

// The driver holds the Configurator role in memory only, so a device-list change or an
// AudioServer restart requires the app to claim the role again before any setting can be written.
- (void)handleDeviceChange {
    if ([self registerConfigurator]) {
        [self readAllSettings];
    }
}

- (void)setDeviceName:(NSString *)name {
    NSString *trimmed = [name stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmed.length == 0) {
        self.state.deviceName = self.gateway.deviceName ?: @"";
    } else {
        [self.gateway setDeviceName:trimmed];
        self.state.deviceName = trimmed;
    }
    [self notifyDelegate];
}

- (void)selectOutputDevice:(PADOutputDevice *)device {
    [self.gateway selectOutputDevice:device];
    self.state.selectedOutputDevice = device;
    [self notifyDelegate];
}

- (void)setBufferFrameSize:(NSString *)frameSize {
    [self.gateway setBufferFrameSize:frameSize];
    self.state.bufferFrameSize = frameSize;
    [self notifyDelegate];
}

- (void)setActiveCondition:(PADActiveCondition)condition {
    [self.gateway setActiveCondition:condition];
    self.state.activeCondition = condition;
    [self notifyDelegate];
}

- (void)setHideWhenUnavailable:(BOOL)hide {
    [self.gateway setHideWhenUnavailable:hide];
    self.state.hideWhenUnavailable = hide;
    [self notifyDelegate];
}

- (void)notifyDelegate {
    if ([self.delegate respondsToSelector:@selector(settingsControllerDidUpdate:)]) {
        [self.delegate settingsControllerDidUpdate:self];
    }
}

@end
