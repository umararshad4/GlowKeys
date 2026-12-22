#import <AppKit/AppKit.h>
BOOL installTray(NSTouchBarItem *_Nonnull item);
void showBar(NSTouchBar *_Nonnull bar, NSTouchBarItem *_Nonnull item);
void hideBar(NSTouchBar *_Nonnull bar);
void removeTray(NSTouchBarItem *_Nonnull item);
float brightness(void);
BOOL setLight(float value);
BOOL refreshTouchBarIdleTimer(void);
