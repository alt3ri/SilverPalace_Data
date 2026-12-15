local SM_WP_WantedPosterGemShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterGemShopUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterGemShopUI/SMC_WP_WantedPosterGemShopUI"):New()
SM_WP_WantedPosterGemShopUI.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterGemShopUI/SL_WP_WantedPosterGemShopUI"):New()

function SM_WP_WantedPosterGemShopUI:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterGemShopUI:OnUnInitialize()
end

function SM_WP_WantedPosterGemShopUI:GMOpenGemShopUI()
  self.SubSystems.ShopDataSystem:OpenGemShopUI()
end

return SM_WP_WantedPosterGemShopUI
