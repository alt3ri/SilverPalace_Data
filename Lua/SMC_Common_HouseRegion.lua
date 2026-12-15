local SMC_Common_HouseRegion = {}
SMC_Common_HouseRegion.HouseContainerInstanceLuaPath = "Module/CommonSubModule/SubModule_HouseRegion/Instance/lt_CSM_HR_HouseContainerInstance"
SMC_Common_HouseRegion.HouseItemInstanceLuaPath = "Module/CommonSubModule/SubModule_HouseRegion/Instance/lt_CSM_HR_HouseItemInstance"
SMC_Common_HouseRegion.HouseInfoWidgetID = 24
SMC_Common_HouseRegion.SequenceWidgetID = 25
SMC_Common_HouseRegion.PrimaryHouseIconID = 1017
SMC_Common_HouseRegion.SurroundHouseIconID = 1018
SMC_Common_HouseRegion.LandmarkHouseIconID = 1315
SMC_Common_HouseRegion.IntelHouseIconID = 1316
SMC_Common_HouseRegion.InteriorHouseIconID = 1488
SMC_Common_HouseRegion.CentralHouseIconID = SMC_Common_HouseRegion.PrimaryHouseIconID
SMC_Common_HouseRegion.ContainerPoolSize = 10
SMC_Common_HouseRegion.ItemPoolSize = 50
SMC_Common_HouseRegion.PauseTypes = {
  [UE.ESPGameSystemPauseType.UIOpen] = true,
  [UE.ESPGameSystemPauseType.EnterBattle] = true
}
SMC_Common_HouseRegion.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadRadius = 6400,
      UnloadRadius = 7400,
      FrameCreateNum = 4,
      FrameDestroyNum = 4
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadRadius = 6400,
      UnloadRadius = 7400,
      FrameCreateNum = 4,
      FrameDestroyNum = 4
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadRadius = 5000,
      UnloadRadius = 6000,
      FrameCreateNum = 3,
      FrameDestroyNum = 3
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadRadius = 4000,
      UnloadRadius = 5000,
      FrameCreateNum = 2,
      FrameDestroyNum = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadRadius = 3000,
      UnloadRadius = 4000,
      FrameCreateNum = 2,
      FrameDestroyNum = 2
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadRadius = 2500,
      UnloadRadius = 3000,
      FrameCreateNum = 4,
      FrameDestroyNum = 4
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadRadius = 2100,
      UnloadRadius = 2500,
      FrameCreateNum = 3,
      FrameDestroyNum = 3
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadRadius = 1750,
      UnloadRadius = 2150,
      FrameCreateNum = 2,
      FrameDestroyNum = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadRadius = 1250,
      UnloadRadius = 1650,
      FrameCreateNum = 2,
      FrameDestroyNum = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadRadius = 1250,
      UnloadRadius = 1650,
      FrameCreateNum = 2,
      FrameDestroyNum = 2
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadRadius = 6400,
      UnloadRadius = 7400,
      FrameCreateNum = 4,
      FrameDestroyNum = 4
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadRadius = 6400,
      UnloadRadius = 7400,
      FrameCreateNum = 4,
      FrameDestroyNum = 4
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadRadius = 5000,
      UnloadRadius = 6000,
      FrameCreateNum = 3,
      FrameDestroyNum = 3
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadRadius = 4000,
      UnloadRadius = 5000,
      FrameCreateNum = 2,
      FrameDestroyNum = 2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadRadius = 3000,
      UnloadRadius = 4000,
      FrameCreateNum = 2,
      FrameDestroyNum = 2
    }
  }
}
SMC_Common_HouseRegion.EHouseSubState = {
  None = 0,
  Buying = 1,
  FinishBuy = 2,
  Opening = 3,
  FinishOpening = 4
}
SMC_Common_HouseRegion.EHouseObserveStatus = {
  NotEnoughCurrency = "0",
  EnoughCurrency = "1",
  Owned = "2"
}
SMC_Common_HouseRegion.HouseRegionModuleName = "HouseRegionEditMode"
return SMC_Common_HouseRegion
