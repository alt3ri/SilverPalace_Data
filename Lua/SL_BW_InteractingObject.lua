local SL_BW_InteractingObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_InteractingObject.value = {
  {
    SystemName = "StateFlowSystem",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/s_BW_InteractingObject_StateFlowSystem"
  },
  {
    SystemName = "ObjectLoaderSystem",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/s_BW_InteractingObject_ObjectLoader"
  },
  {
    SystemName = "UIActionSystem",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/s_BW_InteractingObject_UIActionSystem_K2"
  },
  {
    SystemName = "SoftGuidanceSystem",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/s_BW_InteractingObject_SoftGuidanceSystem"
  },
  {
    SystemName = "UIHookAction",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/s_BW_InteractingObject_UIHookAction"
  },
  {
    SystemName = "Projectile",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/s_BW_InteractingObject_Projectile"
  },
  {
    SystemName = "DamageSystem",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/s_InteractingObject_DamageSystem"
  }
}
return SL_BW_InteractingObject
