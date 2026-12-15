local SMC_Common_Portal = {}
local GConst = require("Global/GlobalSystem/GameSettingSystem/GraphicsSettingConst")
SMC_Common_Portal.EPortalCreateResult = {
  Spawned = 1,
  InstanceNotFound = 2,
  TemplateNotFound = 3,
  InvalidPortalTableData = 4,
  CreateRejected = 5,
  ActorSpawnFailed = 6,
  Unloaded = 7
}
SMC_Common_Portal.EPortalTransmitPolicy = {Direct = 1, Loading = 2}
SMC_Common_Portal.RuntimePortalInstanceIDRangeSize = 1000
SMC_Common_Portal.DevicePerfLevelConfig = {
  [GConst.EDevicePerfLevel.VeryLow] = {
    TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
    SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly
  }
}
SMC_Common_Portal.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Direct,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DistanceBased,
      RealtimeEnterDistance = 2000,
      RealtimeExitDistance = 2100,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Direct,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DistanceBased,
      RealtimeEnterDistance = 2000,
      RealtimeExitDistance = 2100,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Direct,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DistanceBased,
      RealtimeEnterDistance = 2000,
      RealtimeExitDistance = 2100,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Direct,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DistanceBased,
      RealtimeEnterDistance = 2000,
      RealtimeExitDistance = 2100,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Direct,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DistanceBased,
      RealtimeEnterDistance = 2000,
      RealtimeExitDistance = 2100,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
      SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
      RealtimeEnterDistance = 400,
      RealtimeExitDistance = 400,
      NearVisibleRadius = 12000,
      CalcDistanceMaxNum = 20,
      RenderTargetWidth = 1024
    }
  },
  [-1] = {
    TransmitPolicy = SMC_Common_Portal.EPortalTransmitPolicy.Loading,
    SurfacePolicy = UE.ESPPortalSurfacePolicy.DefaultOnly,
    RealtimeEnterDistance = 400,
    RealtimeExitDistance = 400,
    NearVisibleRadius = 12000,
    CalcDistanceMaxNum = 20,
    RenderTargetWidth = 1024
  }
}
SMC_Common_Portal.PendingTeleportTimeout = 10
SMC_Common_Portal.TransmitTimeout = 60
return SMC_Common_Portal
