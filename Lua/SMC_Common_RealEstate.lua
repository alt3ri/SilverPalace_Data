local SMC_Common_RealEstate = {}
SMC_Common_RealEstate.WidgetPanelList = {
  {
    WidgetName = "UMG_RealEstate_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealEstate/UMG_RealEstate_Main.UMG_RealEstate_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RealEstate/Controller/c_UMG_RealEstate_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RealEstate,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Down",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Up",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  }
}
SMC_Common_RealEstate.CoreHouseID = 1
SMC_Common_RealEstate.Max_Event_Amount = 3
SMC_Common_RealEstate.Landmark_Index_To_Widget = {
  [1] = "UMG_RealEstate_Landmark",
  [2] = "UMG_RealEstate_Landmark_1",
  [3] = "UMG_RealEstate_Landmark_2",
  [4] = "UMG_RealEstate_Landmark_3"
}
SMC_Common_RealEstate.Prop_NameID_Map = {
  [1] = 1920100063,
  [2] = 1920100064,
  [3] = 1920100065
}
SMC_Common_RealEstate.EventOrder2NameMap = {
  [1] = 1920100066,
  [2] = 1920100062,
  [3] = 1920100067
}
SMC_Common_RealEstate.UpgradeAttrIconMap = {
  [1] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealEstate/Img_RealEstate_Popularity_Icon.Img_RealEstate_Popularity_Icon",
  [2] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealEstate/Img_RealEstate_Review_Icon.Img_RealEstate_Review_Icon",
  [3] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealEstate/Img_RealEstate_passenger_flow_Icon.Img_RealEstate_passenger_flow_Icon"
}
SMC_Common_RealEstate.CoreRealEstateIconMap = {
  [UE.ESPHouseItemState.Opening] = "/Game/UI/Common/Atlas/Icon/Navigation/Img_HUD_RealEstate_Core_OpeningForBusiness.Img_HUD_RealEstate_Core_OpeningForBusiness",
  [UE.ESPHouseItemState.ToBeOpened] = "/Game/UI/Common/Atlas/Icon/Navigation/Img_HUD_RealEstate_Core_Get.Img_HUD_RealEstate_Core_Get"
}
SMC_Common_RealEstate.HouseEventIcons = {
  [1] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RealEstate/Img_RealEstate_Update_Icon.Img_RealEstate_Update_Icon",
  [2] = "/Game/UI/Common/Atlas/Icon/Navigation/T_Navigation_RealEstate_Core_Get.T_Navigation_RealEstate_Core_Get",
  [3] = "/Game/UI/Common/Atlas/Icon/Navigation/T_Navigation_RealEstate_Nearby_Get.T_Navigation_RealEstate_Nearby_Get",
  [4] = "/Game/UI/Common/Atlas/Icon/Navigation/T_Navigation_RealEstate_Core_Get.T_Navigation_RealEstate_Core_Get"
}
SMC_Common_RealEstate.UnlockedAreaIDList = {1}
SMC_Common_RealEstate.Index2NameIDMap = {
  [1] = 1920100102,
  [2] = 1920100103,
  [3] = 1920100104,
  [4] = 1920100105
}
SMC_Common_RealEstate.AudioIDs = {
  14362,
  14363,
  14364,
  14365,
  14366,
  14367
}
SMC_Common_RealEstate.ViewModelVariableTable = {}
SMC_Common_RealEstate.ViewModelVariableTable.UITitle = {
  Value = "False",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateLevelNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateLevel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateProperty = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstatePropertyName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstatePopularityNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateReviewNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstatePassengerNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateIncomeTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateIncomeForecast = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateMissionTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateLongBtnText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateShortBlackBtnText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstateShortGoldBtnText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.BasicIncomeDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.PrevBasicIncome = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.NextBasicIncome = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.BusinessName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.LowLevel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.HighLevel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoinCost = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoinName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.UpgradeBtnText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.Landmark1LevelNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.Landmark2LevelNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.Landmark3LevelNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.Landmark4LevelNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreLandmarkLevelNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreLandmarkBusinessName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.Income = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.Estimate = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstatePrice = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.CoreRealEstatePriceDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.RefreshTime = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.BasicIncomeDesc2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.Claim = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.Profit = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.EstimateIncomeAmount = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.EstimateIncomeTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RealEstate.ViewModelVariableTable.RealEstatePriceGamepadText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_RealEstate
