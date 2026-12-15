local s_CSM_ActivitySkinMysteryBoxUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ActivitySkinMysteryBoxUI:OnConstruct(WaitingList)
  self.OnMysteryBoxDataRefreshDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._HandleProxy = nil
  self.SkinBlindBoxModule = nil
  self._ActivityMainUISystem = nil
  self._ActivityID = 0
  self._WidgetName = nil
  self._DataUpdateHandle = nil
  self._CachedData = {}
end

function s_CSM_ActivitySkinMysteryBoxUI:OnInitialize(WaitingList)
  self.SkinBlindBoxModule = self:GetOtherSubModule("SkinBlindBox")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self._ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
  if self.SkinBlindBoxModule then
    self._DataUpdateHandle = self.SkinBlindBoxModule:RegisterDataUpdateDelegate(self, self.OnSkinBlindBoxDataUpdate)
  else
    _SP.Logger.LogWarn("s_CSM_ActivitySkinMysteryBoxUI:OnInitialize SkinBlindBox module is nil")
  end
  self._HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.Activity_SkinBlindBoxUI,
    AudioID = 0
  })
end

function s_CSM_ActivitySkinMysteryBoxUI:OnUnInitialize()
  if self._ActivityMainUISystem then
    self._ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  if self.SkinBlindBoxModule and self._DataUpdateHandle then
    self.SkinBlindBoxModule:UnRegisterDataUpdateDelegate(self._DataUpdateHandle)
    self._DataUpdateHandle = nil
  end
  if self.OnMysteryBoxDataRefreshDelegate then
    self.OnMysteryBoxDataRefreshDelegate:RemoveAll()
  end
  self._HandleProxy = nil
  self.SkinBlindBoxModule = nil
  self._ActivityMainUISystem = nil
  self:ClearActivityState(false)
end

function s_CSM_ActivitySkinMysteryBoxUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self.ViewModel = self.ViewModel or self.ParentSubModule:GetViewModel()
  local SwitcherParams = Params and Params.SwitcherParams or nil
  if not SwitcherParams then
    _SP.Logger.LogWarn("s_CSM_ActivitySkinMysteryBoxUI:OnSystemFunctionActive SwitcherParams is nil")
    return
  end
  if not _SP.SPUtil.IsNullOrEmpty(SwitcherParams.WidgetName) then
    self._WidgetName = SwitcherParams.WidgetName
    local bValidActivity = self:SetActivityID(SwitcherParams.ActivityID, SwitcherParams.PreparedActivityData)
    if self._ActivityMainUISystem and bValidActivity then
      self._ActivityMainUISystem:OpenActivityWidget("ActivitySkinBlindBoxUI", self._WidgetName, self._ActivityID, self)
    end
    return
  end
  self:SetActivityID(SwitcherParams.ActivityID, SwitcherParams.PreparedActivityData)
end

function s_CSM_ActivitySkinMysteryBoxUI:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  local SwitcherParams = Params and Params.SwitcherParams or nil
  if not SwitcherParams then
    return
  end
  local PreviousWidgetName = self._WidgetName
  if not _SP.SPUtil.IsNullOrEmpty(SwitcherParams.WidgetName) then
    self._WidgetName = SwitcherParams.WidgetName
  end
  if SwitcherParams.ActivityID ~= nil then
    local bValidActivity = self:SetActivityID(SwitcherParams.ActivityID, SwitcherParams.PreparedActivityData)
    if PreviousWidgetName ~= self._WidgetName and self.ViewModel and PreviousWidgetName then
      self.ViewModel:CloseWidget(PreviousWidgetName)
    end
    if self._ActivityMainUISystem and self._WidgetName and bValidActivity then
      self._ActivityMainUISystem:OpenActivityWidget("ActivitySkinBlindBoxUI", self._WidgetName, self._ActivityID, self)
    end
    return
  end
  self:RefreshCachedData(true)
end

function s_CSM_ActivitySkinMysteryBoxUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self._ActivityMainUISystem then
    self._ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  if self.ViewModel and self._WidgetName then
    self.ViewModel:CloseWidget(self._WidgetName)
  end
  self:ClearActivityState(true)
end

function s_CSM_ActivitySkinMysteryBoxUI:SetActivityID(ActivityID, PreparedActivityData)
  ActivityID = tonumber(ActivityID) or 0
  if ActivityID <= 0 then
    _SP.Logger.LogWarn("s_CSM_ActivitySkinMysteryBoxUI:SetActivityID invalid ActivityID:%s", tostring(ActivityID))
    self:ClearActivityState(true)
    return false
  end
  if not self.SkinBlindBoxModule then
    _SP.Logger.LogWarn("s_CSM_ActivitySkinMysteryBoxUI:SetActivityID SkinBlindBox module is nil, ActivityID:%d", ActivityID)
    return false
  end
  local bActivityChanged = self._ActivityID ~= ActivityID
  if bActivityChanged and self._ActivityMainUISystem then
    self._ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  self._ActivityID = ActivityID
  self:RefreshCachedData(true)
  if bActivityChanged and not PreparedActivityData then
    self.SkinBlindBoxModule:RequestData(ActivityID)
  end
  return true
end

function s_CSM_ActivitySkinMysteryBoxUI:GetActivityID()
  return self._ActivityID
end

function s_CSM_ActivitySkinMysteryBoxUI:RefreshCachedData(bBroadcast)
  local ActivityID = self._ActivityID
  if not self.SkinBlindBoxModule or ActivityID <= 0 then
    self._CachedData = {}
    if bBroadcast then
      self.OnMysteryBoxDataRefreshDelegate:Broadcast(ActivityID)
    end
    return
  end
  local Config = self.SkinBlindBoxModule:GetBlindBoxConfig(ActivityID)
  local GrandPrize, FirstReward
  local AdditionRewards = {}
  if Config then
    GrandPrize = self.SkinBlindBoxModule:GetGrandPrize(ActivityID)
    if GrandPrize then
      local DropID = GrandPrize.ItemID
      local ItemData = self.ItemTableReader and self.ItemTableReader:GetItemTableDataByID(GrandPrize.ItemID)
      if ItemData and ItemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddDrop and ItemData.Param and ItemData.Param[1] then
        DropID = ItemData.Param[1]
      end
      local DropRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DropID) or {}
      for Index, RewardText in ipairs(DropRewardShow) do
        local RewardParams = _SP.SPUtil.split(RewardText, "=")
        local Reward = {
          ItemID = tonumber(RewardParams[1]) or 0,
          ItemCount = tonumber(RewardParams[2]) or 0,
          bObtained = GrandPrize.bObtained,
          RemainCount = GrandPrize.bObtained and 0 or 1
        }
        if 1 == Index then
          FirstReward = Reward
        else
          AdditionRewards[#AdditionRewards + 1] = Reward
        end
      end
    end
  end
  self._CachedData = {
    ActivityID = ActivityID,
    Config = Config,
    RewardPool = Config and self.SkinBlindBoxModule:GetRewardPool(ActivityID) or {},
    DrawRecords = Config and self.SkinBlindBoxModule:GetDrawRecords(ActivityID) or {},
    ShowCaseVideo = self.SkinBlindBoxModule:GetShowCaseVideo(ActivityID),
    GrandPrize = GrandPrize,
    FirstReward = FirstReward,
    AdditionRewards = AdditionRewards
  }
  if bBroadcast then
    self.OnMysteryBoxDataRefreshDelegate:Broadcast(ActivityID)
  end
end

function s_CSM_ActivitySkinMysteryBoxUI:GetBlindBoxConfig()
  local Config = self._CachedData and self._CachedData.Config
  if not Config then
    return nil
  end
  return _SP.DeepCopyTable(Config, {})
end

function s_CSM_ActivitySkinMysteryBoxUI:GetRewardPool()
  local RewardPool = self._CachedData and self._CachedData.RewardPool
  return RewardPool and _SP.DeepCopyTable(RewardPool, {}) or {}
end

function s_CSM_ActivitySkinMysteryBoxUI:GetGrandPrizeInfo()
  local GrandPrize = self._CachedData and self._CachedData.GrandPrize
  return GrandPrize and _SP.DeepCopyTable(GrandPrize, {}) or nil
end

function s_CSM_ActivitySkinMysteryBoxUI:GetFirstReward()
  local FirstReward = self._CachedData and self._CachedData.FirstReward
  return FirstReward and _SP.DeepCopyTable(FirstReward, {}) or nil
end

function s_CSM_ActivitySkinMysteryBoxUI:GetAdditionRewards()
  local AdditionRewards = self._CachedData and self._CachedData.AdditionRewards
  return AdditionRewards and _SP.DeepCopyTable(AdditionRewards, {}) or {}
end

function s_CSM_ActivitySkinMysteryBoxUI:GetDrawRecords()
  local DrawRecords = self._CachedData and self._CachedData.DrawRecords
  return DrawRecords and _SP.DeepCopyTable(DrawRecords, {}) or {}
end

function s_CSM_ActivitySkinMysteryBoxUI:GetShowCaseVideo()
  return self._CachedData and self._CachedData.ShowCaseVideo or nil
end

function s_CSM_ActivitySkinMysteryBoxUI:RegisterDataRefreshDelegate(LuaObject, Callback, ...)
  return self.OnMysteryBoxDataRefreshDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_ActivitySkinMysteryBoxUI:UnRegisterDataRefreshDelegate(BindID)
  self.OnMysteryBoxDataRefreshDelegate:UnRegister(BindID)
end

function s_CSM_ActivitySkinMysteryBoxUI:ClearActivityState(bBroadcast)
  self._ActivityID = 0
  self._WidgetName = nil
  self._CachedData = {}
  if bBroadcast then
    self.OnMysteryBoxDataRefreshDelegate:Broadcast(0)
  end
end

function s_CSM_ActivitySkinMysteryBoxUI:OnSkinBlindBoxDataUpdate(ActivityID)
  if ActivityID == self._ActivityID then
    self:RefreshCachedData(true)
  end
end

function s_CSM_ActivitySkinMysteryBoxUI:RequestDraw(bCheckCoin)
  if self._ActivityMainUISystem and self._ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return false
  end
  if not self.SkinBlindBoxModule or self._ActivityID <= 0 then
    return false
  end
  if bCheckCoin then
    local _, NeedNum = self.SkinBlindBoxModule:GetDrawCost(self._ActivityID)
    if NeedNum and not self.SkinBlindBoxModule:CheckDrawCoin(self._ActivityID) then
      self.SkinBlindBoxModule:ShowCoinExchangePopup(self._ActivityID)
      return false
    end
  end
  return self.SkinBlindBoxModule:RequestDraw(self._ActivityID)
end

return s_CSM_ActivitySkinMysteryBoxUI
