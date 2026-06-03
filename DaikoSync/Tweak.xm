#import <UIKit/UIKit.h>
#import "Sources/DAMenuViewController.h"

// ボタンタップを処理するシングルトンハンドラ
@interface DAButtonHandler : NSObject
+ (instancetype)shared;
- (void)handleTap:(id)sender;
@end

@implementation DAButtonHandler

+ (instancetype)shared {
    static DAButtonHandler *s = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [self new]; });
    return s;
}

- (void)handleTap:(id)sender {
    UIWindow *kw = [DAButtonHandler keyWindow];
    if (!kw) return;

    UIViewController *top = kw.rootViewController;
    while (top.presentedViewController) top = top.presentedViewController;

    DAMenuViewController *menu = [DAMenuViewController new];
    UINavigationController *nav =
        [[UINavigationController alloc] initWithRootViewController:menu];
    if (@available(iOS 13.0, *)) {
        nav.modalPresentationStyle = UIModalPresentationPageSheet;
    } else {
        nav.modalPresentationStyle = UIModalPresentationFormSheet;
    }
    [top presentViewController:nav animated:YES completion:nil];
}

+ (nullable UIWindow *)keyWindow {
    UIWindow *kw = nil;
    if (@available(iOS 13.0, *)) {
        for (UIWindowScene *sc in UIApplication.sharedApplication.connectedScenes) {
            if (![sc isKindOfClass:UIWindowScene.class]) continue;
            if (sc.activationState != UISceneActivationStateForegroundActive) continue;
            for (UIWindow *w in ((UIWindowScene *)sc).windows) {
                if (w.isKeyWindow) { kw = w; break; }
            }
            if (kw) break;
        }
    }
    if (!kw) kw = UIApplication.sharedApplication.keyWindow;
    return kw;
}

@end

// ---------------------------------------------------------------------------

static UIButton *gDaikoBtn = nil;

static void da_insertOverlayButton(void) {
    if (gDaikoBtn) return;

    UIWindow *kw = [DAButtonHandler keyWindow];
    if (!kw) return;

    const CGFloat sz = 50.0f;
    gDaikoBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    gDaikoBtn.frame            = CGRectMake(10.0f, 80.0f, sz, sz);
    gDaikoBtn.backgroundColor  = [UIColor colorWithRed:0.1f green:0.5f blue:0.95f alpha:0.85f];
    gDaikoBtn.layer.cornerRadius = sz * 0.5f;
    gDaikoBtn.clipsToBounds    = NO;
    gDaikoBtn.layer.shadowColor    = UIColor.blackColor.CGColor;
    gDaikoBtn.layer.shadowOpacity  = 0.4f;
    gDaikoBtn.layer.shadowRadius   = 4.0f;
    gDaikoBtn.layer.shadowOffset   = CGSizeMake(0.0f, 2.0f);

    if (@available(iOS 13.0, *)) {
        UIImageSymbolConfiguration *cfg =
            [UIImageSymbolConfiguration configurationWithPointSize:22
                                                           weight:UIImageSymbolWeightSemibold];
        UIImage *img = [UIImage systemImageNamed:@"arrow.triangle.2.circlepath"
                                withConfiguration:cfg];
        [gDaikoBtn setImage:img forState:UIControlStateNormal];
        gDaikoBtn.tintColor = UIColor.whiteColor;
    } else {
        [gDaikoBtn setTitle:@"DS" forState:UIControlStateNormal];
        [gDaikoBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        gDaikoBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13.0f];
    }

    [gDaikoBtn addTarget:[DAButtonHandler shared]
                 action:@selector(handleTap:)
       forControlEvents:UIControlEventTouchUpInside];

    gDaikoBtn.alpha = 0.0f;
    [kw addSubview:gDaikoBtn];
    [kw bringSubviewToFront:gDaikoBtn];

    [UIView animateWithDuration:0.35 animations:^{
        gDaikoBtn.alpha = 1.0f;
    }];
}

// ---------------------------------------------------------------------------
// アプリがアクティブになったときに1回だけボタンを挿入する
// (UIViewController を全 hook するより軽量)
// ---------------------------------------------------------------------------

%ctor {
    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidBecomeActiveNotification
                    object:nil
                     queue:[NSOperationQueue mainQueue]
                usingBlock:^(NSNotification *note) {
            // 1.5秒後に試みる。Unity 初期化が遅い場合は 3.0秒 に増やす
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{
                da_insertOverlayButton();
            });
    }];
}
