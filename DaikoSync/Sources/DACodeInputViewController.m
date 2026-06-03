#import "DACodeInputViewController.h"

@interface DACodeInputViewController () <UITextFieldDelegate>
@property (nonatomic, copy) DACodeInputCompletion completion;
@property (nonatomic, strong) UITextField *transferField;
@property (nonatomic, strong) UITextField *confirmField;
@end

@implementation DACodeInputViewController

- (instancetype)initWithCompletion:(DACodeInputCompletion)completion {
    self = [super init];
    if (self) _completion = [completion copy];
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"引継ぎコード入力";
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    self.navigationItem.leftBarButtonItem =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel
                                                      target:self
                                                      action:@selector(cancel)];
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"次へ"
                                         style:UIBarButtonItemStyleDone
                                        target:self
                                        action:@selector(proceed)];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis         = UILayoutConstraintAxisVertical;
    stack.spacing      = 20;
    stack.alignment    = UIStackViewAlignmentFill;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];

    NSLayoutConstraint *top = [stack.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:32];
    NSLayoutConstraint *leading = [stack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24];
    NSLayoutConstraint *trailing = [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24];
    [NSLayoutConstraint activateConstraints:@[top, leading, trailing]];

    // 引継ぎコード
    UILabel *tcLabel = [UILabel new];
    tcLabel.text     = @"引継ぎコード";
    tcLabel.font     = [UIFont boldSystemFontOfSize:14];
    [stack addArrangedSubview:tcLabel];

    self.transferField = [self makeTextField:@"例: ABC123XYZ"
                                    keyboard:UIKeyboardTypeASCIICapable];
    self.transferField.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
    [stack addArrangedSubview:self.transferField];

    // 確認コード
    UILabel *ccLabel = [UILabel new];
    ccLabel.text     = @"確認コード";
    ccLabel.font     = [UIFont boldSystemFontOfSize:14];
    [stack addArrangedSubview:ccLabel];

    self.confirmField = [self makeTextField:@"例: 1234" keyboard:UIKeyboardTypeNumberPad];
    [stack addArrangedSubview:self.confirmField];

    UILabel *note = [UILabel new];
    note.text          = @"※ 引継ぎコードは使用すると無効になります。";
    note.font          = [UIFont systemFontOfSize:12];
    note.textColor     = [UIColor secondaryLabelColor];
    note.numberOfLines = 0;
    [stack addArrangedSubview:note];
}

- (UITextField *)makeTextField:(NSString *)placeholder keyboard:(UIKeyboardType)kb {
    UITextField *tf = [UITextField new];
    tf.placeholder              = placeholder;
    tf.borderStyle              = UITextBorderStyleRoundedRect;
    tf.keyboardType             = kb;
    tf.returnKeyType            = UIReturnKeyDone;
    tf.clearButtonMode          = UITextFieldViewModeWhileEditing;
    tf.delegate                 = self;
    tf.heightAnchor.constraint.active = NO;
    [tf.heightAnchor constraintEqualToConstant:44].active = YES;
    return tf;
}

- (void)cancel {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)proceed {
    NSString *tc = [self.transferField.text stringByTrimmingCharactersInSet:
                    [NSCharacterSet whitespaceCharacterSet]];
    NSString *cc = [self.confirmField.text stringByTrimmingCharactersInSet:
                    [NSCharacterSet whitespaceCharacterSet]];

    if (tc.length == 0 || cc.length == 0) {
        UIAlertController *a =
            [UIAlertController alertControllerWithTitle:@"入力不足"
                                               message:@"引継ぎコードと確認コードを両方入力してください。"
                                        preferredStyle:UIAlertControllerStyleAlert];
        [a addAction:[UIAlertAction actionWithTitle:@"OK"
                                             style:UIAlertActionStyleDefault
                                           handler:nil]];
        [self presentViewController:a animated:YES completion:nil];
        return;
    }

    if (self.completion) self.completion(tc, cc);
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

@end
