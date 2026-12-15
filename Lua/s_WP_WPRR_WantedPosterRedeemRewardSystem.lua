local s_WP_WPRR_WantedPosterRedeemRewardSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPRR_WantedPosterRedeemRewardSystem:OnConstruct(waitingList)
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:OnInitialize(waitingList)
  self.SystemFunctionControllerModule = self:GetOtherSubModule("SystemFunctionController")
  self.SystemFunctionHandle = self.SystemFunctionControllerModule:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterRedeemRewardUI)
  self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnWantedPosterRedeemRewardHandleActive)
  self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnWantedPosterRedeemRewardHandleDeactive)
  self.SwitcherHandle = nil
  self.RedeemUIInfo = {}
  self.ItemTableReader = nil
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  end
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:OnInitializeNetworkData(waitingList)
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:OnActive()
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:OnClear(waitingList)
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:OnUnInitialize()
  if self.SystemFunctionHandle ~= nil then
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionDeActive()
    self.SystemFunctionHandle = nil
  end
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:OnWantedPosterRedeemRewardHandleActive(Params)
  local redeemUIInfo = {}
  local entryID = Params.ActiveParams.WantedPosterRedeemRewardUI.EntryID
  self.EntryID = entryID
  local WantedPosterEntryTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, entryID)
  if not WantedPosterEntryTable then
    _SP.Logger.LogWarn("s_WP_WPRR_WantedPosterRedeemRewardSystem:OnWantedPosterRedeemRewardHandleActive WantedPosterEntryTable not found! EntryID:%s", tostring(entryID))
    self:TryExitSystem()
    return
  end
  self.RateNum = Params.ActiveParams.WantedPosterRedeemRewardUI.RateNum or 0
  self.TransID = Params.ActiveParams.WantedPosterRedeemRewardUI.TransID or 0
  local OptionalAwardDisplay = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(WantedPosterEntryTable.OptionalAward) or {}
  for i = 1, #OptionalAwardDisplay do
    local splitAward = _SP.SPUtil.split(OptionalAwardDisplay[i], "=")
    local itemID, itemAmount = splitAward[1], splitAward[2]
    redeemUIInfo[i] = {
      item_id = tonumber(itemID),
      item_amount = tonumber(itemAmount)
    }
  end
  local WantedPosterEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  if WantedPosterEnterModule then
    local IndexList = WantedPosterEnterModule:GetEntryChooseItems(self.EntryID) or {}
    table.sort(IndexList, function(a, b)
      if a ~= b then
        return a < b
      end
      return false
    end)
    local _, ItemInfoList = WantedPosterEnterModule:GetChooseDropItem(self.EntryID, IndexList)
    for k, v in ipairs(ItemInfoList or {}) do
      redeemUIInfo[#redeemUIInfo + 1] = {
        item_id = tonumber(v.ItemID),
        item_amount = tonumber(v.ItemCount)
      }
    end
  end
  self.SwitcherHandle = Params.SwitcherHandle
  self.RedeemUIInfo.Reward = redeemUIInfo
  self.ParentSubModule:SetWantedPosterRedeemRewardPopupUIShow(true)
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetRewardRate()
  return self.RateNum or 0
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetRateTransID()
  return self.TransID or 0
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetEntryID()
  return self.EntryID or 0
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:OnWantedPosterRedeemRewardHandleDeactive(Params)
  self.ParentSubModule:SetWantedPosterRedeemRewardPopupUIShow(false)
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:TryExitSystem()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetRedeemUIInfo()
  return self.RedeemUIInfo
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:CheckItemIsValid(item_id)
  local item_data
  if self.ItemTableReader ~= nil then
    item_data = self.ItemTableReader:GetItemInfoById(item_id)
  end
  return nil ~= item_data
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:IsStaminaEnough(RewardRate)
  local _, OptionalAwardCost = self:GetShowRewardTips()
  OptionalAwardCost = OptionalAwardCost * (RewardRate or 1)
  local CurrStamina = _SP.NetWork:GetStaminaCur()
  return OptionalAwardCost <= CurrStamina
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetShowRewardTips()
  local rewardItemTips, OptionalAwardCost = "\230\182\136\232\128\151\228\189\147\229\138\155\232\142\183\229\190\151\229\165\150\229\138\177", 0
  local WantedPosterTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, 101)
  OptionalAwardCost = WantedPosterTable.OptionalAwardCost
  return rewardItemTips, OptionalAwardCost
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetCurrencyInfo()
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
  return ""
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetFreeStaminaRemaining()
  if not self.WantedPosterGameplayModule then
    return 0
  end
  if not self.WantedPosterGameplayModule.GetFreeStaminaRemaining then
    return 0
  end
  return self.WantedPosterGameplayModule:GetFreeStaminaRemaining() or 0
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetStaminaShowItemID()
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

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetStaminaProxy()
  local StaminaExchange = self:GetOtherSubModule("StaminaExchange")
  if nil == StaminaExchange then
    return nil
  end
  return StaminaExchange:GetStaminaProxy(self:GetStaminaType(), true)
end

function s_WP_WPRR_WantedPosterRedeemRewardSystem:GetStaminaType()
  return _SP.DataManager.DataEnumTypeConfig.StaminaType.Common
end

return s_WP_WPRR_WantedPosterRedeemRewardSystem
