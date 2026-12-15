local s_CSM_RRUI_RedeemRewardSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType

function s_CSM_RRUI_RedeemRewardSystem:OnConstruct(waitingList)
end

function s_CSM_RRUI_RedeemRewardSystem:OnInitialize(waitingList)
  self.SystemFunctionControllerModule = self:GetOtherSubModule("SystemFunctionController")
  self.SystemFunctionHandle = self.SystemFunctionControllerModule:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RedeemRewardUI)
  self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnRedeemRewardHandleActive)
  self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnRedeemRewardHandleDeactive)
  self.SwitcherHandle = nil
  self.RedeemUIInfo = {}
  self.ItemTableReader = nil
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  end
end

function s_CSM_RRUI_RedeemRewardSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_RRUI_RedeemRewardSystem:OnActive()
end

function s_CSM_RRUI_RedeemRewardSystem:OnClear(waitingList)
end

function s_CSM_RRUI_RedeemRewardSystem:OnUnInitialize()
  if self.SystemFunctionHandle ~= nil then
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionDeActive()
    self.SystemFunctionHandle = nil
  end
end

function s_CSM_RRUI_RedeemRewardSystem:OnRedeemRewardHandleActive(Params)
  local redeemUIInfo = {}
  self.CostStaminaNum = Params.ActiveParams.RedeemRewardUI.CostStaminaNum or 0
  self.ExchangeRewardTransID = Params.ActiveParams.RedeemRewardUI.ExchangeRewardTransID or 1910000250
  self.CancelTransID = Params.ActiveParams.RedeemRewardUI.CancelTransID or 1910000249
  self.RateNum = Params.ActiveParams.RedeemRewardUI.RateNum or 1
  self.RateTransID = Params.ActiveParams.RedeemRewardUI.RateTransID or 1910000259
  self.TitleTransID = Params.ActiveParams.RedeemRewardUI.TitleTransID or 1880000115
  self.DescTransID = Params.ActiveParams.RedeemRewardUI.DescTransID or 1910000054
  self.GetTipsTransID = Params.ActiveParams.RedeemRewardUI.GetTipsTransID or 1910000055
  self.OnConfirmExchangeDelegate = Params.ActiveParams.RedeemRewardUI.OnConfirmExchangeDelegate
  self.OnCancelExchangeDelegate = Params.ActiveParams.RedeemRewardUI.OnCancelExchangeDelegate
  self.OnCloseExchangeDelegate = Params.ActiveParams.RedeemRewardUI.OnCloseExchangeDelegate
  self.RewardList = Params.ActiveParams.RedeemRewardUI.RewardList or {}
  self.DontExitWhenClickCancelButton = Params.ActiveParams.RedeemRewardUI.DontExitWhenClickCancelButton or false
  local IncomingStaminaType = Params.ActiveParams.RedeemRewardUI.StaminaType
  if IncomingStaminaType == StaminaType.IntelCenter then
    self.StaminaType = StaminaType.IntelCenter
  else
    self.StaminaType = StaminaType.Common
  end
  for k, v in ipairs(self.RewardList) do
    if self:CheckItemIsValid(v.item_id) then
      table.insert(redeemUIInfo, {
        item_id = v.item_id,
        item_amount = v.item_amount
      })
    end
  end
  self.SwitcherHandle = Params.SwitcherHandle
  self.RedeemUIInfo.Reward = redeemUIInfo
  self.ParentSubModule:SetRedeemRewardPopupUIShow(true)
end

function s_CSM_RRUI_RedeemRewardSystem:GetTitleTransID()
  return self.TitleTransID or 0
end

function s_CSM_RRUI_RedeemRewardSystem:GetGetTipsTransID()
  return self.GetTipsTransID or 0
end

function s_CSM_RRUI_RedeemRewardSystem:GetDescTransID()
  return self.DescTransID or 0
end

function s_CSM_RRUI_RedeemRewardSystem:GetExchangeRewardTransID()
  return self.ExchangeRewardTransID or 0
end

function s_CSM_RRUI_RedeemRewardSystem:GetCancelTransID()
  return self.CancelTransID or 0
end

function s_CSM_RRUI_RedeemRewardSystem:GetRewardRate()
  if not self.RateNum or self.RateNum <= 1 then
    return 1
  end
  return self.RateNum
end

function s_CSM_RRUI_RedeemRewardSystem:GetRateTransID()
  return self.RateTransID or 0
end

function s_CSM_RRUI_RedeemRewardSystem:GetEntryID()
  return self.EntryID or 0
end

function s_CSM_RRUI_RedeemRewardSystem:OnRedeemRewardHandleDeactive(Params)
  self.ParentSubModule:SetRedeemRewardPopupUIShow(false)
end

function s_CSM_RRUI_RedeemRewardSystem:TryDoExchangeCallback(Rate)
  if self.OnConfirmExchangeDelegate and type(self.OnConfirmExchangeDelegate) == "function" then
    self.OnConfirmExchangeDelegate(Rate)
  end
end

function s_CSM_RRUI_RedeemRewardSystem:TryDoCancelCallback()
  if self.OnCancelExchangeDelegate and type(self.OnCancelExchangeDelegate) == "function" then
    self.OnCancelExchangeDelegate()
  end
end

function s_CSM_RRUI_RedeemRewardSystem:TryDoCloseCallback()
  if self.OnCloseExchangeDelegate and type(self.OnCloseExchangeDelegate) == "function" then
    self.OnCloseExchangeDelegate()
  end
end

function s_CSM_RRUI_RedeemRewardSystem:TryExitSystem()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_RRUI_RedeemRewardSystem:GetRedeemUIInfo()
  return self.RedeemUIInfo
end

function s_CSM_RRUI_RedeemRewardSystem:CheckItemIsValid(item_id)
  local item_data
  if self.ItemTableReader ~= nil then
    item_data = self.ItemTableReader:GetItemInfoById(item_id)
  end
  return nil ~= item_data
end

function s_CSM_RRUI_RedeemRewardSystem:GetStaminaType()
  return self.StaminaType or StaminaType.Common
end

function s_CSM_RRUI_RedeemRewardSystem:GetStaminaProxy()
  local StaminaExchange = self:GetOtherSubModule("StaminaExchange")
  if nil == StaminaExchange then
    return nil
  end
  return StaminaExchange:GetStaminaProxy(self:GetStaminaType(), true)
end

function s_CSM_RRUI_RedeemRewardSystem:GetInsufficientToastTransID()
  local toastMap = self.SubModuleConfig.InsufficientToastTransID
  return toastMap[self:GetStaminaType()] or toastMap[StaminaType.Common]
end

function s_CSM_RRUI_RedeemRewardSystem:GetStaminaShowItemID()
  local proxy = self:GetStaminaProxy()
  if nil == proxy then
    return nil
  end
  local itemID = proxy:GetItemID()
  if nil == itemID or itemID <= 0 then
    return nil
  end
  return itemID
end

function s_CSM_RRUI_RedeemRewardSystem:GetCurrentStaminaCount()
  if self:GetStaminaType() == StaminaType.Common then
    return _SP.NetWork:GetStaminaCur() or 0
  end
  local proxy = self:GetStaminaProxy()
  if nil == proxy then
    _SP.Logger.LogWarn("s_CSM_RRUI_RedeemRewardSystem:GetCurrentStaminaCount stamina proxy is nil, StaminaType=%s", tostring(self:GetStaminaType()))
    return 0
  end
  return proxy:GetCurrentCount() or 0
end

function s_CSM_RRUI_RedeemRewardSystem:IsStaminaEnough(RewardRate)
  local OptionalAwardCost = self:GetStaminaCost()
  OptionalAwardCost = OptionalAwardCost * (RewardRate or 1)
  return OptionalAwardCost <= self:GetCurrentStaminaCount()
end

function s_CSM_RRUI_RedeemRewardSystem:GetStaminaCost()
  return self.CostStaminaNum or 0
end

function s_CSM_RRUI_RedeemRewardSystem:GetCurrencyInfo()
  if self:GetStaminaType() == StaminaType.Common then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
      local itemData = ItemTableReader:GetItemInfoById(_SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina)
      if itemData and itemData.Icon then
        local currencyInfo = {
          icon_path = itemData.Icon
        }
        return currencyInfo
      end
    end
    return {}
  end
  local proxy = self:GetStaminaProxy()
  if nil == proxy then
    _SP.Logger.LogWarn("s_CSM_RRUI_RedeemRewardSystem:GetCurrencyInfo stamina proxy is nil, StaminaType=%s", tostring(self:GetStaminaType()))
    return {}
  end
  local iconPath = proxy:GetIcon()
  if nil ~= iconPath and "" ~= iconPath then
    return {icon_path = iconPath}
  end
  return {}
end

return s_CSM_RRUI_RedeemRewardSystem
