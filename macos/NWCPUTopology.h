#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/* A read-only snapshot using the same logical CPU ordering as Modern mode.
   Only the first 128 CPUs are classified/animated; detectedCount retains the
   complete host count. Missing/unsupported classifications remain Unknown. */
@interface NWCPUTopology : NSObject
@property(nonatomic, readonly) NSUInteger detectedCount;
@property(nonatomic, readonly, copy) NSArray<NSString *> *types;
+ (instancetype)detect;
- (instancetype)initWithDetectedCount:(NSUInteger)count
                              types:(NSArray<NSString *> *)types NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
- (NSString *)summary;
- (NSArray<NSDictionary<NSString *, id> *> *)rowsForColorStart:(NSInteger)colorStart;
@end

NS_ASSUME_NONNULL_END
