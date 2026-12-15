local SMC_Common_Duct = {}
SMC_Common_Duct.PauseTypes = {
  [UE.ESPGameSystemPauseType.UIOpen] = true,
  [UE.ESPGameSystemPauseType.EnterBattle] = true
}
SMC_Common_Duct.ObjectPoolSize = 20
SMC_Common_Duct.DuctInstanceLuaTablePath = "Module/CommonSubModule/SubModule_Duct/Instance/It_CSM_D_DuctInstance"
SMC_Common_Duct.DuctSystemConfig = "/Game/LogicRes/Configs/DataAsset/DA_DuctSystemConfig.DA_DuctSystemConfig"
SMC_Common_Duct.DuctInstanceTable = "/Game/LogicRes/Configs/Data/DT_DuctInstanceTable.DT_DuctInstanceTable"
SMC_Common_Duct.LoaderTag = "DuctEditMode_"
SMC_Common_Duct.DuctUseCostStartState = 101
SMC_Common_Duct.DuctUseCostOpenUI = 102
SMC_Common_Duct.DuctUseCostCloseUIMessage = "CostCloseUI"
SMC_Common_Duct.DuctUseCostUnlockMessage = "CostUnlock"
SMC_Common_Duct.DuctMapTagTypeMapping = {
  [UE.ESPDuctMapTagType.VerticalLowLevel] = _SP.DataManager.DataEnumTypeConfig.MapTagType.Duct3,
  [UE.ESPDuctMapTagType.VerticalMediumLevel] = _SP.DataManager.DataEnumTypeConfig.MapTagType.Duct2,
  [UE.ESPDuctMapTagType.VerticalHighLevel] = _SP.DataManager.DataEnumTypeConfig.MapTagType.Duct1,
  [UE.ESPDuctMapTagType.Horizontal] = _SP.DataManager.DataEnumTypeConfig.MapTagType.DuctHor
}
SMC_Common_Duct.DuctHideReason = {ByFight = 1, ByScenario = 2}
SMC_Common_Duct.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadRadius = 6400,
      DeactiveRadius = 7400,
      FrameCreateNum = 5,
      FrameDestroyNum = 5,
      FrameShowOrHideNum = 10,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadRadius = 6400,
      DeactiveRadius = 7400,
      FrameCreateNum = 5,
      FrameDestroyNum = 5,
      FrameShowOrHideNum = 10,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadRadius = 5000,
      DeactiveRadius = 6000,
      FrameCreateNum = 4,
      FrameDestroyNum = 4,
      FrameShowOrHideNum = 8,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadRadius = 5000,
      DeactiveRadius = 6000,
      FrameCreateNum = 4,
      FrameDestroyNum = 4,
      FrameShowOrHideNum = 8,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadRadius = 4000,
      DeactiveRadius = 5000,
      FrameCreateNum = 3,
      FrameDestroyNum = 3,
      FrameShowOrHideNum = 6,
      CreateInstanceUpdateTime = 0.5
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadRadius = 3200,
      DeactiveRadius = 3600,
      FrameCreateNum = 3,
      FrameDestroyNum = 3,
      FrameShowOrHideNum = 6,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadRadius = 2500,
      DeactiveRadius = 3000,
      FrameCreateNum = 2,
      FrameDestroyNum = 2,
      FrameShowOrHideNum = 4,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadRadius = 2000,
      DeactiveRadius = 2500,
      FrameCreateNum = 1,
      FrameDestroyNum = 1,
      FrameShowOrHideNum = 2,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadRadius = 2000,
      DeactiveRadius = 2500,
      FrameCreateNum = 1,
      FrameDestroyNum = 1,
      FrameShowOrHideNum = 2,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadRadius = 2000,
      DeactiveRadius = 2500,
      FrameCreateNum = 1,
      FrameDestroyNum = 1,
      FrameShowOrHideNum = 2,
      CreateInstanceUpdateTime = 0.5
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadRadius = 6400,
      DeactiveRadius = 7400,
      FrameCreateNum = 4,
      FrameDestroyNum = 4,
      FrameShowOrHideNum = 8,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadRadius = 5000,
      DeactiveRadius = 6000,
      FrameCreateNum = 3,
      FrameDestroyNum = 3,
      FrameShowOrHideNum = 6,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadRadius = 5000,
      DeactiveRadius = 6000,
      FrameCreateNum = 3,
      FrameDestroyNum = 3,
      FrameShowOrHideNum = 6,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadRadius = 4000,
      DeactiveRadius = 5000,
      FrameCreateNum = 2,
      FrameDestroyNum = 2,
      FrameShowOrHideNum = 4,
      CreateInstanceUpdateTime = 0.5
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadRadius = 4000,
      DeactiveRadius = 5000,
      FrameCreateNum = 2,
      FrameDestroyNum = 2,
      FrameShowOrHideNum = 4,
      CreateInstanceUpdateTime = 0.5
    }
  },
  [-1] = {
    LoadRadius = 6400,
    DeactiveRadius = 6400,
    FrameCreateNum = 4,
    FrameDestroyNum = 4,
    FrameShowOrHideNum = 8,
    CreateInstanceUpdateTime = 0.5
  }
}
return SMC_Common_Duct
