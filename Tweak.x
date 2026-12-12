#import <UIKit/UIKit.h>
#import <version.h>

@interface UITextSelectionView : UIView
@end

#if __IPHONE_OS_VERSION_MAX_ALLOWED < 170000
@interface UITextSelectionDisplayInteraction : NSObject
@property (nonatomic, strong) UIView *cursorView;
@end
#endif

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wunguarded-availability-new"

static BOOL smoothCursorInsideUpdate;

static void SmoothCursorSlide(UIView *cursor, CGRect oldBounds, CGPoint oldCenter) {
    if (!cursor || CGRectIsEmpty(oldBounds))
        return;
    CGRect newBounds = cursor.bounds;
    CGPoint newCenter = cursor.center;
    if (CGRectEqualToRect(oldBounds, newBounds) && CGPointEqualToPoint(oldCenter, newCenter))
        return;
    [UIView performWithoutAnimation:^{
        cursor.bounds = oldBounds;
        cursor.center = oldCenter;
    }];
    [UIView animateWithDuration:0.2 animations:^{
        cursor.bounds = newBounds;
        cursor.center = newCenter;
    }];
}

%group iOS17

%hook UITextSelectionDisplayInteraction

- (void)_updateSelectionIfNeeded {
    if (smoothCursorInsideUpdate) {
        %orig;
        return;
    }
    smoothCursorInsideUpdate = YES;
    UIView *cursor = self.cursorView;
    CGRect oldBounds = cursor.bounds;
    CGPoint oldCenter = cursor.center;
    %orig;
    smoothCursorInsideUpdate = NO;
    SmoothCursorSlide(cursor, oldBounds, oldCenter);
}

- (void)_updateSelectionIfNeededResettingBlinkingAnimation:(id)reset {
    if (smoothCursorInsideUpdate) {
        %orig;
        return;
    }
    smoothCursorInsideUpdate = YES;
    UIView *cursor = self.cursorView;
    CGRect oldBounds = cursor.bounds;
    CGPoint oldCenter = cursor.center;
    %orig;
    smoothCursorInsideUpdate = NO;
    SmoothCursorSlide(cursor, oldBounds, oldCenter);
}

%end

%end

#pragma clang diagnostic pop

%group iOS13

%hook UITextSelectionView

- (id)dynamicCaret {
    return [self valueForKey:@"m_caretView"];
}

%end

%end

%group iOS12

%hook UITextSelectionView

- (void)updateSelectionRects {
    [UIView animateWithDuration:0.2 animations:^{
        %orig;
    }];
}

%end

%end

%ctor {
    if (IS_IOS_OR_NEWER(iOS_17_0)) {
        %init(iOS17);
    }
    if (IS_IOS_OR_NEWER(iOS_13_0)) {
        %init(iOS13);
    } else {
        %init(iOS12);
    }
}
