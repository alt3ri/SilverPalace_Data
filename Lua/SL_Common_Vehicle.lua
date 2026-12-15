local SL_Common_Vehicle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Vehicle.value = {
  {
    SystemName = "VehicleSequenceManager",
    SystemPath = "/Module/CommonSubModule/SubModule_Vehicle/ModuleSystem/s_CSM_V_VehicleSequenceManager"
  },
  {
    SystemName = "HorseSkinManager",
    SystemPath = "/Module/CommonSubModule/SubModule_Vehicle/ModuleSystem/s_CSM_V_HorseSkinManager"
  },
  {
    SystemName = "VehicleControlSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Vehicle/ModuleSystem/s_CSM_V_VehicleControlSystem"
  },
  {
    SystemName = "VehicleData",
    SystemPath = "/Module/CommonSubModule/SubModule_Vehicle/ModuleSystem/s_CSM_V_VehicleData"
  },
  {
    SystemName = "VehicleAbilityModifier",
    SystemPath = "/Module/CommonSubModule/SubModule_Vehicle/ModuleSystem/s_CSM_V_VehicleAbilityModifier"
  },
  {
    SystemName = "VehicleBuff",
    SystemPath = "/Module/CommonSubModule/SubModule_Vehicle/ModuleSystem/s_CSM_V_VehicleBuff"
  },
  {
    SystemName = "HorseDebugInfo",
    SystemPath = "/Module/CommonSubModule/SubModule_Vehicle/ModuleSystem/s_CSM_V_HorseDebugInfo"
  },
  {
    SystemName = "HorseSkillRedDot",
    SystemPath = "/Module/CommonSubModule/SubModule_Vehicle/ModuleSystem/s_CSM_V_HorseSkillRedDot"
  }
}
return SL_Common_Vehicle
