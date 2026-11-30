#import "FakeDeviceGateway.h"

@interface FakeDeviceGateway ()
@property(nonatomic, copy) void (^changeHandler)(PADDeviceChange);
@end

@implementation FakeDeviceGateway

@synthesize deviceName = _deviceName;
@synthesize selectedOutputDevice = _selectedOutputDevice;
@synthesize bufferFrameSize = _bufferFrameSize;
@synthesize activeCondition = _activeCondition;
@synthesize hideWhenUnavailable = _hideWhenUnavailable;
@synthesize changeHandler = _changeHandler;

- (instancetype)init {
    self = [super init];
    if (self) {
        _registrationSucceeds = YES;
        _outputDevices = @[];
        _activeCondition = PADActiveConditionUserActive;
    }
    return self;
}

- (BOOL)registerAsConfigurator {
    self.registerAsConfiguratorCount++;
    return self.registrationSucceeds;
}

- (nullable NSString *)deviceName {
    return _deviceName;
}

- (void)setDeviceName:(NSString *)name {
    self.lastDeviceNameWritten = name;
    _deviceName = [name copy];
}

- (NSArray<PADOutputDevice *> *)outputDevices {
    return _outputDevices;
}

- (nullable PADOutputDevice *)selectedOutputDevice {
    return _selectedOutputDevice;
}

- (void)selectOutputDevice:(PADOutputDevice *)device {
    self.lastOutputDeviceWritten = device;
    _selectedOutputDevice = device;
}

- (nullable NSString *)bufferFrameSize {
    return _bufferFrameSize;
}

- (void)setBufferFrameSize:(NSString *)frameSize {
    self.lastBufferFrameSizeWritten = frameSize;
    _bufferFrameSize = [frameSize copy];
}

- (PADActiveCondition)activeCondition {
    return _activeCondition;
}

- (void)setActiveCondition:(PADActiveCondition)condition {
    self.lastActiveConditionWritten = condition;
    _activeCondition = condition;
}

- (BOOL)hideWhenUnavailable {
    return _hideWhenUnavailable;
}

- (void)setHideWhenUnavailable:(BOOL)hide {
    self.lastHideWhenUnavailableWritten = hide;
    _hideWhenUnavailable = hide;
}

- (void)emitChange:(PADDeviceChange)change {
    if (self.changeHandler) {
        self.changeHandler(change);
    }
}

@end
