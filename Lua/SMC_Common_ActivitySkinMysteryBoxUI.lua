local SMC_Common_ActivitySkinMysteryBoxUI = {}
SMC_Common_ActivitySkinMysteryBoxUI.LazyWidgetPanelList = {
  {
    WidgetName = "UMG_SkinMysteryBox_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBox/UMG_SkinMysteryBox_Main.UMG_SkinMysteryBox_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBoxUI/Controller/c_UMG_SkinMysteryBox_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Activity_SkinBlindBoxUI
  }
}
SMC_Common_ActivitySkinMysteryBoxUI.WidgetPanelList = {
  {
    WidgetName = "UMG_SkinMysteryBox_Details_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBox/Popup/UMG_SkinMysteryBox_Details_Popup.UMG_SkinMysteryBox_Details_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBoxUI/Controller/c_UMG_SkinMysteryBox_Details_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Activity_SkinBlindBoxUI
  },
  {
    WidgetName = "UMG_SkinMysteryBox_MoviePlayer",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBox/UMG_SkinMysteryBox_MoviePlayer.UMG_SkinMysteryBox_MoviePlayer_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBoxUI/Controller/c_UMG_SkinMysteryBox_MoviePlayer",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Activity_SkinBlindBoxUI
  }
}
SMC_Common_ActivitySkinMysteryBoxUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Activity_Common_Title",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title"
  },
  {
    ControllerName = "UMG_SkinMysteryBox_Pool",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBox/Popup/UMG_SkinMysteryBox_Pool.UMG_SkinMysteryBox_Pool_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBoxUI/Controller/c_UMG_SkinMysteryBox_Pool"
  },
  {
    ControllerName = "UMG_SkinMysteryBox_Probability",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBox/Popup/UMG_SkinMysteryBox_Probability.UMG_SkinMysteryBox_Probability_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBoxUI/Controller/c_UMG_SkinMysteryBox_Probability"
  },
  {
    ControllerName = "UMG_SkinMysteryBox_Record",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBox/Popup/UMG_SkinMysteryBox_Record.UMG_SkinMysteryBox_Record_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBoxUI/Controller/c_UMG_SkinMysteryBox_Record"
  },
  {
    ControllerName = "UMG_SkinMysteryBox_Probability_List",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBox/Popup/Item/UMG_SkinMysteryBox_Probability_List.UMG_SkinMysteryBox_Probability_List_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBoxUI/Controller/c_UMG_SkinMysteryBox_Probability_List"
  }
}
SMC_Common_ActivitySkinMysteryBoxUI.MainWidgetName = "UMG_SkinMysteryBox_Main"
SMC_Common_ActivitySkinMysteryBoxUI.BgVideoPath = "BlindBox/Gacha/BlindBox_Gacha_Golden"
SMC_Common_ActivitySkinMysteryBoxUI.PopupVideoPath = "BlindBox/Gacha/BlindBox_Gacha_Purple"
return SMC_Common_ActivitySkinMysteryBoxUI
