#import "NWCPUTopology.h"
#import "NWSettings.h"
#import <IOKit/IOKitLib.h>

@implementation NWCPUTopology
- (instancetype)initWithDetectedCount:(NSUInteger)count types:(NSArray<NSString *> *)types {
    self = [super init];
    if (!self) return nil;
    _detectedCount = MAX((NSUInteger)1, count);
    NSMutableArray *normalized = [NSMutableArray new];
    for (NSUInteger p = 0; p < MIN((NSUInteger)128, _detectedCount); ++p) {
        id type = p < types.count ? types[p] : nil;
        [normalized addObject:[type isKindOfClass:NSString.class] &&
            [@[ @"E", @"P", @"S" ] containsObject:type] ? [type copy] : @"Unknown"];
    }
    _types = [normalized copy];
    return self;
}
+ (instancetype)detect {
    NSUInteger count = MAX((NSUInteger)1, NSProcessInfo.processInfo.processorCount);
    NSMutableArray *types = [NSMutableArray new];
    for (NSUInteger p = 0; p < MIN((NSUInteger)128, count); ++p) [types addObject:@"Unknown"];
    io_registry_entry_t cpus = IORegistryEntryFromPath(kIOMainPortDefault, "IODeviceTree:/cpus");
    io_iterator_t iterator = 0;
    if (cpus && IORegistryEntryGetChildIterator(cpus, kIODeviceTreePlane, &iterator) == KERN_SUCCESS) {
        io_registry_entry_t cpu;
        while ((cpu = IOIteratorNext(iterator))) {
            CFMutableDictionaryRef raw = NULL;
            if (IORegistryEntryCreateCFProperties(cpu, &raw, kCFAllocatorDefault, 0) == KERN_SUCCESS) {
                NSDictionary *properties = CFBridgingRelease(raw);
                NSNumber *index = properties[@"logical-cpu-id"];
                id value = properties[@"cluster-type"];
                NSString *type = [value isKindOfClass:NSData.class]
                    ? [[NSString alloc] initWithData:value encoding:NSUTF8StringEncoding]
                    : ([value isKindOfClass:NSString.class] ? value : nil);
                NSMutableCharacterSet *trim = [NSCharacterSet.controlCharacterSet mutableCopy];
                [trim formUnionWithCharacterSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
                type = [[type stringByTrimmingCharactersInSet:trim] uppercaseString];
                if ([index isKindOfClass:NSNumber.class] && index.unsignedIntegerValue < types.count &&
                    [@[ @"E", @"P", @"S" ] containsObject:type]) types[index.unsignedIntegerValue] = type;
            }
            IOObjectRelease(cpu);
        }
        IOObjectRelease(iterator);
    }
    if (cpus) IOObjectRelease(cpus);
    return [[self alloc] initWithDetectedCount:count types:types];
}
- (NSString *)summary {
    NSMutableArray *lines = [NSMutableArray arrayWithObject:[NSString stringWithFormat:
        @"%lu logical processors detected · %lu snakes%@", (unsigned long)_detectedCount,
        (unsigned long)_types.count, _detectedCount > 128 ? @" (limit 128)" : @""]];
    NSArray *keys = @[ @"E", @"P", @"S", @"Unknown" ];
    NSArray *names = @[ @"Efficiency (E)", @"Performance (P)", @"Reported S class", @"Unclassified" ];
    NSArray *sizes = @[ @"Small", @"Medium", @"Large", @"Medium fallback" ];
    NSMutableArray *groups = [NSMutableArray new];
    for (NSUInteger i = 0; i < keys.count; ++i) {
        NSUInteger count = 0;
        for (NSString *type in _types) if ([type isEqual:keys[i]]) ++count;
        if (count) [groups addObject:[NSString stringWithFormat:@"%@: %lu — %@", names[i],
            (unsigned long)count, sizes[i]]];
    }
    if (_detectedCount > 128) [lines addObject:@"Classes shown for the animated processors:"];
    [lines addObject:[groups componentsJoinedByString:@" · "]];
    return [lines componentsJoinedByString:@"\n"];
}
- (NSArray<NSDictionary<NSString *, id> *> *)rowsForColorStart:(NSInteger)colorStart {
    NSMutableArray *rows = [NSMutableArray new];
    for (NSUInteger p = 0; p < _types.count; ++p) {
        NSString *type = _types[p];
        NSString *kind = [type isEqual:@"E"] ? @"Efficiency (E)" : [type isEqual:@"P"] ? @"Performance (P)" :
            [type isEqual:@"S"] ? @"Reported S class" : @"Unclassified";
        NSString *size = [type isEqual:@"E"] ? @"Small" : [type isEqual:@"S"] ? @"Large" : @"Medium";
        NSUInteger attribute = [NWSettings paletteAttributeForCPU:p colorStart:colorStart];
        [rows addObject:@{ @"cpu": @(p), @"classification": kind, @"size": size,
            @"color": [NWSettings paletteColorNameForAttribute:attribute], @"attribute": @(attribute) }];
    }
    return rows;
}
@end
