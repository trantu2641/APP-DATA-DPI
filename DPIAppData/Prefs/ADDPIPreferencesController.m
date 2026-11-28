#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>

static NSString * const kDPIPlist =
    @"/var/mobile/Library/Preferences/com.trantu2641.appdata-dpi.plist";

@interface ADDPIPreferencesController : PSListController
@property(nonatomic,strong) NSMutableDictionary *p;
@property(nonatomic,strong) NSArray *v;
@property(nonatomic,strong) NSArray *apps;
@end

@implementation ADDPIPreferencesController

@synthesize p = _p;
@synthesize v = _v;
@synthesize apps = _apps;

- (id)initForContentSize:(CGSize)size {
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

        NSMutableArray *list = [NSMutableArray array];

        /*
         * Có thể thêm Bundle ID thủ công bằng nút +.
         * Các Bundle ID đã có trong plist cũng được giữ lại.
         */
        NSDictionary *saved = [_p isKindOfClass:[NSDictionary class]]
            ? _p[@"apps"] : nil;

        if ([saved isKindOfClass:[NSDictionary class]]) {
            [list addObjectsFromArray:[saved allKeys]];
        }

        self.apps = [list sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
    }
    return self;
}

- (NSArray *)specifiers {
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

    [group setProperty:@"Chọn ứng dụng và đặt DPI riêng cho từng ứng dụng."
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

    for (NSString *bundleID in self.apps) {
        NSString *title = bundleID;

        PSSpecifier *app =
            [PSSpecifier preferenceSpecifierNamed:title
                                           target:self
                                              set:nil
                                              get:nil
                                           detail:nil
                                             cell:PSLinkCell
                                             edit:nil];

        [app setProperty:bundleID forKey:@"bundleIdentifier"];
        [s addObject:app];
    }

    _specifiers = [s copy];
    return _specifiers;
}

- (NSString *)tableView:(UITableView *)t
 titleForHeaderInSection:(NSInteger)s
{
    if (s < (NSInteger)self.apps.count) {
        return self.apps[s];
    }

    return nil;
}

- (NSInteger)tableView:(UITableView *)t
 numberOfRowsInSection:(NSInteger)section
{
    return self.apps.count > 0 ? self.v.count : 0;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)t
{
    return self.apps.count;
}

- (UITableViewCell *)tableView:(UITableView *)t
         cellForRowAtIndexPath:(NSIndexPath *)i
{
    UITableViewCell *c =
        [t dequeueReusableCellWithIdentifier:@"dpi"];

    if (!c) {
        c = [[UITableViewCell alloc]
             initWithStyle:UITableViewCellStyleDefault
             reuseIdentifier:@"dpi"];
    }

    if (i.row < (NSInteger)self.v.count) {
        c.textLabel.text = self.v[i.row];
    }

    c.accessoryType = UITableViewCellAccessoryNone;

    NSString *bundleID = nil;
    if (i.section < (NSInteger)self.apps.count) {
        bundleID = self.apps[i.section];
    }

    NSNumber *current = nil;
    NSDictionary *saved = self.p[@"apps"];
    if ([saved isKindOfClass:[NSDictionary class]] && bundleID.length) {
        current = saved[bundleID];
    }

    if (i.row == 0) {
        c.accessoryType = current ? UITableViewCellAccessoryNone
                                  : UITableViewCellAccessoryCheckmark;
    } else if (i.row < (NSInteger)self.v.count - 1) {
        NSInteger dpi = [self.v[i.row] integerValue];
        if (current.integerValue == dpi) {
            c.accessoryType = UITableViewCellAccessoryCheckmark;
        }
    }

    return c;
}

- (void)tableView:(UITableView *)t
 didSelectRowAtIndexPath:(NSIndexPath *)i
{
    if (i.section >= (NSInteger)self.apps.count ||
        i.row >= (NSInteger)self.v.count) {
        return;
    }

    NSString *bundleID = self.apps[i.section];
    NSString *label = self.v[i.row];

    NSMutableDictionary *saved = [NSMutableDictionary dictionary];

    NSDictionary *oldApps = self.p[@"apps"];
    if ([oldApps isKindOfClass:[NSDictionary class]]) {
        [saved addEntriesFromDictionary:oldApps];
    }

    if (i.row == 0) {
        [saved removeObjectForKey:bundleID];
    } else if (i.row == 8) {
        UIAlertController *a =
            [UIAlertController alertControllerWithTitle:@"Tùy chỉnh DPI"
                                                message:@"Nhập DPI từ 50% đến 200%."
                                         preferredStyle:UIAlertControllerStyleAlert];

        [a addTextFieldWithConfigurationHandler:^(UITextField *f) {
            f.keyboardType = UIKeyboardTypeNumberPad;
            f.placeholder = @"100";
        }];

        [a addAction:
            [UIAlertAction actionWithTitle:@"Hủy"
                                     style:UIAlertActionStyleCancel
                                   handler:nil]];

        __weak typeof(self) weakSelf = self;

        [a addAction:
            [UIAlertAction actionWithTitle:@"Lưu"
                                     style:UIAlertActionStyleDefault
                                   handler:^(__unused UIAlertAction *x) {
            __strong typeof(weakSelf) self = weakSelf;
            if (!self) {
                return;
            }

            NSInteger dpi =
                a.textFields.firstObject.text.integerValue;

            if (dpi < 50) {
                dpi = 50;
            }

            if (dpi > 200) {
                dpi = 200;
            }

            NSMutableDictionary *apps =
                [NSMutableDictionary dictionary];

            NSDictionary *old =
                self.p[@"apps"];

            if ([old isKindOfClass:[NSDictionary class]]) {
                [apps addEntriesFromDictionary:old];
            }

            apps[bundleID] = @(dpi);

            self.p[@"apps"] = apps;
            [self.p writeToFile:kDPIPlist atomically:YES];

            [t reloadData];
        }]];

        [self presentViewController:a animated:YES completion:nil];
        [t deselectRowAtIndexPath:i animated:YES];
        return;
    } else {
        NSInteger dpi = [label integerValue];

        if (dpi >= 50 && dpi <= 200) {
            saved[bundleID] = @(dpi);
        }
    }

    self.p[@"apps"] = saved;
    [self.p writeToFile:kDPIPlist atomically:YES];

    [t reloadData];
    [t deselectRowAtIndexPath:i animated:YES];
}

- (void)add
{
    UIAlertController *a =
        [UIAlertController alertControllerWithTitle:@"Chọn ứng dụng"
                                            message:@"Nhập Bundle ID"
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

    __weak typeof(self) weakSelf = self;

    [a addAction:
        [UIAlertAction actionWithTitle:@"Thêm"
                                 style:UIAlertActionStyleDefault
                               handler:^(__unused UIAlertAction *x) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self) {
            return;
        }

        NSString *bundleID =
            [a.textFields.firstObject.text
                stringByTrimmingCharactersInSet:
                    [NSCharacterSet whitespaceAndNewlineCharacterSet]];

        if (!bundleID.length) {
            return;
        }

        if (![self.apps containsObject:bundleID]) {
            self.apps =
                [self.apps arrayByAddingObject:bundleID];

            self.apps =
                [self.apps sortedArrayUsingSelector:
                    @selector(localizedCaseInsensitiveCompare:)];

            [self setSpecifiers:nil];
            [self reloadSpecifiers];
        }
    }]];

    [self presentViewController:a animated:YES completion:nil];
}

@end
