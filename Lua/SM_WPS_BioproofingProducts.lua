local SM_WPS_BioproofingProducts = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WPS_BioproofingProducts.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_BioproofingProducts/SMC_WPS_BioproofingProducts"):New()
SM_WPS_BioproofingProducts.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterShopUI/SM_WPS_BioproofingProducts/SL_WPS_BioproofingProducts"):New()

function SM_WPS_BioproofingProducts:OnConstruct(MainModuleConfig)
end

function SM_WPS_BioproofingProducts:OnInitialize(MainModuleConfig)
  self.IsPopUpShow = false
  self.IsShopUIOpenState = false
end

function SM_WPS_BioproofingProducts:OnUnInitialize()
end

function SM_WPS_BioproofingProducts:NeedAutoTickSystem()
  return true
end

function SM_WPS_BioproofingProducts:SetShopUIOpen(IsOpen)
  if not IsOpen then
    if self.IsShopUIOpenState ~= IsOpen then
      self:CloseWidget("UMG_BionicsShop")
      self:SetPopUpShow(IsOpen)
    end
  else
    if self.IsShopUIOpenState ~= IsOpen then
      self:OpenWidget("UMG_BionicsShop")
    end
    local MainShopUI_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BionicsShop")
    if MainShopUI_Lua then
      MainShopUI_Lua:RefreshItemListCount(self.IsShopUIOpenState ~= IsOpen)
    end
  end
  self.IsShopUIOpenState = IsOpen
end

function SM_WPS_BioproofingProducts:SetPopUpShow(IsShow)
  if self.IsPopUpShow == IsShow then
    return
  end
  self.IsPopUpShow = IsShow
  if not IsShow then
    self:CloseWidget("UMG_BionicsPopup")
  else
    self:OpenWidget("UMG_BionicsPopup")
  end
end

return SM_WPS_BioproofingProducts
