local SM_Common_DeathUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_DeathUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DeathUI/SMC_Common_DeathUI"):New()
SM_Common_DeathUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DeathUI/SL_Common_DeathUI"):New()

function SM_Common_DeathUI:OnConstruct(MainModuleConfig)
end

function SM_Common_DeathUI:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "DeathUI")
end

function SM_Common_DeathUI:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_DeathUI:GetDeathSystem()
  return self:GetSubModuleSystem("Death")
end

return SM_Common_DeathUI
