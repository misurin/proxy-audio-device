#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Mirrors ProxyAudioDevice::ActiveCondition without exposing C++ to the controller or tests.
typedef NS_ENUM(NSUInteger, PADActiveCondition) {
    PADActiveConditionOutputDeviceActive = 0,
    PADActiveConditionUserActive = 1,
    PADActiveConditionAlways = 2,
};

typedef NS_ENUM(NSUInteger, PADDeviceChange) {
    PADDeviceChangeOutputDevices,
    PADDeviceChangeServiceRestart,
};

@interface PADOutputDevice : NSObject
@property(nonatomic, copy, readonly) NSString *name;
@property(nonatomic, copy, readonly) NSString *uid;
- (instancetype)initWithName:(NSString *)name uid:(NSString *)uid;
@end

// The single seam between settings logic and CoreAudio. Tests inject a fake; the app injects
// CoreAudioDeviceGateway.
@protocol PADDeviceGateway <NSObject>
@property(nonatomic, readonly) BOOL proxyAudioDeviceAvailable;

- (BOOL)registerAsConfigurator;
- (nullable NSString *)deviceName;
- (void)setDeviceName:(NSString *)name;
- (NSArray<PADOutputDevice *> *)outputDevices;
- (nullable PADOutputDevice *)selectedOutputDevice;
- (void)selectOutputDevice:(PADOutputDevice *)device;
- (nullable NSString *)bufferFrameSize;
- (void)setBufferFrameSize:(NSString *)frameSize;
- (PADActiveCondition)activeCondition;
- (void)setActiveCondition:(PADActiveCondition)condition;
- (BOOL)hideWhenUnavailable;
- (void)setHideWhenUnavailable:(BOOL)hide;
- (void)setChangeHandler:(nullable void (^)(PADDeviceChange change))handler;
@end

NS_ASSUME_NONNULL_END
