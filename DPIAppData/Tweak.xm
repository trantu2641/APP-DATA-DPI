#import <UIKit/UIKit.h>
static NSDictionary *ADDPIPrefs(void){NSDictionary*d=[NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.trantu2641.appdata-dpi.plist"];return [d isKindOfClass:[NSDictionary class]]?d:@{};}
static CGFloat ADDPIFactor(void){NSNumber*n=ADDPIPrefs()[NSBundle.mainBundle.bundleIdentifier];double p=n.doubleValue;if(!n||p<50||p>200)return 1.0;return p/100.0;}
%hook UIView
- (void)setContentScaleFactor:(CGFloat)s { CGFloat f=ADDPIFactor(); %orig(f==1.0?s:s*f); }
%end
