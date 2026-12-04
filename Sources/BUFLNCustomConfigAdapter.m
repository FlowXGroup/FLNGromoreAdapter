//
//  BUFLNCustomConfigAdapter.m
//

#import "BUFLNCustomConfigAdapter.h"
#import "BUFLNInitHelper.h"
#import <BUAdSDK/BUMPrivacyConfig.h>
#import <FLNAdSDK/FLNAdSDKManager.h>

@interface BUFLNCustomConfigAdapter ()
@property (nonatomic, strong) NSMutableDictionary *flnInitMetrics;
@end

@implementation BUFLNCustomConfigAdapter

- (instancetype)init {
    if (self = [super init]) {
        _flnInitMetrics = [@{ @"status" : @(NO), @"duration" : @(0) } mutableCopy];
    }
    return self;
}

- (BUMCustomAdapterVersion *)basedOnCustomAdapterVersion {
    return BUMCustomAdapterVersion1_1;
}

- (void)initializeAdapterWithConfiguration:(BUMSdkInitConfig *)initConfig {
    // 只落地 appId；SDK 初始化由各广告 load 前 ensureReadyForAdLoad 完成。
    [BUFLNInitHelper saveAppId:initConfig.appID];
}

- (NSString *)adapterVersion {
    return @"1.0.7";
}

- (NSString *)networkSdkVersion {
    return [FLNAdSDKManager sdkVersion] ?: @"";
}

- (NSMutableDictionary *)adnInitInfo {
    return self.flnInitMetrics;
}

- (void)didRequestAdPrivacyConfigUpdate:(NSDictionary *)config {
    id personal = config[(NSString *)kBUMPrivacyLimitPersonalAds];
    if ([personal respondsToSelector:@selector(integerValue)]) {
        // 0 不限制 / 1 限制，与 FLN personalizedEnable 一致。
        [BUFLNInitHelper savePersonalizedEnable:[personal integerValue]];
    }
    id motion = config[(NSString *)kBUMPrivacyMotionInfo];
    if ([motion respondsToSelector:@selector(integerValue)]) {
        // GroMore motion_info：0 不允许采集，1 允许。FLN sensorEnable：0 开，1 关。
        [BUFLNInitHelper saveSensorEnable:[motion integerValue] == 0 ? 1 : 0];
    }
}

- (void)didReceiveConfigUpdateRequest:(BUMUserConfig *)__unused config {
}

@end
