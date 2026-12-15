local SL_BW_NPCMonster = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_NPCMonster.value = {
  {
    SystemName = "NPCMonsterManager",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_NPCMonster/ModuleSystem/s_BW_NPCM_Manager"
  },
  {
    SystemName = "NPCMonster_ServerData",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_NPCMonster/ModuleSystem/s_BW_NPCM_NPCMonster_ServerData"
  }
}
return SL_BW_NPCMonster
