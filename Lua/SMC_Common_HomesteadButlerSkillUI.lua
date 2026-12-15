local SMC_Common_HomesteadButlerSkillUI = {}
SMC_Common_HomesteadButlerSkillUI.WidgetPanelList = {
  {
    WidgetName = "UMG_RealtySystem_ButlerSkills_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/ButlerSkills/UMG_RealtySystem_ButlerSkills_Main.UMG_RealtySystem_ButlerSkills_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadButlerSkillUI/Controller/c_UMG_RealtySystem_ButlerSkills_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HomesteadButlerSkillUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_HomesteadButlerSkillUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_RealtySystem_ButlerSkills_Info_Panle",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/ButlerSkills/UMG_RealtySystem_ButlerSkills_Info_Panle.UMG_RealtySystem_ButlerSkills_Info_Panle_C",
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadButlerSkillUI/Controller/c_UMG_RealtySystem_ButlerSkills_Info_Panle"
  }
}
return SMC_Common_HomesteadButlerSkillUI
