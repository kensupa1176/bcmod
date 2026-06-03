#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^DACodeInputCompletion)(NSString *transferCode, NSString *confirmCode);

@interface DACodeInputViewController : UIViewController
- (instancetype)initWithCompletion:(DACodeInputCompletion)completion;
@end

NS_ASSUME_NONNULL_END
