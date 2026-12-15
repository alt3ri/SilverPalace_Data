local SM_Common_BuffShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_BuffShopUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ShopsUI/SubModule_BuffShopUI/SMC_Common_BuffShopUI"):New()
SM_Common_BuffShopUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ShopsUI/SubModule_BuffShopUI/SL_Common_BuffShopUI"):New()

function SM_Common_BuffShopUI:OnConstruct(MainModuleConfig, WaitingList)
  self.HandleProxy = self:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BuffShopUI,
    AudioID = 0,
    WidgetName = "UMG_Main_BuffShopUI"
  })
  self.ShopModule = self:GetOtherSubModule("ShopModule")
  local Params = _SP.SystemFunctionController:GetSystemFunctionActiveParams(_SP.SystemFunctionController.Config.SystemFunctionType.BuffShopUI)
  if Params.ActiveParams.SystemJump then
    self.CurShopID = Params.ActiveParams.SystemJump.IntArgs[1]
  elseif Params.ActiveParams.OpenShop then
    self.CurShopID = Params.ActiveParams.OpenShop.ShopID
  else
    _SP.Logger.LogWarn("SM_Common_BuffShopUI:OnConstruct Params is unknown")
    return
  end
  self:GetSubModuleSystem("BuffShopUI"):UpdateShopData(self.CurShopID)
  self.ShopModule:InitShopNetData(self.CurShopID, WaitingList)
  _SP.Logger.LogFormat("SM_Common_BuffShopUI:OnConstruct CurShopID:%q", self.CurShopID)
end

function SM_Common_BuffShopUI:OnInitialize(MainModuleConfig, WaitingList)
end

function SM_Common_BuffShopUI:OnUnInitialize()
end

function SM_Common_BuffShopUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  if not self.ShopModule:IsShopDataValid(self.CurShopID) then
    _SP.Logger.LogWarn("SM_Common_BuffShopUI:OnSystemFunctionLoad Shop Data is invalid ShopID:%d", self.CurShopID)
    self:TryExitSystem(false)
    return
  end
  self.ShopModule:GetSequencePlayerSystem():LoadShopSequence(WaitingList, self.CurShopID, self, self.OnSequenceLoaded)
end

function SM_Common_BuffShopUI:OnSystemFunctionUnLoad(Params)
  self.ShopModule:GetSequencePlayerSystem():UnloadShopSequence(self.CurShopID)
end

function SM_Common_BuffShopUI:OnSystemFunctionActive(Params)
  self.CurShopID = 0
  if Params.ActiveParams.SystemJump then
    self.CurShopID = Params.ActiveParams.SystemJump.IntArgs[1]
  elseif Params.ActiveParams.OpenShop then
    self.CurShopID = Params.ActiveParams.OpenShop.ShopID
  else
    _SP.Logger.LogError(string.format("SM_Common_BuffShopUI:OnSystemFunctionActive   Params is unknown    Params:%s", _SP.TableToString(Params))(""))
    self:TryExitSystem(true)
    return
  end
  if Params.ActiveParams.OpenShop and Params.ActiveParams.OpenShop.NpcInstanceID then
    self.NpcInstanceID = Params.ActiveParams.OpenShop.NpcInstanceID
  end
  self:GetSubModuleSystem("BuffShopUI"):InitShopId(self.CurShopID)
  self:RealOpenShopUI()
  self.GuideParams = Params.ObserverParams ~= nil and Params.ObserverParams.Guide_Highlight or nil
  self:TrackShop_OnOpen()
end

function SM_Common_BuffShopUI:TrackShop(buttonType, extraParams)
  local ShopUISys = self:GetSubModuleSystem("BuffShopUI")
  if not (buttonType and ShopUISys) or not self.ShopModule then
    return
  end
  local TrackParams = extraParams or {}
  TrackParams.shop_id = ShopUISys.CurShopId
  TrackParams.shop_tab_id = 0
  local CurrentShopInfo = self.ShopModule:GetCurrentShopInfo()
  if CurrentShopInfo and CurrentShopInfo.ShopGroup then
    TrackParams.shop_group_id = CurrentShopInfo.ShopGroup
  end
  self.ShopModule:TrackShopChange(buttonType, TrackParams)
end

function SM_Common_BuffShopUI:TrackShop_OnOpen()
  local SystemFunctionGroup = "BuffShopUI"
  if not _SP.SystemFunctionController:IsGroupFirstActivating(SystemFunctionGroup) then
    return
  end
  self.ShopFrom = _SP.SystemFunctionController:GetAnotherSwitchingGroup(SystemFunctionGroup)
  local ShopUISys = self:GetSubModuleSystem("BuffShopUI")
  local GoodsIDs = {}
  if ShopUISys.ShopItemListDataSort then
    for _, CommodityId in ipairs(ShopUISys.ShopItemListDataSort) do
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

function SM_Common_BuffShopUI:OnSystemFunctionDeActive(Params)
  self:GetSubModuleSystem("BuffShopUI"):CloseShop()
end

function SM_Common_BuffShopUI:OnSequenceLoaded()
  self.ShopModule:GetSequencePlayerSystem():PlayShopSequence(self.CurShopID, 1)
end

function SM_Common_BuffShopUI:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function SM_Common_BuffShopUI:NeedAutoTickSystem()
  return true
end

function SM_Common_BuffShopUI:RealOpenShopUI()
  self:GetSubModuleSystem("BuffShopUI"):RealOpenShopUI()
end

function SM_Common_BuffShopUI:SetShopUIOpen(IsOpen)
  if not IsOpen then
    self:CloseWidget("UMG_Main_BuffShopUI")
  else
    self:OpenWidget("UMG_Main_BuffShopUI")
  end
end

function SM_Common_BuffShopUI:TryExitSystem(IsFromUI, TrackInfo)
  self:TrackShop(TrackInfo)
  if not IsFromUI then
    _SP.AudioUtil.PlayAudioAt2DSync(14012)
  end
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

return SM_Common_BuffShopUI
