local SM_Common_Store = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Store.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Store/SMC_Common_Store"):New()
SM_Common_Store.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Store/SL_Common_Store"):New()

function SM_Common_Store:OnConstruct(MainModuleConfig)
end

function SM_Common_Store:OnInitialize(MainModuleConfig)
end

function SM_Common_Store:OnUnInitialize()
end

function SM_Common_Store:NeedAutoTickSystem()
  return true
end

function SM_Common_Store:RegisterOnGoodsInfoUpdate(luaobject, callback, ...)
  return self.SubSystems.StoreManager:RegisterOnGoodsInfoUpdate(luaobject, callback, ...)
end

function SM_Common_Store:UnRegisterOnGoodsInfoUpdate(bindID)
  self.SubSystems.StoreManager:UnRegisterOnGoodsInfoUpdate(bindID)
end

function SM_Common_Store:RegisterSDKBuyCommodityInfo(luaobject, callback, ...)
  return self.SubSystems.StoreManager:RegisterSDKBuyCommodityInfo(luaobject, callback, ...)
end

function SM_Common_Store:UnRegisterSDKBuyCommodityInfo(bindID)
  self.SubSystems.StoreManager:UnRegisterSDKBuyCommodityInfo(bindID)
end

function SM_Common_Store:RegisterNormalBuyCommodityInfo(luaobject, callback, ...)
  return self.SubSystems.StoreManager:RegisterNormalBuyCommodityInfo(luaobject, callback, ...)
end

function SM_Common_Store:UnRegisterNormalBuyCommodityInfo(bindID)
  self.SubSystems.StoreManager:UnRegisterNormalBuyCommodityInfo(bindID)
end

function SM_Common_Store:RegisterOnPayDone(luaobject, callback, ...)
  return self.SubSystems.StoreManager:RegisterOnPayDone(luaobject, callback, ...)
end

function SM_Common_Store:UnRegisterOnPayDone(bindID)
  self.SubSystems.StoreManager:UnRegisterOnPayDone(bindID)
end

function SM_Common_Store:OpenStore(StoreID, SubStoreID)
  self.SubSystems.StoreManager:OpenStore(StoreID, SubStoreID)
end

function SM_Common_Store:OpenSubStore(SubStoreID)
  self.SubSystems.StoreManager:OpenSubStore(SubStoreID)
end

function SM_Common_Store:SetActiveShopGroupID(shopGroupID)
end

function SM_Common_Store:GetAllStoreGoodsDataByID(SubStoreID)
  self.SubSystems.StoreManager:GetAllStoreGoodsDataByID(SubStoreID)
end

function SM_Common_Store:CloseStore(StoreID)
  self.SubSystems.StoreManager:CloseStore(StoreID)
end

function SM_Common_Store:OnBuyCommodityBtnPressed(SubStoreID, BuyGoods)
  self.SubSystems.StoreManager:OnBuyCommodityBtnPressed(SubStoreID, BuyGoods)
end

return SM_Common_Store
