#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DACategoryViewController : UIViewController
- (instancetype)initWithCategoryName:(NSString *)name
                               items:(NSArray<NSDictionary *> *)items;
@end

NS_ASSUME_NONNULL_END
