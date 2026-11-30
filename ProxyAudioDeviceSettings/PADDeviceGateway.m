#import "PADDeviceGateway.h"

@implementation PADOutputDevice

- (instancetype)initWithName:(NSString *)name uid:(NSString *)uid {
    self = [super init];
    if (self) {
        _name = [name copy];
        _uid = [uid copy];
    }
    return self;
}

@end
