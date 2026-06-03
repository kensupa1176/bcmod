#import "DAResultViewController.h"

@interface DAResultViewController ()
@property (nonatomic, assign) BOOL    succeeded;
@property (nonatomic, copy)   NSString *newTC;
@property (nonatomic, copy)   NSString *newCC;
@property (nonatomic, copy)   NSString *message;
@end

@implementation DAResultViewController

- (instancetype)initWithSuccess:(BOOL)success
                newTransferCode:(nullable NSString *)transferCode
                 newConfirmCode:(nullable NSString *)confirmCode
                        message:(NSString *)message {
    self = [super init];
    if (self) {
        _succeeded = success;
        _newTC     = [transferCode copy];
        _newCC     = [confirmCode  copy];
        _message   = [message copy];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.succeeded ? @"成功" : @"失敗";
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis         = UILayoutConstraintAxisVertical;
    stack.spacing      = 16;
    stack.alignment    = UIStackViewAlignmentFill;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [stack.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [stack.leadingAnchor  constraintEqualToAnchor:self.view.leadingAnchor  constant:32],
        [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-32],
    ]];

    // アイコン
    UILabel *iconLabel = [UILabel new];
    iconLabel.textAlignment = NSTextAlignmentCenter;
    iconLabel.font          = [UIFont systemFontOfSize:60];
    iconLabel.text          = self.succeeded ? @"✅" : @"❌";
    [stack addArrangedSubview:iconLabel];

    // メッセージ
    UILabel *msgLabel = [UILabel new];
    msgLabel.textAlignment = NSTextAlignmentCenter;
    msgLabel.numberOfLines = 0;
    msgLabel.text          = self.message.length > 0 ? self.message
                                                      : (self.succeeded ? @"編集完了" : @"エラーが発生しました");
    [stack addArrangedSubview:msgLabel];

    if (self.succeeded && self.newTC.length > 0) {
        [stack addArrangedSubview:[self codeCardWithLabel:@"新しい引継ぎコード" code:self.newTC]];
    }
    if (self.succeeded && self.newCC.length > 0) {
        [stack addArrangedSubview:[self codeCardWithLabel:@"新しい確認コード" code:self.newCC]];
    }

    // 閉じるボタン
    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [closeBtn setTitle:@"閉じる" forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [closeBtn addTarget:self action:@selector(closeSelf) forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:closeBtn];
}

- (UIView *)codeCardWithLabel:(NSString *)label code:(NSString *)code {
    UIView *card = [UIView new];
    card.backgroundColor    = [UIColor secondarySystemBackgroundColor];
    card.layer.cornerRadius = 12;
    card.clipsToBounds      = YES;

    UILabel *titleLbl = [UILabel new];
    titleLbl.text  = label;
    titleLbl.font  = [UIFont systemFontOfSize:12];
    titleLbl.textColor = [UIColor secondaryLabelColor];
    titleLbl.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *codeLbl = [UILabel new];
    codeLbl.text              = code;
    codeLbl.font              = [UIFont monospacedSystemFontOfSize:20 weight:UIFontWeightBold];
    codeLbl.textAlignment     = NSTextAlignmentCenter;
    codeLbl.adjustsFontSizeToFitWidth = YES;
    codeLbl.translatesAutoresizingMaskIntoConstraints = NO;

    UIButton *copyBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [copyBtn setTitle:@"コピー" forState:UIControlStateNormal];
    copyBtn.tag = (NSInteger)[code hash];
    [copyBtn addTarget:self action:@selector(copyCode:) forControlEvents:UIControlEventTouchUpInside];
    copyBtn.translatesAutoresizingMaskIntoConstraints = NO;
    // store code in accessibility value for copying
    copyBtn.accessibilityValue = code;

    [card addSubview:titleLbl];
    [card addSubview:codeLbl];
    [card addSubview:copyBtn];

    [NSLayoutConstraint activateConstraints:@[
        [titleLbl.topAnchor    constraintEqualToAnchor:card.topAnchor    constant:12],
        [titleLbl.centerXAnchor constraintEqualToAnchor:card.centerXAnchor],
        [codeLbl.topAnchor     constraintEqualToAnchor:titleLbl.bottomAnchor constant:6],
        [codeLbl.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [codeLbl.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [copyBtn.topAnchor     constraintEqualToAnchor:codeLbl.bottomAnchor constant:8],
        [copyBtn.centerXAnchor constraintEqualToAnchor:card.centerXAnchor],
        [copyBtn.bottomAnchor  constraintEqualToAnchor:card.bottomAnchor   constant:-12],
    ]];

    return card;
}

- (void)copyCode:(UIButton *)sender {
    NSString *code = sender.accessibilityValue;
    if (code.length > 0) {
        [UIPasteboard generalPasteboard].string = code;
        [sender setTitle:@"コピーしました" forState:UIControlStateNormal];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            [sender setTitle:@"コピー" forState:UIControlStateNormal];
        });
    }
}

- (void)closeSelf {
    // 結果画面を閉じてメインメニューまで戻る
    [self.navigationController popToRootViewControllerAnimated:YES];
}

@end
