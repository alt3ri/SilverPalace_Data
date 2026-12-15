local SMC_Common_SystemFunctionController = {}
SMC_Common_SystemFunctionController.DAPath = "/Game/LogicRes/DevelopGame/SystemFunctionController/DA_SystemFunctionControllerDataConfig.DA_SystemFunctionControllerDataConfig"
SMC_Common_SystemFunctionController.AreaCheckInterval = 0.1
SMC_Common_SystemFunctionController.lt_basePath = "Module/CommonSubModule/SubModule_SystemFunctionController/SubModuleGroupSwitcher/"
SMC_Common_SystemFunctionController.SubModuleSwitcherPath = {
  [_SP.SystemFunctionController.Config.SwitcherType.UI_Normal] = SMC_Common_SystemFunctionController.lt_basePath .. "Normal/lt_SystemFunctionSubModuleGroupSwitcher_Normal",
  [_SP.SystemFunctionController.Config.SwitcherType.SYS_Normal] = SMC_Common_SystemFunctionController.lt_basePath .. "Normal/lt_SystemFunctionSubModuleGroupSwitcher_SysNormal",
  [_SP.SystemFunctionController.Config.SwitcherType.UI_HUD] = SMC_Common_SystemFunctionController.lt_basePath .. "Normal/lt_SystemFunctionSubModuleGroupSwitcher_HUD"
}
SMC_Common_SystemFunctionController.SubModuleSwitcherHandlePath = {
  [_SP.SystemFunctionController.Config.SwitcherType.UI_Normal] = SMC_Common_SystemFunctionController.lt_basePath .. "Normal/lt_SystemFunctionSubModuleGroupSwitcherHandle_Normal",
  [_SP.SystemFunctionController.Config.SwitcherType.SYS_Normal] = SMC_Common_SystemFunctionController.lt_basePath .. "Normal/lt_SystemFunctionSubModuleGroupSwitcherHandle_Normal",
  [_SP.SystemFunctionController.Config.SwitcherType.UI_HUD] = SMC_Common_SystemFunctionController.lt_basePath .. "Normal/lt_SystemFunctionSubModuleGroupSwitcherHandle_Normal"
}
return SMC_Common_SystemFunctionController
