#import <Foundation/Foundation.h>

@interface YouTubeFetcher : NSObject

- (void)fetchVideoIds:(NSString*)title completion:(void(^)(NSArray<NSString*>* videoIds))completion;

@end
