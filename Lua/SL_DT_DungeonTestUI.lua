local SL_DT_DungeonTestUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_DT_DungeonTestUI.value = {
  {
    SystemName = "EntranceUI",
    SystemPath = "/Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/ModuleSystem/s_DT_DTUI_EntranceUI"
  },
  {
    SystemName = "PauseUI",
    SystemPath = "/Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/ModuleSystem/s_DT_DTUI_PauseUI"
  },
  {
    SystemName = "VictoryUI",
    SystemPath = "/Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/ModuleSystem/s_DT_DTUI_VictoryUI"
  },
  {
    SystemName = "DefeatedUI",
    SystemPath = "/Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/ModuleSystem/s_DT_DTUI_DefeatedUI"
  }
}
return SL_DT_DungeonTestUI
