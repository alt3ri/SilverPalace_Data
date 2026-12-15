local SM_DT_UIController = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/SM_Common_UIController")
SM_DT_UIController.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/SMC_Common_UIController"):New()
SM_DT_UIController.SubModuleConfig.WidgetPanelList = _SP.DeepCopyTable(SM_DT_UIController.SubModuleConfig.WidgetPanelList, {})
local quit_widget_replaced = false
for _, widget_config in ipairs(SM_DT_UIController.SubModuleConfig.WidgetPanelList) do
  if widget_config.WidgetName == "UMG_Controller_Quit" then
    widget_config.LuaFile = "Module/MainModule_DungeonTest/SM_DT_UIController/Controller/c_DT_Controller_Quit"
    quit_widget_replaced = true
    break
  end
end
if not quit_widget_replaced then
  _SP.Logger.LogError("[DungeonTestHUDQuit] UMG_Controller_Quit entry not found in common UI config, DungeonTest HUD pause entry is disabled.")
end
return SM_DT_UIController
