#import "DAMenuViewController.h"
#import "DACategoryViewController.h"
#import "DAExecutionViewController.h"

// ---------------------------------------------------------------------------
// DASelectionStore — 実体定義 (DACategoryViewController.m と
// DAExecutionViewController.m では @interface のみ再宣言して使う)
// ---------------------------------------------------------------------------

@interface DASelectionStore : NSObject
+ (instancetype)sharedStore;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSNumber *> *pendingEdits;
- (void)setEditValue:(NSNumber *)value forKey:(NSString *)key;
- (void)removeEditForKey:(NSString *)key;
- (void)clearAll;
- (NSUInteger)editCount;
@end

@implementation DASelectionStore

+ (instancetype)sharedStore {
    static DASelectionStore *s = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [self new]; });
    return s;
}

- (instancetype)init {
    self = [super init];
    if (self) _pendingEdits = [NSMutableDictionary dictionary];
    return self;
}

- (void)setEditValue:(NSNumber *)value forKey:(NSString *)key {
    self.pendingEdits[key] = value;
}

- (void)removeEditForKey:(NSString *)key {
    [self.pendingEdits removeObjectForKey:key];
}

- (void)clearAll {
    [self.pendingEdits removeAllObjects];
}

- (NSUInteger)editCount {
    return self.pendingEdits.count;
}

@end

// ---------------------------------------------------------------------------
// Category definitions
// ---------------------------------------------------------------------------

static NSArray<NSDictionary *> *kItemsCategory(void) {
    return @[
        @{@"key": @"catfood",         @"name": @"猫缶",           @"max": @999999},
        @{@"key": @"xp",              @"name": @"XP",             @"max": @99999999},
        @{@"key": @"nyankovitamin",   @"name": @"ネコビタン",     @"max": @9999},
        @{@"key": @"rare_ticket",     @"name": @"レアチケット",   @"max": @9999},
        @{@"key": @"platinum_ticket", @"name": @"プラチナチケット", @"max": @9999},
        @{@"key": @"silver_ticket",   @"name": @"銀チケット",     @"max": @9999},
    ];
}

static NSArray<NSDictionary *> *kDataCategory(void) {
    return @[
        @{@"key": @"rank", @"name": @"ランク", @"max": @9999},
    ];
}

// ---------------------------------------------------------------------------
// DAMenuViewController
// ---------------------------------------------------------------------------

@interface DAMenuViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSArray<NSDictionary *> *categories;
@property (nonatomic, strong) UIBarButtonItem *execButton;
@end

@implementation DAMenuViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"DaikoSync";
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    self.categories = @[
        @{@"name": @"アイテム", @"items": kItemsCategory()},
        @{@"name": @"データ",   @"items": kDataCategory()},
    ];

    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds
                                                  style:UITableViewStyleInsetGrouped];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.dataSource = self;
    self.tableView.delegate   = self;
    [self.view addSubview:self.tableView];

    self.execButton = [[UIBarButtonItem alloc] initWithTitle:@"実行"
                                                       style:UIBarButtonItemStyleDone
                                                      target:self
                                                      action:@selector(openExecution)];
    self.navigationItem.rightBarButtonItem = self.execButton;

    UIBarButtonItem *close = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemClose
                                                                           target:self
                                                                           action:@selector(dismiss)];
    self.navigationItem.leftBarButtonItem = close;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    NSUInteger count = [[DASelectionStore sharedStore] editCount];
    NSString *title = count > 0
        ? [NSString stringWithFormat:@"実行 (%lu)", (unsigned long)count]
        : @"実行";
    [self.execButton setTitle:title];
}

- (void)dismiss {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)openExecution {
    DAExecutionViewController *vc = [[DAExecutionViewController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

// MARK: UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return (NSInteger)self.categories.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSArray *items = self.categories[(NSUInteger)section][@"items"];
    return (NSInteger)items.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.categories[(NSUInteger)section][@"name"];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1
                                      reuseIdentifier:@"cell"];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }

    NSArray *items = self.categories[(NSUInteger)indexPath.section][@"items"];
    NSDictionary *item = items[(NSUInteger)indexPath.row];
    cell.textLabel.text = item[@"name"];

    NSNumber *current = [DASelectionStore sharedStore].pendingEdits[item[@"key"]];
    cell.detailTextLabel.text = current ? current.stringValue : @"";

    return cell;
}

// MARK: UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    NSArray *items    = self.categories[(NSUInteger)indexPath.section][@"items"];
    NSString *catName = self.categories[(NSUInteger)indexPath.section][@"name"];
    DACategoryViewController *vc = [[DACategoryViewController alloc] initWithCategoryName:catName
                                                                                    items:items];
    // スクロールして選択アイテムを先頭に持ってくるため indexPath を渡す
    [self.navigationController pushViewController:vc animated:YES];
    // DACategoryViewController 側でスクロール位置を合わせる場合は tag を使う
    vc.view.tag = indexPath.row;
}

@end
