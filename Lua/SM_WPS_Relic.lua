local SM_WPS_Relic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WPS_Relic.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_Relic/SMC_WPS_Relic"):New()
SM_WPS_Relic.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_Relic/SL_WPS_Relic"):New()

function SM_WPS_Relic:OnConstruct(MainModuleConfig)
end

function SM_WPS_Relic:OnInitialize(MainModuleConfig)
  self.IsShopUIOpenState = false
end

function SM_WPS_Relic:OnUnInitialize()
end

function SM_WPS_Relic:NeedAutoTickSystem()
  return true
end

function SM_WPS_Relic:SetShopUIOpen(IsOpen)
  if not IsOpen then
    if self.IsShopUIOpenState ~= IsOpen then
      self:CloseWidget("UMG_RelicShop")
    end
  else
    if self.IsShopUIOpenState ~= IsOpen then
      self:OpenWidget("UMG_RelicShop")
    end
    local MainShopUI_Lua = self.ViewModel:GetWidgetLuaObject("UMG_RelicShop")
    if MainShopUI_Lua then
      MainShopUI_Lua:RefreshItemListCount(self.IsShopUIOpenState ~= IsOpen)
    end
  end
  self.IsShopUIOpenState = IsOpen
end

return SM_WPS_Relic
