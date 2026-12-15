local c_UMG_IntelCenter_CliamReward_Refresh = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelCenter_CliamReward_Refresh:_GetSettlementSystem()
  return self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("SysSettlementUI")
end

function c_UMG_IntelCenter_CliamReward_Refresh:OnInitialize()
end

function c_UMG_IntelCenter_CliamReward_Refresh:OnUnInitialize()
  _SP.Logger.LogFormat("[CliamRewardRefresh] OnUnInitialize")
  if self._DataChangedBindID then
    local sysSettlement = self:_GetSettlementSystem()
    if sysSettlement and sysSettlement.UnRegisterDataChangedDelegate then
      sysSettlement:UnRegisterDataChangedDelegate(self._DataChangedBindID)
    end
    self._DataChangedBindID = nil
  end
end

function c_UMG_IntelCenter_CliamReward_Refresh:OnShow()
  _SP.Logger.LogFormat("[CliamRewardRefresh] OnShow")
  self:_OnDataChanged()
end

function c_UMG_IntelCenter_CliamReward_Refresh:OnHidden()
end

function c_UMG_IntelCenter_CliamReward_Refresh:_OnDataChanged()
  _SP.Logger.LogFormat("[CliamRewardRefresh] _OnDataChanged")
  self:_RefreshSWState()
  self:_RefreshBoxNumDisplay()
  self:_RefreshStaminaCost()
end

function c_UMG_IntelCenter_CliamReward_Refresh:_RefreshSWState()
  if not self.WidgetBP or not self.WidgetBP.SW_State then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local isComplete = sys:IsComplete()
  if self.WidgetBP.SW_State.SetActiveWidgetIndex then
    self.WidgetBP.SW_State:SetActiveWidgetIndex(isComplete and 0 or 1)
  end
end

function c_UMG_IntelCenter_CliamReward_Refresh:_RefreshBoxNumDisplay()
  if not self.WidgetBP then
    _SP.Logger.LogWarn("[CliamRewardRefresh] _RefreshBoxNumDisplay WidgetBP nil")
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    _SP.Logger.LogWarn("[CliamRewardRefresh] _RefreshBoxNumDisplay sys nil")
    return
  end
  local current = sys:BoxReward_GetCurrentBoxNum()
  local max = sys:BoxReward_GetMaxBoxNum()
  local hasReward = max > 0
  _SP.Logger.LogFormat("[CliamRewardRefresh] _RefreshBoxNumDisplay current=%d max=%d", current, max)
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local fmtLocID = locIDs.CliamReward_Refresh_BoxNum_Format
  local text
  if not hasReward then
    text = "0"
  elseif fmtLocID and fmtLocID > 0 then
    local fmt = _SP.MultiLanguageManager:GetLanguageTransData(fmtLocID)
    text = _SP.LocalizeUtil.FormatText(fmt, tostring(current), tostring(max))
  else
    text = string.format("%d/%d", current, max)
  end
  if self.WidgetBP.Text_Count_Complete and self.WidgetBP.Text_Count_Complete.SetText then
    self.WidgetBP.Text_Count_Complete:SetText(text)
  end
  if self.WidgetBP.Text_Count_Interrupt and self.WidgetBP.Text_Count_Interrupt.SetText then
    self.WidgetBP.Text_Count_Interrupt:SetText(text)
  end
  local visibleVis = UE.ESlateVisibility.SelfHitTestInvisible
  local hiddenVis = UE.ESlateVisibility.Collapsed
  if self.WidgetBP.Btn_Add and self.WidgetBP.Btn_Add.SetVisibility then
    self.WidgetBP.Btn_Add:SetVisibility(hasReward and visibleVis or hiddenVis)
  end
  if self.WidgetBP.Btn_Reduce and self.WidgetBP.Btn_Reduce.SetVisibility then
    self.WidgetBP.Btn_Reduce:SetVisibility(hasReward and visibleVis or hiddenVis)
  end
  if hasReward then
    if self.WidgetBP.Btn_Add and self.WidgetBP.Btn_Add.SetIsEnabled then
      self.WidgetBP.Btn_Add:SetIsEnabled(sys:BoxReward_CanNext())
    end
    if self.WidgetBP.Btn_Reduce and self.WidgetBP.Btn_Reduce.SetIsEnabled then
      self.WidgetBP.Btn_Reduce:SetIsEnabled(sys:BoxReward_CanPrev())
    end
  end
end

function c_UMG_IntelCenter_CliamReward_Refresh:_RefreshStaminaCost()
  if not (self.WidgetBP and self.WidgetBP.Text_Description) or not self.WidgetBP.Text_Description.SetText then
    return
  end
  local sys = self:_GetSettlementSystem()
  if not sys then
    return
  end
  local max = sys:BoxReward_GetMaxBoxNum()
  local hasReward = max > 0
  local locIDTab = self.ParentSubModule.SubModuleConfig.LocIDTable
  local mlm = _SP.MultiLanguageManager
  local text
  if not hasReward then
    if locIDTab.Hint_Incomplete and locIDTab.Hint_Incomplete > 0 then
      text = mlm:GetLanguageTransData(locIDTab.Hint_Incomplete)
    else
      text = ""
    end
  elseif locIDTab.Hint_Complete and locIDTab.Hint_Complete > 0 then
    text = mlm:GetLanguageTransData(locIDTab.Hint_Complete)
  else
    local perBox = sys:BoxReward_GetStaminaPerBox()
    local totalCost = sys:BoxReward_GetStaminaCost()
    text = string.format("%d/\231\174\177  \229\133\177\230\182\136\232\128\151 %d", perBox, totalCost)
  end
  self.WidgetBP.Text_Description:SetText(text)
end

function c_UMG_IntelCenter_CliamReward_Refresh:BindEvent_Btn_Add_ButtonClickedEvent()
  local sys = self:_GetSettlementSystem()
  if sys and sys.BoxReward_OnNextClicked then
    sys:BoxReward_OnNextClicked()
  end
end

function c_UMG_IntelCenter_CliamReward_Refresh:BindEvent_Btn_Reduce_ButtonClickedEvent()
  local sys = self:_GetSettlementSystem()
  if sys and sys.BoxReward_OnPrevClicked then
    sys:BoxReward_OnPrevClicked()
  end
end

return c_UMG_IntelCenter_CliamReward_Refresh
