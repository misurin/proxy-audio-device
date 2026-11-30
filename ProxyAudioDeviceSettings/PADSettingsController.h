#import <Foundation/Foundation.h>
#import "PADDeviceGateway.h"

NS_ASSUME_NONNULL_BEGIN

// Plain state object: what the user can see, with no AppKit views involved.
@interface PADSettingsState : NSObject
@property(nonatomic) BOOL loading;
@property(nonatomic) BOOL proxyAudioDeviceAvailable;
@property(nonatomic, copy) NSString *deviceName;
@property(nonatomic, copy) NSArray<PADOutputDevice *> *outputDevices;
@property(nonatomic, strong, nullable) PADOutputDevice *selectedOutputDevice;
@property(nonatomic, copy) NSString *bufferFrameSize;
@property(nonatomic) PADActiveCondition activeCondition;
@property(nonatomic) BOOL hideWhenUnavailable;
@property(nonatomic, copy, nullable) NSString *emptyStateMessage;
@end

@protocol PADSettingsControllerDelegate <NSObject>
- (void)settingsControllerDidUpdate:(id)controller;
@end

@interface PADSettingsController : NSObject
@property(nonatomic, strong, readonly) PADSettingsState *state;
@property(nonatomic, weak, nullable) id<PADSettingsControllerDelegate> delegate;

- (instancetype)initWithGateway:(id<PADDeviceGateway>)gateway;
- (void)loadSettings;
- (void)setDeviceName:(NSString *)name;
- (void)selectOutputDevice:(PADOutputDevice *)device;
- (void)setBufferFrameSize:(NSString *)frameSize;
- (void)setActiveCondition:(PADActiveCondition)condition;
- (void)setHideWhenUnavailable:(BOOL)hide;
@end

NS_ASSUME_NONNULL_END
