local SL_Common_PlayerControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_PlayerControl.value = {
  {
    SystemName = "InputInterpretationConfigSystem",
    SystemPath = "Module/CommonSubModule/SubModule_PlayerControl/ModuleSystem/s_CSM_CS_InputInterpretationConfig"
  },
  {
    SystemName = "ControlSettingsSystem",
    SystemPath = "Module/CommonSubModule/SubModule_PlayerControl/ModuleSystem/s_CSM_CS_ControlSettings"
  },
  {
    SystemName = "InputIntentSystem",
    SystemPath = "Module/CommonSubModule/SubModule_PlayerControl/ModuleSystem/s_CSM_CS_InputIntent"
  }
}
return SL_Common_PlayerControl
