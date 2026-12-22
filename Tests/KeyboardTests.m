#import "../Sources/Global.m"
#include <assert.h>

@interface FakeLighting : NSObject <KeyboardLighting>
@property BOOL external;
@property double timeout;
@property int writes;
@property int failedRestores;
@property BOOL changed;
@end
@implementation FakeLighting
- (NSArray *)copyKeyboardBacklightIDs { return @[@1]; }
- (BOOL)isKeyboardBuiltIn:(uint64_t)keyboard { return !self.external; }
- (double)idleDimTimeForKeyboard:(uint64_t)keyboard { return self.timeout; }
- (BOOL)setIdleDimTime:(double)value forKeyboard:(uint64_t)keyboard {
  self.writes++;
  if (value == 0 && self.failedRestores > 0) {
    self.failedRestores--;
    return NO;
  }
  self.timeout = self.changed ? 30 : value;
  return YES;
}
@end

int main(void) {
  @autoreleasepool {
    FakeLighting *client = [FakeLighting new];
    client.external = YES;
    assert(!refreshKeyboard(client, 1) && client.writes == 0);
    client.external = NO;
    client.timeout = 30;
    assert(!refreshKeyboard(client, 1) && client.writes == 0);
    client.timeout = 0;
    assert(refreshKeyboard(client, 1) && client.timeout == 0 && client.writes == 2);
    client.failedRestores = 1;
    assert(refreshKeyboard(client, 1) && client.timeout == 0 && client.writes == 5);
    client.changed = YES;
    assert(!refreshKeyboard(client, 1) && client.timeout == 30 && client.writes == 6);
    puts("PASS keyboard selection, timeout restoration, retry and concurrent changes");
  }
}
