local SMC_BW_CollectionObject = {}
SMC_BW_CollectionObject.FlyLogicKey = ""
SMC_BW_CollectionObject.CollectSuccessLogicKey = ""
SMC_BW_CollectionObject.CollectFailedRestartKey = ""
SMC_BW_CollectionObject.LockLogicKey = ""
SMC_BW_CollectionObject.UnlocLogicKeyPrefix = ""
SMC_BW_CollectionObject.ServerLockState = -1
SMC_BW_CollectionObject.ServerUnlockState = -1
SMC_BW_CollectionObject.ServerUnlockLogicEvent = ""
SMC_BW_CollectionObject.AutoOperateLogicEvent = ""
SMC_BW_CollectionObject.AutoOperateFlyRange = 0
SMC_BW_CollectionObject.AutoOperateFlyNum = 0
SMC_BW_CollectionObject.DestroyState = -1
SMC_BW_CollectionObject.ExitInteractiveState = -1
SMC_BW_CollectionObject.LockState = -1
SMC_BW_CollectionObject.OperatedStartState = -1
SMC_BW_CollectionObject.FlyState = -1
SMC_BW_CollectionObject.OperatedState = -1
SMC_BW_CollectionObject.StartLockPickingStateID = -1
SMC_BW_CollectionObject.FlyTime = 0
SMC_BW_CollectionObject.ForceDestroyTime = 20
SMC_BW_CollectionObject.ExceedLimitTipsID = 0
SMC_BW_CollectionObject.PreloadAssetPath = ""
SMC_BW_CollectionObject.SpawnQueueSize = 1
SMC_BW_CollectionObject.DestroyQueueSize = 1
SMC_BW_CollectionObject.ModuleName = "CollectionObjectEditMode_"
SMC_BW_CollectionObject.EntityPoolSize = 50
SMC_BW_CollectionObject.LockDistance = 5000
SMC_BW_CollectionObject.VisibilitySafeDistance = 2500
SMC_BW_CollectionObject.SceneWidgetConfigID = 32
SMC_BW_CollectionObject.EnrichmentAreaCollectionPlaceIconID = 120
SMC_BW_CollectionObject.EnrichmentAreaNextTrackTipsID = 1012003008
SMC_BW_CollectionObject.EnrichmentAreaEmptyTipsID = 1012003009
SMC_BW_CollectionObject.OperateTimeoutTime = 5
SMC_BW_CollectionObject.MaxBlockCount = 64
SMC_BW_CollectionObject.DYNAMIC_BEGIN_UID = 1000000000
SMC_BW_CollectionObject.EnmCollectionStatus = {
  ECS_LOCK = 0,
  ECS_CAN_COLLECT = 1,
  ECS_COLLECTED = 2,
  ECS_DESTROYED = 3
}
SMC_BW_CollectionObject.EnmCollectionFromType = {
  ECOLLECT_FROM_GM = 0,
  ECOLLECT_FROM_TABLE = 1,
  ECOLLECT_FROM_COLLECTION = 2,
  ECOLLECT_FROM_BATTLE = 3,
  ECOLLECT_FROM_TASK = 4
}
SMC_BW_CollectionObject.EnmCollectionOP = {
  EN_COLLECTION_OP_MIN = 0,
  EN_COLLECTION_OP_COLLECT = 1,
  EN_COLLECTION_OP_DESTROY = 2,
  EN_COLLECTION_OP_MAX = 3
}
SMC_BW_CollectionObject.EnmCollectionType = {NORMAL = 0, CHEST = 1}
SMC_BW_CollectionObject.RedeemDescTransID = {
  [_SP.DataManager.DataEnumTypeConfig.StaminaType.Common] = 1020000012,
  [_SP.DataManager.DataEnumTypeConfig.StaminaType.IntelCenter] = 1890100010
}
SMC_BW_CollectionObject.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      NearLoadRadius = 6000,
      SkyNearLoadRadius = 12000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 60,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      NearLoadRadius = 5000,
      SkyNearLoadRadius = 10000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 60,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      NearLoadRadius = 3500,
      SkyNearLoadRadius = 8000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 40,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      NearLoadRadius = 3000,
      SkyNearLoadRadius = 7000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 30,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      NearLoadRadius = 2500,
      SkyNearLoadRadius = 6000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 30,
      StaticItemUpdateTime = 0.4
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      NearLoadRadius = 3000,
      SkyNearLoadRadius = 8000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 30,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      NearLoadRadius = 2500,
      SkyNearLoadRadius = 7000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 30,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      NearLoadRadius = 1500,
      SkyNearLoadRadius = 6000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 20,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      NearLoadRadius = 1300,
      SkyNearLoadRadius = 5000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 20,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      NearLoadRadius = 1000,
      SkyNearLoadRadius = 4000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 10,
      StaticItemUpdateTime = 0.35
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      NearLoadRadius = 6000,
      SkyNearLoadRadius = 12000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 30,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      NearLoadRadius = 5000,
      SkyNearLoadRadius = 10000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 30,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      NearLoadRadius = 4500,
      SkyNearLoadRadius = 8000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 25,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      NearLoadRadius = 4000,
      SkyNearLoadRadius = 7000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 20,
      StaticItemUpdateTime = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      NearLoadRadius = 3000,
      SkyNearLoadRadius = 4000,
      FarUnloadFactor = 1.2,
      CalcDistanceMaxNum = 20,
      StaticItemUpdateTime = 0.25
    }
  },
  [-1] = {
    NearLoadRadius = 3000,
    SkyNearLoadRadius = 8000,
    FarUnloadFactor = 1.2,
    CalcDistanceMaxNum = 20,
    StaticItemUpdateTime = 0.25
  }
}
SMC_BW_CollectionObject.EnmCollectionOperateResult = {
  SUCCESS = 0,
  EXCEED_LIMIT = 1059,
  SERVER_FAIL_1 = 2000,
  SERVER_FAIL_2 = 2001,
  NOT_EXISTS = 1050,
  INVALID_OP = 1051,
  INVALID_STATE = 1052
}
return SMC_BW_CollectionObject
