local SM_Common_AchievementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_AchievementUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AchievementUI/SMC_Common_AchievementUI"):New()
SM_Common_AchievementUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AchievementUI/SL_Common_AchievementUI"):New()

function SM_Common_AchievementUI:OnInitialize(MainModuleConfig)
  self.AudioIdTab = {}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function SM_Common_AchievementUI:OnUnInitialize()
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

return SM_Common_AchievementUI
