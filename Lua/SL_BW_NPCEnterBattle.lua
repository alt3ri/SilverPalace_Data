local SL_BW_NPCEnterBattle = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_NPCEnterBattle.value = {
  {
    SystemName = "NPCEnterBattleManager",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_NPCEnterBattle/ModuleSystem/s_BW_NPCEB_Manager"
  },
  {
    SystemName = "NativeBridgeSystem",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_NPCEnterBattle/ModuleSystem/s_BW_NPCEB_NativeBridgeSystem"
  },
  {
    SystemName = "ConfigReader",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_NPCEnterBattle/ModuleSystem/s_BW_NPCEB_ConfigReader"
  }
}
return SL_BW_NPCEnterBattle
