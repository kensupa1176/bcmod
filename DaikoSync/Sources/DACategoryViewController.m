#import "DACategoryViewController.h"

// DASelectionStore の再宣言 (実体は DAMenuViewController.m)
@interface DASelectionStore : NSObject
+ (instancetype)sharedStore;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSNumber *> *pendingEdits;
- (void)setEditValue:(NSNumber *)value forKey:(NSString *)key;
- (void)removeEditForKey:(NSString *)key;
- (NSUInteger)editCount;
@end

// ---------------------------------------------------------------------------

@interface DACategoryViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, copy)   NSString *categoryName;
@property (nonatomic, strong) NSArray<NSDictionary *> *items;
@property (nonatomic, strong) UITableView *tableView;
@end

@implementation DACategoryViewController

- (instancetype)initWithCategoryName:(NSString *)name items:(NSArray<NSDictionary *> *)items {
    self = [super init];
    if (self) {
        _categoryName = name;
        _items = items;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.categoryName;
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds
                                                  style:UITableViewStyleInsetGrouped];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.dataSource = self;
    self.tableView.delegate   = self;
    [self.view addSubview:self.tableView];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];

    // 呼び出し元から渡された選択行へスクロール
    NSInteger row = self.view.tag;
    if (row >= 0 && row < (NSInteger)self.items.count) {
        NSIndexPath *ip = [NSIndexPath indexPathForRow:row inSection:0];
        [self.tableView scrollToRowAtIndexPath:ip
                              atScrollPosition:UITableViewScrollPositionTop
                                      animated:NO];
    }
}

// MARK: UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 1; }

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.items.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return @"編集する項目を選択";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"catcell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1
                                      reuseIdentifier:@"catcell"];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }

    NSDictionary *item = self.items[(NSUInteger)indexPath.row];
    cell.textLabel.text = item[@"name"];

    NSNumber *current = [DASelectionStore sharedStore].pendingEdits[item[@"key"]];
    cell.detailTextLabel.text = current ? current.stringValue : @"";

    return cell;
}

// MARK: UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    NSDictionary *item = self.items[(NSUInteger)indexPath.row];
    NSString *key  = item[@"key"];
    NSString *name = item[@"name"];
    NSNumber *max  = item[@"max"];

    NSNumber *existing = [DASelectionStore sharedStore].pendingEdits[key];
    NSString *current  = existing ? existing.stringValue : @"";

    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:name
                                            message:[NSString stringWithFormat:@"最大: %@", max]
                                     preferredStyle:UIAlertControllerStyleAlert];

    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.keyboardType   = UIKeyboardTypeNumberPad;
        tf.placeholder    = @"値を入力";
        tf.text           = current;
    }];

    UIAlertAction *ok = [UIAlertAction actionWithTitle:@"追加/更新"
                                                 style:UIAlertActionStyleDefault
                                               handler:^(UIAlertAction *action) {
        NSString *text = alert.textFields.firstObject.text ?: @"";
        NSInteger val  = text.integerValue;
        if (val < 0)            val = 0;
        if (val > max.integerValue) val = max.integerValue;
        [[DASelectionStore sharedStore] setEditValue:@(val) forKey:key];
        [tableView reloadRowsAtIndexPaths:@[indexPath]
                         withRowAnimation:UITableViewRowAnimationAutomatic];
    }];

    UIAlertAction *remove = [UIAlertAction actionWithTitle:@"削除"
                                                     style:UIAlertActionStyleDestructive
                                                   handler:^(UIAlertAction *action) {
        [[DASelectionStore sharedStore] removeEditForKey:key];
        [tableView reloadRowsAtIndexPaths:@[indexPath]
                         withRowAnimation:UITableViewRowAnimationAutomatic];
    }];

    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"キャンセル"
                                                     style:UIAlertActionStyleCancel
                                                   handler:nil];

    [alert addAction:ok];
    if (existing) [alert addAction:remove];
    [alert addAction:cancel];

    [self presentViewController:alert animated:YES completion:nil];
}

@end
