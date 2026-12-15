local SL_Common_AirWall = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_AirWall.value = {
  {
    SystemName = "AirWallPostProcess",
    SystemPath = "/Module/CommonSubModule/SubModule_AirWall/ModuleSystem/s_CSM_AW_AirWallPostProcess"
  },
  {
    SystemName = "AirWallSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_AirWall/ModuleSystem/s_CSM_AW_AirWallSystem"
  }
}
return SL_Common_AirWall
