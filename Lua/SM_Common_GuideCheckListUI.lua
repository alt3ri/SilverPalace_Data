local SM_Common_GuideCheckListUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_GuideCheckListUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GuideCheckListUI/SMC_Common_GuideCheckListUI"):New()
SM_Common_GuideCheckListUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GuideCheckListUI/SL_Common_GuideCheckListUI"):New()

function SM_Common_GuideCheckListUI:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "GuideCheckListUI")
end

function SM_Common_GuideCheckListUI:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_GuideCheckListUI:NeedAutoTickSystem()
  return true
end

return SM_Common_GuideCheckListUI
