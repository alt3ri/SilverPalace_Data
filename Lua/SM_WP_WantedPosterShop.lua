local SM_WP_WantedPosterShop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterShop.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterShop/SMC_WP_WantedPosterShop"):New()
SM_WP_WantedPosterShop.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterShop/SL_WP_WantedPosterShop"):New()

function SM_WP_WantedPosterShop:OnConstruct(MainModuleConfig)
end

function SM_WP_WantedPosterShop:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterShop:OnUnInitialize()
end

function SM_WP_WantedPosterShop:OpenShop(ShopID)
  return self:GetShopManagerSystem():OpenShop(ShopID)
end

function SM_WP_WantedPosterShop:CloseShop()
  return self:GetShopManagerSystem():CloseShop()
end

function SM_WP_WantedPosterShop:RequestShopCommodityList(ShopID)
  return self:GetShopManagerSystem():RequestShopCommodityList(ShopID)
end

function SM_WP_WantedPosterShop:RegisterShopCommodityListResult(Luaobject, Callback, ...)
  return self:GetShopManagerSystem().OnShopCommodityListDelegate:Register(Luaobject, Callback, ...)
end

function SM_WP_WantedPosterShop:UnregisterShopCommodityListResult(BindID)
  return self:GetShopManagerSystem().OnShopCommodityListDelegate:UnRegister(BindID)
end

function SM_WP_WantedPosterShop:RegisterShopOpen(Luaobject, Callback, ...)
  return self:GetShopManagerSystem().OnShopOpenDelegate:Register(Luaobject, Callback, ...)
end

function SM_WP_WantedPosterShop:UnregisterShopOpen(BindID)
  return self:GetShopManagerSystem().OnShopOpenDelegate:UnRegister(BindID)
end

function SM_WP_WantedPosterShop:GetShopInfoByID(ShopID)
  return self:GetShopManagerSystem():GetShopInfoByID(ShopID)
end

function SM_WP_WantedPosterShop:GetCurrentShopInfo()
  return self:GetShopManagerSystem():GetCurrentShopInfo()
end

function SM_WP_WantedPosterShop:RequestBuyShopItem(ShopID, CommodityID, CommodityNum)
  return self:GetShopManagerSystem():RequestBuyShopItem(ShopID, CommodityID, CommodityNum)
end

function SM_WP_WantedPosterShop:RegisterBuyShopCommodityResult(Luaobject, Callback, ...)
  return self:GetShopManagerSystem().OnBuyCommodityResultDelegate:Register(Luaobject, Callback, ...)
end

function SM_WP_WantedPosterShop:UnregisterBuyShopCommodityResult(BindID)
  return self:GetShopManagerSystem().OnBuyCommodityResultDelegate:UnRegister(BindID)
end

function SM_WP_WantedPosterShop:GetShopManagerSystem()
  return self:GetSubModuleSystem("ShopManager")
end

return SM_WP_WantedPosterShop
