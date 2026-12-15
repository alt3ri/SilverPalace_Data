local SL_Common_RoleManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_RoleManager.value = {
  {
    SystemName = "CharacterOperatorSystem",
    SystemPath = "Module/CommonSubModule/SubModule_RoleManager/ModuleSystem/s_CSM_RoleManager_CharacterOperator"
  },
  {
    SystemName = "RoleSystemFunc",
    SystemPath = "/Module/CommonSubModule/SubModule_RoleManager/ModuleSystem/s_CSM_RM_RoleSystemFunc"
  },
  {
    SystemName = "RoleManagerCore_Debug",
    SystemPath = "/Module/CommonSubModule/SubModule_RoleManager/ModuleSystem/s_CSM_RM_RoleManagerCore_Debug"
  },
  {
    SystemName = "RoleManager_SimulateOperator",
    SystemPath = "/Module/CommonSubModule/SubModule_RoleManager/ModuleSystem/s_CSM_RoleManager_SimulateOperator"
  },
  {
    SystemName = "RoleManagerCore_WantedPoster",
    SystemPath = "/Module/CommonSubModule/SubModule_RoleManager/ModuleSystem/s_CSM_RM_RoleManagerCore_WantedPoster"
  },
  {
    SystemName = "VehicleManager",
    SystemPath = "/Module/CommonSubModule/SubModule_RoleManager/ModuleSystem/s_CSM_RM_VehicleManager"
  },
  {
    SystemName = "ExtraPostureManager",
    SystemPath = "/Module/CommonSubModule/SubModule_RoleManager/ModuleSystem/s_CSM_RM_ExtraPostureManager"
  },
  {
    SystemName = "GEManager",
    SystemPath = "/Module/CommonSubModule/SubModule_RoleManager/ModuleSystem/s_CSM_RM_GEManager"
  },
  {
    SystemName = "CharacterLockSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_RoleManager/ModuleSystem/s_CSM_RM_CharacterLockSystem"
  }
}
return SL_Common_RoleManager
