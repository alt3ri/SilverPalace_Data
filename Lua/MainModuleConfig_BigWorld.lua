local MainModuleConfig_BigWorld = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleConfigBase)
MainModuleConfig_BigWorld.DefaultLevelPath = ""
MainModuleConfig_BigWorld.ModuleType = _SP.CommonDefine.ModuleType.BigWorld
MainModuleConfig_BigWorld.DefaultHUDPath = ""
MainModuleConfig_BigWorld.ESPExposeType = {e_et_human = 1, e_et_exposed_monster = 2}
return MainModuleConfig_BigWorld
