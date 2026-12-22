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
