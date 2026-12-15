local SMC_Common_TrainCarBattleUI = {}
SMC_Common_TrainCarBattleUI.WidgetPanelList = {
  {
    WidgetName = "UMG_TrainCarBattle_Crosshair",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TrainCarBattle/UMG_TrainCarBattle_Crosshair.UMG_TrainCarBattle_Crosshair_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_TrainCarBattleUI/Controller/c_UMG_TrainCarBattle_Crosshair",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TrainCarBattleUI_Crosshair
  },
  {
    WidgetName = "UMG_TrainCarBattle_Magazine",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TrainCarBattle/UMG_TrainCarBattle_Magazine.UMG_TrainCarBattle_Magazine_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_TrainCarBattleUI/Controller/c_UMG_TrainCarBattle_Magazine",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TrainCarBattleUI_Magazine
  },
  {
    WidgetName = "UMG_TrainCarBattle_OperationTip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TrainCarBattle/UMG_TrainCarBattle_OperationTip.UMG_TrainCarBattle_OperationTip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_TrainCarBattleUI/Controller/c_UMG_TrainCarBattle_OperationTip",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TrainCarBattleUI_OperationTip
  },
  {
    WidgetName = "UMG_TrainCarBattle_DeadEyeMask",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerInScene,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TrainCarBattle/UMG_TrainCarBattle_DeadEyeMask.UMG_TrainCarBattle_DeadEyeMask_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_TrainCarBattleUI/Controller/c_UMG_TrainCarBattle_DeadEyeMask"
  }
}
return SMC_Common_TrainCarBattleUI
