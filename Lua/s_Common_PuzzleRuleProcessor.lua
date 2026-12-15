local s_Common_PuzzleRuleProcessor = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_PuzzleRuleProcessor:OnConstruct()
  _SP.Logger.Log(string.format("s_Common_PuzzleRuleProcessor:OnConstruct"))
  self.bMessageDataDirty = false
  self.NotifyMessageEventHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNotifyPuzzleMessage, self, self.OnNotifyMessage)
  self.MessageNotifyDataList = {}
  self.RulePuzzles = {}
  self.InteractingObjectInstanceIDLUT = {}
  self.FinishedScenarioIDList = {}
  self.PlayingScenarioToInstanceUID = {}
  self.AllScenarioFinishedIDList = {}
  self.ExternalScenarioFinishWarnedList = {}
  self.ScenarioPlaybackSuppressionReasons = {}
end

function s_Common_PuzzleRuleProcessor:OnInitialize(WaitingList)
  local ScenarioModule = _SP.ModuleManager.CurrentModule:GetSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    self.ScenarioSystem = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  end
  if self.ScenarioSystem then
    self.ScenarioFinishHandle = self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:Register(self, self.OnScenarioPlayOver)
  end
end

function s_Common_PuzzleRuleProcessor:OnUnInitialize()
  _SP.Logger.Log(string.format("s_Common_PuzzleRuleProcessor:OnUnInitialize"))
  _SP.CppEventCenter:UnRegisterCppEvent(self.NotifyMessageEventHandle)
  if self.ScenarioFinishHandle and self.ScenarioSystem then
    self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.ScenarioFinishHandle)
    self.ScenarioFinishHandle = nil
  end
  self.FinishedScenarioIDList = {}
  self.PlayingScenarioToInstanceUID = {}
  self.AllScenarioFinishedIDList = {}
  self.ExternalScenarioFinishWarnedList = {}
  self.ScenarioPlaybackSuppressionReasons = {}
  self.RulePuzzles = {}
  self.MessageNotifyDataList = {}
end

function s_Common_PuzzleRuleProcessor:AddPuzzle(PuzzleInstance)
  local InstanceUID = PuzzleInstance.InstanceUID
  if self.RulePuzzles[InstanceUID] ~= nil then
    return false
  end
  self.RulePuzzles[InstanceUID] = PuzzleInstance
  local PuzzleInteractingObjectInstanceIDs = self:GetPuzzleInteractingObjectInstanceIDs(PuzzleInstance)
  for _, InteractingObjectInstanceID in ipairs(PuzzleInteractingObjectInstanceIDs) do
    self.InteractingObjectInstanceIDLUT[InteractingObjectInstanceID] = PuzzleInstance.InstanceUID
  end
  return true
end

function s_Common_PuzzleRuleProcessor:RemovePuzzle(PuzzleInstance)
  if self.RulePuzzles[PuzzleInstance.InstanceUID] ~= PuzzleInstance then
    return false
  end
  self.RulePuzzles[PuzzleInstance.InstanceUID] = nil
  local PuzzleInteractingObjectInstanceIDs = self:GetPuzzleInteractingObjectInstanceIDs(PuzzleInstance)
  for _, InteractingObjectInstanceID in ipairs(PuzzleInteractingObjectInstanceIDs) do
    self.InteractingObjectInstanceIDLUT[InteractingObjectInstanceID] = nil
  end
  return true
end

function s_Common_PuzzleRuleProcessor:GetPuzzleInteractingObjectInstanceIDs(PuzzleInstance)
  local Ids = {}
  for _, PuzzleObject in pairs(PuzzleInstance.PuzzleObjects) do
    local Id = PuzzleObject:GetInteractingObjectInstanceID()
    if nil ~= Id then
      table.insert(Ids, Id)
    end
  end
  return Ids
end

function s_Common_PuzzleRuleProcessor:ClearPuzzleRuntimeData(PuzzleInstance)
  local InstanceUID = PuzzleInstance.InstanceUID
  self.FinishedScenarioIDList[InstanceUID] = nil
  self.ExternalScenarioFinishWarnedList[InstanceUID] = nil
  self.ScenarioPlaybackSuppressionReasons[InstanceUID] = nil
  for ScenarioID, RegisteredInstanceUID in pairs(self.PlayingScenarioToInstanceUID) do
    if RegisteredInstanceUID == InstanceUID then
      self.PlayingScenarioToInstanceUID[ScenarioID] = nil
    end
  end
  return true
end

function s_Common_PuzzleRuleProcessor:BeginScenarioPlaybackSuppression(InstanceUID, Reason)
  if nil == InstanceUID or nil == Reason then
    return
  end
  local ReasonKey = tostring(Reason)
  local ReasonCounts = self.ScenarioPlaybackSuppressionReasons[InstanceUID]
  if nil == ReasonCounts then
    ReasonCounts = {}
    self.ScenarioPlaybackSuppressionReasons[InstanceUID] = ReasonCounts
  end
  ReasonCounts[ReasonKey] = (ReasonCounts[ReasonKey] or 0) + 1
end

function s_Common_PuzzleRuleProcessor:EndScenarioPlaybackSuppression(InstanceUID, Reason)
  if nil == InstanceUID then
    return
  end
  if nil == Reason then
    self.ScenarioPlaybackSuppressionReasons[InstanceUID] = nil
    return
  end
  local ReasonCounts = self.ScenarioPlaybackSuppressionReasons[InstanceUID]
  if nil == ReasonCounts then
    return
  end
  local ReasonKey = tostring(Reason)
  local Count = ReasonCounts[ReasonKey]
  if nil == Count then
    return
  elseif Count > 1 then
    ReasonCounts[ReasonKey] = Count - 1
  else
    ReasonCounts[ReasonKey] = nil
  end
  if nil == next(ReasonCounts) then
    self.ScenarioPlaybackSuppressionReasons[InstanceUID] = nil
  end
end

function s_Common_PuzzleRuleProcessor:ShouldSuppressScenarioPlayback(InstanceUID, ScenarioID, PlayReason)
  if nil == InstanceUID or nil == ScenarioID then
    return false
  end
  local ReasonCounts = self.ScenarioPlaybackSuppressionReasons[InstanceUID]
  if nil == ReasonCounts or nil == next(ReasonCounts) then
    return false
  end
  if nil == self.ScenarioSystem or self.ScenarioSystem:GetScenarioType(ScenarioID) ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    return false
  end
  local FinishedScenarioList = self.FinishedScenarioIDList[InstanceUID]
  if nil == FinishedScenarioList then
    FinishedScenarioList = {}
    self.FinishedScenarioIDList[InstanceUID] = FinishedScenarioList
  end
  FinishedScenarioList[ScenarioID] = true
  local ReasonList = {}
  for ReasonKey in pairs(ReasonCounts) do
    ReasonList[#ReasonList + 1] = ReasonKey
  end
  table.sort(ReasonList)
  _SP.Logger.Log(string.format("s_Common_PuzzleRuleProcessor:ShouldSuppressScenarioPlayback, InstanceUID=%s, ScenarioID=%s, PlayReason=%s, SuppressionReasons=[%s]", tostring(InstanceUID), tostring(ScenarioID), tostring(PlayReason), table.concat(ReasonList, ",")))
  return true
end

function s_Common_PuzzleRuleProcessor:RegisterPlayingScenario(InstanceUID, ScenarioID)
  if nil == InstanceUID or nil == ScenarioID then
    return
  end
  self.PlayingScenarioToInstanceUID[ScenarioID] = InstanceUID
  if nil == self.FinishedScenarioIDList[InstanceUID] then
    self.FinishedScenarioIDList[InstanceUID] = {}
  end
end

function s_Common_PuzzleRuleProcessor:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_Common_PuzzleRuleProcessor:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  self:RefreshAllRule(true)
end

function s_Common_PuzzleRuleProcessor:IsMessageDispatchAllowed(ObjectInstanceID)
  local InstanceUID = self.InteractingObjectInstanceIDLUT[ObjectInstanceID]
  if nil == InstanceUID then
    return false
  end
  local PuzzleInstance = self.RulePuzzles[InstanceUID]
  return nil ~= PuzzleInstance and not PuzzleInstance:IsPause()
end

function s_Common_PuzzleRuleProcessor:RefreshAllRule(bAlwaysCheckRules)
  local bNewMessage = false
  if self.bMessageDataDirty then
    self.bMessageDataDirty = false
    local PuzzleSystemUE = self:GetPuzzleSystemUE()
    local MessageDataArray = PuzzleSystemUE:ConsumeMessageData()
    for i = 1, MessageDataArray:Num() do
      bNewMessage = true
      local MessageData = MessageDataArray:GetRef(i)
      local ObjectInstanceID = MessageData.ObjectInstanceID
      if -1 == ObjectInstanceID or self:IsMessageDispatchAllowed(ObjectInstanceID) then
        local ConditionName = MessageData.ConditionName
        local IndexToFound = self:FindMessageNotifyDataIndex(ObjectInstanceID, ConditionName)
        if -1 == IndexToFound then
          local MessageNotifyData = {InteractingObjectInstanceID = ObjectInstanceID, ConditionName = ConditionName}
          table.insert(self.MessageNotifyDataList, MessageNotifyData)
        end
      end
    end
    if #self.MessageNotifyDataList > 1000 then
      _SP.Logger.LogError("s_Common_PuzzleRuleProcessor:RefreshAllRule, to much message notify data list")
    end
  end
  if (bNewMessage or bAlwaysCheckRules) and self.RulePuzzles then
    for _, RulePuzzle in pairs(self.RulePuzzles) do
      self:RefreshRule(RulePuzzle)
    end
  end
end

function s_Common_PuzzleRuleProcessor:RefreshRule(RulePuzzle)
  if RulePuzzle:IsPause() or RulePuzzle:IsObjectPauseSyncPending() then
    return
  end
  for RuleID, Rule in pairs(RulePuzzle.RuleList) do
    if Rule.bExecutedOnce == false then
      local ConditionMeet = self:CheckRuleConditions(Rule.Conditions)
      if true == ConditionMeet then
        if Rule.Once then
          Rule.bExecutedOnce = true
        end
        for _, Action in pairs(Rule.Actions) do
          Action:Execute(Rule.Conditions)
        end
      end
    end
  end
end

function s_Common_PuzzleRuleProcessor:OnNotifyMessage()
  self.bMessageDataDirty = true
end

function s_Common_PuzzleRuleProcessor:CheckRuleConditions(RuleConditions)
  local bResult = true
  for _, Condition in pairs(RuleConditions) do
    if Condition:CheckMeet() ~= true then
      bResult = false
    end
  end
  for _, Condition in pairs(RuleConditions) do
    Condition:OnRuleEvaluated(bResult)
  end
  return bResult
end

function s_Common_PuzzleRuleProcessor:FindMessageToken(TestObjectInstanceId, TestConditionName)
  local WildcardToken
  for _, MessageNotifyData in ipairs(self.MessageNotifyDataList) do
    if MessageNotifyData.ConditionName == TestConditionName then
      if MessageNotifyData.InteractingObjectInstanceID == TestObjectInstanceId then
        return MessageNotifyData
      elseif -1 == MessageNotifyData.InteractingObjectInstanceID and not WildcardToken then
        WildcardToken = MessageNotifyData
      end
    end
  end
  return WildcardToken
end

function s_Common_PuzzleRuleProcessor:ConsumeMessageToken(Token)
  if nil == Token then
    return false
  end
  for Index, MessageNotifyData in ipairs(self.MessageNotifyDataList) do
    if MessageNotifyData == Token then
      table.remove(self.MessageNotifyDataList, Index)
      return true
    end
  end
  return false
end

function s_Common_PuzzleRuleProcessor:FindMessageNotifyDataIndex(TestObjectInstanceId, TestConditionName)
  local Token = self:FindMessageToken(TestObjectInstanceId, TestConditionName)
  if nil == Token then
    return -1
  end
  for Index, MessageNotifyData in ipairs(self.MessageNotifyDataList) do
    if MessageNotifyData == Token then
      return Index
    end
  end
  return -1
end

function s_Common_PuzzleRuleProcessor:GetPuzzleSystemUE()
  local PuzzleSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPuzzleSystem.StaticClass())
  if nil == PuzzleSystem then
    _SP.Logger.Log(string.format("s_Common_PuzzleManager USPPuzzleSystem is nil"))
    return
  end
  return PuzzleSystem
end

function s_Common_PuzzleRuleProcessor:OnScenarioPlayOver(ScenarioID)
  self.AllScenarioFinishedIDList[ScenarioID] = true
  local InstanceUID = self.PlayingScenarioToInstanceUID[ScenarioID]
  if nil == InstanceUID then
    return
  end
  if nil == self.FinishedScenarioIDList[InstanceUID] then
    self.FinishedScenarioIDList[InstanceUID] = {}
  end
  self.FinishedScenarioIDList[InstanceUID][ScenarioID] = true
  self.PlayingScenarioToInstanceUID[ScenarioID] = nil
  _SP.Logger.Log(string.format("s_Common_PuzzleRuleProcessor:OnScenarioPlayOver, InstanceUID=%d, ScenarioID=%d", InstanceUID or -1, ScenarioID or 0))
end

function s_Common_PuzzleRuleProcessor:CheckScenarioPlayOver(InstanceUID, ScenarioID)
  local FinishedScenarioList = self.FinishedScenarioIDList[InstanceUID]
  if nil ~= FinishedScenarioList and true == FinishedScenarioList[ScenarioID] then
    return true
  end
  if true == self.AllScenarioFinishedIDList[ScenarioID] then
    local WarnedScenarioList = self.ExternalScenarioFinishWarnedList[InstanceUID]
    if nil == WarnedScenarioList then
      WarnedScenarioList = {}
      self.ExternalScenarioFinishWarnedList[InstanceUID] = WarnedScenarioList
    end
    if true ~= WarnedScenarioList[ScenarioID] then
      WarnedScenarioList[ScenarioID] = true
      _SP.Logger.LogWarn(string.format("s_Common_PuzzleRuleProcessor:CheckScenarioPlayOver, ScenarioID=%d already finished but not registered by InstanceUID=%d, maybe invalid ScenarioFinish config", ScenarioID or -1, InstanceUID or -1))
    end
  end
  return false
end

return s_Common_PuzzleRuleProcessor
