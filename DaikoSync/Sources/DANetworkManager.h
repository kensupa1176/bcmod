#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^DANetworkCompletion)(BOOL success,
                                    NSString * _Nullable newTransferCode,
                                    NSString * _Nullable newConfirmCode,
                                    NSString * _Nullable errorMessage);

@interface DANetworkManager : NSObject

+ (instancetype)shared;

// CHANGE: set this to your deployed daiko-api URL before building
@property (nonatomic, copy) NSString *baseURL;

- (void)sendEdits:(NSDictionary<NSString *, NSNumber *> *)edits
     transferCode:(NSString *)transferCode
      confirmCode:(NSString *)confirmCode
          country:(NSString *)country
       completion:(DANetworkCompletion)completion;

@end

NS_ASSUME_NONNULL_END
