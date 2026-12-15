local SMC_Common_DestructableObject = {}
SMC_Common_DestructableObject.DOInstanceLuaTablePath = "Module/CommonSubModule/SubModule_DestructableObject/ModuleSystem/lt_Common_DestructableObject_Instance"
SMC_Common_DestructableObject.DestructableObjectSystemConfig = "/Game/LogicRes/Configs/DataAsset/DA_DestructableObjectSystemConfig.DA_DestructableObjectSystemConfig"
SMC_Common_DestructableObject.DynamicSignificanceLevelConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      {SignificanceScale = 0.9, TickInterval = 0},
      {SignificanceScale = 0.6, TickInterval = 0.2},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      {SignificanceScale = 0.9, TickInterval = 0},
      {SignificanceScale = 0.6, TickInterval = 0.2},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      {SignificanceScale = 0.8, TickInterval = 0},
      {SignificanceScale = 0.5, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.6}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      {SignificanceScale = 0.7, TickInterval = 0},
      {SignificanceScale = 0.4, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.6}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      {SignificanceScale = 0.7, TickInterval = 0},
      {SignificanceScale = 0.4, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.6}
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      {SignificanceScale = 0.9, TickInterval = 0},
      {SignificanceScale = 0.6, TickInterval = 0.2},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      {SignificanceScale = 0.9, TickInterval = 0},
      {SignificanceScale = 0.6, TickInterval = 0.2},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      {SignificanceScale = 0.8, TickInterval = 0},
      {SignificanceScale = 0.5, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.6}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      {SignificanceScale = 0.7, TickInterval = 0},
      {SignificanceScale = 0.4, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.6}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      {SignificanceScale = 0.7, TickInterval = 0},
      {SignificanceScale = 0.4, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.6}
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      {SignificanceScale = 0.9, TickInterval = 0},
      {SignificanceScale = 0.6, TickInterval = 0.2},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      {SignificanceScale = 0.9, TickInterval = 0},
      {SignificanceScale = 0.6, TickInterval = 0.2},
      {SignificanceScale = 0, TickInterval = 0.5}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      {SignificanceScale = 0.8, TickInterval = 0},
      {SignificanceScale = 0.5, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.6}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      {SignificanceScale = 0.7, TickInterval = 0},
      {SignificanceScale = 0.4, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.6}
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      {SignificanceScale = 0.7, TickInterval = 0},
      {SignificanceScale = 0.4, TickInterval = 0.3},
      {SignificanceScale = 0, TickInterval = 0.6}
    }
  }
}
SMC_Common_DestructableObject.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadRadius = 10000,
      DeactiveRadius = 12800,
      FrameCreateNum = 5,
      FrameDestroyNum = 5,
      ChaosEnable = true,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 3
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadRadius = 9000,
      DeactiveRadius = 10800,
      FrameCreateNum = 5,
      FrameDestroyNum = 5,
      ChaosEnable = true,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadRadius = 7000,
      DeactiveRadius = 9000,
      FrameCreateNum = 4,
      FrameDestroyNum = 4,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadRadius = 6000,
      DeactiveRadius = 8000,
      FrameCreateNum = 4,
      FrameDestroyNum = 4,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadRadius = 5000,
      DeactiveRadius = 7000,
      FrameCreateNum = 3,
      FrameDestroyNum = 3,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 1
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadRadius = 3600,
      DeactiveRadius = 4800,
      FrameCreateNum = 3,
      FrameDestroyNum = 3,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadRadius = 3200,
      DeactiveRadius = 3600,
      FrameCreateNum = 3,
      FrameDestroyNum = 3,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadRadius = 2800,
      DeactiveRadius = 3200,
      FrameCreateNum = 2,
      FrameDestroyNum = 2,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadRadius = 2000,
      DeactiveRadius = 3000,
      FrameCreateNum = 1,
      FrameDestroyNum = 1,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadRadius = 1000,
      DeactiveRadius = 1500,
      FrameCreateNum = 1,
      FrameDestroyNum = 1,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 1
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadRadius = 10000,
      DeactiveRadius = 12800,
      FrameCreateNum = 4,
      FrameDestroyNum = 4,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadRadius = 9000,
      DeactiveRadius = 10800,
      FrameCreateNum = 3,
      FrameDestroyNum = 3,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadRadius = 7000,
      DeactiveRadius = 9000,
      FrameCreateNum = 3,
      FrameDestroyNum = 3,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadRadius = 6000,
      DeactiveRadius = 8000,
      FrameCreateNum = 2,
      FrameDestroyNum = 2,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadRadius = 5000,
      DeactiveRadius = 7000,
      FrameCreateNum = 2,
      FrameDestroyNum = 2,
      ChaosEnable = false,
      CreateInstanceUpdateTime = 0.5,
      DestructableTemplateType = 1
    }
  },
  [-1] = {
    LoadRadius = 6400,
    DeactiveRadius = 6400,
    FrameCreateNum = 4,
    FrameDestroyNum = 4,
    ChaosEnable = false,
    CreateInstanceUpdateTime = 0.5,
    DestructableTemplateType = 2
  }
}
return SMC_Common_DestructableObject
