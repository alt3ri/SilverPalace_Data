local SL_Common_CameraActionInstance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_CameraActionInstance.value = {
  {
    SystemName = "TaskCameraActionInstanceManagerSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_CameraActionInstance/ModuleSystem/s_CSM_CAI_TaskCameraActionInstanceManagerSystem"
  },
  {
    SystemName = "FieldOrbCamera",
    SystemPath = "/Module/CommonSubModule/SubModule_CameraActionInstance/ModuleSystem/s_CSM_CAI_FieldOrbCamera"
  },
  {
    SystemName = "CameraActionTravel",
    SystemPath = "/Module/CommonSubModule/SubModule_CameraActionInstance/ModuleSystem/s_CSM_CAI_CameraActionTravel"
  }
}
return SL_Common_CameraActionInstance
