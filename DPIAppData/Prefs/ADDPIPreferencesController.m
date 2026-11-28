#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>

static NSString * const kDPIPlist =
    @"/var/mobile/Library/Preferences/com.trantu2641.appdata-dpi.plist";

@interface ADDPIPreferencesController : PSListController
@property(nonatomic,strong) NSMutableDictionary *p;
@property(nonatomic,strong) NSArray *v;
@property(nonatomic,strong) NSMutableArray *apps;
@end

@implementation ADDPIPreferencesController

@synthesize p = _p;
@synthesize v = _v;
@synthesize apps = _apps;

- (id)initForContentSize:(CGSize)size
{
    self = [super initForContentSize:size];

    if (self) {
        _p = [NSMutableDictionary dictionaryWithContentsOfFile:kDPIPlist];

        if (!_p) {
            _p = [NSMutableDictionary dictionary];
        }

        _v = @[
            @"Mặc định",
            @"80%",
            @"90%",
            @"100%",
            @"110%",
            @"120%",
            @"130%",
            @"150%",
            @"Tùy chỉnh"
        ];

        _apps = [NSMutableArray array];

        NSDictionary *saved = _p[@"apps"];

        if ([saved isKindOfClass:[NSDictionary class]]) {
            [_apps addObjectsFromArray:saved.allKeys];
        }

        [_apps sortUsingSelector:
            @selector(localizedCaseInsensitiveCompare:)];
    }

    return self;
}

- (void)save
{
    if (!_p) {
        _p = [NSMutableDictionary dictionary];
    }

    [_p writeToFile:kDPIPlist atomically:YES];
}

- (void)addBundleID:(NSString *)bundleID
{
    if (bundleID.length == 0) {
        return;
    }

    if (![_apps containsObject:bundleID]) {
        [_apps addObject:bundleID];

        [_apps sortUsingSelector:
            @selector(localizedCaseInsensitiveCompare:)];

        [self setSpecifiers:nil];
        [self reloadSpecifiers];
    }
}

- (NSArray *)specifiers
{
    if (_specifiers) {
        return _specifiers;
    }

    NSMutableArray *s = [NSMutableArray array];

    PSSpecifier *group =
        [PSSpecifier preferenceSpecifierNamed:@"Ứng dụng"
                                       target:nil
                                          set:nil
                                          get:nil
                                       detail:nil
                                         cell:PSGroupCell
                                         edit:nil];

    [group setProperty:
        @"Chọn ứng dụng và đặt DPI riêng cho từng Bundle ID."
        forKey:@"footerText"];

    [s addObject:group];

    PSSpecifier *add =
        [PSSpecifier preferenceSpecifierNamed:@"Thêm ứng dụng"
                                       target:self
                                          set:nil
                                          get:nil
                                       detail:nil
                                         cell:PSButtonCell
                                         edit:nil];

    [add setProperty:@"add" forKey:@"action"];
    [s addObject:add];

    for (NSString *bundleID in _apps) {
        PSSpecifier *app =
            [PSSpecifier preferenceSpecifierNamed:bundleID
                                           target:self
                                              set:nil
                                              get:nil
                                           detail:nil
                                             cell:PSLinkCell
                                             edit:nil];

        [app setProperty:bundleID forKey:@"bundleIdentifier"];
        [app setProperty:bundleID forKey:@"id"];

        [s addObject:app];
    }

    _specifiers = [s copy];
    return _specifiers;
}

- (void)showDPIForBundleID:(NSString *)bundleID
{
    if (bundleID.length == 0) {
        return;
    }

    UIAlertController *a =
        [UIAlertController alertControllerWithTitle:bundleID
                                            message:nil
                                     preferredStyle:UIAlertControllerStyleActionSheet];

    NSDictionary *apps = _p[@"apps"];
    NSNumber *current = [apps isKindOfClass:[NSDictionary class]]
        ? apps[bundleID] : nil;

    for (NSString *label in _v) {
        [a addAction:
            [UIAlertAction actionWithTitle:label
                                     style:UIAlertActionStyleDefault
                                   handler:^(__unused UIAlertAction *action) {
            NSMutableDictionary *newApps = [NSMutableDictionary dictionary];

            NSDictionary *old = self.p[@"apps"];

            if ([old isKindOfClass:[NSDictionary class]]) {
                [newApps addEntriesFromDictionary:old];
            }

            if ([label isEqualToString:@"Mặc định"]) {
                [newApps removeObjectForKey:bundleID];
            }
            else if ([label isEqualToString:@"Tùy chỉnh"]) {
                [self showCustomDPIForBundleID:bundleID];
                return;
            }
            else {
                NSInteger dpi = label.integerValue;

                if (dpi >= 50 && dpi <= 200) {
                    newApps[bundleID] = @(dpi);
                }
            }

            self.p[@"apps"] = newApps;
            [self save];
            [self reloadSpecifiers];
        }]];
    }

    [a addAction:
        [UIAlertAction actionWithTitle:@"Hủy"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    [self presentViewController:a animated:YES completion:nil];

    (void)current;
}

- (void)showCustomDPIForBundleID:(NSString *)bundleID
{
    UIAlertController *a =
        [UIAlertController alertControllerWithTitle:@"Tùy chỉnh DPI"
                                            message:@"Nhập giá trị từ 50% đến 200%."
                                     preferredStyle:UIAlertControllerStyleAlert];

    [a addTextFieldWithConfigurationHandler:^(UITextField *f) {
        f.keyboardType = UIKeyboardTypeNumberPad;
        f.placeholder = @"100";
    }];

    [a addAction:
        [UIAlertAction actionWithTitle:@"Hủy"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    [a addAction:
        [UIAlertAction actionWithTitle:@"Lưu"
                                 style:UIAlertActionStyleDefault
                               handler:^(__unused UIAlertAction *action) {
        NSInteger dpi =
            a.textFields.firstObject.text.integerValue;

        if (dpi < 50) {
            dpi = 50;
        }

        if (dpi > 200) {
            dpi = 200;
        }

        NSMutableDictionary *newApps =
            [NSMutableDictionary dictionary];

        NSDictionary *old = self.p[@"apps"];

        if ([old isKindOfClass:[NSDictionary class]]) {
            [newApps addEntriesFromDictionary:old];
        }

        newApps[bundleID] = @(dpi);
        self.p[@"apps"] = newApps;

        [self save];
        [self reloadSpecifiers];
    }]];

    [self presentViewController:a animated:YES completion:nil];
}

- (void)tableView:(UITableView *)tableView
 didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.row == 0) {
        return;
    }

    NSInteger appIndex = indexPath.row - 1;

    if (appIndex >= 0 && appIndex < (NSInteger)_apps.count) {
        [self showDPIForBundleID:_apps[appIndex]];
    }

    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (void)add
{
    UIAlertController *a =
        [UIAlertController alertControllerWithTitle:@"Thêm ứng dụng"
                                            message:@"Nhập Bundle ID của ứng dụng."
                                     preferredStyle:UIAlertControllerStyleAlert];

    [a addTextFieldWithConfigurationHandler:^(UITextField *f) {
        f.placeholder = @"com.example.app";
        f.autocapitalizationType = UITextAutocapitalizationTypeNone;
        f.autocorrectionType = UITextAutocorrectionTypeNo;
        f.keyboardType = UIKeyboardTypeASCIICapable;
    }];

    [a addAction:
        [UIAlertAction actionWithTitle:@"Hủy"
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    [a addAction:
        [UIAlertAction actionWithTitle:@"Thêm"
                                 style:UIAlertActionStyleDefault
                               handler:^(__unused UIAlertAction *action) {
        NSString *bundleID =
            [a.textFields.firstObject.text
                stringByTrimmingCharactersInSet:
                    [NSCharacterSet whitespaceAndNewlineCharacterSet]];

        [self addBundleID:bundleID];
    }]];

    [self presentViewController:a animated:YES completion:nil];
}

@end
