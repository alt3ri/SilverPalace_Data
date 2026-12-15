local SL_Common_BattleDynamicUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_BattleDynamicUI.value = {
  {
    SystemName = "DynamicUILoader",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleDynamicUI/ModuleSystem/s_CSM_BDUI_DynamicUILoader"
  },
  {
    SystemName = "BattleEventDispatcher",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleDynamicUI/ModuleSystem/s_CSM_BDUI_BattleEventDispatcher"
  },
  {
    SystemName = "LockWidgetSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleDynamicUI/ModuleSystem/s_CSM_BDUI_LockWidgetSystem"
  },
  {
    SystemName = "ExecutionMarkWidgetSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleDynamicUI/ModuleSystem/s_CSM_BDUI_ExecutionMarkWidgetSystem"
  },
  {
    SystemName = "NumberPopWidgetSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleDynamicUI/ModuleSystem/s_CSM_BDUI_NumberPopWidgetSystem"
  }
}
return SL_Common_BattleDynamicUI
