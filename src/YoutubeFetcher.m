#import "YoutubeFetcher.h"

@implementation YouTubeFetcher

- (void)fetchVideoIds:(NSString*)title completion:(void(^)(NSArray<NSString*>* videoIds))completion {
  
  title = [title stringByReplacingOccurrencesOfString:@" " withString:@"%20"];
  title = [title stringByReplacingOccurrencesOfString:@"?" withString:@"%20"];
  title = [title stringByReplacingOccurrencesOfString:@".mp4" withString:@"%20"];
  NSString* urlString = [NSString stringWithFormat:@"https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&q=%@&maxResults=5&key=AIzaSyD13KdlZXzJndcraDX0yhjyQ9zArtGqWdA", title];
  NSURL* url = [NSURL URLWithString:urlString];
  
  // [urlString writeToFile:@"/Users/christian/Downloads/test.txt" atomically:YES encoding:NSUTF8StringEncoding error:nil];

  if (!url) {
    NSLog(@"Invalid URL string.");
    return;
  }
  
  NSMutableURLRequest* request =[NSMutableURLRequest requestWithURL:url];
  [request setHTTPMethod:@"GET"];
  
  NSURLSession* session = [NSURLSession sharedSession];
  NSURLSessionDataTask* task = [session dataTaskWithRequest:request 
                                          completionHandler:^(NSData* data, NSURLResponse* response, NSError* error) {
    
    if (error) {
      NSLog(@"Network error: %@", error.localizedDescription);
      return;
    }
    
    if (!data) {
      NSLog(@"No data received.");
      return;
    }
    
    NSError* jsonError = nil;
    NSDictionary* jsonResponse = [NSJSONSerialization JSONObjectWithData:data 
                                                                 options:0 
                                                                   error:&jsonError];
    
    if (jsonError) {
      NSLog(@"JSON Parsing error: %@", jsonError.localizedDescription);
      return;
    }
    
    if (jsonResponse[@"error"]) {
      NSLog(@"API Error: %@", jsonResponse[@"error"]);
      return;
    }
    
    NSArray* items = jsonResponse[@"items"];
    NSMutableArray<NSString*>* videoIds =[NSMutableArray array];
    
    for (NSDictionary* item in items) {
      NSDictionary* idDictionary = item[@"id"];
      NSString* videoId = idDictionary[@"videoId"];
      
      if (videoId) {
        [videoIds addObject:videoId];
      }
    }
    
    NSLog(@"Found %lu videos.", (unsigned long)videoIds.count);
    for (NSString* vId in videoIds) {
      NSLog(@"Video ID: %@", vId);
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
      completion(videoIds);
    });
  }];
  
  [task resume];
}

@end