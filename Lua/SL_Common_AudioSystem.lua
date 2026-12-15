local SL_Common_AudioSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_AudioSystem.value = {
  {
    SystemName = "3DAudioSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_AudioSystem/ModuleSystem/s_CSM_AS_3DAudioSystem"
  },
  {
    SystemName = "AudioStateEventSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_AudioSystem/ModuleSystem/s_CSM_AS_AudioStateEventSystem"
  },
  {
    SystemName = "CharacterAudioSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_AudioSystem/ModuleSystem/s_CSM_AS_CharacterAudioSystem"
  }
}
return SL_Common_AudioSystem
