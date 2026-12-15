local SL_Common_NavigationTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_NavigationTrack.value = {
  {
    SystemName = "NavigationTrackManager",
    SystemPath = "/Module/CommonSubModule/SubModule_NavigationTrack/ModuleSystem/s_CSM_NT_NavigationTrackManager"
  },
  {
    SystemName = "NavigationUISystem",
    SystemPath = "/Module/CommonSubModule/SubModule_NavigationTrack/ModuleSystem/s_CSM_NT_NavigationUISystem"
  },
  {
    SystemName = "NavigationBattleUISystem",
    SystemPath = "/Module/CommonSubModule/SubModule_NavigationTrack/ModuleSystem/s_CSM_NT_NavigationBattleUISystem"
  }
}
return SL_Common_NavigationTrack
