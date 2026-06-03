#import "DANetworkManager.h"

@implementation DANetworkManager

+ (instancetype)shared {
    static DANetworkManager *s = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [self new]; });
    return s;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        // CHANGE: replace with your deployed daiko-api URL
        _baseURL = @"http://localhost:8000";
    }
    return self;
}

- (void)sendEdits:(NSDictionary<NSString *, NSNumber *> *)edits
     transferCode:(NSString *)transferCode
      confirmCode:(NSString *)confirmCode
          country:(NSString *)country
       completion:(DANetworkCompletion)completion {

    NSURL *url = [NSURL URLWithString:[self.baseURL stringByAppendingString:@"/transfer"]];
    if (!url) {
        completion(NO, nil, nil, @"無効なサーバーURLです");
        return;
    }

    NSMutableArray *editArray = [NSMutableArray array];
    [edits enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSNumber *value, BOOL *stop) {
        [editArray addObject:@{@"key": key, @"value": value}];
    }];

    NSDictionary *body = @{
        @"transfer_code": transferCode,
        @"confirm_code":  confirmCode,
        @"country":       country,
        @"edits":         editArray,
    };

    NSData *bodyData = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
    if (!bodyData) {
        completion(NO, nil, nil, @"リクエストの生成に失敗しました");
        return;
    }

    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url
                                                       cachePolicy:NSURLRequestReloadIgnoringLocalCacheData
                                                   timeoutInterval:30.0];
    req.HTTPMethod = @"POST";
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    req.HTTPBody = bodyData;

    NSURLSessionDataTask *task =
        [[NSURLSession sharedSession] dataTaskWithRequest:req
                                       completionHandler:^(NSData *data,
                                                           NSURLResponse *response,
                                                           NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                completion(NO, nil, nil, error.localizedDescription);
                return;
            }

            NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
            NSDictionary *json = data ?
                [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;

            if (http.statusCode == 200 && json) {
                BOOL success = [json[@"success"] boolValue];
                completion(success,
                           json[@"new_transfer_code"],
                           json[@"new_confirm_code"],
                           json[@"message"] ?: @"");
            } else {
                NSString *detail = json[@"detail"] ?: @"サーバーエラーが発生しました";
                completion(NO, nil, nil, detail);
            }
        });
    }];
    [task resume];
}

@end
