local SM_Common_QTE = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_QTE.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_QTE/SMC_Common_QTE"):New()
SM_Common_QTE.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_QTE/SL_Common_QTE"):New()

function SM_Common_QTE:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "QTEModule")
end

function SM_Common_QTE:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_QTE:NeedAutoTickSystem()
  return true
end

return SM_Common_QTE
