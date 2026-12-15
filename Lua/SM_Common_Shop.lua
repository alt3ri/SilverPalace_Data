local SM_Common_Shop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Shop.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Shop/SMC_Common_Shop"):New()
SM_Common_Shop.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Shop/SL_Common_Shop"):New()

function SM_Common_Shop:OnConstruct(MainModuleConfig)
end

function SM_Common_Shop:OnInitialize(MainModuleConfig)
end

function SM_Common_Shop:OnUnInitialize()
end

function SM_Common_Shop:OpenShop(ShopID, NpcInstanceID)
  return self:GetShopMainSystem():OpenShop(ShopID, NpcInstanceID)
end

function SM_Common_Shop:InitShopNetData(ShopID, WaitingList)
  return self:GetShopMainSystem():InitShopNetData(ShopID, WaitingList)
end

function SM_Common_Shop:IsShopDataValid(ShopID)
  return self:GetShopMainSystem():IsShopDataValid(ShopID)
end

function SM_Common_Shop:RegisterShopCommodityUpdate(Luaobject, Callback, ...)
  return self:GetShopMainSystem().OnShopCommodityUpdateDelegate:Register(Luaobject, Callback, ...)
end

function SM_Common_Shop:UnregisterShopCommodityUpdate(BindID)
  return self:GetShopMainSystem().OnShopCommodityUpdateDelegate:UnRegister(BindID)
end

function SM_Common_Shop:GetShopInfoByID(ShopID)
  return self:GetShopMainSystem():GetShopInfoByID(ShopID)
end

function SM_Common_Shop:GetCurrentShopInfo()
  return self:GetShopMainSystem():GetCurrentShopInfo()
end

function SM_Common_Shop:TrackDataReport_Shop(ReportType, Params)
  self:GetShopMainSystem():TrackDataReport_Shop(ReportType, Params)
end

function SM_Common_Shop:RequestBuyShopItem(ShopID, ShopCommodityList)
  return self:GetShopMainSystem():RequestBuyShopItem(ShopID, ShopCommodityList)
end

function SM_Common_Shop:RegisterBuyShopCommodityResult(Luaobject, Callback, ...)
  return self:GetShopMainSystem().OnBuyCommodityResultDelegate:Register(Luaobject, Callback, ...)
end

function SM_Common_Shop:UnregisterBuyShopCommodityResult(BindID)
  return self:GetShopMainSystem().OnBuyCommodityResultDelegate:UnRegister(BindID)
end

function SM_Common_Shop:TrackShopChange(ButtonName, Params)
  return self:GetShopMainSystem():TrackShopChange(ButtonName, Params)
end

function SM_Common_Shop:GetShopMainSystem()
  return self:GetSubModuleSystem("MainShopSystem")
end

function SM_Common_Shop:GetSequencePlayerSystem()
  return self:GetSubModuleSystem("ShopSequencePlayer")
end

function SM_Common_Shop:GetSequencePlayerSystem()
  return self:GetSubModuleSystem("ShopSequencePlayer")
end

return SM_Common_Shop
