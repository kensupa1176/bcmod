#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DAResultViewController : UIViewController
- (instancetype)initWithSuccess:(BOOL)success
                newTransferCode:(nullable NSString *)transferCode
                 newConfirmCode:(nullable NSString *)confirmCode
                        message:(NSString *)message;
@end

NS_ASSUME_NONNULL_END
