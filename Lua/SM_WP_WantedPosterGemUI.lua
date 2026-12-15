local SM_WP_WantedPosterGemUI = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterBackground/BackgroundModuleBase/SubModuleBase_WantedPosterTabContentUI")
SM_WP_WantedPosterGemUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterGemUI/SMC_WP_WantedPosterGemUI"):New()
SM_WP_WantedPosterGemUI.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterGemUI/SL_WP_WantedPosterGemUI"):New()

function SM_WP_WantedPosterGemUI:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterGemUI:OnUnInitialize()
end

function SM_WP_WantedPosterGemUI:OnSystemOpen(GemUIType, ...)
  local WantedPosterGemUISystem = self:GetSubModuleSystem("WantedPosterGemUI")
  if not WantedPosterGemUISystem then
    return
  end
  WantedPosterGemUISystem:OpenGemUI(GemUIType, ...)
end

function SM_WP_WantedPosterGemUI:GetSystemDeActiveParams()
  local WantedPosterGemUISystem = self:GetSubModuleSystem("WantedPosterGemUI")
  if WantedPosterGemUISystem then
    return WantedPosterGemUISystem:GetSystemDeActiveParams()
  end
end

function SM_WP_WantedPosterGemUI:OnConfirmButtonClicked()
  local WantedPosterGemUISystem = self:GetSubModuleSystem("WantedPosterGemUI")
  if WantedPosterGemUISystem then
    return WantedPosterGemUISystem:OnConfirmButtonClicked()
  end
end

return SM_WP_WantedPosterGemUI
