#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

static NSString * const kDPIPlistPath =
    @"/var/mobile/Library/Preferences/com.trantu2641.appdata-dpi.plist";

static NSDictionary *ADDPILoadPrefs(void)
{
    NSDictionary *d =
        [NSDictionary dictionaryWithContentsOfFile:kDPIPlistPath];

    return [d isKindOfClass:[NSDictionary class]] ? d : @{};
}

static CGFloat ADDPIFactorForBundle(NSString *bundleID)
{
    if (bundleID.length == 0) {
        return 1.0;
    }

    NSDictionary *root = ADDPILoadPrefs();
    NSDictionary *apps = root[@"apps"];

    if (![apps isKindOfClass:[NSDictionary class]]) {
        return 1.0;
    }

    NSNumber *dpi = apps[bundleID];

    if (![dpi isKindOfClass:[NSNumber class]]) {
        return 1.0;
    }

    CGFloat value = dpi.doubleValue;

    if (value < 50.0 || value > 200.0) {
        return 1.0;
    }

    return value / 100.0;
}

static CGFloat ADDPIFactor(void)
{
    NSString *bundleID = NSBundle.mainBundle.bundleIdentifier;
    return ADDPIFactorForBundle(bundleID);
}

/*
 * UIKit is used as the injection target. This is intentional: a tweak
 * filtered on com.apple.UIKit is loaded into applications that link UIKit,
 * while the runtime check below makes the DPI setting per-Bundle-ID.
 *
 * The hook only changes the requested content scale when a non-default
 * profile exists. "Mặc định" therefore falls through to the original
 * value and does not alter native iOS scaling.
 */
%hook UIView

- (void)setContentScaleFactor:(CGFloat)scale
{
    CGFloat factor = ADDPIFactor();

    if (factor <= 0.0 || factor == 1.0) {
        %orig(scale);
        return;
    }

    CGFloat adjusted = scale * factor;

    if (adjusted < 0.5) {
        adjusted = 0.5;
    }

    if (adjusted > 8.0) {
        adjusted = 8.0;
    }

    %orig(adjusted);
}

%end
