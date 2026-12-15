local s_BW_FG_FightGuideSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local EResetFlag = {
  StopTime = 1,
  Input = 2,
  UIState = 3,
  PauseUIGuideEventListening = 4,
  StartUIGuide = 5
}
local FIGHT_GUIDE_EVENT_LISTEN_REASON = "FightGuide"
local FIGHT_GUIDE_GAME_PAUSE_REASON = "FightGuide.GamePause"

function s_BW_FG_FightGuideSystem:OnConstruct(waitingList)
  self.CurrentCondition = nil
  self.CurrentAction = nil
  self.CurrentGuideItem = nil
  self.FightGuideTable = nil
  self.CurrentGuideID = nil
  self.NextGuideID = nil
  self.bIsProcessing = false
  self.bStarted = false
  self.bPaused = false
  self.bAdvancePending = false
  self.bConditionUnInited = false
  self.PauseBindID = nil
  self.GuideEndMulticastDelegate = nil
  self.ActionClass = nil
  self.ResetFlag = {}
  self.bUIGuideLaunchHeld = false
end

function s_BW_FG_FightGuideSystem:OnInitialize(waitingList)
  self.GuideEndMulticastDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ActionClass = require("Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideAction")
  self.FightGuideTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FightGuide)
  self.OnWorldStateLeaveHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self:_RegisterGamePause()
end

function s_BW_FG_FightGuideSystem:OnInitializeNetworkData(waitingList)
end

function s_BW_FG_FightGuideSystem:OnActive()
  self:_RegisterGamePause()
end

function s_BW_FG_FightGuideSystem:OnClear(waitingList)
end

function s_BW_FG_FightGuideSystem:OnUnInitialize()
  if self.bStarted then
    self:EndGuide()
  end
  self:_resetUIGuideLaunchHold()
  if self.OnWorldStateLeaveHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnWorldStateLeaveHandle)
    self.OnWorldStateLeaveHandle = nil
  end
  self:_CancelScheduledAdvance()
  self:_UnregisterGamePause()
  self.FightGuideTable = nil
end

function s_BW_FG_FightGuideSystem:OnLeaveWorldState(fromState, toState)
  if not self.bStarted then
    return
  end
  if fromState.EWS == UE.EWorldState.EWS_PostFight or toState.EWS == UE.EWorldState.EWS_Die or toState.EWS == UE.EWorldState.EWS_Transmit then
    _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:OnLeaveWorldState - Leave fight state. Current GuideID: %s", tostring(self.CurrentGuideID))
    self:EndGuide()
  end
end

function s_BW_FG_FightGuideSystem:RegisterGuideEndDelegate(LuaObj, Callback)
  if self.GuideEndMulticastDelegate then
    return self.GuideEndMulticastDelegate:Register(LuaObj, Callback)
  end
end

function s_BW_FG_FightGuideSystem:UnRegisterGuideEndDelegate(BindID)
  if self.GuideEndMulticastDelegate then
    self.GuideEndMulticastDelegate:UnRegister(BindID)
  end
end

function s_BW_FG_FightGuideSystem:StartGuide(GuideID)
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:StartGuide - GuideID: %s", tostring(GuideID))
  if not self.FightGuideTable then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:StartGuide - FightGuideTable is nil")
    return
  end
  if self.ParentSubModule and self.ParentSubModule:GetFightGuideDisabled() then
    _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:StartGuide  FightGuideDisabled - GuideID: %s", tostring(GuideID))
    self:EndGuide()
    return
  end
  if self.bStarted then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:StartGuide - Guide is already started")
    return
  end
  self.bStarted = true
  local InputSystem = self:GetOtherSubModule("InputSystem")
  InputSystem:UpdateCurrentInputState()
  self:ProcessGuide(GuideID)
  self.ParentSubModule:OnGuideStart_ForAutomationTest(function()
    self:SkipGuide()
  end)
end

function s_BW_FG_FightGuideSystem:ProcessGuide(GuideID)
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:ProcessGuide GuideID: %s", tostring(GuideID))
  self.NextGuideID = GuideID
  self.bIsProcessing = true
  while true do
    if not self.NextGuideID or 0 == self.NextGuideID then
      _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:ProcessGuide - Guide finished. Last guide id: %s", tostring(self.CurrentGuideID))
      self:EndGuide()
      return
    end
    if self.CurrentGuideID == self.NextGuideID then
      _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:ProcessGuide - Wait condition. CurrentGuideID: %s", tostring(self.CurrentGuideID))
      break
    end
    self.CurrentGuideID = self.NextGuideID
    self.CurrentGuideItem = self.FightGuideTable[self.CurrentGuideID]
    if not self.CurrentGuideItem then
      _SP.Logger.LogError("s_BW_FG_FightGuideSystem:StartGuide - GuideItem is nil. GuideID: %d", self.CurrentGuideID)
      self:EndGuide()
      return
    end
    self.SubModuleConfig = self.ParentSubModule.SubModuleConfig
    local ConditionType = self.CurrentGuideItem.ConditionType
    local ActionType = self.CurrentGuideItem.ActionType
    if not ConditionType and not ActionType then
      _SP.Logger.LogError("s_BW_FG_FightGuideSystem:StartGuide - ConditionType and ActionType are nil. GuideID: %d", self.CurrentGuideID)
      self:EndGuide()
      return
    end
    if ConditionType then
      _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:StartGuide - StartCondition. GuideID: %d, ConditionType: %s", self.CurrentGuideID, ConditionType)
      local bSuccess, Ret = pcall(self.StartCondition, self, ConditionType, self.CurrentGuideItem.ConditionParam)
      if not bSuccess then
        _SP.Logger.LogError([[
s_BW_FG_FightGuideSystem:StartGuide - StartCondition failed. GuideID: %d, ConditionType: %s
%s]], self.CurrentGuideID, ConditionType, Ret)
        self:EndGuide()
        return
      end
    end
    if ActionType then
      _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:StartGuide - StartAction. GuideID: %d, ActionType: %s", self.CurrentGuideID, ActionType)
      local bCheckCondition = nil ~= ConditionType
      local bSuccess, Ret = pcall(self.StartAction, self, ActionType, self.CurrentGuideItem.ActionParam, bCheckCondition)
      if not bSuccess then
        _SP.Logger.LogError([[
s_BW_FG_FightGuideSystem:StartGuide - StartAction failed. GuideID: %d, ActionType: %s
%s]], self.CurrentGuideID, ActionType, Ret)
        self:EndGuide()
        return
      end
    end
  end
  self.bIsProcessing = false
end

function s_BW_FG_FightGuideSystem:NextGuide()
  if not self.CurrentGuideItem then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:NextGuide - CurrentGuideItem is nil")
    self:EndGuide()
    return
  end
  if self.bIsProcessing then
    self.NextGuideID = self.CurrentGuideItem.NextID
  else
    self:ProcessGuide(self.CurrentGuideItem.NextID)
  end
end

function s_BW_FG_FightGuideSystem:SkipGuide()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:SkipGuide - GuideID: %s", tostring(self.CurrentGuideID))
  self:EndGuide()
end

function s_BW_FG_FightGuideSystem:EndGuide()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:EndGuide - GuideID: %s", tostring(self.CurrentGuideID))
  self:_reset()
  self:_CancelScheduledAdvance()
  if self.CurrentCondition and not self.bConditionUnInited then
    self.CurrentCondition:UnInit()
  end
  self.CurrentCondition = nil
  self.bConditionUnInited = false
  self.bAdvancePending = false
  self.CurrentAction = nil
  self.CurrentGuideItem = nil
  self.CurrentGuideID = nil
  self.NextGuideID = nil
  self.bIsProcessing = false
  self.bStarted = false
  if self.GuideEndMulticastDelegate then
    self.GuideEndMulticastDelegate:Broadcast()
  end
  if not self.bStarted then
    self:_resetUIGuideLaunchHold()
  end
end

function s_BW_FG_FightGuideSystem:StartCondition(ConditionType, ConditionParam)
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:StartCondition ConditionType: %s", tostring(ConditionType))
  local ConditionClassPath = self.SubModuleConfig.ConditionMap[ConditionType]
  if not ConditionClassPath then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:StartGuide - ConditionType is not valid. GuideID: %d", self.CurrentGuideID)
    return
  end
  local ConditionClass = require(ConditionClassPath)
  if not ConditionClass then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:StartGuide - ConditionClass is nil. GuideID: %d", self.CurrentGuideID)
    return
  end
  self.bConditionUnInited = false
  self.bAdvancePending = false
  self.CurrentCondition = ConditionClass.New(self, self.CurrentGuideItem.ID, ConditionType)
  self.CurrentCondition:RegisterDelegate(self, self.OnConditionTrigger)
  self.CurrentCondition:OnCondition(ConditionParam)
  if self.bPaused and self.CurrentCondition and not self.bConditionUnInited and self.CurrentCondition.Pause then
    self.CurrentCondition:Pause()
  end
end

function s_BW_FG_FightGuideSystem:OnConditionTrigger()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:OnConditionTrigger - GuideID: %s, ConditionType: %s", self.CurrentGuideItem.ID, self.CurrentCondition.ConditionType)
  self.CurrentCondition:UnInit()
  self.bConditionUnInited = true
  if not self.bIsProcessing then
    self.CurrentCondition = nil
  end
  if self.bPaused then
    self.bAdvancePending = true
    self:_CancelScheduledAdvance()
    return
  end
  self:_ScheduleAdvance()
end

function s_BW_FG_FightGuideSystem:OnFastCoreTick()
  self:_CancelScheduledAdvance()
  self.CurrentCondition = nil
  self.bConditionUnInited = false
  self.bAdvancePending = false
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:OnFastCoreTick OnConditionTrigger")
  self:NextGuide()
end

function s_BW_FG_FightGuideSystem:StartAction(ActionType, ActionParam, bCheckCondition)
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:StartAction ActionType: %s", tostring(ActionType))
  self.CurrentAction = self.ActionClass.New(self, self.CurrentGuideItem.ID, ActionType)
  self.CurrentAction:OnAction(ActionParam)
  self.CurrentAction = nil
  if bCheckCondition and self.CurrentCondition and not self.CurrentCondition.bIsTriggered then
    return
  end
  self:NextGuide()
end

function s_BW_FG_FightGuideSystem:IsGuideStarted()
  return self.bStarted
end

function s_BW_FG_FightGuideSystem:_reset()
  if self.ResetFlag[EResetFlag.Input] then
    self:_resetInput()
  end
  if self.ResetFlag[EResetFlag.StopTime] then
    self:_resetTimeStop()
  end
  if self.ResetFlag[EResetFlag.UIState] then
    self:_resetUIState()
  end
  if self.ResetFlag[EResetFlag.PauseUIGuideEventListening] then
    self:_resetUIGuideEventListening()
  end
  if self.ResetFlag[EResetFlag.StartUIGuide] then
    self:_resetStartedUIGuide()
  end
  self:_resetUIGuideLaunchHold()
  for k, v in pairs(self.ResetFlag) do
    self.ResetFlag[k] = nil
  end
end

function s_BW_FG_FightGuideSystem:_resetInput()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:_resetInput")
  local InputSystemSubModule = self:GetOtherSubModule("InputSystem")
  if not InputSystemSubModule then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_resetInput - InputSystemSubModule invalid")
    return
  end
  InputSystemSubModule:ResetPlayControlKeyConfigWithInputState(_SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NewPlayerGuideInFight)
end

function s_BW_FG_FightGuideSystem:_resetTimeStop()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:_resetTimeStop")
  local TimeDilation = self:GetOtherSubModule("TimeDilation")
  if not TimeDilation then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_resetTimeStop TimeDilation invalid")
    return
  end
  TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.NewPlayerGuide)
end

function s_BW_FG_FightGuideSystem:_resetUIState()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:_resetUIState")
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if not CommonUISubModule then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_resetUIState - CommonUISubModule invalid")
    return
  end
  local SkillUIControl = self:GetOtherSubModule("UISkillButton")
  if not SkillUIControl then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_resetUIState - SkillUIControl invalid")
    return
  end
  SkillUIControl:ShowSkillButtonByState({})
end

function s_BW_FG_FightGuideSystem:_resetUIGuideEventListening()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:_resetUIGuideEventListening")
  local GuideModule = self:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_resetUIGuideEventListening - Guide module invalid")
    return
  end
  GuideModule:ResumeEventListening(FIGHT_GUIDE_EVENT_LISTEN_REASON)
end

function s_BW_FG_FightGuideSystem:_HoldUIGuideLaunch()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:_HoldUIGuideLaunch")
  local GuideModule = self:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_HoldUIGuideLaunch - Guide module invalid")
    return
  end
  GuideModule:HoldGuideLaunch(FIGHT_GUIDE_GAME_PAUSE_REASON)
  self.bUIGuideLaunchHeld = true
end

function s_BW_FG_FightGuideSystem:_resetUIGuideLaunchHold()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:_resetUIGuideLaunchHold")
  self.bUIGuideLaunchHeld = false
  local GuideModule = self:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_resetUIGuideLaunchHold - Guide module invalid")
    return
  end
  GuideModule:ReleaseGuideLaunch(FIGHT_GUIDE_GAME_PAUSE_REASON)
end

function s_BW_FG_FightGuideSystem:_resetStartedUIGuide()
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:_resetStartedUIGuide")
  local ids = self:_GetRecordedUIGuideIDs()
  if 0 == #ids then
    return
  end
  local GuideModule = self:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_resetStartedUIGuide - Guide module invalid")
    return
  end
  local reason = _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort
  for _, id in ipairs(ids) do
    _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:_resetStartedUIGuide - UIGuideID: %s, IsGuiding: %s, IsWaiting: %s", tostring(id), tostring(GuideModule:IsGuiding(id)), tostring(GuideModule:IsWaiting(id)))
  end
  local stopped_waiting = 0
  local stopped_guiding = 0
  for _, id in ipairs(ids) do
    if GuideModule:IsWaiting(id) then
      GuideModule:StopGuide(id, reason)
      stopped_waiting = stopped_waiting + 1
    end
  end
  for _, id in ipairs(ids) do
    if GuideModule:IsGuiding(id) then
      GuideModule:StopGuide(id, reason)
      stopped_guiding = stopped_guiding + 1
    end
  end
  _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:_resetStartedUIGuide - recorded: %d, stopped_waiting: %d, stopped_guiding: %d", #ids, stopped_waiting, stopped_guiding)
end

function s_BW_FG_FightGuideSystem:GetGuideEventListenReason()
  return FIGHT_GUIDE_EVENT_LISTEN_REASON
end

function s_BW_FG_FightGuideSystem:_GetRecordedUIGuideIDs()
  local recorded = self.ResetFlag[EResetFlag.StartUIGuide]
  if type(recorded) ~= "table" then
    return {}
  end
  local ids = {}
  for _, id in ipairs(recorded) do
    ids[#ids + 1] = id
  end
  return ids
end

function s_BW_FG_FightGuideSystem:_PauseStartedUIGuides()
  local GuideModule = self:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_PauseStartedUIGuides - Guide module invalid")
    return
  end
  local ids = self:_GetRecordedUIGuideIDs()
  local paused_count = 0
  for _, id in ipairs(ids) do
    local b_guiding = GuideModule:IsGuiding(id)
    if b_guiding then
      GuideModule:RequestGuidePermanentPending(id, FIGHT_GUIDE_GAME_PAUSE_REASON)
      paused_count = paused_count + 1
    end
    _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:_PauseStartedUIGuides - UIGuideID: %s, IsGuiding: %s, IsWaiting: %s", tostring(id), tostring(b_guiding), tostring(GuideModule:IsWaiting(id)))
  end
  _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:_PauseStartedUIGuides - recorded: %d, paused: %d", #ids, paused_count)
end

function s_BW_FG_FightGuideSystem:_ResumeStartedUIGuides()
  local GuideModule = self:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_ResumeStartedUIGuides - Guide module invalid")
    return
  end
  local ids = self:_GetRecordedUIGuideIDs()
  for _, id in ipairs(ids) do
    GuideModule:ReleaseGuidePermanentPending(id, FIGHT_GUIDE_GAME_PAUSE_REASON)
    _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:_ResumeStartedUIGuides - UIGuideID: %s, IsGuiding: %s, IsWaiting: %s", tostring(id), tostring(GuideModule:IsGuiding(id)), tostring(GuideModule:IsWaiting(id)))
  end
  _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:_ResumeStartedUIGuides - recorded: %d", #ids)
end

function s_BW_FG_FightGuideSystem:RecordStartedUIGuide(UIGuideID)
  if type(UIGuideID) ~= "number" then
    _SP.Logger.LogWarn("s_BW_FG_FightGuideSystem:RecordStartedUIGuide - invalid UIGuideID: %s", tostring(UIGuideID))
    return
  end
  local ids = self.ResetFlag[EResetFlag.StartUIGuide]
  if type(ids) ~= "table" then
    ids = {}
    self:SetResetFlag(EResetFlag.StartUIGuide, ids)
  end
  for _, id in ipairs(ids) do
    if id == UIGuideID then
      _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:RecordStartedUIGuide - duplicate, UIGuideID: %s, recorded: %d", tostring(UIGuideID), #ids)
      return
    end
  end
  ids[#ids + 1] = UIGuideID
  _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:RecordStartedUIGuide - UIGuideID: %s, recorded: %d", tostring(UIGuideID), #ids)
end

function s_BW_FG_FightGuideSystem:RemoveStartedUIGuide(UIGuideID)
  local ids = self.ResetFlag[EResetFlag.StartUIGuide]
  if type(ids) ~= "table" then
    _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:RemoveStartedUIGuide - UIGuideID: %s, no record", tostring(UIGuideID))
    return
  end
  local b_removed = false
  for i = #ids, 1, -1 do
    if ids[i] == UIGuideID then
      table.remove(ids, i)
      b_removed = true
    end
  end
  _SP.Logger.LogFormat("s_BW_FG_FightGuideSystem:RemoveStartedUIGuide - UIGuideID: %s, removed: %s, recorded: %d", tostring(UIGuideID), tostring(b_removed), #ids)
  if 0 == #ids then
    self:SetResetFlag(EResetFlag.StartUIGuide, nil)
  end
end

function s_BW_FG_FightGuideSystem:SetResetFlag(Flag, Value)
  self.ResetFlag[Flag] = Value
end

function s_BW_FG_FightGuideSystem:GetResetFlagDefine()
  return EResetFlag
end

function s_BW_FG_FightGuideSystem:_RegisterGamePause()
  local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
  if not ConfirmAndPauseModule then
    _SP.Logger.LogError("s_BW_FG_FightGuideSystem:_RegisterGamePause - ConfirmAndPause invalid")
    return
  end
  if self.PauseBindID then
    return
  end
  self.PauseBindID = ConfirmAndPauseModule:RegisterPauseFunction(self, self.OnGamePauseChanged)
end

function s_BW_FG_FightGuideSystem:_UnregisterGamePause()
  if not self.PauseBindID then
    return
  end
  local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule then
    ConfirmAndPauseModule:UnregisterPauseFunction(self.PauseBindID)
  end
  self.PauseBindID = nil
end

function s_BW_FG_FightGuideSystem:OnGamePauseChanged(bPausing)
  self.bPaused = true == bPausing
  _SP.Logger.LogWithGFrameNumber("s_BW_FG_FightGuideSystem:OnGamePauseChanged - Paused: %s, GuideID: %s", tostring(self.bPaused), tostring(self.CurrentGuideID))
  if not self.bStarted then
    if self.bUIGuideLaunchHeld then
      self:_resetUIGuideLaunchHold()
    end
    return
  end
  if self.bPaused then
    self:_ApplyGamePause()
  else
    self:_ApplyGameResume()
  end
end

function s_BW_FG_FightGuideSystem:_ApplyGamePause()
  self:_HoldUIGuideLaunch()
  self:_PauseStartedUIGuides()
  if self.FastCoreTickHandle then
    self:_CancelScheduledAdvance()
    self.bAdvancePending = true
    return
  end
  if self.bAdvancePending then
    return
  end
  if self.CurrentCondition and not self.bConditionUnInited and self.CurrentCondition.Pause then
    self.CurrentCondition:Pause()
  end
end

function s_BW_FG_FightGuideSystem:_ApplyGameResume()
  self:_resetUIGuideLaunchHold()
  self:_ResumeStartedUIGuides()
  if self.bAdvancePending then
    self:_ScheduleAdvance()
    return
  end
  if self.CurrentCondition and not self.bConditionUnInited and self.CurrentCondition.Resume then
    self.CurrentCondition:Resume()
  end
end

function s_BW_FG_FightGuideSystem:_ScheduleAdvance()
  if self.FastCoreTickHandle then
    return
  end
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_BW_FG_FightGuideSystem:_CancelScheduledAdvance()
  if not self.FastCoreTickHandle then
    return
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
  self.FastCoreTickHandle = nil
end

return s_BW_FG_FightGuideSystem
