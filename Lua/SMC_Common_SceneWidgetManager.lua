local SMC_Common_SceneWidgetManager = {}
SMC_Common_SceneWidgetManager.roleUltimateIconColor = {
  [7] = "#769c3fff",
  [4] = "#2b98d0ff",
  [8] = "#F9D476FF",
  [5] = "#df2c31ff",
  [6] = "#9a0cfaff"
}
SMC_Common_SceneWidgetManager.ElementIndexTable = {
  [103] = 4,
  [100] = 1,
  [101] = 0,
  [102] = 3,
  [104] = 2,
  [105] = 5,
  [106] = 6
}
SMC_Common_SceneWidgetManager.NPCInfoType = {
  IconAndOneText = 1,
  IconAndTwoText = 2,
  OneText = 3,
  TwoText = 4,
  IconOnly = 5
}
SMC_Common_SceneWidgetManager.LoadAssetGroup = {
  Observe = {
    "/Game/UI/Common/UIBP_P/SceneWidget/SubModule/SubModule_ExposeObserve/UMG_ExposeObserve_Mark.UMG_ExposeObserve_Mark_C"
  },
  BattleNormal = {
    "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SceneWidgetManager/UMG_HealthWidget_Monster_New.UMG_HealthWidget_Monster_New_C",
    "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SceneWidgetManager/UMG_HealthWidget_Monster_New.UMG_HealthWidget_Monster_New_C"
  }
}
SMC_Common_SceneWidgetManager.WeakCurvePath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SceneWidgetManager/Curve_UIFX_Weakness.Curve_UIFX_Weakness"
SMC_Common_SceneWidgetManager.HomesteadButlerNPCIcon = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Steward.T_Navigation_Hud_Steward"
SMC_Common_SceneWidgetManager.AutoLoadConfig = {
  BigWorldObserve = {
    AssetGroup = {"Observe"},
    ConditionGroup = {
      {
        MainModule = {
          _SP.CommonDefine.ModuleType.BigWorld
        }
      }
    }
  },
  BattleNormal = {
    AssetGroup = {
      "BattleNormal"
    },
    ConditionGroup = {
      {
        WorldState = {
          UE.EWorldState.EWS_Fight
        }
      }
    }
  }
}
SMC_Common_SceneWidgetManager.GuideHighlightWidgetInfo = {
  WidgetName = "UMG_GuideUI_HighlightBox_Combat",
  WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
  WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_HighlightBox_Combat.UMG_GuideUI_HighlightBox_Combat_C",
  ZOrder = -1,
  LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_HighlightBox_Combat"
}
SMC_Common_SceneWidgetManager.GuideTextWidgetInfo = {
  WidgetName = "UMG_GuideUI_HighlightDesc_Combat",
  WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
  WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_HighlightDesc_Combat.UMG_GuideUI_HighlightDesc_Combat_C",
  ZOrder = -1,
  LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_HighlightDesc_Combat"
}
return SMC_Common_SceneWidgetManager
