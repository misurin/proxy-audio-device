#import <Foundation/Foundation.h>
#import "PADDeviceGateway.h"

NS_ASSUME_NONNULL_BEGIN

@interface FakeDeviceGateway : NSObject <PADDeviceGateway>
@property(nonatomic) BOOL proxyAudioDeviceAvailable;
@property(nonatomic) BOOL registrationSucceeds;
@property(nonatomic, copy, nullable) NSString *deviceName;
@property(nonatomic, copy) NSArray<PADOutputDevice *> *outputDevices;
@property(nonatomic, strong, nullable) PADOutputDevice *selectedOutputDevice;
@property(nonatomic, copy, nullable) NSString *bufferFrameSize;
@property(nonatomic) PADActiveCondition activeCondition;
@property(nonatomic) BOOL hideWhenUnavailable;

@property(nonatomic) NSInteger registerAsConfiguratorCount;
@property(nonatomic, copy, nullable) NSString *lastDeviceNameWritten;
@property(nonatomic, strong, nullable) PADOutputDevice *lastOutputDeviceWritten;
@property(nonatomic, copy, nullable) NSString *lastBufferFrameSizeWritten;
@property(nonatomic) PADActiveCondition lastActiveConditionWritten;
@property(nonatomic) BOOL lastHideWhenUnavailableWritten;

- (void)emitChange:(PADDeviceChange)change;
@end

NS_ASSUME_NONNULL_END
