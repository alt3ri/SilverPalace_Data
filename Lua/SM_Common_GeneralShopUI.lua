local SM_Common_GeneralShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_GeneralShopUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ShopsUI/SubModule_GeneralShopUI/SMC_Common_GeneralShopUI"):New()
SM_Common_GeneralShopUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ShopsUI/SubModule_GeneralShopUI/SL_Common_GeneralShopUI"):New()

function SM_Common_GeneralShopUI:OnConstruct(MainModuleConfig, WaitingList)
  self.HandleProxy = self:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CommonShopUI,
    AudioID = 0,
    WidgetName = "UMG_Main_GeneralShopUI"
  })
  self.ShopModule = self:GetOtherSubModule("ShopModule")
  local Params = _SP.SystemFunctionController:GetSystemFunctionActiveParams(_SP.SystemFunctionController.Config.SystemFunctionType.CommonShopUI)
  if Params.ActiveParams.SystemJump then
    self.CurShopID = Params.ActiveParams.SystemJump.IntArgs[1]
  elseif Params.ActiveParams.OpenShop then
    self.CurShopID = Params.ActiveParams.OpenShop.ShopID
  else
    _SP.Logger.LogWarn("SM_Common_GeneralShopUI:OnConstruct Params is unknown")
    return
  end
  _SP.Logger.LogFormat("SM_Common_GeneralShopUI:OnConstruct CurShopID:%q", self.CurShopID)
  self.ShopModule:InitShopNetData(self.CurShopID, WaitingList)
  self:GetShopUISystem():InitAsyLoadAsset(WaitingList)
end

function SM_Common_GeneralShopUI:OnInitialize(MainModuleConfig)
end

function SM_Common_GeneralShopUI:OnUnInitialize()
  self.CurShopID = nil
  self.HandleProxy = nil
end

function SM_Common_GeneralShopUI:OnSystemFunctionLoad(Params)
  if not self.ShopModule:IsShopDataValid(self.CurShopID) then
    _SP.Logger.LogWarn("SM_Common_GeneralShopUI:OnSystemFunctionLoad Shop Data is invalid ShopID:%d", self.CurShopID)
    self:TryExitSystem(true)
  end
end

function SM_Common_GeneralShopUI:OnSystemFunctionActive(Params)
  if Params.ActiveParams.OpenShop and Params.ActiveParams.OpenShop.NpcInstanceID then
    self.NpcInstanceID = Params.ActiveParams.OpenShop.NpcInstanceID
  end
  self:GetShopUISystem():InitShopsData()
  self:GetShopUISystem():RealOpenShopUI()
  self:TrackShop_OnOpen()
end

function SM_Common_GeneralShopUI:TrackShop_OnOpen()
  local SystemFunctionGroup = "CommonShopUI"
  if not _SP.SystemFunctionController:IsGroupFirstActivating(SystemFunctionGroup) then
    return
  end
  self.ShopFrom = _SP.SystemFunctionController:GetAnotherSwitchingGroup(SystemFunctionGroup)
  local ShopUISys = self:GetShopUISystem()
  local GoodsIDs = {}
  local ItemListDataSort = ShopUISys.ShopItemListDataSort[self.CurShopID] and ShopUISys.ShopItemListDataSort[self.CurShopID][ShopUISys.CurShopPageId]
  if ItemListDataSort then
    for _, CommodityId in ipairs(ItemListDataSort) do
      table.insert(GoodsIDs, CommodityId)
    end
  end
  local TrackParams = {
    shop_id = self.CurShopID,
    GoodsList = GoodsIDs
  }
  if self.NpcInstanceID then
    TrackParams.Source = "2"
  else
    TrackParams.Source = self.ShopFrom
  end
  if self.ShopModule:GetCurrentShopInfo() then
    TrackParams.shop_group_id = self.ShopModule:GetCurrentShopInfo().ShopGroup
  end
  self.ShopModule:TrackDataReport_Shop(1, TrackParams)
end

function SM_Common_GeneralShopUI:NeedAutoTickSystem()
  return true
end

function SM_Common_GeneralShopUI:TryExitSystem(IsFromUI, TrackInfo)
  local ShopUISys = self:GetShopUISystem()
  if TrackInfo and ShopUISys and self.ShopModule then
    local TrackParams = {
      shop_id = ShopUISys:GetCurShopId(),
      shop_tab_id = ShopUISys:GetCurShopPageId()
    }
    local CurrentShopInfo = self.ShopModule:GetCurrentShopInfo()
    if CurrentShopInfo and CurrentShopInfo.ShopGroup then
      TrackParams.shop_group_id = CurrentShopInfo.ShopGroup
    end
    local ButtonName = TrackInfo
    self.ShopModule:TrackShopChange(ButtonName, TrackParams)
  end
  if not IsFromUI then
    _SP.AudioUtil.PlayAudioAt2DSync(14012)
  end
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem("CommonShopUI")
    self.HandleProxy = nil
  end
  self:GetShopUISystem():ClosePopPurchaseItem()
end

function SM_Common_GeneralShopUI:GetShopUISystem()
  return self:GetSubModuleSystem("GeneralShopUI")
end

return SM_Common_GeneralShopUI
