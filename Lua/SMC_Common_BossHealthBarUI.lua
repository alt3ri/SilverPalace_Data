local SMC_Common_BossHealthBarUI = {}
SMC_Common_BossHealthBarUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Boss_HealthWidget",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_SB_AshleyBossWar/UMG_Boss_HealthWidget_New.UMG_Boss_HealthWidget_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BossHealthBarUI/Controller/c_UMG_Common_MonsterBossHealthWidget_V2"
  }
}
SMC_Common_BossHealthBarUI.AshleyBossWarHealthWidgetInfo = {
  WidgetName = "UMG_Ashley_Boss_HealthWidget",
  WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
  WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_SB_AshleyBossWar/UMG_Boss_HealthWidget_New.UMG_Boss_HealthWidget_New_C",
  ZOrder = 0,
  LuaFile = "Module/CommonSubModule/SubModule_BossHealthBarUI/Controller/c_UMG_Ashley_Boss_HealthWidget_V2"
}
SMC_Common_BossHealthBarUI.roleUltimateIconColor = {
  [4] = "#769c3fff",
  [1] = "#2b98d0ff",
  [2] = "#F9D476FF",
  [0] = "#df2c31ff",
  [3] = "#9a0cfaff"
}
SMC_Common_BossHealthBarUI.ElementIndexTable = {
  [103] = 4,
  [100] = 1,
  [101] = 0,
  [102] = 3,
  [104] = 2,
  [105] = 5,
  [106] = 6
}
SMC_Common_BossHealthBarUI.WeakCurvePath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SceneWidgetManager/Curve_UIFX_Weakness_Boss.Curve_UIFX_Weakness_Boss"
SMC_Common_BossHealthBarUI.BaseDecoratorControllerPath = "Module/CommonSubModule/SubModule_BossHealthBarUI/Controller/c_UMG_BossHealthBar_Decorator_Base"
SMC_Common_BossHealthBarUI.DecoratorControllerPathMap = {
  [1] = "Module/CommonSubModule/SubModule_BossHealthBarUI/Controller/c_UMG_BossHealthBar_Decorator_Base"
}
SMC_Common_BossHealthBarUI.BaseDecoratorWidgetInfo = {
  WidgetName = "BossHealthBar_Decorator",
  WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
  WidgetPath = "",
  ZOrder = 0,
  LuaFile = SMC_Common_BossHealthBarUI.BaseDecoratorControllerPath
}
return SMC_Common_BossHealthBarUI
