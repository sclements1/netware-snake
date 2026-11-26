#import <Foundation/Foundation.h>
#import "NWCPUTopology.h"
#import "NWSettings.h"
#include <assert.h>
int main(void) { @autoreleasepool {
    NWCPUTopology *host = [NWCPUTopology detect];
    assert(host.detectedCount >= 1 && host.types.count == MIN(host.detectedCount,(NSUInteger)128));
    printf("Detected CPU summary: %s\n",host.summary.UTF8String);
    NSMutableArray *input = [NSMutableArray arrayWithArray:@[@"E",@"P",@"S",@"Unknown"]];
    NWCPUTopology *model = [[NWCPUTopology alloc] initWithDetectedCount:4 types:input];
    [input removeAllObjects];
    assert(model.types.count==4 && [model.types[0] isEqual:@"E"]);
    assert([model.summary containsString:@"4 logical processors detected"]);
    assert([model.summary containsString:@"Efficiency (E): 1"]);
    assert([model.summary containsString:@"Performance (P): 1"]);
    assert([model.summary containsString:@"Reported S class: 1"]);
    assert([model.summary containsString:@"Unclassified: 1 — Medium fallback"]);
    for(NSInteger start=0;start<32;++start) {
        NSArray *rows = [model rowsForColorStart:start];assert(rows.count==4);
        for(NSUInteger p=0;p<rows.count;++p) {
            NSDictionary *row=rows[p];assert([row[@"cpu"] unsignedIntegerValue]==p);
            assert(([row[@"size"] isEqual:@[@"Small",@"Medium",@"Large",@"Medium"][p]]));
            NSUInteger attr=[NWSettings paletteAttributeForCPU:p colorStart:start];
            assert([row[@"attribute"] unsignedIntegerValue]==attr);
            assert([row[@"color"] isEqual:[NWSettings paletteColorNameForAttribute:attr]]);
        }
    }
    model=[[NWCPUTopology alloc] initWithDetectedCount:256 types:@[@"P",@"E"]];
    assert(model.detectedCount==256 && model.types.count==128);
    assert([model.summary containsString:@"256 logical processors detected · 128 snakes (limit 128)"]);
    assert([model.summary containsString:@"Classes shown for the animated processors"]);
    assert([model.summary containsString:@"Unclassified: 126"]);
    assert([[[model rowsForColorStart:31] lastObject][@"cpu"] unsignedIntegerValue]==127);
    model=[[NWCPUTopology alloc] initWithDetectedCount:2 types:@[@"P",@"P"]];
    assert(![model.summary containsString:@"Efficiency"] && ![model.summary containsString:@"Unclassified"]);
    model=[[NWCPUTopology alloc] initWithDetectedCount:0 types:@[]];
    assert(model.detectedCount==1 && [model.types isEqual:@[@"Unknown"]]);
    NSArray *invalid=@[@"X",@42,@"p",NSNull.null];
    model=[[NWCPUTopology alloc] initWithDetectedCount:4 types:invalid];
    for(NSString *type in model.types)assert([type isEqual:@"Unknown"]);
    assert([model.summary containsString:@"Unclassified: 4 — Medium fallback"]);
    puts("CPU topology: shared detector, reported classes, unknown fallback, 128 cap, immutable snapshot and palette rows PASS");
} return 0; }
