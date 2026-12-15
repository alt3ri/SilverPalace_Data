local s_CSM_MCUI_MonthCardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_MCUI_MonthCardUI:OnConstruct()
  self.OnMonthCardDisplayInfoChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_MCUI_MonthCardUI:OnInitialize()
  self.MonthCardModule = self:GetOtherSubModule("StoreModule")
  self.MonthCardInfoHandle = self.MonthCardModule:RegisterOnGetMonthCardInfo(self, self.OnMonthCardInfoChanged)
  self.SystemFunctionControllerModule = self:GetOtherSubModule("SystemFunctionController")
  self.SysMonthCardRulesHandle = self.SystemFunctionControllerModule:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.MonthCardRules)
  if self.SysMonthCardRulesHandle then
    self.SysMonthCardRulesHandle:RegisterOnSystemFunctionActive(self, self.OnMonthCardRulesHandleActive)
    self.SysMonthCardRulesHandle:RegisterOnSystemFunctionDeActive(self, self.OnMonthCardRulesHandleDeActive)
  end
  self.SystemFunctionRewardHandle = self.SystemFunctionControllerModule:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.MonthCardReward)
  if self.SystemFunctionRewardHandle then
    self.SystemFunctionRewardHandle:RegisterOnSystemFunctionActive(self, self.OnMonthCardRewardHandleActive)
    self.SystemFunctionRewardHandle:RegisterOnSystemFunctionDeActive(self, self.OnTMonthCardRewardHandleDeActive)
  end
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  self.RewardSwitcherHandle = nil
  self.RewardData = nil
  self.RewardIDList = nil
end

function s_CSM_MCUI_MonthCardUI:OnUnInitialize()
  if self.MonthCardInfoHandle then
    self.MonthCardModule:UnRegisterOnMonthCardInfo(self.MonthCardInfoHandle)
    self.MonthCardInfoHandle = nil
  end
  if self.SystemFunctionRewardHandle then
    self.SystemFunctionRewardHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionRewardHandle:UnRegisterOnSystemFunctionDeActive()
    self.SystemFunctionRewardHandle = nil
  end
  if self.SysMonthCardRulesHandle then
    self.SysMonthCardRulesHandle:UnRegisterOnSystemFunctionActive()
    self.SysMonthCardRulesHandle:UnRegisterOnSystemFunctionDeActive()
    self.SysMonthCardRulesHandle = nil
  end
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
  self.OnMonthCardDisplayInfoChanged:RemoveAll()
end

function s_CSM_MCUI_MonthCardUI:OnMonthCardInfoChanged()
  self.OnMonthCardDisplayInfoChanged:Broadcast()
end

function s_CSM_MCUI_MonthCardUI:GetMonthCardDisplayInfo(cardID)
  local monthCardConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MonthCardTable, cardID)
  if not monthCardConfig then
    return nil
  end
  local cardInfo = self.MonthCardModule:GetMonthCardInfo()
  return {
    CardID = cardID,
    ChargeDays = monthCardConfig.ChargeDays,
    DaysUplimit = monthCardConfig.DaysUplimit,
    OnceRewards = monthCardConfig.OnceRewards,
    DailyRewards = monthCardConfig.DailyRewards,
    ExpireTime = cardInfo and cardInfo[cardID] and cardInfo[cardID].expire_time or 0
  }
end

function s_CSM_MCUI_MonthCardUI:RegisterMonthCardDisplayInfoChanged(luaobject, callback, ...)
  return self.OnMonthCardDisplayInfoChanged:Register(luaobject, callback, ...)
end

function s_CSM_MCUI_MonthCardUI:UnRegisterMonthCardDisplayInfoChanged(bindID)
  self.OnMonthCardDisplayInfoChanged:UnRegister(bindID)
end

function s_CSM_MCUI_MonthCardUI:OnMonthCardRulesHandleActive(Params)
  self.RulesSwitcherHandle = Params.SwitcherHandle
  self.ParentSubModule:OpenWidget("MonthCard_RulesPopup")
end

function s_CSM_MCUI_MonthCardUI:OnMonthCardRulesHandleDeActive(Params)
  self.ParentSubModule:CloseWidget("MonthCard_RulesPopup")
end

function s_CSM_MCUI_MonthCardUI:OnMonthCardRewardHandleActive(Params)
  local RewardData = {}
  for k, v in pairs(Params.ActiveParams.MonthCardReward) do
    RewardData[k] = v
  end
  self.RewardSwitcherHandle = Params.SwitcherHandle
  self.RewardData = RewardData
  self:AddRewardIDList()
  self.ParentSubModule:SetMonthCardRewardUIShow(true)
end

function s_CSM_MCUI_MonthCardUI:OnTMonthCardRewardHandleDeActive(Params)
  local SwitcherHandle = Params and Params.SwitcherHandle or nil
  if not SwitcherHandle or SwitcherHandle ~= self.RewardSwitcherHandle then
    return
  end
  self.RewardSwitcherHandle = nil
  self.ParentSubModule:SetMonthCardRewardUIShow(false)
  if self.MonthCardModule then
    self.MonthCardModule:NotifyMonthCardRewardFinished(SwitcherHandle)
  end
end

function s_CSM_MCUI_MonthCardUI:OnRulesPopupSystemEnter()
  if not self.RulesSwitcherHandle then
    _SP.SystemFunctionController:SwitchMutexGroup("MonthCardRules", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "MonthCardUI", {}, false)
  end
end

function s_CSM_MCUI_MonthCardUI:OnPopupSystemExit()
  if self.RewardSwitcherHandle ~= nil then
    self.RewardSwitcherHandle:OnSystemExit()
  end
  if nil ~= self.RulesSwitcherHandle then
    self.RulesSwitcherHandle:OnSystemExit()
    self.RulesSwitcherHandle = nil
  end
end

function s_CSM_MCUI_MonthCardUI:OnWorldStateChange(FromWorldState, ToWorldState)
end

function s_CSM_MCUI_MonthCardUI:AddRewardIDList()
  local RewardIDList = {}
  if self.RewardData then
    local RewardItems = self.RewardData.RewardItems or {}
    for i, RewardItem in ipairs(RewardItems) do
      RewardIDList[#RewardIDList + 1] = RewardItem.id
    end
  end
  self.RewardIDList = RewardIDList
end

function s_CSM_MCUI_MonthCardUI:GetMonthCardRewardData()
  return self.RewardData
end

function s_CSM_MCUI_MonthCardUI:GetMonthCardRewardIDList()
  return self.RewardIDList
end

return s_CSM_MCUI_MonthCardUI
