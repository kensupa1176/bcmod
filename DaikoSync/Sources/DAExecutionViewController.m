#import "DAExecutionViewController.h"
#import "DANetworkManager.h"
#import "DACodeInputViewController.h"
#import "DAResultViewController.h"

// DASelectionStore の再宣言 (実体は DAMenuViewController.m)
@interface DASelectionStore : NSObject
+ (instancetype)sharedStore;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSNumber *> *pendingEdits;
- (void)clearAll;
- (NSUInteger)editCount;
@end

// ---------------------------------------------------------------------------

static NSDictionary<NSString *, NSString *> *kKeyToDisplayName(void) {
    return @{
        @"catfood":         @"猫缶",
        @"xp":              @"XP",
        @"nyankovitamin":   @"ネコビタン",
        @"rare_ticket":     @"レアチケット",
        @"platinum_ticket": @"プラチナチケット",
        @"silver_ticket":   @"銀チケット",
        @"rank":            @"ランク",
    };
}

// ---------------------------------------------------------------------------

@interface DAExecutionViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView     *tableView;
@property (nonatomic, strong) NSArray<NSString *> *sortedKeys;
@end

@implementation DAExecutionViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"引継ぎ実行";
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds
                                                  style:UITableViewStyleInsetGrouped];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.dataSource = self;
    self.tableView.delegate   = self;
    [self.view addSubview:self.tableView];

    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"実行"
                                         style:UIBarButtonItemStyleDone
                                        target:self
                                        action:@selector(executeTransfer)];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.sortedKeys = [[[DASelectionStore sharedStore].pendingEdits allKeys]
                       sortedArrayUsingSelector:@selector(compare:)];
    [self.tableView reloadData];
}

- (void)executeTransfer {
    if ([[DASelectionStore sharedStore] editCount] == 0) {
        [self showAlert:@"編集項目なし" message:@"カテゴリから編集する項目を追加してください。"];
        return;
    }

    DACodeInputViewController *codeVC =
        [[DACodeInputViewController alloc] initWithCompletion:^(NSString *tc, NSString *cc) {
            [self dismissViewControllerAnimated:YES completion:^{
                [self doExecuteWithTransferCode:tc confirmCode:cc];
            }];
        }];
    UINavigationController *nav =
        [[UINavigationController alloc] initWithRootViewController:codeVC];
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)doExecuteWithTransferCode:(NSString *)tc confirmCode:(NSString *)cc {
    UIAlertController *progress =
        [UIAlertController alertControllerWithTitle:@"実行中..."
                                            message:@"サーバーに接続しています。"
                                     preferredStyle:UIAlertControllerStyleAlert];
    [self presentViewController:progress animated:YES completion:nil];

    NSDictionary *edits = [NSDictionary dictionaryWithDictionary:
                           [DASelectionStore sharedStore].pendingEdits];

    [[DANetworkManager shared] sendEdits:edits
                            transferCode:tc
                             confirmCode:cc
                                 country:@"jp"
                              completion:^(BOOL success,
                                          NSString *newTC,
                                          NSString *newCC,
                                          NSString *errorMsg) {
        [progress dismissViewControllerAnimated:YES completion:^{
            if (success) {
                [[DASelectionStore sharedStore] clearAll];
            }
            DAResultViewController *result =
                [[DAResultViewController alloc] initWithSuccess:success
                                                newTransferCode:newTC
                                                 newConfirmCode:newCC
                                                        message:errorMsg ?: @""];
            [self.navigationController pushViewController:result animated:YES];
        }];
    }];
}

// MARK: UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return (NSInteger)self.sortedKeys.count;
    return 1; // "クリア" ボタン行
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return section == 0 ? @"編集リスト" : nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 1) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                       reuseIdentifier:nil];
        cell.textLabel.text      = @"リストをクリア";
        cell.textLabel.textColor = [UIColor systemRedColor];
        cell.textLabel.textAlignment = NSTextAlignmentCenter;
        return cell;
    }

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"editcell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1
                                      reuseIdentifier:@"editcell"];
    }

    NSString *key   = self.sortedKeys[(NSUInteger)indexPath.row];
    NSNumber *value = [DASelectionStore sharedStore].pendingEdits[key];
    cell.textLabel.text       = kKeyToDisplayName()[key] ?: key;
    cell.detailTextLabel.text = value.stringValue ?: @"-";
    return cell;
}

// MARK: UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 1) {
        [[DASelectionStore sharedStore] clearAll];
        self.sortedKeys = @[];
        [self.tableView reloadData];
    }
}

// MARK: helpers

- (void)showAlert:(NSString *)title message:(NSString *)msg {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:title
                                                               message:msg
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK"
                                          style:UIAlertActionStyleDefault
                                        handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

@end
