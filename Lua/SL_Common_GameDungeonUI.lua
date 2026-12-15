local SL_Common_GameDungeonUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_GameDungeonUI.value = {
  {
    SystemName = "DungeonInfo",
    SystemPath = "/Module/CommonSubModule/SubModule_GameDungeonUI/ModuleSystem/s_CSM_GDUI_DungeonInfo"
  },
  {
    SystemName = "DungeonsFightUI",
    SystemPath = "/Module/CommonSubModule/SubModule_GameDungeonUI/ModuleSystem/s_CSM_GDUI_DungeonsFightUI"
  },
  {
    SystemName = "DungeonRewardConfirm",
    SystemPath = "/Module/CommonSubModule/SubModule_GameDungeonUI/ModuleSystem/s_CSM_GDUI_DungeonRewardConfirm"
  },
  {
    SystemName = "AbyssFightUI",
    SystemPath = "/Module/CommonSubModule/SubModule_GameDungeonUI/ModuleSystem/s_CSM_GDUI_AbyssFightUI"
  },
  {
    SystemName = "DungeonSelectReward",
    SystemPath = "/Module/CommonSubModule/SubModule_GameDungeonUI/ModuleSystem/s_CSM_GDUI_DungeonSelectReward"
  }
}
return SL_Common_GameDungeonUI
