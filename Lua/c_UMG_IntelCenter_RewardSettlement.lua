local c_UMG_IntelCenter_RewardSettlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelCenter_RewardSettlement:_GetSettlementSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("SysSettlementUI")
end

function c_UMG_IntelCenter_RewardSettlement:OnInitialize()
  _SP.Logger.LogFormat("[RewardSettlement] OnInitialize")
  self._FilteredBreakdown = {}
  local listWidget = self.WidgetBP and self.WidgetBP.UniFallView_Reward
  if listWidget and listWidget.BP_OnEntryInitialized then
    self._RewardEntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(listWidget.BP_OnEntryInitialized, self, self._OnEntryInitialized)
  end
  local sysSettlement = self:_GetSettlementSystem()
  if sysSettlement and sysSettlement.RegisterDataChangedDelegate then
    self._DataChangedBindID = sysSettlement:RegisterDataChangedDelegate(self, self._OnDataChanged)
  end
end

function c_UMG_IntelCenter_RewardSettlement:OnUnInitialize()
  _SP.Logger.LogFormat("[RewardSettlement] OnUnInitialize")
  if self._DataChangedBindID then
    local sysSettlement = self:_GetSettlementSystem()
    if sysSettlement and sysSettlement.UnRegisterDataChangedDelegate then
      sysSettlement:UnRegisterDataChangedDelegate(self._DataChangedBindID)
    end
    self._DataChangedBindID = nil
  end
  if self._RewardEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._RewardEntryInitHandle)
    self._RewardEntryInitHandle = nil
  end
  self._FilteredBreakdown = nil
end

function c_UMG_IntelCenter_RewardSettlement:OnShow()
  self:_OnDataChanged()
end

function c_UMG_IntelCenter_RewardSettlement:OnHidden()
  if self.WidgetBP and self.WidgetBP.UniFallView_Reward and self.WidgetBP.UniFallView_Reward.ClearItems then
    self.WidgetBP.UniFallView_Reward:ClearItems()
  end
end

function c_UMG_IntelCenter_RewardSettlement:_OnDataChanged()
  self:_RefreshList()
end

function c_UMG_IntelCenter_RewardSettlement:_RefreshList()
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Reward then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  self._FilteredBreakdown = sys:Reward_GetItems()
  local count = #self._FilteredBreakdown
  if count > 0 then
    self.WidgetBP.UniFallView_Reward:BP_SetListItems(count)
  elseif self.WidgetBP.UniFallView_Reward.ClearItems then
    self.WidgetBP.UniFallView_Reward:ClearItems()
  end
end

function c_UMG_IntelCenter_RewardSettlement:_OnEntryInitialized(_DelegateID, Index, _Widget)
  Index = Index + 1
  local listWidget = self.WidgetBP and self.WidgetBP.UniFallView_Reward
  if not listWidget then
    return
  end
  local entry = listWidget:GetEntryWidgetFromItem(Index - 1)
  if not entry then
    return
  end
  local data = self._FilteredBreakdown and self._FilteredBreakdown[Index]
  if not data then
    return
  end
  local titleText = ""
  local itemCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, data.itemId)
  if itemCfg and itemCfg.Name and itemCfg.Name > 0 then
    titleText = _SP.MultiLanguageManager:GetLanguageTransData(itemCfg.Name) or ""
  end
  if entry.Text_Title and entry.Text_Title.SetText then
    entry.Text_Title:SetText(titleText)
  end
  if entry.Text_Value and entry.Text_Value.SetText then
    entry.Text_Value:SetText(string.format("x%d", data.itemNum or 0))
  end
end

return c_UMG_IntelCenter_RewardSettlement
