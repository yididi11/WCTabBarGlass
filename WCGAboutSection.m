#import "WCGAboutSection.h"
static NSString *const FNVersion = WCGVersion;
static NSString *const FNRepositoryURL = @"https://apt.mjh.im";
static NSString *const FNAuthorURL = @"https://mjh.im/";
static NSString *const FNTelegramURL = @"https://t.me/junhongdev";
static NSString *const FNCoffeeURL = @"alipays://platformapi/startapp?saId=10000007&qrcode=https%3A%2F%2Fqr.alipay.com%2Ffkx180736inoxop5mkbqh83%3F_s%3Dweb-other&launchKey=c7f8d186-3e05-4668-a7eb-8cf336c2108f-1780370320745";

#import "WCGSupportPanel.h"



#pragma mark - 工具

static void WCGAboutOpenURL(NSString *url, void (^failure)(void)) {
    NSURL *target = url.length ? [NSURL URLWithString:url] : nil;
    if (!target) { if (failure) failure(); return; }
    [UIApplication.sharedApplication openURL:target options:@{} completionHandler:^(BOOL success) {
        if (!success && failure) dispatch_async(dispatch_get_main_queue(), failure);
    }];
}

static BOOL WCGAboutCanPresent(UIViewController *page) {
    return page && page.isViewLoaded && page.view.window && !page.presentedViewController;
}

static void WCGAboutAlert(UIViewController *page, NSString *title, NSString *message) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!WCGAboutCanPresent(page)) return;
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                       message:message
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"好" style:UIAlertActionStyleDefault handler:nil]];
        [page presentViewController:alert animated:YES completion:nil];
    });
}

static void WCGAboutToast(UIView *host, NSString *text) {
    if (!host || !text.length) return;
    UILabel *label = [UILabel new];
    label.text = text;
    label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    label.textColor = UIColor.whiteColor;
    label.textAlignment = NSTextAlignmentCenter;
    label.backgroundColor = [UIColor colorWithWhite:0 alpha:0.78];
    label.layer.cornerRadius = 16;
    label.clipsToBounds = YES;
    CGSize size = [label sizeThatFits:CGSizeMake(host.bounds.size.width - 64, CGFLOAT_MAX)];
    label.frame = CGRectMake(0, 0, size.width + 32, size.height + 14);
    label.center = CGPointMake(CGRectGetMidX(host.bounds),
                               CGRectGetMaxY(host.bounds) - host.safeAreaInsets.bottom - 64);
    label.alpha = 0;
    [host addSubview:label];
    [UIView animateWithDuration:0.2 animations:^{ label.alpha = 1; } completion:^(BOOL done) {
        [UIView animateWithDuration:0.25 delay:1.3 options:0 animations:^{ label.alpha = 0; }
                         completion:^(BOOL f) { [label removeFromSuperview]; }];
    }];
}

static void WCGAboutCopy(NSString *text, UIViewController *page, NSString *toast) {
    if (!text.length) return;
    UIPasteboard.generalPasteboard.string = text;
    [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeSuccess];
    WCGAboutToast(page.view.window ?: page.view, toast);
}

static void WCGAboutPresentSheet(UIAlertController *sheet, UIViewController *page, UIView *source) {
    if (!WCGAboutCanPresent(page)) return;
    UIPopoverPresentationController *pop = sheet.popoverPresentationController;
    if (pop) {   // iPad：指向点击的那一行，没有就居中
        if (source.window) {
            pop.sourceView = source;
            pop.sourceRect = source.bounds;
        } else {
            pop.sourceView = page.view;
            pop.sourceRect = CGRectMake(CGRectGetMidX(page.view.bounds), CGRectGetMidY(page.view.bounds), 1, 1);
            pop.permittedArrowDirections = 0;
        }
    }
    [page presentViewController:sheet animated:YES completion:nil];
}

static NSString *WCGAboutRepoURL(void) {
    NSString *repo = FNRepositoryURL ?: @"";
    if (repo.length && ![repo containsString:@"://"]) repo = [@"https://" stringByAppendingString:repo];
    // 源地址统一带尾斜杠，Sileo / Irisin 都按这个格式识别。
    if (repo.length && ![repo hasSuffix:@"/"]) repo = [repo stringByAppendingString:@"/"];
    return repo;
}

#pragma mark - 文案

NSString *WCGAboutTitle(NSInteger item) {
    if (item == kFNTelegramEntry) return @"关注tg频道";
    if (item == kFNSourceEntry) return @"添加越狱源";
    if (item == kFNCoffeeEntry) return @"请我喝杯咖啡";
    return nil;
}

NSString *WCGAboutSubtitle(NSInteger item) {
    if (item == kFNTelegramEntry) return @"@junhongdev";
    if (item == kFNSourceEntry) return @"apt.mjh.im";
    if (item == kFNCoffeeEntry) return @"支付宝 / 微信";
    return nil;
}

#pragma mark - 面板

static void WCGAboutShowCoffeeSheet(UIViewController *page, UIView *source) {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"请我喝杯咖啡 ☕"
                                                                   message:@"你的支持是持续更新的动力，谢谢！"
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    __weak UIViewController *weakPage = page;
    [sheet addAction:[UIAlertAction actionWithTitle:@"支付宝" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        WCGAboutOpenURL(FNCoffeeURL, ^{
            WCGAboutAlert(weakPage, @"无法打开支付宝", @"请确认已安装支付宝后重试。");
        });
    }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"微信赞赏" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        void (^openReward)(void) = ^{
            if (!WCGOpenWechatReward(weakPage))
                WCGAboutAlert(weakPage, @"无法打开微信赞赏", @"当前微信版本未能打开赞赏页面。");
        };
        // UIAlertController dismisses itself after invoking its action.
        dispatch_async(dispatch_get_main_queue(), ^{
            id<UIViewControllerTransitionCoordinator> transition = weakPage.presentedViewController.transitionCoordinator;
            if (![transition animateAlongsideTransition:nil completion:^(id<UIViewControllerTransitionCoordinatorContext> context) {
                if (!context.isCancelled) openReward();
            }]) openReward();
        });
    }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    WCGAboutPresentSheet(sheet, page, source);
}

// Irisin：irisin://repository/add?url=<完整 http(s) 地址>
static NSString *WCGAboutIrisinAddURL(NSString *repo) {
    NSURLComponents *c = [NSURLComponents new];
    c.scheme = @"irisin";
    c.host = @"repository";
    c.path = @"/add";
    c.queryItems = @[[NSURLQueryItem queryItemWithName:@"url" value:repo]];
    return c.URL.absoluteString;
}

// 顺序尝试 Sileo → Irisin → Zebra；全部失败就复制源地址并 Toast。
static void WCGAboutTryOpenSource(NSArray<NSString *> *urls, NSUInteger index, UIViewController *page) {
    if (index >= urls.count) {
        WCGAboutCopy(WCGAboutRepoURL(), page, @"已复制源地址");
        return;
    }
    NSURL *url = [NSURL URLWithString:urls[index]];
    if (!url) { WCGAboutTryOpenSource(urls, index + 1, page); return; }
    [UIApplication.sharedApplication openURL:url options:@{} completionHandler:^(BOOL success) {
        if (success) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            WCGAboutTryOpenSource(urls, index + 1, page);
        });
    }];
}

static void WCGAboutOpenSource(UIViewController *page) {
    NSString *repo = WCGAboutRepoURL();
    if (!repo.length) return;
    WCGAboutTryOpenSource(@[
        [@"sileo://source/" stringByAppendingString:repo],
        WCGAboutIrisinAddURL(repo),
        [@"zbra://sources/add/" stringByAppendingString:repo],
    ], 0, page);
}

#pragma mark - 页脚

// 「2.0.0+4」→「2.0.0」
static NSString *WCGAboutShortVersion(void) {
    NSString *v = FNVersion ?: @"";
    NSRange plus = [v rangeOfString:@"+"];
    return plus.location == NSNotFound ? v : [v substringToIndex:plus.location];
}

UIView *WCGAboutFooterView(void) {
    // Installed as tableFooterView so this content cannot pin as a section footer.
    UIView *container = [UIView new];
    container.backgroundColor = UIColor.clearColor;

    UILabel *first = [UILabel new];
    first.text = [NSString stringWithFormat:@"微信底栏玻璃 · v %@", WCGAboutShortVersion()];
    first.font = [UIFont systemFontOfSize:12];
    first.textColor = UIColor.secondaryLabelColor;
    first.textAlignment = NSTextAlignmentCenter;
    first.translatesAutoresizingMaskIntoConstraints = NO;
    [container addSubview:first];

    UILabel *prefix = [UILabel new];
    prefix.text = @"Made with ♥ by ";
    prefix.font = [UIFont systemFontOfSize:12];
    prefix.textColor = UIColor.secondaryLabelColor;

    UIButton *author = [UIButton buttonWithType:UIButtonTypeSystem];
    [author setTitle:@"Junhong" forState:UIControlStateNormal];
    author.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    author.tintColor = UIColor.systemBlueColor;
    [author addAction:[UIAction actionWithHandler:^(UIAction *action) {
        (void)action;
        NSURL *url = [NSURL URLWithString:FNAuthorURL];
        if (url) [UIApplication.sharedApplication openURL:url options:@{} completionHandler:nil];
    }] forControlEvents:UIControlEventTouchUpInside];

    UIStackView *second = [[UIStackView alloc] initWithArrangedSubviews:@[prefix, author]];
    second.axis = UILayoutConstraintAxisHorizontal;
    second.spacing = 0;
    second.alignment = UIStackViewAlignmentCenter;
    second.translatesAutoresizingMaskIntoConstraints = NO;
    [container addSubview:second];

    [NSLayoutConstraint activateConstraints:@[
        [first.centerXAnchor constraintEqualToAnchor:container.centerXAnchor],
        [first.topAnchor constraintEqualToAnchor:container.topAnchor constant:16],
        [second.centerXAnchor constraintEqualToAnchor:container.centerXAnchor],
        [second.topAnchor constraintEqualToAnchor:first.bottomAnchor constant:5],
        [second.bottomAnchor constraintLessThanOrEqualToAnchor:container.bottomAnchor constant:-8],
    ]];
    return container;
}

CGFloat WCGAboutFooterHeight(void) { return 68; }

#pragma mark - 点击

void WCGAboutHandleTapFromView(NSInteger item, UIViewController *page, UIView *sourceView) {
    if (item == kFNTelegramEntry) { WCGAboutOpenURL(FNTelegramURL, nil); return; }
    if (item == kFNSourceEntry)   { WCGAboutOpenSource(page); return; }
    if (item == kFNCoffeeEntry) { WCGAboutShowCoffeeSheet(page, sourceView); return; }
    // 版本行只展示，无点击行为。
}
