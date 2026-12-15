local s_WP_WPUID_WantedPosterUIDispatcher_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnConstruct(waitingList)
  self.bIsDisConnected = false
  self.EventInfoList = {}
  self.CurEventID = nil
  self.EventIDBase = 1
  self.CurSettlementType = self.SubModuleConfig.ESettlementType.None
  self:ResetLastSettlementType()
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnInitialize(waitingList)
  self.EEventType = self.SubModuleConfig.EEventType_New
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if self.WantedPosterGameplayModule then
    self.WantedPosterState = self.WantedPosterGameplayModule.SubModuleConfig.EState
    self.OnWantedPosterStateChangeHandle = self.WantedPosterGameplayModule:RegisterStateChangedEvent(self, self.OnWantedPosterStateChange)
    self.OnRoleBattleLeaveHandle = self.WantedPosterGameplayModule:RegisterStepRoleBattleLeaveEvent(self, self.OnRoleBattleLeave)
  end
  self:BindDelegate_Module()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnUnInitialize()
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  if self.WantedPosterGameplayModule then
    self.WantedPosterGameplayModule:UnregisterStateChangedEvent(self.OnWantedPosterStateChangeHandle)
    self.WantedPosterGameplayModule:UnRegisterStepRoleBattleLeaveEvent(self.OnRoleBattleLeaveHandle)
  end
  self:UnBindDelegate_Module()
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnActive()
  if self.WantedPosterGameplayModule and self.WantedPosterGameplayModule:IsFirstAndUnselectStep() then
    _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterFullScreenNotice", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "Normal", {FullScreenNoticeType = 1}, false)
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnClear()
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:BindDelegate_Module()
  self.BlessModule = self:GetOtherSubModule("Blessing")
  if self.BlessModule then
    self.OnReceived_RandomReward_Bless_Handle = self.BlessModule:RegisterChooseBlessingDelegate(self, self.OnReceived_RandomReward_Bless)
    self.OnReceived_RewardTip_Bless_Handle = self.BlessModule:RegisterBlessDataDelegate(self, self.OnReceived_RewardTip_Bless)
  end
  self.RelicModule = self:GetOtherSubModule("Relic")
  if self.RelicModule then
    self.OnReceived_RandomReward_Relic_Handle = self.RelicModule:RegisterChooseRelicDelegate(self, self.OnReceived_RandomReward_Relic)
    self.OnReceived_RewardTip_Relic_Handle = self.RelicModule:RegisterRelicDataDelegate(self, self.OnReceived_RewardTip_Relic)
  end
  self.GemModule = self:GetOtherSubModule("WantedPosterGemSystem")
  if self.GemModule then
    self.GemDataHandle_RewardTip = self.GemModule:RegisterGemRandomDataDelegate(self, self.OnReceived_RewardTip_Gem)
    self.GemDataHandle_RandomReward = self.GemModule:RegisterGemSelectDataDelegate(self, self.OnReceived_RandomReward_Gem)
    self.GemDataHandle_Evolution = self.GemModule:RegisterGemEvolutionDataDelegate(self, self.OnReceived_GemEvolution)
    self.GemDataHandle_Merge = self.GemModule:RegisterGemMergeDataDelegate(self, self.OnReceived_GemMerge)
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:UnBindDelegate_Module()
  if self.BlessModule then
    self.BlessModule:UnRegisterChooseBlessingDelegate(self.OnReceived_RandomReward_Bless_Handle)
    self.BlessModule:UnRegisterBlessDataDelegate(self.OnReceived_RewardTip_Bless_Handle)
  end
  if self.RelicModule then
    self.RelicModule:UnRegisterChooseRelicDelegate(self.OnReceived_RandomReward_Relic_Handle)
    self.RelicModule:UnRegisterRelicDataDelegate(self.OnReceived_RewardTip_Relic_Handle)
  end
  if self.GemModule then
    self.GemModule:UnRegisterGemRandomDataDelegate(self.GemDataHandle_RewardTip)
    self.GemModule:UnRegisterGemSelectDataDelegate(self.GemDataHandle_RandomReward)
    self.GemModule:UnRegisterGemEvolutionDataDelegate(self.GemDataHandle_Evolution)
    self.GemModule:UnRegisterGemMergeDataDelegate(self.GemDataHandle_Merge)
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnRoleBattleLeave()
  self:TrySettlement()
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnWantedPosterStateChange(OldState, NewState)
  if NewState == self.WantedPosterState.InBattle then
    self:SetCurSettlementType(self.SubModuleConfig.ESettlementType.Battle)
  elseif NewState == self.WantedPosterState.InTransmit then
    self:ClearEvent(true)
    self:ResetLastSettlementType()
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:SetCurSettlementType(InSettlementType)
  self._LastSettlementType = self.CurSettlementType
  self.CurSettlementType = InSettlementType
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:SetCurSettlementType", self.CurSettlementType)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:RestoreLastSettlementType()
  if self._LastSettlementType ~= nil then
    self:SetCurSettlementType(self._LastSettlementType)
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:ResetLastSettlementType()
  self._LastSettlementType = nil
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:TrySettlement()
  if self.bIsDisConnected then
    return
  end
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:TrySettlement CurSettlementType", self.CurSettlementType)
  self:TryDoEvent(true)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:ObserveSystem()
  self.ObserverHandle_Adventure = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterAdventureUI)
  if self.ObserverHandle_Adventure then
    self.OnAdventureActiveHandle = self.ObserverHandle_Adventure:RegisterOnSystemFunctionActive(self, self.OnAdventureActive)
    self.OnAdventureDeActiveHandle = self.ObserverHandle_Adventure:RegisterOnSystemFunctionDeActive(self, self.OnAdventureDeActive)
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:UnObserveSystem()
  if self.ObserverHandle_Adventure then
    self.ObserverHandle_Adventure:UnRegisterOnSystemFunctionActive(self.OnAdventureActiveHandle)
    self.ObserverHandle_Adventure:UnRegisterOnSystemFunctionDeActive(self.OnAdventureDeActiveHandle)
    self.ObserverHandle_Adventure = nil
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnAdventureActive()
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnAdventureDeActive()
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:AddEventInfo(EventType, ...)
  if not EventType then
    _SP.Logger.LogWarn("s_WP_WPUID_WantedPosterUIDispatcher_New:AddEventInfo EventType Could Not Find,EventType is %s ", tostring(EventType))
    return
  end
  local EventID = self.EventIDBase + 1
  self.EventIDBase = self.EventIDBase + 1
  local EventInfo = {
    EventType = EventType,
    EventID = EventID,
    Args = {
      ...
    }
  }
  self.EventInfoList[#self.EventInfoList + 1] = EventInfo
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:AddEventInfo EventType is,EventID", EventType, EventID)
  self:TryDoEvent(false)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:TryDoEvent(bForce)
  if 0 == #self.EventInfoList then
    self.CurEventID = nil
    if bForce and self.CurSettlementType ~= self.SubModuleConfig.ESettlementType.None then
      self:SetCurSettlementType(self.SubModuleConfig.ESettlementType.None)
    end
    return
  end
  if not bForce and self.CurSettlementType ~= self.SubModuleConfig.ESettlementType.None then
    _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:TryDoEvent Failed, bForce is,CurEveCurSettlementType is", bForce, self.CurSettlementType)
    return
  elseif bForce and self.CurSettlementType ~= self.SubModuleConfig.ESettlementType.None then
    self:SetCurSettlementType(self.SubModuleConfig.ESettlementType.None)
  end
  if self.CurEventID ~= nil then
    _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:TryDoEvent Failed, CurEventID is", self.CurEventID)
    return
  end
  local EventInfo = self.EventInfoList[1]
  self:DoEvent(EventInfo)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:DoEvent(EventInfo)
  if not EventInfo or not EventInfo.EventType then
    return
  end
  local EventFunctionName = self.SubModuleConfig.EventTypeFunctionName[EventInfo.EventType]
  if not EventFunctionName then
    _SP.Logger.LogWarn("s_WP_WPUID_WantedPosterUIDispatcher_New:DoEvent EventFunctionName Could Not Find, EventType is %s", tostring(EventInfo.EventType))
    table.remove(self.EventInfoList, 1)
    self:TryDoEvent(false)
    return
  end
  if type(self[EventFunctionName]) ~= "function" then
    _SP.Logger.LogWarn("s_WP_WPUID_WantedPosterUIDispatcher_New:DoEvent EventFunctionName is not function, EventType is %s", tostring(EventInfo.EventType))
    table.remove(self.EventInfoList, 1)
    self:TryDoEvent(false)
    return
  end
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:DoEvent EventID is, EventType is", EventInfo.EventID, EventInfo.EventType)
  self.CurEventID = EventInfo.EventID
  self[EventFunctionName](self, self.CurEventID, table.unpack(EventInfo.Args))
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnEventEnd(EventID, bIsFinish)
  if not EventID then
    _SP.Logger.LogWarn("s_WP_WPUID_WantedPosterUIDispatcher_New:OnEventEnd EventID %s is nil", EventID)
    return
  end
  if nil == bIsFinish then
    bIsFinish = true
  end
  if EventID ~= self.CurEventID then
    _SP.Logger.LogWarn("s_WP_WPUID_WantedPosterUIDispatcher_New:OnEventEnd EventID %s is no Equal CurEventID %s", tostring(EventID), tostring(self.CurEventID))
    return
  end
  local EventInfo = self:GetEventInfoByEventID(EventID)
  if not EventInfo then
    _SP.Logger.LogWarn("s_WP_WPUID_WantedPosterUIDispatcher_New:OnEventEnd EventInfo is nil, EventID is %s", tostring(EventID))
    return
  end
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnEventEnd, EventID is,bIsFinish is,EventType is", EventID, bIsFinish, EventInfo.EventType)
  local RemoveIndex = -1
  for index, EventInfo in pairs(self.EventInfoList) do
    if EventInfo.EventID == EventID then
      RemoveIndex = index
      break
    end
  end
  if RemoveIndex > 0 then
    table.remove(self.EventInfoList, RemoveIndex)
  end
  if not bIsFinish then
    self.CurEventID = nil
    if _SP.SystemFunctionController:IsActiveGroup("WantedPosterBackground") then
      local EventInfo = self.EventInfoList[1]
      if EventInfo and EventInfo.EventType and self.SubModuleConfig.EventTypeInBackgroundModuleMap[EventInfo.EventType] then
        self:TryDoEvent(true)
      end
    end
  else
    self.CurEventID = nil
    self:CheckCloseBackgroundModule()
    self:TryDoEvent(true)
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:CheckCloseBackgroundModule()
  local bNeedCloseBackgroundModule = true
  local EventInfo = self.EventInfoList[1]
  if EventInfo and EventInfo.EventType and self.SubModuleConfig.EventTypeInBackgroundModuleMap[EventInfo.EventType] then
    bNeedCloseBackgroundModule = false
  end
  if bNeedCloseBackgroundModule and _SP.SystemFunctionController:IsActiveGroup("WantedPosterBackground") then
    local SwitcherHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterBackground)
    if SwitcherHandle then
      SwitcherHandle:OnSystemExit("WantedPosterUIDispatcherClose", true)
    end
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:GetEventInfoByEventID(EventID)
  if not EventID then
    return
  end
  for _, EventInfo in pairs(self.EventInfoList) do
    if EventInfo.EventID == EventID then
      local TempEventInfo = {}
      TempEventInfo = _SP.DeepCopyTable(EventInfo, {})
      return TempEventInfo
    end
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:ClearEvent(bNeedWarning)
  if bNeedWarning then
    if self.CurEventID then
      _SP.Logger.LogWarn("s_WP_WPUID_WantedPosterUIDispatcher_New:ClearEvent CurEventID is %s should be nil", tostring(self.CurEventID))
    end
    for _, EventInfo in pairs(self.EventInfoList) do
      _SP.Logger.LogWarn("s_WP_WPUID_WantedPosterUIDispatcher_New:ClearEvent EventID is %s,EventType is %s", tostring(EventInfo.EventID), tostring(EventInfo.EventType))
    end
  end
  self.CurEventID = nil
  self.EventInfoList = {}
  self:SetCurSettlementType(self.SubModuleConfig.ESettlementType.None)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnDisConnected()
  self.bIsDisConnected = true
  self:ClearEvent()
  if _SP.SystemFunctionController:IsActiveGroup("WantedPosterBackground") then
    local SwitcherHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterBackground)
    if SwitcherHandle then
      SwitcherHandle:OnSystemExit("WantedPosterUIDispatcher", true)
      _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnDisConnected")
    end
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnEstablished()
  self.bIsDisConnected = false
  self:RestoreLastSettlementType()
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:DoEvent_AddEventToBackgroundModule(EventID, ...)
  local EventInfo = self:GetEventInfoByEventID(EventID)
  if not EventInfo then
    _SP.Logger.LogWarn("s_WP_WPUID_WantedPosterUIDispatcher_New:DoEvent_AddEventToBackgroundModule EventInfo is nil, EventID is %s", tostring(EventID))
    return
  end
  local EventType = EventInfo.EventType
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:DoEvent_AddEventToBackgroundModule EventID is,EventType is", EventID, EventType)
  local Params = {
    EventID = EventID,
    EventType = EventType,
    Args = {
      ...
    }
  }
  if _SP.SystemFunctionController:IsSystemFunctionActive(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterGemShopUI) or _SP.SystemFunctionController:IsSystemFunctionActive(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterBlessingShopUI) or _SP.SystemFunctionController:IsSystemFunctionActive(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterRelicShopUI) then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("WantedPosterBackground", Params, "WantedPosterUIDispatcher")
  else
    _SP.SystemFunctionController:SwitchGroupBySystemLogic("WantedPosterBackground", Params, "WantedPosterUIDispatcher")
  end
  if EventInfo.EventType == self.EEventType.RandomReward_Bless then
    self.ParentSubModule:OnRewardOpen(_SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Bless)
  elseif EventInfo.EventType == self.EEventType.RandomReward_Relic then
    self.ParentSubModule:OnRewardOpen(_SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Relic)
  elseif EventInfo.EventType == self.EEventType.RandomReward_Gem then
    self.ParentSubModule:OnRewardOpen(_SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Gem)
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RandomReward_Bless(BlessRewardInfo)
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RandomReward_Bless")
  local WantedPosterBackgroundModule = self:GetOtherSubModule("WantedPosterBackground")
  if WantedPosterBackgroundModule and WantedPosterBackgroundModule:CheckIsRefreshReward(BlessRewardInfo) then
    return
  end
  self:AddEventInfo(self.EEventType.RandomReward_Bless, BlessRewardInfo)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RandomReward_Relic(RelicRewardInfo)
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RandomReward_Relic")
  local WantedPosterBackgroundModule = self:GetOtherSubModule("WantedPosterBackground")
  if WantedPosterBackgroundModule and WantedPosterBackgroundModule:CheckIsRefreshReward(RelicRewardInfo) then
    return
  end
  self:AddEventInfo(self.EEventType.RandomReward_Relic, RelicRewardInfo)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RandomReward_Gem(GemRewardInfo)
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RandomReward_Gem")
  local WantedPosterBackgroundModule = self:GetOtherSubModule("WantedPosterBackground")
  if WantedPosterBackgroundModule and WantedPosterBackgroundModule:CheckIsRefreshReward(GemRewardInfo) then
    return
  end
  self:AddEventInfo(self.EEventType.RandomReward_Gem, GemRewardInfo)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RewardTip_Bless(BlessIDList)
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RewardTip_Bless")
  self:AddEventInfo(self.EEventType.RewardTip_Bless, BlessIDList)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RewardTip_Relic(RelicIDList)
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RewardTip_Relic")
  local RelicIDList_Normal, RelicIDList_Negative = self:SplitRelic(RelicIDList)
  if #RelicIDList_Normal > 0 then
    self:AddEventInfo(self.EEventType.RewardTip_Relic, RelicIDList_Normal)
  end
  if #RelicIDList_Negative > 0 then
    self:AddEventInfo(self.EEventType.RewardTip_RelicNegative, RelicIDList_Negative)
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:SplitRelic(DataIDList)
  local RelicIDList = {}
  local RelicIDList_Negative = {}
  for _, DataID in pairs(DataIDList) do
    local RelicConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, DataID)
    if RelicConfig and RelicConfig.Quality then
      if RelicConfig.Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative then
        RelicIDList_Negative[#RelicIDList_Negative + 1] = DataID
      else
        RelicIDList[#RelicIDList + 1] = DataID
      end
    end
  end
  return RelicIDList, RelicIDList_Negative
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RewardTip_Gem(GemInfoList)
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_RewardTip_Gem")
  for _, GemInfo in pairs(GemInfoList) do
    self:AddEventInfo(self.EEventType.RewardTip_Gem, GemInfo)
  end
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_GemEvolution(EvolveList)
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_GemEvolution")
  self:AddEventInfo(self.EEventType.GemEvolution, EvolveList)
end

function s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_GemMerge(MergeList)
  _SP.Logger.Log("s_WP_WPUID_WantedPosterUIDispatcher_New:OnReceived_GemMerge")
  self:AddEventInfo(self.EEventType.GemMerge, MergeList)
end

return s_WP_WPUID_WantedPosterUIDispatcher_New
