local SMC_BW_NPCMonster = {}
local ModuleType = _SP.CommonDefine.ModuleType
SMC_BW_NPCMonster.FindNearByRegionRange = 12800
SMC_BW_NPCMonster.MainModuleConfig = {
  [ModuleType.Story] = {
    MonsterLoadDistance = 9000,
    MonsterUnloadDistance = 10000,
    MonsterAlertResetDistance = 3000,
    MonsterTickDistance = 4000
  }
}
SMC_BW_NPCMonster.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      MonsterLoadDistance = 9000,
      MonsterUnloadDistance = 10000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      MonsterLoadDistance = 9000,
      MonsterUnloadDistance = 10000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      MonsterLoadDistance = 9000,
      MonsterUnloadDistance = 10000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      MonsterLoadDistance = 8000,
      MonsterUnloadDistance = 9000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      MonsterLoadDistance = 7000,
      MonsterUnloadDistance = 8000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      MonsterLoadDistance = 3500,
      MonsterUnloadDistance = 4000,
      MonsterAlertResetDistance = 1500,
      MonsterTickDistance = 2000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      MonsterLoadDistance = 3000,
      MonsterUnloadDistance = 3500,
      MonsterAlertResetDistance = 1500,
      MonsterTickDistance = 2000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      MonsterLoadDistance = 2500,
      MonsterUnloadDistance = 3000,
      MonsterAlertResetDistance = 1500,
      MonsterTickDistance = 2000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      MonsterLoadDistance = 2000,
      MonsterUnloadDistance = 2500,
      MonsterAlertResetDistance = 1500,
      MonsterTickDistance = 2000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      MonsterLoadDistance = 1000,
      MonsterUnloadDistance = 1500,
      MonsterAlertResetDistance = 1000,
      MonsterTickDistance = 2000
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      MonsterLoadDistance = 5000,
      MonsterUnloadDistance = 6000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      MonsterLoadDistance = 5000,
      MonsterUnloadDistance = 6000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      MonsterLoadDistance = 5000,
      MonsterUnloadDistance = 6000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      MonsterLoadDistance = 5000,
      MonsterUnloadDistance = 6000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      MonsterLoadDistance = 5000,
      MonsterUnloadDistance = 6000,
      MonsterAlertResetDistance = 3000,
      MonsterTickDistance = 4000
    }
  }
}
return SMC_BW_NPCMonster
