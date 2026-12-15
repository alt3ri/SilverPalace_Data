local SL_Common_PreciousAwardShow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_PreciousAwardShow.value = {
  {
    SystemName = "Dispatcher",
    SystemPath = "/Module/CommonSubModule/SubModule_PreciousAwardShow/ModuleSystem/s_CSM_PAS_Dispatcher"
  },
  {
    SystemName = "DefaultAwardDispatcher",
    SystemPath = "/Module/CommonSubModule/SubModule_PreciousAwardShow/ModuleSystem/s_CSM_PAS_DefaultAwardDispatcher"
  }
}
return SL_Common_PreciousAwardShow
