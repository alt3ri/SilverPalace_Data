local SM_WP_WantedPosterBlessingShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterBlessingShopUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterBlessingShopUI/SMC_WP_WantedPosterBlessingShopUI"):New()
SM_WP_WantedPosterBlessingShopUI.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterBlessingShopUI/SL_WP_WantedPosterBlessingShopUI"):New()

function SM_WP_WantedPosterBlessingShopUI:OnConstruct(MainModuleConfig, WaitingList)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnDisConnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.DisConnected)
  self.SwitcherHandle = nil
  self.BlessingShopUISystem = self:GetSubModuleSystem("BlessingShopUISystem")
  self.WantedPosterShopModule = self:GetOtherSubModule("WantedPosterShop")
  self.OnShopCommodityListHandle = self.WantedPosterShopModule:RegisterShopCommodityListResult(self, self.OnShopCommodityList)
  self.OnBuyShopCommodityHandle = self.WantedPosterShopModule:RegisterBuyShopCommodityResult(self, self.OnBuyShopCommodity)
  self.UpdateShopCommodityListDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_WP_WantedPosterBlessingShopUI:OnSystemFunctionConstruct(params, WaitingList)
  local Params = {}
  _SP.SystemFunctionController:GetSystemFunctionActiveParams(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterBlessingShopUI, Params)
  self.BlessingShopUISystem:BuildShopBasicInfo(Params)
  self.BlessingShopUISystem:RequestBlessingShopData()
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubModulePath .. tostring("ShopData"))
  end
end

function SM_WP_WantedPosterBlessingShopUI:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterBlessingShopUI,
    AudioID = 0,
    WidgetName = "UMG_BW_WPUI_Shop_Bless"
  })
  self.BlessingShopUISystem:BroadcastBlessingShopData()
  self.SwitcherHandle = nil
end

function SM_WP_WantedPosterBlessingShopUI:OnUnInitialize()
  if self.OnShopCommodityListHandle then
    self.WantedPosterShopModule:UnregisterShopCommodityListResult(self.OnShopCommodityListHandle)
    self.OnShopCommodityListHandle = nil
  end
  if self.OnBuyShopCommodityHandle then
    self.WantedPosterShopModule:UnregisterBuyShopCommodityResult(self.OnBuyShopCommodityHandle)
    self.OnBuyShopCommodityHandle = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self.NetOnDisConnectedEventID)
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function SM_WP_WantedPosterBlessingShopUI:DisConnected()
  _SP.Logger.Log("SM_WP_WantedPosterBlessingShopUI:DisConnected Close ShopUI")
  if self.WantedPosterShopModule then
    self.WantedPosterShopModule:CloseShop()
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function SM_WP_WantedPosterBlessingShopUI:OnSystemFunctionUnLoad(Params, WaitingList)
end

function SM_WP_WantedPosterBlessingShopUI:OnShopCommodityList(ShopID, CommodityList)
  local CurrShopID = self.BlessingShopUISystem:GetShopID()
  if ShopID ~= CurrShopID then
    return
  end
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if _SP.SPUtil.CountTableNum(CommodityList) <= 0 then
    _SP.Logger.LogError("SM_WP_WantedPosterBlessingShopUI:OnShopCommodityList There is no store data in the CommodityList! ShopID:%d", ShopID)
    return
  end
  self.BlessingShopUISystem:BuildBlessingListInfo()
  self.BlessingShopUISystem:BuildPreviewBondDetails()
  self.BlessingShopUISystem:BroadcastBlessingShopData()
end

function SM_WP_WantedPosterBlessingShopUI:OnBuyShopCommodity(BuyResult)
  if BuyResult.ShopID ~= self.BlessingShopUISystem:GetShopID() or BuyResult.Result then
  else
  end
end

function SM_WP_WantedPosterBlessingShopUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

return SM_WP_WantedPosterBlessingShopUI
