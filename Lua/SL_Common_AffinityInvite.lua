local SL_Common_AffinityInvite = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_AffinityInvite.value = {
  {
    SystemName = "AffinityInvite",
    SystemPath = "/Module/CommonSubModule/SubModule_AffinityInvite/ModuleSystem/s_CSM_AffinityInvite"
  },
  {
    SystemName = "AffinityInviteSendGift",
    SystemPath = "/Module/CommonSubModule/SubModule_AffinityInvite/ModuleSystem/s_CSM_AffinityInviteSendGift"
  }
}
return SL_Common_AffinityInvite
