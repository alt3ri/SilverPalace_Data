local SM_Common_ElementAbnormal = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ElementAbnormal.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ElementAbnormal/SMC_Common_ElementAbnormal"):New()
SM_Common_ElementAbnormal.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ElementAbnormal/SL_Common_ElementAbnormal"):New()

function SM_Common_ElementAbnormal:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "ElementAbnormal")
end

function SM_Common_ElementAbnormal:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

return SM_Common_ElementAbnormal
