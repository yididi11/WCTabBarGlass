#import "WCGSupportPanel.h"
#import <objc/message.h>

// The payment manager can choose a different split-navigation stack from the settings page.
static __weak UIViewController *rewardSource;
static __weak id pendingRewardData;

UINavigationController *WCGRewardDestination(UIViewController *controller) {
    if (!pendingRewardData || ![controller isKindOfClass:NSClassFromString(@"WCPayQRCodeRewardPayerDetailViewController")]) return nil;
    SEL delegateSelector = NSSelectorFromString(@"delegate");
    SEL dataSelector = NSSelectorFromString(@"data");
    if (![controller respondsToSelector:delegateSelector]) return nil;
    id logic = ((id (*)(id,SEL))objc_msgSend)(controller,delegateSelector);
    if (![logic respondsToSelector:dataSelector] || ((id (*)(id,SEL))objc_msgSend)(logic,dataSelector) != pendingRewardData) return nil;
    UIViewController *source = rewardSource;
    pendingRewardData = nil;
    rewardSource = nil;
    return source.viewIfLoaded.window && source.navigationController.topViewController == source ? source.navigationController : nil;
}

static UIViewController *WCGNativeHost(UIViewController *controller, UIViewController *page) {
    if (!controller || controller == page) return nil;
    if ([controller isKindOfClass:UITabBarController.class])
        return WCGNativeHost(((UITabBarController *)controller).selectedViewController,page);
    if ([controller isKindOfClass:UINavigationController.class]) {
        for (UIViewController *child in ((UINavigationController *)controller).viewControllers.reverseObjectEnumerator) {
            UIViewController *host = WCGNativeHost(child,page);
            if (host) return host;
        }
    } else {
        for (UIViewController *child in controller.childViewControllers.reverseObjectEnumerator) {
            if (!child.viewIfLoaded.window) continue;
            UIViewController *host = WCGNativeHost(child,page);
            if (host) return host;
        }
    }
    if ([controller isKindOfClass:NSClassFromString(@"MMUIViewController")] &&
        [controller respondsToSelector:@selector(getViewController)]) return controller;
    return nil;
}

BOOL WCGOpenWechatReward(UIViewController *page) {
    UIWindow *window = page.viewIfLoaded.window;
    if (!window) return NO;
    UIViewController *host = WCGNativeHost(page.navigationController,page);
    if (!host) host = WCGNativeHost(window.rootViewController,page);
    if (!host) return NO;
    Class managerClass = NSClassFromString(@"WCPayControlMgr");
    if (!managerClass) return NO;
    SEL serviceSelector = NSSelectorFromString(@"getService:");
    SEL activeContext = NSSelectorFromString(@"activeUserContext");
    Class contextClass = NSClassFromString(@"MMContext");
    id provider = nil;
    if ([contextClass respondsToSelector:activeContext])
        provider = ((id (*)(id,SEL))objc_msgSend)(contextClass,activeContext);
    id manager = nil;
    if ([provider respondsToSelector:serviceSelector])
        manager = ((id (*)(id,SEL,Class))objc_msgSend)(provider,serviceSelector,managerClass);
    if (!manager) {
        Class centerClass = NSClassFromString(@"MMServiceCenter");
        SEL defaultCenter = NSSelectorFromString(@"defaultCenter");
        if (![centerClass respondsToSelector:defaultCenter]) return NO;
        provider = ((id (*)(id,SEL))objc_msgSend)(centerClass,defaultCenter);
        if ([provider respondsToSelector:serviceSelector])
            manager = ((id (*)(id,SEL,Class))objc_msgSend)(provider,serviceSelector,managerClass);
    }
    SEL open = NSSelectorFromString(@"startQRCodeRewardPayerControlLogic:controlData:");
    id reward = [NSClassFromString(@"WCPayQRCodeRewardControlData") new];
    id data = [NSClassFromString(@"WCPayControlData") new];
    SEL setCode = NSSelectorFromString(@"setScanUrl:");
    SEL setChannel = NSSelectorFromString(@"setPayChannel:");
    SEL setReward = NSSelectorFromString(@"setQrcodeRewardData:");
    if (![manager respondsToSelector:open] || ![reward respondsToSelector:setCode] ||
        ![reward respondsToSelector:setChannel] || ![data respondsToSelector:setReward]) return NO;

    // Public recipient code decoded from Junhong's reward artwork and verified against a native scan.
    ((void (*)(id,SEL,id))objc_msgSend)(reward,setCode,@"m028'xoSO3X;Eg(#tbeYn;8");
    ((void (*)(id,SEL,NSInteger))objc_msgSend)(reward,setChannel,12);
    ((void (*)(id,SEL,id))objc_msgSend)(data,setReward,reward);
    pendingRewardData = data;
    rewardSource = page;
    ((unsigned int (*)(id,SEL,id,id))objc_msgSend)(manager,open,host,data);
    return YES;
}
