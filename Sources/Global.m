#import <AppKit/AppKit.h>
#import <dlfcn.h>
@interface NSTouchBar (Global)
+ (void)presentSystemModalTouchBar:(NSTouchBar *)bar
                         placement:(NSInteger)p
          systemTrayItemIdentifier:(NSString *)identifier;
+ (void)dismissSystemModalTouchBar:(NSTouchBar *)bar;
@end
@interface NSTouchBarItem (Tray)
+ (void)addSystemTrayItem:(NSTouchBarItem *)item;
+ (void)removeSystemTrayItem:(NSTouchBarItem *)item;
@end
static void (*presence)(NSString *, BOOL);
BOOL installTray(NSTouchBarItem *item) {
  void *lib = dlopen(
      "/System/Library/PrivateFrameworks/DFRFoundation.framework/DFRFoundation",
      RTLD_NOW);
  if (!lib)
    return NO;
  presence = dlsym(lib, "DFRElementSetControlStripPresenceForIdentifier");
  if (!presence ||
      ![NSTouchBar respondsToSelector:@selector
                   (presentSystemModalTouchBar:
                                     placement:systemTrayItemIdentifier:)] ||
      ![NSTouchBar respondsToSelector:@selector(dismissSystemModalTouchBar:)] ||
      ![NSTouchBarItem respondsToSelector:@selector(addSystemTrayItem:)] ||
      ![NSTouchBarItem respondsToSelector:@selector(removeSystemTrayItem:)])
    return NO;
  [NSTouchBarItem addSystemTrayItem:item];
  presence(item.identifier, YES);
  return YES;
}
void showBar(NSTouchBar *bar, NSTouchBarItem *item) {
  [NSTouchBar presentSystemModalTouchBar:bar
                               placement:1
                systemTrayItemIdentifier:item.identifier];
}
void hideBar(NSTouchBar *bar) { [NSTouchBar dismissSystemModalTouchBar:bar]; }
void removeTray(NSTouchBarItem *item) {
  if (presence) {
    presence(item.identifier, NO);
    [NSTouchBarItem removeSystemTrayItem:item];
  }
}
static void *displayLibrary(void) {
  static void *lib;
  if (!lib)
    lib = dlopen("/System/Library/PrivateFrameworks/DisplayServices.framework/"
                 "DisplayServices",
                 RTLD_NOW);
  return lib;
}
float brightness(void) {
  void *lib = displayLibrary();
  if (!lib)
    return -1;
  int (*readLight)(CGDirectDisplayID, float *) =
      dlsym(lib, "DisplayServicesGetBrightness");
  float value = 0;
  if (!readLight || readLight(CGMainDisplayID(), &value))
    return -1;
  return value;
}
BOOL setLight(float value) {
  void *lib = displayLibrary();
  if (!lib)
    return NO;
  int (*writeLight)(CGDirectDisplayID, float) =
      dlsym(lib, "DisplayServicesSetBrightness");
  return writeLight &&
         writeLight(CGMainDisplayID(), fmaxf(.05, fminf(1, value))) == 0;
}

@protocol KeyboardLighting <NSObject>
- (NSArray<NSNumber *> *)copyKeyboardBacklightIDs;
- (BOOL)isKeyboardBuiltIn:(uint64_t)keyboard;
- (double)idleDimTimeForKeyboard:(uint64_t)keyboard;
- (BOOL)setIdleDimTime:(double)seconds forKeyboard:(uint64_t)keyboard;
@end

// TouchBarServer re-arms its own idle timer when the keyboard timeout changes.
// Only refresh from Never (0). Never replace a user's finite keyboard timeout.
static BOOL refreshKeyboard(id<KeyboardLighting> client, uint64_t keyboard) {
  if (![client isKeyboardBuiltIn:keyboard] || [client idleDimTimeForKeyboard:keyboard] != 0)
    return NO;
  if (![client setIdleDimTime:59 forKeyboard:keyboard])
    return NO;

  // Keep the two writes synchronous. Retry a failed restore only while our
  // temporary value is still current.
  for (int attempt = 0; attempt < 3; ++attempt) {
    double current = [client idleDimTimeForKeyboard:keyboard];
    if (current != 59)
      return current == 0;
    [client setIdleDimTime:0 forKeyboard:keyboard];
  }
  return [client idleDimTimeForKeyboard:keyboard] == 0;
}

BOOL refreshTouchBarIdleTimer(void) {
  static Class keyboardClass;
  static dispatch_once_t once;
  dispatch_once(&once, ^{
    if (dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness",
               RTLD_LAZY))
      keyboardClass = NSClassFromString(@"KeyboardBrightnessClient");
  });
  id<KeyboardLighting> client = [keyboardClass new];
  if (![client respondsToSelector:@selector(copyKeyboardBacklightIDs)] ||
      ![client respondsToSelector:@selector(isKeyboardBuiltIn:)] ||
      ![client respondsToSelector:@selector(idleDimTimeForKeyboard:)] ||
      ![client respondsToSelector:@selector(setIdleDimTime:forKeyboard:)])
    return NO;
  for (NSNumber *identifier in [client copyKeyboardBacklightIDs]) {
    if (refreshKeyboard(client, identifier.unsignedLongLongValue))
      return YES;
  }
  return NO;
}
