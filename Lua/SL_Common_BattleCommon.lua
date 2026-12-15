local SL_Common_BattleCommon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_BattleCommon.value = {
  {
    SystemName = "AdaptiveDifficultySystem",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleCommon/ModuleSystem/s_CSM_BC_AdaptiveDifficultySystem"
  },
  {
    SystemName = "BattleCommonSystemManager",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleCommon/ModuleSystem/s_CSM_BC_BattleCommonSystemManager"
  },
  {
    SystemName = "NumberPop",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleCommon/ModuleSystem/s_CSM_BC_NumberPop"
  },
  {
    SystemName = "BattleVerifyReport",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleCommon/ModuleSystem/s_CSM_BC_BattleVerifyReport"
  },
  {
    SystemName = "BattleStats",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleCommon/ModuleSystem/s_CSM_BC_BattleStats"
  },
  {
    SystemName = "BattleCommonGM",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleCommon/ModuleSystem/s_CSM_BC_BattleCommonGM"
  },
  {
    SystemName = "ElementStateManager",
    SystemPath = "/Module/CommonSubModule/SubModule_BattleCommon/ModuleSystem/s_CSM_BC_ElementStateManager"
  }
}
return SL_Common_BattleCommon
