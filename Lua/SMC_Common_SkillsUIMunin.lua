local SMC_Common_SkillsUIMunin = {}
SMC_Common_SkillsUIMunin.WidgetList = {
  UMG_Crosshair = {
    WidgetName = "UMG_CrosshairMunin",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Munin/UMG_Munin_Crosshair.UMG_Munin_Crosshair_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIMunin/Controller/c_UMG_Munin_Crosshair",
    bBindingDebug = true
  },
  UMG_SkillBar = {
    WidgetName = "UMG_SkillPMunin",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Munin/UMG_Munin_StatusBar_New.UMG_Munin_StatusBar_New_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIMunin/Controller/c_UMG_Munin_StatusBar_New",
    bBindingDebug = true
  }
}
SMC_Common_SkillsUIMunin.bBindingDebug = true
return SMC_Common_SkillsUIMunin
