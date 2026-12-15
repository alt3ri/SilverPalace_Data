local SMC_BW_NPCFlow = {}
SMC_BW_NPCFlow.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      DensityTypetoConfigID = {
        1,
        3,
        5
      },
      FarShowDistance = 9000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      DensityTypetoConfigID = {
        2,
        4,
        6
      },
      FarShowDistance = 9000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      DensityTypetoConfigID = {
        3,
        5,
        7
      },
      FarShowDistance = 8200,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      DensityTypetoConfigID = {
        3,
        5,
        7
      },
      FarShowDistance = 7200,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      DensityTypetoConfigID = {
        4,
        5,
        7
      },
      FarShowDistance = 6000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      DensityTypetoConfigID = {
        3,
        4,
        6
      },
      FarShowDistance = 4000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      DensityTypetoConfigID = {
        4,
        5,
        7
      },
      FarShowDistance = 3000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      DensityTypetoConfigID = {
        4,
        6,
        7
      },
      FarShowDistance = 2500,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      DensityTypetoConfigID = {
        6,
        7,
        8
      },
      FarShowDistance = 2000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      DensityTypetoConfigID = {
        7,
        8,
        9
      },
      FarShowDistance = 2000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      DensityTypetoConfigID = {
        1,
        3,
        5
      },
      FarShowDistance = 9000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      DensityTypetoConfigID = {
        2,
        4,
        6
      },
      FarShowDistance = 9000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      DensityTypetoConfigID = {
        3,
        5,
        7
      },
      FarShowDistance = 8200,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      DensityTypetoConfigID = {
        3,
        5,
        7
      },
      FarShowDistance = 7200,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      DensityTypetoConfigID = {
        4,
        5,
        7
      },
      FarShowDistance = 6000,
      PerformanceWeight = 1,
      MaxPartNumber = 200,
      WarningPartNumber = 130
    }
  }
}
return SMC_BW_NPCFlow
