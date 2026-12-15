local SMC_Common_IntelCenter_ArchitectureUI = {}
SMC_Common_IntelCenter_ArchitectureUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Intelligence_Center_Architecture_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Architecture/UMG_Intelligence_Center_Architecture_List.UMG_Intelligence_Center_Architecture_List_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_ArchitectureUI/Controller/c_UMG_Intelligence_Center_Architecture_List"
  },
  {
    WidgetName = "UMG_Intelligence_Center_Architecture_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Architecture/UMG_Intelligence_Center_Architecture_Main.UMG_Intelligence_Center_Architecture_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_ArchitectureUI/Controller/c_UMG_Intelligence_Center_Architecture_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.IntelRealtyUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Intelligence_Center_Architecture_Property",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Architecture/UMG_Intelligence_Center_Architecture_Property.UMG_Intelligence_Center_Architecture_Property_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_ArchitectureUI/Controller/c_UMG_Intelligence_Center_Architecture_Property"
  },
  {
    WidgetName = "UMG_Intelligence_Center_Change_Dispatch_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Architecture/UMG_Intelligence_Center_Change_Dispatch_Panel.UMG_Intelligence_Center_Change_Dispatch_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_ArchitectureUI/Controller/c_UMG_Intelligence_Center_Change_Dispatch_Panel"
  },
  {
    WidgetName = "UMG_Intelligence_Center_Construction_Revenue",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Architecture/UMG_Intelligence_Center_Construction_Revenue.UMG_Intelligence_Center_Construction_Revenue_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelCenter_ArchitectureUI/Controller/c_UMG_Intelligence_Center_Construction_Revenue",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_IntelCenter_ArchitectureUI.SubPageLocType = {Left = 1, Right = 2}
SMC_Common_IntelCenter_ArchitectureUI.EIntelHouseState = {Obtained = 1, NotObtained = 2}
SMC_Common_IntelCenter_ArchitectureUI.EIntelHouseStateTabName = {
  [SMC_Common_IntelCenter_ArchitectureUI.EIntelHouseState.Obtained] = 1890000094,
  [SMC_Common_IntelCenter_ArchitectureUI.EIntelHouseState.NotObtained] = 1890000095
}
SMC_Common_IntelCenter_ArchitectureUI.ETabType = {Title = 1, Item = 2}
SMC_Common_IntelCenter_ArchitectureUI.SubPageList = {
  {
    WidgetName = "UMG_Intelligence_Center_Architecture_List",
    LocType = SMC_Common_IntelCenter_ArchitectureUI.SubPageLocType.Left
  },
  {
    WidgetName = "UMG_Intelligence_Center_Change_Dispatch_Panel",
    LocType = SMC_Common_IntelCenter_ArchitectureUI.SubPageLocType.Right
  }
}
SMC_Common_IntelCenter_ArchitectureUI.RightPanelWidgetList = {
  [SMC_Common_IntelCenter_ArchitectureUI.EIntelHouseState.Obtained] = "UMG_Intelligence_Center_Change_Dispatch_Panel",
  [SMC_Common_IntelCenter_ArchitectureUI.EIntelHouseState.NotObtained] = "UMG_Intelligence_Center_Architecture_Property"
}
SMC_Common_IntelCenter_ArchitectureUI.TextID_SubRegionLocked = 1890000145
SMC_Common_IntelCenter_ArchitectureUI.TextID_RealtySystemLocked = 1000012137
SMC_Common_IntelCenter_ArchitectureUI.TextID_SystemTitle = 1890000058
SMC_Common_IntelCenter_ArchitectureUI.TextID_OutputLabel = 1890000093
SMC_Common_IntelCenter_ArchitectureUI.TextID_TotalRevenue = 1890000099
SMC_Common_IntelCenter_ArchitectureUI.TextID_DetailRevenue = 1890000097
SMC_Common_IntelCenter_ArchitectureUI.TextID_Employee = 1890000098
SMC_Common_IntelCenter_ArchitectureUI.TextID_Efficiency = 1890000101
SMC_Common_IntelCenter_ArchitectureUI.TextID_StationCharacter = 1890000103
SMC_Common_IntelCenter_ArchitectureUI.TextID_SelectAssistant = 1890000104
SMC_Common_IntelCenter_ArchitectureUI.TextID_NoAssistant = 1890000108
SMC_Common_IntelCenter_ArchitectureUI.TextID_ClosePrompt = 1910000034
SMC_Common_IntelCenter_ArchitectureUI.TextID_Price = 1920100011
SMC_Common_IntelCenter_ArchitectureUI.TextID_Track = 1920100020
SMC_Common_IntelCenter_ArchitectureUI.TextID_Collect = 1920100021
SMC_Common_IntelCenter_ArchitectureUI.TextID_BuyRequirement = 1920100156
SMC_Common_IntelCenter_ArchitectureUI.TextID_PropertyOwner = 1920100182
SMC_Common_IntelCenter_ArchitectureUI.TextID_NotPurchased = 1920100225
SMC_Common_IntelCenter_ArchitectureUI.TextID_RevenueTitle = 1890000096
SMC_Common_IntelCenter_ArchitectureUI.TextID_ClosePrompt_Gamepad = 1000002004
return SMC_Common_IntelCenter_ArchitectureUI
