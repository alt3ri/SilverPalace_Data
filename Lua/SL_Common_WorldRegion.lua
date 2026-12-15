local SL_Common_WorldRegion = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_WorldRegion.value = {
  {
    SystemName = "EnterMapCore",
    SystemPath = "/Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/s_CSM_WR_EnterMapCore"
  },
  {
    SystemName = "RegionTransition",
    SystemPath = "Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/s_Common_RegionTransition"
  },
  {
    SystemName = "PointRangeEvent",
    SystemPath = "Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/s_CSM_WR_PointRangeEvent"
  },
  {
    SystemName = "WorldSubRegionManager",
    SystemPath = "/Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/s_CSM_WR_WorldSubRegionManager"
  },
  {
    SystemName = "InitialCoordinator",
    SystemPath = "Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/s_Common_InitialCoordinator"
  },
  {
    SystemName = "MindPalaceConfig",
    SystemPath = "Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/s_Common_MindPalaceConfig"
  },
  {
    SystemName = "LevelStreamingManager",
    SystemPath = "/Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/s_CSM_WR_LevelStreamingManager"
  },
  {
    SystemName = "TransmitSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_WorldRegion/ModuleSystem/s_CSM_WR_TransmitSystem"
  }
}
return SL_Common_WorldRegion
