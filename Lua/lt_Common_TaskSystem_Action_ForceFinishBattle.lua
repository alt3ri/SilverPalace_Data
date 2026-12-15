local lt_Common_TaskSystem_Action_ForceFinishBattle = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")
local SMC_BW_WorldEnemyEncounter = require("Module/MainModule_BigWorld/SM_BW_WorldEnemyEncounter/SMC_BW_WorldEnemyEncounter")

local function ParseBoolParam(raw)
  if nil == raw then
    return false
  end
  local n = tonumber(raw)
  if nil ~= n then
    return 0 ~= n
  end
  local s = string.lower(tostring(raw))
  if "" == s or "false" == s then
    return false
  end
  return true
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:OnConstruct_CallFromBase(ActionConfig, ...)
  self.DelayTime = math.max(tonumber(ActionConfig.client_param1 or 0) or 0, 0)
  self.bCleanup = ParseBoolParam(ActionConfig.client_param2)
  self.BattleFieldIDSnapshot = nil
  self.bActionEnded = false
  self.bStartActionRan = false
  self.bWaitingForBattle = false
  self.GlobalTimeModule = _SP.ModuleManager:GetSubModule("GlobalTime")
  self:LevelActionLog("ForceFinishBattle:OnConstruct DelayTime=%.2f, bCleanup=%s", self.DelayTime, tostring(self.bCleanup))
  self.TimerEvent_Delay = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimerEvent_Delay:Bind(self, self.OnDelayOver)
  self.ParentSystem.TickManager:RegisterTickObjectLvA(self)
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:StartAction_CallFromBase(...)
  local WEEModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  local IsInBattle = nil ~= WEEModule and WEEModule:IsInBattle() or false
  local CurrentState = nil ~= WEEModule and WEEModule:GetCurrentBattleState() or nil
  local IsBattleStarted = CurrentState == SMC_BW_WorldEnemyEncounter.WorldBattleState.Started
  local BattleFieldID = nil ~= BattleFieldModule and BattleFieldModule:GetCurrentBattleFieldID() or nil
  self:LevelActionLog("ForceFinishBattle:StartAction DelayTime=%.2f, bCleanup=%s, " .. "WEEModule=%s, IsInBattle=%s, BattleState=%s (Started=%s), BattleFieldModule=%s, BattleFieldID=%s", self.DelayTime, tostring(self.bCleanup), tostring(WEEModule), tostring(IsInBattle), tostring(CurrentState), tostring(IsBattleStarted), tostring(BattleFieldModule), tostring(BattleFieldID))
  self.bStartActionRan = true
  if nil == BattleFieldModule or nil == WEEModule then
    self:LevelActionLogWarn("ForceFinishBattle:StartAction Required modules missing (BFM=%s, WEE=%s) \226\128\148 unrecoverable. End immediately.", tostring(BattleFieldModule), tostring(WEEModule))
    self:SafeEndAction()
    return
  end
  local BattleState = SMC_BW_WorldEnemyEncounter.WorldBattleState
  if CurrentState == BattleState.Finish or CurrentState == BattleState.Ended then
    self:LevelActionLogWarn("ForceFinishBattle:StartAction WEE already in Finish/Ended (state=%s, BattleFieldID=%s). " .. "LA placed too late in step ordering \226\128\148 battle is ending. End immediately.", tostring(CurrentState), tostring(BattleFieldID))
    self:SafeEndAction()
    return
  end
  if IsBattleStarted then
    if nil == BattleFieldID or BattleFieldID <= 0 then
      self:LevelActionLogWarn("ForceFinishBattle:StartAction Inconsistent state \226\128\148 WEE Started but BattleFieldID=%s invalid. End immediately.", tostring(BattleFieldID))
      self:SafeEndAction()
      return
    end
    self:AttachToBattle(BattleFieldID, "StartAction (already Started)")
  else
    self.bWaitingForBattle = true
    self.OnBattleStartedHandle = WEEModule:RegisterOnWorldBattleStarted(self, self.OnWorldBattleStarted)
    if IsInBattle then
      self:LevelActionLog("ForceFinishBattle:StartAction WEE in Prepare (state=%s, BattleFieldID=%s). " .. "Registered OnWorldBattleStarted; will attach when battle transitions to Started.", tostring(CurrentState), tostring(BattleFieldID))
    else
      self:LevelActionLog("ForceFinishBattle:StartAction NOT in battle at start (state=%s, BattleFieldID=%s). " .. "Registered OnWorldBattleStarted; will attach to next battle that enters Started state.", tostring(CurrentState), tostring(BattleFieldID))
    end
  end
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:OnWorldBattleStarted(BattleType)
  self:LevelActionLog("ForceFinishBattle:OnWorldBattleStarted callback fired, BattleType=%s, bActionEnded=%s", tostring(BattleType), tostring(self.bActionEnded))
  if self.bActionEnded then
    return
  end
  self:UnregisterOnBattleStarted()
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    self:LevelActionLogWarn("ForceFinishBattle:OnWorldBattleStarted BattleFieldModule missing on callback. End.")
    self:SafeEndAction()
    return
  end
  local BattleFieldID = BattleFieldModule:GetCurrentBattleFieldID()
  if nil == BattleFieldID or BattleFieldID <= 0 then
    self:LevelActionLogWarn("ForceFinishBattle:OnWorldBattleStarted Invalid BattleFieldID=%s on Started callback (BattleType=%s). End.", tostring(BattleFieldID), tostring(BattleType))
    self:SafeEndAction()
    return
  end
  self:AttachToBattle(BattleFieldID, "OnWorldBattleStarted")
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:UnregisterOnBattleStarted()
  if self.OnBattleStartedHandle ~= nil then
    local WEEModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if nil ~= WEEModule then
      WEEModule:UnRegisterOnWorldBattleStarted(self.OnBattleStartedHandle)
    end
    self.OnBattleStartedHandle = nil
  end
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:AttachToBattle(BattleFieldID, Phase)
  self.BattleFieldIDSnapshot = BattleFieldID
  self.bWaitingForBattle = false
  self.TimerEvent_Delay:Start(false, self.DelayTime)
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    self.OnFinishBattleFieldHandle = BattleFieldModule:RegisterOnFinishBattleField(self, self.OnFinishBattleField)
  end
  self:LevelActionLog("ForceFinishBattle:%s Attached to battle, BattleFieldID=%s, countdown %.2fs started, bCleanup=%s.", Phase, tostring(BattleFieldID), self.DelayTime, tostring(self.bCleanup))
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:OnFinishBattleField(battleFieldID)
  if self.bActionEnded then
    return
  end
  if battleFieldID ~= self.BattleFieldIDSnapshot then
    return
  end
  self:LevelActionLog("ForceFinishBattle:OnFinishBattleField BattleFieldID=%s finished externally -> end action.", tostring(battleFieldID))
  self:SafeEndAction()
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:UnregisterOnFinishBattleField()
  if self.OnFinishBattleFieldHandle ~= nil then
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      BattleFieldModule:UnregisterOnFinishBattleField(self.OnFinishBattleFieldHandle)
    end
    self.OnFinishBattleFieldHandle = nil
  end
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:OnCoreTick(DeltaTime)
  if self.bActionEnded then
    return
  end
  if not self.bStartActionRan then
    return
  end
  if self.bWaitingForBattle then
    return
  end
  if self.GlobalTimeModule then
    DeltaTime = DeltaTime * self.GlobalTimeModule:QueryCurrentDilationValue()
  end
  if self.TimerEvent_Delay ~= nil then
    self.TimerEvent_Delay:TickEvent(DeltaTime)
  end
  if self.bActionEnded then
    return
  end
  if not self:IsTargetBattleStillAlive("OnCoreTick") then
    self:SafeEndAction()
  end
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:IsTargetBattleStillAlive(Phase)
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    self:LevelActionLogWarn("ForceFinishBattle:%s BattleFieldModule missing -> abort.", Phase)
    return false
  end
  local CurrentID = BattleFieldModule:GetCurrentBattleFieldID()
  if CurrentID ~= self.BattleFieldIDSnapshot then
    self:LevelActionLog("ForceFinishBattle:%s BattleFieldID changed (snapshot=%s, current=%s) -> abort.", Phase, tostring(self.BattleFieldIDSnapshot), tostring(CurrentID))
    return false
  end
  return true
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:OnDelayOver(...)
  if self.bActionEnded then
    return
  end
  if self.TimerEvent_Delay ~= nil then
    self.TimerEvent_Delay:Reset()
  end
  if not self:IsTargetBattleStillAlive("OnDelayOver") then
    self:SafeEndAction()
    return
  end
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  self:LevelActionLog("ForceFinishBattle:OnDelayOver Call FinishCurrentBattle, BattleFieldID=%s, bCleanup=%s", tostring(self.BattleFieldIDSnapshot), tostring(self.bCleanup))
  BattleFieldModule:FinishCurrentBattle()
  if self.bCleanup then
    self:LevelActionLog("ForceFinishBattle:OnDelayOver Cleanup -> DestroyBattleMonster + DestroyBattleGeneratedObjects")
    BattleFieldModule:DestroyBattleMonster()
    BattleFieldModule:DestroyBattleGeneratedObjects()
  end
  self:SafeEndAction()
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:SafeEndAction()
  if self.bActionEnded then
    return
  end
  self.bActionEnded = true
  self:UnregisterOnBattleStarted()
  self:UnregisterOnFinishBattleField()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_ForceFinishBattle:OnUnInitialize_CallFromBase()
  self:UnregisterOnBattleStarted()
  self:UnregisterOnFinishBattleField()
  if self.ParentSystem ~= nil and nil ~= self.ParentSystem.TickManager then
    self.ParentSystem.TickManager:UnRegisterTickObjectLvA(self)
  end
  if nil ~= self.TimerEvent_Delay then
    self.TimerEvent_Delay:Reset()
    self.TimerEvent_Delay = nil
  end
  self:LevelActionLog("ForceFinishBattle:OnUnInitialize done, SnapshotID=%s, bActionEnded=%s, " .. "bStartActionRan=%s, bWaitingForBattle=%s", tostring(self.BattleFieldIDSnapshot), tostring(self.bActionEnded), tostring(self.bStartActionRan), tostring(self.bWaitingForBattle))
end

return lt_Common_TaskSystem_Action_ForceFinishBattle
