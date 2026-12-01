#import "SettingsViewController.h"
#import "PADSettingsController.h"
#import "CoreAudioDeviceGateway.h"
#import "PADLaunchAtLogin.h"

@interface SettingsViewController () <PADSettingsControllerDelegate>
@property(nonatomic, strong) PADSettingsController *controller;
@property(nonatomic, strong) NSView *controlsView;
@property(nonatomic, strong) NSTextField *emptyStateLabel;
@property(nonatomic, strong) NSTextField *deviceNameField;
@property(nonatomic, strong) NSComboBox *outputDeviceComboBox;
@property(nonatomic, strong) NSComboBox *bufferSizeComboBox;
@property(nonatomic, strong) NSButton *outputDeviceActiveRadio;
@property(nonatomic, strong) NSButton *userActiveRadio;
@property(nonatomic, strong) NSButton *alwaysRadio;
@property(nonatomic, strong) NSButton *hideWhenUnavailableCheckbox;
@property(nonatomic, strong) NSButton *launchAtLoginCheckbox;
@property(nonatomic, strong) PADLaunchAtLoginController *launchAtLoginController;
@end

static const CGFloat kPanelWidth = 470;
static const CGFloat kPanelHeight = 424;

@implementation SettingsViewController

- (instancetype)init {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _controller = [[PADSettingsController alloc] initWithGateway:[[CoreAudioDeviceGateway alloc] init]];
        _controller.delegate = self;
        _launchAtLoginController = [[PADLaunchAtLoginController alloc] initWithMechanism:[[PADLaunchAtLoginService alloc] init]];
        self.preferredContentSize = NSMakeSize(kPanelWidth, kPanelHeight);
    }
    return self;
}

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, kPanelWidth, kPanelHeight)];
    [self buildControls];
    [self buildEmptyState];
    [self.controller loadSettings];
    [self.launchAtLoginController load];
    [self updateControls];
}

- (void)buildControls {
    self.controlsView = [[NSView alloc] initWithFrame:self.view.bounds];
    [self.view addSubview:self.controlsView];

    [self addLabelWithTitle:NSLocalizedString(@"Proxy Audio Device", nil)
                      frame:NSMakeRect(20, 386, 430, 20)
                       font:[NSFont boldSystemFontOfSize:13]];

    [self addLabelWithTitle:NSLocalizedString(@"Proxy Audio Device name:", nil)
                      frame:NSMakeRect(20, 350, 150, 16)
                       font:[NSFont systemFontOfSize:11]];
    self.deviceNameField = [[NSTextField alloc] initWithFrame:NSMakeRect(175, 346, 275, 23)];
    self.deviceNameField.bezelStyle = NSTextFieldRoundedBezel;
    self.deviceNameField.target = self;
    self.deviceNameField.action = @selector(deviceNameEntered:);
    self.deviceNameField.accessibilityLabel = NSLocalizedString(@"Proxy Audio Device name", nil);
    [self.controlsView addSubview:self.deviceNameField];

    [self addLabelWithTitle:NSLocalizedString(@"Output Device:", nil)
                      frame:NSMakeRect(20, 314, 150, 16)
                       font:[NSFont systemFontOfSize:11]];
    self.outputDeviceComboBox = [[NSComboBox alloc] initWithFrame:NSMakeRect(175, 310, 275, 23)];
    self.outputDeviceComboBox.target = self;
    self.outputDeviceComboBox.action = @selector(outputDeviceSelected:);
    self.outputDeviceComboBox.accessibilityLabel = NSLocalizedString(@"Output Device", nil);
    [self.controlsView addSubview:self.outputDeviceComboBox];

    [self addLabelWithTitle:NSLocalizedString(@"Buffer size:", nil)
                      frame:NSMakeRect(20, 278, 150, 16)
                       font:[NSFont systemFontOfSize:11]];
    self.bufferSizeComboBox = [[NSComboBox alloc] initWithFrame:NSMakeRect(175, 274, 150, 23)];
    self.bufferSizeComboBox.usesDataSource = NO;
    [self.bufferSizeComboBox addItemsWithObjectValues:@[ @"8", @"16", @"32", @"64", @"128", @"256", @"512", @"1024", @"2048" ]];
    self.bufferSizeComboBox.target = self;
    self.bufferSizeComboBox.action = @selector(bufferSizeSelected:);
    self.bufferSizeComboBox.accessibilityLabel = NSLocalizedString(@"Buffer size", nil);
    [self.controlsView addSubview:self.bufferSizeComboBox];

    [self addLabelWithTitle:NSLocalizedString(@"Active Condition:", nil)
                      frame:NSMakeRect(20, 244, 430, 16)
                       font:[NSFont systemFontOfSize:11]];
    [self addRadioWithTitle:NSLocalizedString(@"When Output Device is active", nil)
                      frame:NSMakeRect(42, 212, 400, 18)
                        tag:PADActiveConditionOutputDeviceActive
                     setter:&_outputDeviceActiveRadio
                     action:@selector(activeConditionSelected:)];
    [self addExplanation:NSLocalizedString(@"Uses the least CPU and battery power, but audio will occasionally get cut off as it starts playing.", nil)
                   frame:NSMakeRect(62, 185, 388, 28)];
    [self addRadioWithTitle:NSLocalizedString(@"When user is active", nil)
                      frame:NSMakeRect(42, 155, 400, 18)
                        tag:PADActiveConditionUserActive
                     setter:&_userActiveRadio
                     action:@selector(activeConditionSelected:)];
    [self addExplanation:NSLocalizedString(@"Uses more CPU and battery power, but audio can only get cut off if it starts playing while the system is idle.", nil)
                   frame:NSMakeRect(62, 128, 388, 28)];
    [self addRadioWithTitle:NSLocalizedString(@"Always", nil)
                      frame:NSMakeRect(42, 98, 400, 18)
                        tag:PADActiveConditionAlways
                     setter:&_alwaysRadio
                     action:@selector(activeConditionSelected:)];
    [self addExplanation:NSLocalizedString(@"Uses the most CPU and battery power, and prevents the system from sleeping. But audio will never be cut off.", nil)
                   frame:NSMakeRect(62, 71, 388, 28)];

    self.hideWhenUnavailableCheckbox =
        [[NSButton alloc] initWithFrame:NSMakeRect(20, 40, 430, 20)];
    self.hideWhenUnavailableCheckbox.buttonType = NSButtonTypeSwitch;
    self.hideWhenUnavailableCheckbox.title =
        NSLocalizedString(@"Hide Proxy Audio Device when Output Device is unavailable", nil);
    self.hideWhenUnavailableCheckbox.target = self;
    self.hideWhenUnavailableCheckbox.action = @selector(hideWhenUnavailableToggled:);
    self.hideWhenUnavailableCheckbox.accessibilityLabel = self.hideWhenUnavailableCheckbox.title;
    [self.controlsView addSubview:self.hideWhenUnavailableCheckbox];

    self.launchAtLoginCheckbox = [[NSButton alloc] initWithFrame:NSMakeRect(20, 12, 430, 20)];
    self.launchAtLoginCheckbox.buttonType = NSButtonTypeSwitch;
    self.launchAtLoginCheckbox.title = NSLocalizedString(@"Launch at login", nil);
    self.launchAtLoginCheckbox.target = self;
    self.launchAtLoginCheckbox.action = @selector(launchAtLoginToggled:);
    self.launchAtLoginCheckbox.accessibilityLabel = self.launchAtLoginCheckbox.title;
    [self.controlsView addSubview:self.launchAtLoginCheckbox];
}

- (void)buildEmptyState {
    self.emptyStateLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 20, 430, 80)];
    self.emptyStateLabel.editable = NO;
    self.emptyStateLabel.selectable = YES;
    self.emptyStateLabel.bezeled = NO;
    self.emptyStateLabel.drawsBackground = NO;
    self.emptyStateLabel.lineBreakMode = NSLineBreakByWordWrapping;
    self.emptyStateLabel.maximumNumberOfLines = 4;
    self.emptyStateLabel.font = [NSFont systemFontOfSize:12];
    [self.view addSubview:self.emptyStateLabel];
}

- (void)addLabelWithTitle:(NSString *)title frame:(NSRect)frame font:(NSFont *)font {
    NSTextField *label = [[NSTextField alloc] initWithFrame:frame];
    label.stringValue = title;
    label.editable = NO;
    label.bezeled = NO;
    label.drawsBackground = NO;
    label.alignment = NSTextAlignmentRight;
    label.font = font;
    [self.controlsView addSubview:label];
}

- (void)addExplanation:(NSString *)text frame:(NSRect)frame {
    NSTextField *label = [[NSTextField alloc] initWithFrame:frame];
    label.stringValue = text;
    label.editable = NO;
    label.bezeled = NO;
    label.drawsBackground = NO;
    label.lineBreakMode = NSLineBreakByWordWrapping;
    label.maximumNumberOfLines = 2;
    label.font = [NSFont systemFontOfSize:10];
    label.textColor = [NSColor secondaryLabelColor];
    [self.controlsView addSubview:label];
}

- (void)addRadioWithTitle:(NSString *)title
                    frame:(NSRect)frame
                      tag:(NSInteger)tag
                   setter:(NSButton *__strong *)setter
                   action:(SEL)action {
    NSButton *button = [[NSButton alloc] initWithFrame:frame];
    button.buttonType = NSButtonTypeRadio;
    button.title = title;
    button.tag = tag;
    button.target = self;
    button.action = action;
    button.accessibilityLabel = title;
    *setter = button;
    [self.controlsView addSubview:button];
}

- (void)updateControls {
    PADSettingsState *state = self.controller.state;
    BOOL available = state.proxyAudioDeviceAvailable && !state.loading;
    self.controlsView.hidden = !available;
    self.emptyStateLabel.hidden = available;
    if (!available) {
        self.emptyStateLabel.stringValue = state.emptyStateMessage ?: NSLocalizedString(@"Loading…", nil);
        return;
    }

    // Don't clobber text the user is still typing when a device-change event refreshes the UI.
    if (self.view.window.firstResponder != self.deviceNameField) {
        self.deviceNameField.stringValue = state.deviceName ?: @"";
    }
    [self.outputDeviceComboBox removeAllItems];
    NSInteger selectedIndex = NSNotFound;
    for (PADOutputDevice *device in state.outputDevices) {
        [self.outputDeviceComboBox addItemWithObjectValue:device.name];
        if ([device.uid isEqualToString:state.selectedOutputDevice.uid]) {
            selectedIndex = [self.outputDeviceComboBox numberOfItems] - 1;
        }
    }
    if (selectedIndex != NSNotFound) {
        [self.outputDeviceComboBox selectItemAtIndex:selectedIndex];
    }

    if (state.bufferFrameSize.length > 0 &&
        [self.bufferSizeComboBox.objectValues containsObject:state.bufferFrameSize]) {
        [self.bufferSizeComboBox selectItemWithObjectValue:state.bufferFrameSize];
    }

    self.outputDeviceActiveRadio.state =
        state.activeCondition == PADActiveConditionOutputDeviceActive ? NSControlStateValueOn : NSControlStateValueOff;
    self.userActiveRadio.state =
        state.activeCondition == PADActiveConditionUserActive ? NSControlStateValueOn : NSControlStateValueOff;
    self.alwaysRadio.state =
        state.activeCondition == PADActiveConditionAlways ? NSControlStateValueOn : NSControlStateValueOff;
    self.hideWhenUnavailableCheckbox.state =
        state.hideWhenUnavailable ? NSControlStateValueOn : NSControlStateValueOff;
    // A login item can be changed externally while the popover is open.
    [self.launchAtLoginController refresh];
    self.launchAtLoginCheckbox.state =
        self.launchAtLoginController.state.enabled ? NSControlStateValueOn : NSControlStateValueOff;
    self.launchAtLoginCheckbox.toolTip = self.launchAtLoginController.state.errorMessage;
}

- (void)settingsControllerDidUpdate:(id)controller {
#pragma unused(controller)
    [self updateControls];
}

- (IBAction)deviceNameEntered:(id)sender {
#pragma unused(sender)
    [self.controller setDeviceName:self.deviceNameField.stringValue];
}

- (IBAction)outputDeviceSelected:(id)sender {
#pragma unused(sender)
    NSInteger index = self.outputDeviceComboBox.indexOfSelectedItem;
    NSArray<PADOutputDevice *> *devices = self.controller.state.outputDevices;
    if (index >= 0 && index < (NSInteger)devices.count) {
        [self.controller selectOutputDevice:devices[index]];
    }
}

- (IBAction)bufferSizeSelected:(id)sender {
#pragma unused(sender)
    NSString *size = self.bufferSizeComboBox.objectValueOfSelectedItem ?: self.bufferSizeComboBox.stringValue;
    if (size.length > 0 && size.integerValue > 0) {
        [self.controller setBufferFrameSize:size];
    }
}

- (IBAction)activeConditionSelected:(id)sender {
    NSInteger tag = [(NSButton *)sender tag];
    self.outputDeviceActiveRadio.state = tag == PADActiveConditionOutputDeviceActive ? NSControlStateValueOn : NSControlStateValueOff;
    self.userActiveRadio.state = tag == PADActiveConditionUserActive ? NSControlStateValueOn : NSControlStateValueOff;
    self.alwaysRadio.state = tag == PADActiveConditionAlways ? NSControlStateValueOn : NSControlStateValueOff;
    [self.controller setActiveCondition:(PADActiveCondition)tag];
}

- (IBAction)hideWhenUnavailableToggled:(id)sender {
#pragma unused(sender)
    [self.controller setHideWhenUnavailable:self.hideWhenUnavailableCheckbox.state == NSControlStateValueOn];
}

- (IBAction)launchAtLoginToggled:(id)sender {
#pragma unused(sender)
    [self.launchAtLoginController setEnabled:self.launchAtLoginCheckbox.state == NSControlStateValueOn];
    [self updateControls];
}

@end
