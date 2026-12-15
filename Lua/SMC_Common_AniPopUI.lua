local SMC_Common_AniPopUI = {}
SMC_Common_AniPopUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Anipop_Ranking_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AnipopUI/Anipop_Normal/UMG_Anipop_Ranking_Main.UMG_Anipop_Ranking_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AniPopUI/Controller/c_UMG_AniPop_Ranking_Main"
  },
  {
    WidgetName = "UMG_Anipop_SkillDesc",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AnipopUI/Anipop_Normal/UMG_Anipop_SkillDesc.UMG_Anipop_SkillDesc_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AniPopUI/Controller/c_UMG_AniPop_SkillDesc"
  }
}
return SMC_Common_AniPopUI
