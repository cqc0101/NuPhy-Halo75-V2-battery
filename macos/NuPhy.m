#import <Foundation/Foundation.h>
#import <IOKit/hid/IOHIDManager.h>
#import <dlfcn.h>
#include <assert.h>

typedef struct { int stage, level; bool charging; double start; } Frame;
static bool decode(Frame *f,int usage,double now) {
    if(now-f->start>0.8) f->stage=0;
    if(usage==15){ *f=(Frame){1,0,true,now}; return false; }
    if(usage==7){ *f=(Frame){2,0,f->stage==1,now}; return false; }
    if(f->stage==2 && usage>=8 && usage<=14){
        f->level=(usage-8)*16;
        f->stage=3;
    } else if(f->stage==3 && usage>=16 && usage<=31){
        f->level+=usage-16;
        f->stage=4;
    } else {
        bool ready=f->stage==4 && usage==0 && f->level<=100;
        f->stage=0;
        return ready;
    }
    return false;
}
static Frame frame;
static CFTypeRef source;
static double last;
static int (*createSource)(CFTypeRef *);
static int (*updateSource)(CFTypeRef,CFDictionaryRef);
static void (*releaseSource)(CFTypeRef);
static void clearSource(void){
    if(source){releaseSource(source);source=NULL;}
    frame=(Frame){0};
}
static void report(void *ctx,IOReturn status,void *sender,IOHIDReportType type,uint32_t id,uint8_t *data,CFIndex length){
    if(status || id!=3 || length!=3 || data[0]!=3) return;
    @autoreleasepool {
        double now=CFAbsoluteTimeGetCurrent();
        if(!decode(&frame,data[1]+256*data[2],now))return;
        last=now;
        printf("NuPhy Halo75 V2  %d%%  %s\n",frame.level,frame.charging?"充电中":"电池供电或充电已结束");
        if(!createSource || !updateSource || !releaseSource || (!source && createSource(&source)))return;
        NSDictionary *details=@{@"Name":@"NuPhy Halo75 V2",@"Type":@"Accessory Source",
          @"Transport Type":@"USB",@"Accessory Category":@"Keyboard",
          @"Accessory Identifier":@"E34819EB-C688-4BA6-9430-4DE6704C9CAE",
          @"Vendor ID":@0x19f5,@"Product ID":@0x3247,@"Max Capacity":@100,
          @"Current Capacity":@(frame.level),@"Is Present":@YES,@"Is Charging":@(frame.charging),
          @"Power Source State":frame.charging?@"AC Power":@"Battery Power"};
        if(updateSource(source,(__bridge CFDictionaryRef)details)){
            puts("系统电池发布失败");clearSource();
        }
    }
}
static void removed(void *ctx,IOReturn status,void *sender,IOHIDDeviceRef device){clearSource();}
int main(int argc,char **argv){
    if(argc==2 && !strcmp(argv[1],"--test")){
        for(int i=0;i<=100;i++)for(int c=0;c<2;c++){
            Frame f={0};
            if(c)assert(!decode(&f,15,1));
            assert(!decode(&f,7,1.05));assert(!decode(&f,8+i/16,1.1));
            assert(!decode(&f,16+i%16,1.15));assert(decode(&f,0,1.2));
            assert(f.level==i && f.charging==c);
        }
        Frame f={0};
        decode(&f,7,1); decode(&f,14,1.1);decode(&f,31,1.2);assert(!decode(&f,0,1.3));
        decode(&f,7,2); decode(&f,8,2.1);decode(&f,18,2.2);assert(!decode(&f,0,4));
        puts("202 valid samples and invalid frames passed");return 0;
    }
    @autoreleasepool {
        setbuf(stdout,NULL);
        createSource=dlsym(RTLD_DEFAULT,"IOPSCreatePowerSource");
        updateSource=dlsym(RTLD_DEFAULT,"IOPSSetPowerSourceDetails");
        releaseSource=dlsym(RTLD_DEFAULT,"IOPSReleasePowerSource");
        IOHIDManagerRef manager=IOHIDManagerCreate(NULL,0);
        NSDictionary *match=@{@"VendorID":@0x19f5,@"ProductID":@0x3247,@"Product":@"NuPhy Halo75 V2 Dongle",@"DeviceUsagePage":@12,@"DeviceUsage":@1};
        IOHIDManagerSetDeviceMatching(manager,(__bridge CFDictionaryRef)match);
        IOHIDManagerRegisterInputReportCallback(manager,report,NULL);
        IOHIDManagerRegisterDeviceRemovalCallback(manager,removed,NULL);
        IOHIDManagerScheduleWithRunLoop(manager,CFRunLoopGetCurrent(),kCFRunLoopDefaultMode);
        IOReturn err=IOHIDManagerOpen(manager,0);
        if(err){printf("打开失败 %x，请检查输入监控权限。\n",err);return 1;}
        NSSet *devices=CFBridgingRelease(IOHIDManagerCopyDevices(manager));
        printf("已匹配 %lu 个接收器，等待 2.4G 电量上报。Ctrl+C 退出。\n",(unsigned long)devices.count);
        if(argc==2 && !strcmp(argv[1],"--check"))return devices.count?0:2;
        for(;;) @autoreleasepool {
            CFRunLoopRunInMode(kCFRunLoopDefaultMode,2,false);
            if(source && CFAbsoluteTimeGetCurrent()-last>65)clearSource();
        }
    }
}
