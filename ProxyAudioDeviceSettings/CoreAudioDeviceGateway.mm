#import "CoreAudioDeviceGateway.h"

#include <vector>
#include <CoreAudio/CoreAudio.h>
#include "AudioDevice.h"
#include "ProxyAudioDevice.h"

@interface CoreAudioDeviceGateway ()
@property(nonatomic, copy) void (^changeHandler)(PADDeviceChange);
- (void)installListeners;
- (void)removeListeners;
@end

static AudioDeviceID proxyAudioBox() {
    return AudioDevice::audioDeviceIDForBoxUID(CFSTR(kBox_UID));
}

static OSStatus onDevicesChanged(AudioObjectID inObjectID,
                                 UInt32 inNumberAddresses,
                                 const AudioObjectPropertyAddress *inAddresses,
                                 void *inClientData) {
#pragma unused(inObjectID, inNumberAddresses, inAddresses)
    CoreAudioDeviceGateway *gateway = (__bridge CoreAudioDeviceGateway *)inClientData;
    void (^handler)(PADDeviceChange) = [gateway changeHandler];
    if (handler) {
        dispatch_async(dispatch_get_main_queue(), ^{
            handler(PADDeviceChangeOutputDevices);
        });
    }
    return noErr;
}

static OSStatus onServiceRestarted(AudioObjectID inObjectID,
                                   UInt32 inNumberAddresses,
                                   const AudioObjectPropertyAddress *inAddresses,
                                   void *inClientData) {
#pragma unused(inObjectID, inNumberAddresses, inAddresses)
    CoreAudioDeviceGateway *gateway = (__bridge CoreAudioDeviceGateway *)inClientData;
    void (^handler)(PADDeviceChange) = [gateway changeHandler];
    if (handler) {
        dispatch_async(dispatch_get_main_queue(), ^{
            handler(PADDeviceChangeServiceRestart);
        });
    }
    return noErr;
}

@implementation CoreAudioDeviceGateway

@synthesize changeHandler = _changeHandler;

- (void)dealloc {
    [self removeListeners];
}

- (BOOL)proxyAudioDeviceAvailable {
    return proxyAudioBox() != kAudioObjectUnknown;
}

- (BOOL)registerAsConfigurator {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        // Not installed is an expected state, not a retryable failure.
        return YES;
    }
    return AudioDevice::setIdentifyValue(box, getpid());
}

- (nullable NSString *)deviceName {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return nil;
    }
    AudioDevice::setIdentifyValue(box, -((SInt32)ProxyAudioDevice::ConfigType::deviceName));
    return (__bridge_transfer NSString *)AudioDevice::copyObjectName(box);
}

- (void)setDeviceName:(NSString *)name {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return;
    }
    AudioDevice::setObjectName(box, (__bridge CFStringRef)[NSString stringWithFormat:@"deviceName=%@", name]);
}

- (NSArray<PADOutputDevice *> *)outputDevices {
    std::vector<AudioDeviceID> deviceList = AudioDevice::devicesWithOutputCapabilitiesThatAreNotProxyAudioDevice();
    NSMutableArray<PADOutputDevice *> *devices = [NSMutableArray arrayWithCapacity:deviceList.size()];
    for (AudioDeviceID deviceID : deviceList) {
        NSString *name = (__bridge_transfer NSString *)AudioDevice::copyObjectName(deviceID);
        NSString *uid = (__bridge_transfer NSString *)AudioDevice::copyDeviceUID(deviceID);
        if (!name || !uid) {
            continue;
        }
        [devices addObject:[[PADOutputDevice alloc] initWithName:name uid:uid]];
    }
    return [devices copy];
}

- (nullable PADOutputDevice *)selectedOutputDevice {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return nil;
    }
    AudioDevice::setIdentifyValue(box, -((SInt32)ProxyAudioDevice::ConfigType::outputDevice));
    NSString *uid = (__bridge_transfer NSString *)AudioDevice::copyObjectName(box);
    if (!uid) {
        return nil;
    }
    AudioDeviceID deviceID = AudioDevice::audioDeviceIDForDeviceUID((__bridge CFStringRef)uid);
    if (deviceID == kAudioObjectUnknown) {
        return nil;
    }
    NSString *name = (__bridge_transfer NSString *)AudioDevice::copyObjectName(deviceID);
    return name ? [[PADOutputDevice alloc] initWithName:name uid:uid] : nil;
}

- (void)selectOutputDevice:(PADOutputDevice *)device {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return;
    }
    AudioDevice::setObjectName(box, (__bridge CFStringRef)[NSString stringWithFormat:@"outputDevice=%@", device.uid]);
}

- (nullable NSString *)bufferFrameSize {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return nil;
    }
    AudioDevice::setIdentifyValue(box, -((SInt32)ProxyAudioDevice::ConfigType::outputDeviceBufferFrameSize));
    return (__bridge_transfer NSString *)AudioDevice::copyObjectName(box);
}

- (void)setBufferFrameSize:(NSString *)frameSize {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return;
    }
    AudioDevice::setObjectName(box, (__bridge CFStringRef)
        [NSString stringWithFormat:@"outputDeviceBufferFrameSize=%@", frameSize]);
}

- (PADActiveCondition)activeCondition {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return PADActiveConditionUserActive;
    }
    AudioDevice::setIdentifyValue(box, -((SInt32)ProxyAudioDevice::ConfigType::deviceActiveCondition));
    NSString *value = (__bridge_transfer NSString *)AudioDevice::copyObjectName(box);
    NSInteger raw = [value integerValue];
    if (raw == (NSInteger)ProxyAudioDevice::ActiveCondition::proxiedDeviceActive) {
        return PADActiveConditionOutputDeviceActive;
    }
    if (raw == (NSInteger)ProxyAudioDevice::ActiveCondition::always) {
        return PADActiveConditionAlways;
    }
    return PADActiveConditionUserActive;
}

- (void)setActiveCondition:(PADActiveCondition)condition {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return;
    }
    ProxyAudioDevice::ActiveCondition driverCondition;
    switch (condition) {
        case PADActiveConditionOutputDeviceActive:
            driverCondition = ProxyAudioDevice::ActiveCondition::proxiedDeviceActive;
            break;
        case PADActiveConditionAlways:
            driverCondition = ProxyAudioDevice::ActiveCondition::always;
            break;
        default:
            driverCondition = ProxyAudioDevice::ActiveCondition::userActive;
            break;
    }
    AudioDevice::setObjectName(box, (__bridge CFStringRef)
        [NSString stringWithFormat:@"outputDeviceActiveCondition=%d", (int)driverCondition]);
}

- (BOOL)hideWhenUnavailable {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return NO;
    }
    AudioDevice::setIdentifyValue(box, -((SInt32)ProxyAudioDevice::ConfigType::deviceHideWhenUnavailable));
    NSString *value = (__bridge_transfer NSString *)AudioDevice::copyObjectName(box);
    return [value integerValue] != 0;
}

- (void)setHideWhenUnavailable:(BOOL)hide {
    AudioDeviceID box = proxyAudioBox();
    if (box == kAudioObjectUnknown) {
        return;
    }
    AudioDevice::setObjectName(box, (__bridge CFStringRef)
        [NSString stringWithFormat:@"outputDeviceHideWhenUnavailable=%d", hide ? 1 : 0]);
}

- (void)setChangeHandler:(void (^)(PADDeviceChange))handler {
    [self removeListeners];
    // Assign the ivar directly: `self.changeHandler = ...` would call this setter again.
    _changeHandler = [handler copy];
    if (_changeHandler) {
        [self installListeners];
    }
}

- (void)installListeners {
    AudioObjectPropertyAddress devicesAddress = {
        kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster};
    AudioObjectPropertyAddress restartAddress = {
        kAudioHardwarePropertyServiceRestarted, kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster};
    AudioObjectAddPropertyListener(kAudioObjectSystemObject, &devicesAddress, &onDevicesChanged,
                                   (__bridge void *)self);
    AudioObjectAddPropertyListener(kAudioObjectSystemObject, &restartAddress, &onServiceRestarted,
                                   (__bridge void *)self);
}

- (void)removeListeners {
    AudioObjectPropertyAddress devicesAddress = {
        kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster};
    AudioObjectPropertyAddress restartAddress = {
        kAudioHardwarePropertyServiceRestarted, kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster};
    AudioObjectRemovePropertyListener(kAudioObjectSystemObject, &devicesAddress, &onDevicesChanged,
                                      (__bridge void *)self);
    AudioObjectRemovePropertyListener(kAudioObjectSystemObject, &restartAddress, &onServiceRestarted,
                                      (__bridge void *)self);
}

@end
