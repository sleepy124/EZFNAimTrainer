#import <UIKit/UIKit.h>

@interface EZFTargetView : UIView
@property (nonatomic, strong) UILabel *scoreLabel;
@property (nonatomic, strong) UILabel *infoLabel;
@property (nonatomic) NSInteger score;
@property (nonatomic) NSInteger shots;
@property (nonatomic, strong) UIView *target;
@end

@implementation EZFTargetView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;

    self.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1.0];

    self.scoreLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 50, frame.size.width - 40, 36)];
    self.scoreLabel.textColor = UIColor.whiteColor;
    self.scoreLabel.font = [UIFont boldSystemFontOfSize:24];
    self.scoreLabel.textAlignment = NSTextAlignmentCenter;
    [self addSubview:self.scoreLabel];

    self.infoLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 90, frame.size.width - 40, 28)];
    self.infoLabel.textColor = [UIColor colorWithWhite:0.8 alpha:1.0];
    self.infoLabel.font = [UIFont systemFontOfSize:15];
    self.infoLabel.textAlignment = NSTextAlignmentCenter;
    self.infoLabel.text = @"Tap the target to practice accuracy";
    [self addSubview:self.infoLabel];

    self.target = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 54, 54)];
    self.target.backgroundColor = [UIColor systemRedColor];
    self.target.layer.cornerRadius = 27;
    self.target.layer.borderWidth = 4;
    self.target.layer.borderColor = UIColor.whiteColor.CGColor;
    [self addSubview:self.target];

    [self updateScore];
    [self moveTarget];
    return self;
}

- (void)updateScore {
    self.scoreLabel.text = [NSString stringWithFormat:@"Hits: %ld   Attempts: %ld",
                            (long)self.score, (long)self.shots];
}

- (void)moveTarget {
    CGFloat w = MAX(54, self.bounds.size.width);
    CGFloat h = MAX(54, self.bounds.size.height);
    CGFloat x = arc4random_uniform((uint32_t)MAX(1, (int)(w - 54)));
    CGFloat minY = 145;
    CGFloat rangeY = MAX(1, (int)(h - minY - 70));
    CGFloat y = minY + arc4random_uniform((uint32_t)rangeY);
    self.target.center = CGPointMake(x + 27, y + 27);
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.scoreLabel.frame = CGRectMake(20, 50, self.bounds.size.width - 40, 36);
    self.infoLabel.frame = CGRectMake(20, 90, self.bounds.size.width - 40, 28);
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *touch = touches.anyObject;
    CGPoint point = [touch locationInView:self];
    self.shots += 1;

    if (CGRectContainsPoint(self.target.frame, point)) {
        self.score += 1;
        self.infoLabel.text = @"Nice hit!";
        [self moveTarget];
    } else {
        self.infoLabel.text = @"Miss — try again";
    }
    [self updateScore];
}

@end

@interface EZFTrainerController : UIViewController
@end

@implementation EZFTrainerController

- (void)loadView {
    self.view = [[EZFTargetView alloc] initWithFrame:UIScreen.mainScreen.bounds];
}

@end

static void EZFShowTrainer(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = UIApplication.sharedApplication.keyWindow;
        if (!window || window.rootViewController.presentedViewController) return;

        EZFTrainerController *trainer = [EZFTrainerController new];
        trainer.modalPresentationStyle = UIModalPresentationFullScreen;
        [window.rootViewController presentViewController:trainer animated:YES completion:nil];
    });
}

%ctor {
    @autoreleasepool {
        [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                          object:nil
                                                           queue:NSOperationQueue.mainQueue
                                                      usingBlock:^(__unused NSNotification *note) {
            static dispatch_once_t onceToken;
            dispatch_once(&onceToken, ^{
                EZFShowTrainer();
            });
        }];
    }
}
