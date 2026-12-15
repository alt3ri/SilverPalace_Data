local s_CSM_PT_PlayerTutorialSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PlayerTutorialMuduleConfig = require("Module/CommonSubModule/SubModule_PlayerTutorial/SMC_Common_PlayerTutorial")
local entity_PlayerTutorialGroup_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_PlayerTutorial/EntityClass/entity_PlayerTutorialGroup")
local entity_PlayerTutorialStep_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_PlayerTutorial/EntityClass/entity_PlayerTutorialStep")

function s_CSM_PT_PlayerTutorialSystem:OnConstruct(StateWaitingList)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnConstruct")
  self.OnPlayerTutorialAssetLoad = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CPPSystemEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.PlayerTutorialSystemEvent, self, self.OnPlayerTutorialEventCallback)
  self.PlayerTutorialCPPSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlayerTutorialSystem.StaticClass())
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:OnConstruct() PlayerTutorialCPPSystem is nil")
  else
    self.PlayerTutorialCPPSystem:AsyncLoadPlayerTutorialSystemConfigData(PlayerTutorialMuduleConfig.Config.SystemConfigPath)
  end
  self.ConstructWaitingHandle = StateWaitingList:RegisterWaitingList("PlayerTutorialConfigLoad")
  self.OnStartPlayerTutorial = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnFinishPlayerTutorial = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRefreshPlayerTutorial = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDebugLog = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDebugError = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_PT_PlayerTutorialSystem:OnInitialize()
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnInitialize")
  local BattleCommonModule = self.ParentSubModule:GetOtherSubModule("BattleCommon")
  if BattleCommonModule then
    local AdaptiveDifficultySystem = BattleCommonModule:GetAdaptiveDifficultySystem()
    if AdaptiveDifficultySystem then
      AdaptiveDifficultySystem:SetSystemEnabled(false)
      _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnInitialize() Disable [AdaptiveDifficultySystem]")
    end
  end
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  if not self.GlobalTimeModule then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:OnInitialize() Get [GlobalTimeModule] failed")
  end
end

function s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorialByDungeonID(dungeonID, luaobj, callback)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorialByDungeonID dungeonID:" .. tostring(dungeonID))
  self.DungeonID = dungeonID
  local PlayerTutorialSystemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PlayerTutorialSystem)
  if nil == PlayerTutorialSystemTable then
    _SP.Logger.LogCfgError("C_PlayerTutorialSystem", nil, nil, "s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorialByDungeonID Get PlayerTutorialSystemTable is nil")
    return nil
  end
  if nil == PlayerTutorialSystemTable[dungeonID] then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorialByDungeonID Get PlayerTutorialSystemTable config is nil, dungeonID:" .. tostring(dungeonID))
    return nil
  end
  local TutorialGroupCfgName = PlayerTutorialSystemTable[dungeonID].TutorialGroupCfgName
  local TutorialStepCfgName = PlayerTutorialSystemTable[dungeonID].TutorialStepCfgName
  if _SP.DataManager.DBConfig.TableType[TutorialGroupCfgName] ~= nil and _SP.DataManager.DBConfig.TableType[TutorialStepCfgName] ~= nil then
    local TutorialGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[TutorialGroupCfgName])
    local TutorialStepTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[TutorialStepCfgName])
    if nil == TutorialGroupTable then
      _SP.Logger.LogCfgError(TutorialGroupCfgName, nil, nil, "s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorial Get TutorialGroupTable is nil, TableName=%s", tostring(TutorialGroupCfgName))
      return nil
    end
    if nil == TutorialStepTable then
      _SP.Logger.LogCfgError(TutorialStepCfgName, nil, nil, "s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorial Get TutorialStepTable is nil, TableName:%s", TutorialStepCfgName)
      return nil
    end
    self.TutorialGroupList = {}
    local uniqueLogicKeys = {}
    self.playerTutorialMonsters = UE.TArray(0)
    for GroupID, GroupCfg in pairs(TutorialGroupTable) do
      local TutorialGroupEntity = entity_PlayerTutorialGroup_Class:New()
      TutorialGroupEntity:InitWithConfig(GroupID, GroupCfg, self)
      if GroupCfg.CreateMonster and GroupCfg.CreateMonster > 0 then
        self.playerTutorialMonsters:Add(GroupCfg.CreateMonster)
      end
      local stepList = {}
      for StepID, StepCfg in pairs(TutorialStepTable) do
        if StepCfg.GuideGroupID == TutorialGroupEntity.TutorialGroupID then
          local TutorialStepEntity = entity_PlayerTutorialStep_Class:New()
          TutorialStepEntity:InitWithConfig(StepID, StepCfg, self)
          table.insert(stepList, TutorialStepEntity)
        end
        if nil ~= StepCfg.LogicKey then
          uniqueLogicKeys[StepCfg.LogicKey] = true
        end
      end
      table.sort(stepList, function(a, b)
        return a.TutorialStepID < b.TutorialStepID
      end)
      TutorialGroupEntity.TutorialStepList = stepList
      TutorialGroupEntity.TutorialStepCount = #stepList
      for i = 1, #stepList do
        stepList[i].TutorialStepIndex = i
      end
      for i = 2, #stepList do
        local prevStep = stepList[i - 1]
        local currStep = stepList[i]
        if nil ~= prevStep.TargetStates and prevStep.TargetStates:Length() > 0 then
          for j = 1, prevStep.TargetStates:Length() do
            currStep.AllowStates:Add(prevStep.TargetStates:Get(j))
          end
        end
      end
      table.insert(self.TutorialGroupList, TutorialGroupEntity)
    end
    table.sort(self.TutorialGroupList, function(a, b)
      return a.TutorialGroupID < b.TutorialGroupID
    end)
    for i = 1, #self.TutorialGroupList do
      self.TutorialGroupList[i].TutorialGroupIndex = i
    end
    self.LogicKeyTimestamps = {}
    self.LogicKeyInputHandles = {}
    local InputModule = self:GetOtherSubModule("InputSystem")
    if InputModule then
      for logicKey, _ in pairs(uniqueLogicKeys) do
        local pressedHandle = InputModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, logicKey, UE.ESPInputTriggerType.Pressed, self, function()
          self:OnLogicKeyPressed(logicKey)
        end)
        local releasedHandle = InputModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, logicKey, UE.ESPInputTriggerType.Released, self, function()
          self:OnLogicKeyReleased(logicKey)
        end)
        self.LogicKeyInputHandles[logicKey] = {Pressed = pressedHandle, Released = releasedHandle}
        _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorialByDungeonID - Registered input callbacks for LogicKey: " .. tostring(logicKey))
      end
    else
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorialByDungeonID - InputModule is nil")
    end
    self.CurrentBlockInputList = {}
    if luaobj and callback then
      local handle
      if nil ~= self.OnPlayerTutorialAssetLoad then
        handle = self.OnPlayerTutorialAssetLoad:Register(luaobj, callback)
      end
      if self.PlayerTutorialCPPSystem then
        self.PlayerTutorialCPPSystem:LoadPlayerTutorialBattleFieldAssets(self.DungeonID, self.playerTutorialMonsters)
      else
        _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorialByDungeonID() PlayerTutorialCPPSystem is nil")
      end
      return handle
    end
  else
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:LoadPlayerTutorialByDungeonID Get config table failed, PlayerTutorialSystemTable config of dungeonID:" .. dungeonID .. " TutorialGroupCfgName and TutorialStepCfgName is nil.")
    return nil
  end
end

function s_CSM_PT_PlayerTutorialSystem:ReleasePlayerTutorialLoadHandle(handle)
  if self.OnPlayerTutorialAssetLoad ~= nil then
    self.OnPlayerTutorialAssetLoad:UnRegister(handle)
  end
end

function s_CSM_PT_PlayerTutorialSystem:OnClear(WaitingList)
  self:UnregisterBeAttackForStep()
  self:ForceEndBlackScreen()
  self:ReleaseAllBlockInput()
  self:UnbindAllLogicKeyInputEvents()
  self.LogicKeyTimestamps = nil
  self.LogicKeyInputHandles = nil
  local charTutorialUI = self:GetOtherSubModule("CharacterTutorialUI")
  if charTutorialUI then
    charTutorialUI:ShowAllSkillButtonUI()
  end
  self.CurrentTutorialGroupIndex = nil
  self.TutorialGroupList = {}
  self.PlayerRunningSkillGUIDSinceStepFailed = nil
  self.PlayerRunningSkillGUIDSinceGroupEnd = nil
  if nil ~= self.PlayerTutorialCPPSystem then
    self.PlayerTutorialCPPSystem:UnLoadPlayerTutorialSystemConfigData()
    self.PlayerTutorialCPPSystem:DeactivateSystem()
    self.PlayerTutorialCPPSystem = nil
  else
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:OnClear() PlayerTutorialCPPSystem is nil")
  end
  self.OnStartPlayerTutorial = nil
  self.OnFinishPlayerTutorial = nil
  self.OnRefreshPlayerTutorial = nil
  self.OnPlayerTutorialAssetLoad = nil
end

function s_CSM_PT_PlayerTutorialSystem:OnUnInitialize()
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnUnInitialize")
  self:UnregisterBeAttackForStep()
  _SP.CppEventCenter:UnRegisterCppEvent(self.CPPSystemEventID)
  self.CPPSystemEventID = nil
  local BattleCommonModule = self.ParentSubModule:GetOtherSubModule("BattleCommon")
  if BattleCommonModule then
    local AdaptiveDifficultySystem = BattleCommonModule:GetAdaptiveDifficultySystem()
    if AdaptiveDifficultySystem then
      AdaptiveDifficultySystem:SetSystemEnabled(true)
      _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnUnInitialize() Enable [AdaptiveDifficultySystem]")
    end
  end
end

function s_CSM_PT_PlayerTutorialSystem:OnPlayerTutorialEventCallback(EventParam)
  if 0 == EventParam then
    if self.ConstructWaitingHandle ~= nil then
      self.ConstructWaitingHandle:OnWaitingOver()
    end
    self.ConstructWaitingHandle = nil
  elseif EventParam >= 255 then
    local AssetLoadHandle = EventParam - 255
    if nil ~= self.OnPlayerTutorialAssetLoad then
      self.OnPlayerTutorialAssetLoad:Broadcast(AssetLoadHandle)
    end
  end
end

function s_CSM_PT_PlayerTutorialSystem:OnCoreTick(DeltaTime)
  if self.CurrentTutorialGroupIndex == nil then
    return
  end
  if self.bBlackScreenActive then
    self.BlackScreenElapsed = self.BlackScreenElapsed + DeltaTime
    local fadeInTime = self:GetBlackScreenFadeInTime()
    local blackScreenTime = self:GetBlackScreenTime()
    local fadeOutTime = self:GetBlackScreenFadeOutTime()
    if self.bWaitingForBlackScreenFadeIn and fadeInTime <= self.BlackScreenElapsed then
      self.bWaitingForBlackScreenFadeIn = false
      self:OnBlackScreenFadeInComplete()
    end
    if self.BlackScreenTransitionID and self.BlackScreenElapsed >= fadeInTime + blackScreenTime then
      _SP.UIManager:EndTransition(self.BlackScreenTransitionID, fadeOutTime, "PlayerTutorialSystem:BlackScreenEnd")
      self.BlackScreenTransitionID = nil
    end
    if self.BlackScreenElapsed >= fadeInTime + blackScreenTime + fadeOutTime then
      local cb = self.BlackScreenFadeOutCallback
      self.bBlackScreenActive = false
      self.BlackScreenElapsed = nil
      self.BlackScreenGroup = nil
      self.BlackScreenFadeOutCallback = nil
      if cb then
        cb()
      end
    end
    return
  end
  local currentTutorialGroup = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if nil ~= currentTutorialGroup then
    if not currentTutorialGroup:IsGroupFinished() then
      currentTutorialGroup:OnTick(DeltaTime)
    else
      if self.RunningUIGuide then
        return
      end
      if nil ~= self.GlobalTimeModule and nil ~= currentTutorialGroup.GroupFinishTimestamp then
        local elapsedTime = self.GlobalTimeModule:GetSPGameTimeInSeconds() - currentTutorialGroup.GroupFinishTimestamp
        if nil ~= currentTutorialGroup.DelayEndTime then
          if elapsedTime < currentTutorialGroup.DelayEndTime then
            return
          end
        else
          local defaultGroupEndDelayTime = self:GetDefaultDelayGroupEndTime()
          if elapsedTime < defaultGroupEndDelayTime then
            return
          end
        end
      end
      local nextGroup = self.TutorialGroupList[self.CurrentTutorialGroupIndex + 1]
      if nil ~= nextGroup and nextGroup:HasBlackScreen() then
        self:StartBlackScreenForGroup(nextGroup, function()
          self.CurrentTutorialGroupIndex = self.CurrentTutorialGroupIndex + 1
          if self.CurrentTutorialGroupIndex > #self.TutorialGroupList then
            self:FinishPlayerTutorial()
          else
            self:DebugDrawCurrentGroup()
          end
        end)
        return
      end
      self.CurrentTutorialGroupIndex = self.CurrentTutorialGroupIndex + 1
      if self.CurrentTutorialGroupIndex > #self.TutorialGroupList then
        self:FinishPlayerTutorial()
      else
        self:DebugDrawCurrentGroup()
      end
    end
  end
end

function s_CSM_PT_PlayerTutorialSystem:StartBlackScreenForGroup(group, cbFadeOutComplete)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartBlackScreenForGroup GroupID:" .. tostring(group.TutorialGroupID))
  local fadeInTime = self:GetBlackScreenFadeInTime()
  self.BlackScreenTransitionID = _SP.UIManager:StartTransition(1, fadeInTime, "PlayerTutorialSystem:StartBlackScreen")
  self.BlackScreenElapsed = 0.0
  self.bBlackScreenActive = true
  self.bWaitingForBlackScreenFadeIn = true
  self.BlackScreenGroup = group
  self.BlackScreenFadeOutCallback = cbFadeOutComplete
end

function s_CSM_PT_PlayerTutorialSystem:OnBlackScreenFadeInComplete()
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnBlackScreenFadeInComplete GroupID:" .. tostring(self.BlackScreenGroup and self.BlackScreenGroup.TutorialGroupID))
  if self.BlackScreenGroup ~= nil then
    self.BlackScreenGroup:OnBlackScreen()
  end
end

function s_CSM_PT_PlayerTutorialSystem:ForceEndBlackScreen()
  if self.BlackScreenTransitionID then
    _SP.UIManager:EndTransition(self.BlackScreenTransitionID, nil, "PlayerTutorialSystem:ForceEnd")
    self.BlackScreenTransitionID = nil
  end
  self.bBlackScreenActive = false
  self.bWaitingForBlackScreenFadeIn = false
  self.BlackScreenElapsed = nil
  self.BlackScreenGroup = nil
  self.BlackScreenFadeOutCallback = nil
end

function s_CSM_PT_PlayerTutorialSystem:GetPlayerTutorialMonsters()
  return self.playerTutorialMonsters
end

function s_CSM_PT_PlayerTutorialSystem:StartPlayerTutorial()
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartPlayerTutorial")
  if self.TutorialGroupList == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:StartPlayerTutorial - TutorialGroupList is nil when start PlayerTutorial.")
    return
  end
  if nil ~= self.CurrentTutorialGroupIndex then
    _SP.Logger.Log(string.format("[PTS]:Start player tutorial, reset previous runtime state, currentGroupIndex:%d", self.CurrentTutorialGroupIndex))
    for i = self.CurrentTutorialGroupIndex, 1, -1 do
      local previousGroup = self.TutorialGroupList[i]
      if nil ~= previousGroup then
        previousGroup:OnReset()
      end
    end
  end
  if nil ~= self.PlayerTutorialCPPSystem then
    self.PlayerTutorialCPPSystem:ActivateSystem()
  else
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:StartPlayerTutorial() PlayerTutorialCPPSystem is nil")
  end
  local DungeonModule = self.ParentSubModule:GetOtherSubModule("DungeonModule")
  if not DungeonModule then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:StartPlayerTutorial() Get [DungeonModule] failed")
  else
    self.DungeonHandle = DungeonModule:RegisterCharacterTrialRechallenge(self, self.OnCharacterTrialRechallenge)
  end
  self.CurrentTutorialGroupIndex = 1
  if nil ~= self.OnStartPlayerTutorial then
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartPlayerTutorial - Broadcast OnStartPlayerTutorial event.")
    self.OnStartPlayerTutorial:Broadcast()
  end
  local currentTutorialGroup = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if nil ~= currentTutorialGroup then
    currentTutorialGroup:OnStartPlayerTutorial()
  end
  self:DebugDrawCurrentGroup()
end

function s_CSM_PT_PlayerTutorialSystem:OnCharacterTrialRechallenge()
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnCharacterTrialRechallenge")
  self:FinishPlayerTutorial()
end

function s_CSM_PT_PlayerTutorialSystem:FinishPlayerTutorial()
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:FinishPlayerTutorial")
  self:ForceEndBlackScreen()
  if self.RunningUIGuide ~= nil then
    local charTutorialUI = self:GetOtherSubModule("CharacterTutorialUI")
    if not charTutorialUI then
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:StartUIGuideForStep - CharacterTutorialUI is nil")
    else
      charTutorialUI:UnBindUIGuideStopDelegate()
      charTutorialUI:StopUIGuide(self.RunningUIGuide)
      self.RunningUIGuide = nil
    end
  end
  if nil ~= self.OnFinishPlayerTutorial then
    self.OnFinishPlayerTutorial:Broadcast()
  end
  if nil ~= self.PlayerTutorialCPPSystem then
    self.PlayerTutorialCPPSystem:DeactivateSystem()
  else
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:FinishPlayerTutorial() PlayerTutorialCPPSystem is nil")
  end
  local battleField = _SP.ModuleManager.CurrentModule:GetSubModule("BattleFieldModule")
  if battleField then
    battleField:FinishCurrentBattle()
  end
  local charTutorialUI = self:GetOtherSubModule("CharacterTutorialUI")
  if charTutorialUI then
    charTutorialUI:ShowAllSkillButtonUI()
  end
  self:ReleaseAllBlockInput()
  self.CurrentTutorialGroupIndex = nil
  self.TutorialGroupList = {}
  self.PlayerRunningSkillGUIDSinceStepFailed = nil
  self.PlayerRunningSkillGUIDSinceGroupEnd = nil
  self:LoadPlayerTutorialByDungeonID(self.DungeonID)
  self:DebugDrawFinishPlayerTutorial()
  if nil ~= self.DungeonHandle then
    local DungeonModule = self.ParentSubModule:GetOtherSubModule("DungeonModule")
    if not DungeonModule then
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:FinishPlayerTutorial() Get [DungeonModule] failed")
    else
      DungeonModule:UnRegisterCharacterTrialRechallenge(self.DungeonHandle)
    end
  end
end

function s_CSM_PT_PlayerTutorialSystem:ReleaseAllBlockInput()
  if self.CurrentBlockInputList and #self.CurrentBlockInputList > 0 then
    local InputModule = self:GetOtherSubModule("InputSystem")
    if InputModule then
      for _, v in pairs(self.CurrentBlockInputList) do
        local LogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey[v]
        if not LogicKey then
          _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:BlockInputList - LogicKey invalid. LogicKey: %s", v)
        else
          InputModule:SetPlayControlKeyEnableAtStateToCPP(true, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.Fighting, LogicKey)
          _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:BlockInputList should unblock: " .. tostring(v))
        end
      end
    else
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:BlockInputList - InputModule is nil")
    end
    self.CurrentBlockInputList = {}
  end
end

function s_CSM_PT_PlayerTutorialSystem:UnbindAllLogicKeyInputEvents()
  if self.LogicKeyInputHandles then
    local InputModule = self:GetOtherSubModule("InputSystem")
    if InputModule then
      for logicKey, handles in pairs(self.LogicKeyInputHandles) do
        if handles.Pressed then
          InputModule:UnBindLogicKeyEvent(handles.Pressed)
          _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:UnbindAllLogicKeyInputEvents - Unbound Pressed handle for LogicKey: " .. tostring(logicKey))
        end
        if handles.Released then
          InputModule:UnBindLogicKeyEvent(handles.Released)
          _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:UnbindAllLogicKeyInputEvents - Unbound Released handle for LogicKey: " .. tostring(logicKey))
        end
      end
    end
    self.LogicKeyInputHandles = {}
  end
end

function s_CSM_PT_PlayerTutorialSystem:OnTutorialStepBegin(StepID, TargetStates, AllowStates, MonitoringRole)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnTutorialStepBegin " .. tostring(StepID) .. " MonitoringRole:" .. tostring(MonitoringRole))
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:OnTutorialStepBegin() PlayerTutorialCPPSystem is nil")
    return
  end
  self.PlayerTutorialCPPSystem:StartTutorialStep(StepID, TargetStates, AllowStates, MonitoringRole or 0)
  self:DebugDrawCurrentStep(StepID)
end

function s_CSM_PT_PlayerTutorialSystem:OnTutorialStepFailed(currentTutorialStep, isNotAllowed, isTimeOut)
  local currentTutorialGroup = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if nil ~= currentTutorialGroup then
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnTutorialStepFailed GroupID:" .. tostring(currentTutorialGroup.TutorialGroupID) .. " StepID:" .. tostring(currentTutorialStep.TutorialStepID) .. " Fail Reason: Timeout[" .. tostring(isTimeOut) .. "]" .. " NotAllowed[" .. tostring(isNotAllowed) .. "]")
    self:DebugLog("\230\149\153\229\173\166\230\173\165\233\170\164\229\164\177\232\180\165\239\188\140GroupID:" .. tostring(currentTutorialGroup.TutorialGroupID) .. " StepID:" .. tostring(currentTutorialStep.TutorialStepID) .. (isTimeOut and "\232\182\133\230\151\182" or "") .. (isNotAllowed and "\230\138\128\232\131\189\231\138\182\230\128\129\228\184\141\229\133\129\232\174\184" or ""))
    local skillGUID = -1
    if self.PlayerTutorialCPPSystem then
      skillGUID = self.PlayerTutorialCPPSystem:GetPlayerRunningSkill()
    else
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:OnTutorialStepFailed() PlayerTutorialCPPSystem is nil")
    end
    if nil ~= skillGUID and skillGUID > 0 then
      _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnTutorialStepFailed Player is running skill when step failed, skillGUID:" .. tostring(skillGUID))
      self.PlayerRunningSkillGUIDSinceStepFailed = skillGUID
    else
      self.PlayerRunningSkillGUIDSinceStepFailed = nil
    end
    self:DebugDrawCurrentStepFailed(currentTutorialStep.TutorialStepID)
  end
end

function s_CSM_PT_PlayerTutorialSystem:PlayerIsRunningSkillSinceLastFailed()
  if self.PlayerRunningSkillGUIDSinceStepFailed ~= nil then
    if nil == self.PlayerTutorialCPPSystem then
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:PlayerIsRunningSkillSinceLastFailed() PlayerTutorialCPPSystem is nil")
      return false
    end
    local skillGUID = self.PlayerTutorialCPPSystem:GetPlayerRunningSkill()
    if nil ~= skillGUID and skillGUID == self.PlayerRunningSkillGUIDSinceStepFailed then
      return true
    else
      self.PlayerRunningSkillGUIDSinceStepFailed = nil
    end
  end
  return false
end

function s_CSM_PT_PlayerTutorialSystem:OnTutorialGroupEnd(waitSkillEnd)
  local currentTutorialGroup = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if nil ~= currentTutorialGroup then
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnTutorialGroupEnd GroupID:" .. tostring(currentTutorialGroup.TutorialGroupID))
    self:DebugLog("\230\149\153\229\173\166\231\187\132\229\174\140\230\136\144\239\188\140GroupID:" .. tostring(currentTutorialGroup.TutorialGroupID))
    if waitSkillEnd then
      local skillGUID = -1
      if self.PlayerTutorialCPPSystem then
        skillGUID = self.PlayerTutorialCPPSystem:GetPlayerRunningSkill()
      else
        _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:OnTutorialGroupEnd() PlayerTutorialCPPSystem is nil")
      end
      if nil ~= skillGUID and skillGUID > 0 then
        _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnTutorialGroupEnd Player is running skill when group ended, skillGUID:" .. tostring(skillGUID))
        self.PlayerRunningSkillGUIDSinceGroupEnd = skillGUID
      else
        self.PlayerRunningSkillGUIDSinceGroupEnd = nil
      end
    end
  end
end

function s_CSM_PT_PlayerTutorialSystem:PlayerIsRunningSkillSinceLastGroupEnd()
  if self.PlayerRunningSkillGUIDSinceGroupEnd ~= nil then
    if nil == self.PlayerTutorialCPPSystem then
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:PlayerIsRunningSkillSinceLastGroupEnd() PlayerTutorialCPPSystem is nil")
      return false
    end
    local skillGUID = self.PlayerTutorialCPPSystem:GetPlayerRunningSkill()
    if nil ~= skillGUID and skillGUID == self.PlayerRunningSkillGUIDSinceGroupEnd then
      return true
    else
      self.PlayerRunningSkillGUIDSinceGroupEnd = nil
    end
  end
  return false
end

function s_CSM_PT_PlayerTutorialSystem:IsTutorialStepFinished(StepID)
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:IsTutorialStepFinished() PlayerTutorialCPPSystem is nil")
    return false
  end
  return self.PlayerTutorialCPPSystem:IsTutorialStepFinished(StepID)
end

function s_CSM_PT_PlayerTutorialSystem:IsTutorialStepAllowed(StepID)
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:IsTutorialStepAllowed() PlayerTutorialCPPSystem is nil")
    return false
  end
  return self.PlayerTutorialCPPSystem:IsTutorialStepAllowed(StepID)
end

function s_CSM_PT_PlayerTutorialSystem:StartUIGuideByGroup(group, UIGuideID)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartUIGuideByGroup UIGuideID:" .. tostring(UIGuideID) .. " GroupID:" .. tostring(group.TutorialGroupID))
  local charTutorialUI = self:GetOtherSubModule("CharacterTutorialUI")
  if not charTutorialUI then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:StartUIGuideByGroup - CharacterTutorialUI is nil")
    group:OnEnd()
    return
  end
  charTutorialUI:UnBindUIGuideStopDelegate()
  if self.RunningUIGuide ~= nil then
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartUIGuideByGroup - There is already a running UI guide, stop it first. RunningUIGuideID:" .. tostring(self.RunningUIGuide) .. " NewUIGuideID:" .. tostring(UIGuideID))
    charTutorialUI:StopUIGuide(self.RunningUIGuide)
  end
  self.RunningUIGuide = UIGuideID
  charTutorialUI:BindUIGuideStopDelegate(self, function(self, finishedUIGuideID)
    charTutorialUI:UnBindUIGuideStopDelegate()
    self.RunningUIGuide = nil
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartUIGuideByGroup callback - UI guide finished. FinishedUIGuideID:" .. tostring(finishedUIGuideID) .. " GroupID:" .. tostring(group.TutorialGroupID))
    group:OnEnd()
  end)
  charTutorialUI:StartUIGuide(UIGuideID)
end

function s_CSM_PT_PlayerTutorialSystem:StartUIGuideForStep(step, UIGuideID)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartUIGuideForStep UIGuideID:" .. tostring(UIGuideID) .. " StepID:" .. tostring(step.TutorialStepID))
  local charTutorialUI = self:GetOtherSubModule("CharacterTutorialUI")
  if not charTutorialUI then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:StartUIGuideForStep - CharacterTutorialUI is nil")
    step.bUIGuideFinished = true
    return
  end
  charTutorialUI:UnBindUIGuideStopDelegate()
  if self.RunningUIGuide ~= nil then
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartUIGuideForStep - There is already a running UI guide, stop it first. RunningUIGuideID:" .. tostring(self.RunningUIGuide) .. " NewUIGuideID:" .. tostring(UIGuideID))
    charTutorialUI:StopUIGuide(self.RunningUIGuide)
  end
  self.RunningUIGuide = UIGuideID
  charTutorialUI:BindUIGuideStopDelegate(self, function(self, finishedUIGuideID)
    charTutorialUI:UnBindUIGuideStopDelegate()
    step.bUIGuideFinished = true
    self.RunningUIGuide = nil
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartUIGuideForStep callback - UI guide finished. FinishedUIGuideID:" .. tostring(finishedUIGuideID) .. " StepID:" .. tostring(step.TutorialStepID))
  end)
  charTutorialUI:StartUIGuide(UIGuideID)
end

function s_CSM_PT_PlayerTutorialSystem:RegisterBeAttackForStep(step)
  if nil == step then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:RegisterBeAttackForStep PreSimulationBeHit Reason=MissingStep")
    return
  end
  if nil ~= self.PreSimulationHitEventID and self.BeAttackListeningStep == step then
    return
  end
  self:UnregisterBeAttackForStep()
  self.RoleManagerSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == self.RoleManagerSystem then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:RegisterBeAttackForStep PreSimulationBeHit Reason=MissingRoleManager StepID=" .. tostring(step.TutorialStepID))
    return
  end
  self.PreSimulationHitEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPlayerPreSimulationBeHit, self, self.OnPlayerPreSimulationBeHit)
  if nil == self.PreSimulationHitEventID or self.PreSimulationHitEventID < 0 then
    self.PreSimulationHitEventID = nil
    self.RoleManagerSystem = nil
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:RegisterBeAttackForStep PreSimulationBeHit Reason=RegisterFailed StepID=" .. tostring(step.TutorialStepID))
    return
  end
  self.BeAttackListeningStep = step
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:RegisterBeAttackForStep PreSimulationBeHit Registered StepID=" .. tostring(step.TutorialStepID) .. " EventID=" .. tostring(self.PreSimulationHitEventID))
end

function s_CSM_PT_PlayerTutorialSystem:UnregisterBeAttackForStep(step)
  if nil ~= step and self.BeAttackListeningStep ~= step then
    return
  end
  if nil ~= self.PreSimulationHitEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.PreSimulationHitEventID)
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:UnregisterBeAttackForStep PreSimulationBeHit Unregistered StepID=" .. tostring(self.BeAttackListeningStep and self.BeAttackListeningStep.TutorialStepID) .. " EventID=" .. tostring(self.PreSimulationHitEventID))
  end
  self.PreSimulationHitEventID = nil
  self.BeAttackListeningStep = nil
  self.RoleManagerSystem = nil
end

function s_CSM_PT_PlayerTutorialSystem:OnPlayerPreSimulationBeHit(CharacterInstID)
  if self.PreSimulationHitEventID == nil or nil == self.RoleManagerSystem or nil == self.CurrentTutorialGroupIndex or nil == self.TutorialGroupList or self.bBlackScreenActive then
    return
  end
  if self.RoleManagerSystem:Ca_GetCurrentCharacterInstID() ~= CharacterInstID then
    return
  end
  local currentGroup = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if not (nil ~= currentGroup and currentGroup.bRunOnBegin) or currentGroup:IsGroupFinished() or currentGroup.WaitSkillSinceLastFailed or currentGroup.DelayEndCurrentTutorialStep or nil == currentGroup.TutorialStepList or nil == currentGroup.TutorialStepIndex then
    return
  end
  local step = currentGroup.TutorialStepList[currentGroup.TutorialStepIndex]
  if nil ~= step and step == self.BeAttackListeningStep then
    step:OnPlayerPreSimulationBeHit(CharacterInstID)
  end
end

function s_CSM_PT_PlayerTutorialSystem:StopUIGuideForStep(step, UIGuideID)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StopUIGuideForStep UIGuideID:" .. tostring(UIGuideID) .. " StepID:" .. tostring(step.TutorialStepID))
  local charTutorialUI = self:GetOtherSubModule("CharacterTutorialUI")
  if not charTutorialUI then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:StopUIGuideForStep - CharacterTutorialUI is nil")
    return
  end
  charTutorialUI:UnBindUIGuideStopDelegate()
  charTutorialUI:StopUIGuide(UIGuideID)
  self.RunningUIGuide = nil
end

local function Contain(table, val)
  if nil ~= table then
    for _, v in pairs(table) do
      if v == val then
        return true
      end
    end
  end
  return false
end

function s_CSM_PT_PlayerTutorialSystem:HidenWidgets(HidenWidgets)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:HidenWidgets " .. tostring(HidenWidgets))
  local charTutorialUI = self:GetOtherSubModule("CharacterTutorialUI")
  if charTutorialUI then
    charTutorialUI:UpdateSkillButtonUIShowState(HidenWidgets)
  end
end

function s_CSM_PT_PlayerTutorialSystem:BlockInputList(BlockInputList)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:BlockInputList " .. tostring(BlockInputList))
  local InputModule = self:GetOtherSubModule("InputSystem")
  if not InputModule then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:BlockInputList - InputModule is nil")
    return
  end
  if nil == BlockInputList then
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:BlockInputList should release all blocked input")
    self:ReleaseAllBlockInput()
  else
    for _, v in pairs(BlockInputList) do
      if not Contain(self.CurrentBlockInputList, v) then
        local LogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey[v]
        if not LogicKey then
          _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:BlockInputList - LogicKey invalid. LogicKey: %s", v)
        else
          InputModule:SetPlayControlKeyEnableAtStateToCPP(false, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.Fighting, LogicKey)
          _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:BlockInputList should block: " .. tostring(v))
          table.insert(self.CurrentBlockInputList, v)
        end
      end
    end
    local i = 1
    while i <= #self.CurrentBlockInputList do
      if not Contain(BlockInputList, self.CurrentBlockInputList[i]) then
        local LogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey[self.CurrentBlockInputList[i]]
        InputModule:SetPlayControlKeyEnableAtStateToCPP(true, _SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.Fighting, LogicKey)
        _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:BlockInputList should unblock: " .. tostring(self.CurrentBlockInputList[i]))
        table.remove(self.CurrentBlockInputList, i)
      else
        i = i + 1
      end
    end
  end
end

function s_CSM_PT_PlayerTutorialSystem:ControlledCharacterSwitch(ControlledCharacter)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    local CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if CharacterOperatorSystem then
      _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:ControlledCharacterSwitch " .. tostring(ControlledCharacter))
      CharacterOperatorSystem:ForceChangeCharacter(ControlledCharacter)
    end
  end
end

function s_CSM_PT_PlayerTutorialSystem:ResetCharacterByAction(IsResetCharacterByAction, RecycleMonster)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:ResetCharacterByAction " .. tostring(IsResetCharacterByAction) .. " RecycleMonster: " .. tostring(RecycleMonster))
  if IsResetCharacterByAction then
    if self.PlayerTutorialCPPSystem == nil then
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:ResetCharacterByAction() PlayerTutorialCPPSystem is nil")
      return
    end
    self.PlayerTutorialCPPSystem:ResetCharacterByAction(RecycleMonster)
  end
end

function s_CSM_PT_PlayerTutorialSystem:ResetPosition(IsresetPosition)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:ResetPosition " .. tostring(IsresetPosition))
  if IsresetPosition then
    if self.PlayerTutorialCPPSystem == nil then
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:ResetPosition() PlayerTutorialCPPSystem is nil")
      return
    end
    self.PlayerTutorialCPPSystem:ResetPosition()
  end
end

function s_CSM_PT_PlayerTutorialSystem:DepotSetting(DepotSetting)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:DepotSetting " .. tostring(DepotSetting))
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:DepotSetting() PlayerTutorialCPPSystem is nil")
    return
  end
  self.PlayerTutorialCPPSystem:DepotSetting(DepotSetting)
end

function s_CSM_PT_PlayerTutorialSystem:TemporalSetting(TemporalSetting)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:TemporalSetting " .. tostring(TemporalSetting))
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:TemporalSetting() PlayerTutorialCPPSystem is nil")
    return
  end
  self.PlayerTutorialCPPSystem:TemporalSetting(TemporalSetting)
end

function s_CSM_PT_PlayerTutorialSystem:UltimateSetting(UltimateSetting)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:UltimateSetting " .. tostring(UltimateSetting))
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:UltimateSetting() PlayerTutorialCPPSystem is nil")
    return
  end
  self.PlayerTutorialCPPSystem:UltimateSetting(UltimateSetting)
end

function s_CSM_PT_PlayerTutorialSystem:AddBuffList(AddBuffList)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:AddBuffList " .. tostring(AddBuffList))
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:AddBuffList() PlayerTutorialCPPSystem is nil")
    return
  end
  local SystemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PlayerTutorialSystem)
  local TutorialConfig = SystemTable and SystemTable[self.DungeonID]
  local SourceCharacterID = TutorialConfig and TutorialConfig.CharacterID or 0
  self.PlayerTutorialCPPSystem:AddBuffList(AddBuffList, SourceCharacterID)
end

function s_CSM_PT_PlayerTutorialSystem:RemoveBuffList(RemoveBuffList)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:RemoveBuffList " .. tostring(RemoveBuffList))
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:RemoveBuffList() PlayerTutorialCPPSystem is nil")
    return
  end
  self.PlayerTutorialCPPSystem:RemoveBuffList(RemoveBuffList)
end

function s_CSM_PT_PlayerTutorialSystem:CreateMonster(IsCreateMonster, RecycleMonster)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:CreateMonster " .. tostring(IsCreateMonster) .. " RecycleMonster: " .. tostring(RecycleMonster))
  if IsCreateMonster then
    if self.PlayerTutorialCPPSystem == nil then
      _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:CreateMonster() PlayerTutorialCPPSystem is nil")
      return
    end
    self.PlayerTutorialCPPSystem:CreateMonster(RecycleMonster)
  end
end

function s_CSM_PT_PlayerTutorialSystem:StartBehaviorTree(IsStartBehaviorTree)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:StartBehaviorTree " .. tostring(IsStartBehaviorTree))
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:StartBehaviorTree() PlayerTutorialCPPSystem is nil")
    return
  end
  self.PlayerTutorialCPPSystem:StartBehaviorTree(IsStartBehaviorTree)
end

function s_CSM_PT_PlayerTutorialSystem:EnableHardLocked(bEnable)
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:EnableHardLocked " .. tostring(bEnable))
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:EnableHardLocked() PlayerTutorialCPPSystem is nil")
    return
  end
  self.PlayerTutorialCPPSystem:EnableHardLocked(bEnable)
end

function s_CSM_PT_PlayerTutorialSystem:ClearSummonedObject()
  _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:ClearSummonedObject")
  if self.PlayerTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:ClearSummonedObject() PlayerTutorialCPPSystem is nil")
    return
  end
  self.PlayerTutorialCPPSystem:ClearSummonedObject()
end

function s_CSM_PT_PlayerTutorialSystem:GetCurrentTutorialGroupAndStep()
  if self.CurrentTutorialGroupIndex == nil or nil == self.TutorialGroupList then
    return nil, nil, nil
  end
  local currentGroup = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if nil == currentGroup then
    return nil, nil, nil
  end
  local currentStep = currentGroup.TutorialStepList[currentGroup.TutorialStepIndex]
  local holdingTime = 0
  if nil ~= currentStep and -1 ~= currentStep.AchieveTarget and currentStep.bRunOnBegin and currentStep.TutorialStepConfig and currentStep.TutorialStepConfig.LogicKey and self.GlobalTimeModule and self.LogicKeyTimestamps and self.LogicKeyTimestamps[currentStep.TutorialStepConfig.LogicKey] then
    local currentTime = self.GlobalTimeModule:GetSPGameTimeInSeconds()
    local startTime = self.LogicKeyTimestamps[currentStep.TutorialStepConfig.LogicKey]
    if nil ~= startTime then
      if nil ~= currentStep.StepBeginTimestamp and startTime < currentStep.StepBeginTimestamp then
        startTime = currentStep.StepBeginTimestamp
      end
      holdingTime = currentTime - startTime
    end
  end
  return currentGroup, currentStep, holdingTime
end

function s_CSM_PT_PlayerTutorialSystem:GetPlayerSkillState()
  if self.PlayerTutorialCPPSystem ~= nil then
    local skillState = UE.FSPCurrentRunningSkillInfo()
    local isRunningSkill = self.PlayerTutorialCPPSystem:GetPlayerRunningSkillState(skillState)
    return isRunningSkill, skillState.SkillKey.ID, skillState.State
  end
  _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:GetPlayerSkillState() PlayerTutorialCPPSystem is nil")
  return false
end

function s_CSM_PT_PlayerTutorialSystem:GetDefaultDelayGroupEndTime()
  if self.PlayerTutorialCPPSystem ~= nil then
    return self.PlayerTutorialCPPSystem:GetDefaultDelayGroupEndTime()
  end
  _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:GetDefaultDelayGroupEndTime() PlayerTutorialCPPSystem is nil")
  return 0.0
end

function s_CSM_PT_PlayerTutorialSystem:GetDefaultDelayStepEndTime()
  if self.PlayerTutorialCPPSystem ~= nil then
    return self.PlayerTutorialCPPSystem:GetDefaultDelayStepEndTime()
  end
  _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:GetDefaultDelayStepEndTime() PlayerTutorialCPPSystem is nil")
  return 0.0
end

function s_CSM_PT_PlayerTutorialSystem:GetDefaultTutorialStepFailDelyTime()
  if self.PlayerTutorialCPPSystem ~= nil then
    return self.PlayerTutorialCPPSystem:GetDefaultTutorialStepFailDelyTime()
  end
  _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:GetDefaultTutorialStepFailDelyTime() PlayerTutorialCPPSystem is nil")
  return 0.0
end

function s_CSM_PT_PlayerTutorialSystem:GetBlackScreenFadeInTime()
  if self.PlayerTutorialCPPSystem ~= nil then
    return self.PlayerTutorialCPPSystem:GetBlackScreenFadeInTime()
  end
  _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:GetBlackScreenFadeInTime() PlayerTutorialCPPSystem is nil")
  return 0.2
end

function s_CSM_PT_PlayerTutorialSystem:GetBlackScreenTime()
  if self.PlayerTutorialCPPSystem ~= nil then
    return self.PlayerTutorialCPPSystem:GetBlackScreenTime()
  end
  _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:GetBlackScreenTime() PlayerTutorialCPPSystem is nil")
  return 0.6
end

function s_CSM_PT_PlayerTutorialSystem:GetBlackScreenFadeOutTime()
  if self.PlayerTutorialCPPSystem ~= nil then
    return self.PlayerTutorialCPPSystem:GetBlackScreenFadeOutTime()
  end
  _SP.Logger.LogError("s_CSM_PT_PlayerTutorialSystem:GetBlackScreenFadeOutTime() PlayerTutorialCPPSystem is nil")
  return 0.2
end

function s_CSM_PT_PlayerTutorialSystem:RegisterOnStartPlayerTutorial(luaobject, callback, ...)
  return self.OnStartPlayerTutorial:Register(luaobject, callback, ...)
end

function s_CSM_PT_PlayerTutorialSystem:UnregisterOnStartPlayerTutorial(bindID)
  if self.OnStartPlayerTutorial ~= nil then
    self.OnStartPlayerTutorial:UnRegister(bindID)
  end
end

function s_CSM_PT_PlayerTutorialSystem:RegisterOnFinishPlayerTutorial(luaobject, callback, ...)
  return self.OnFinishPlayerTutorial:Register(luaobject, callback, ...)
end

function s_CSM_PT_PlayerTutorialSystem:UnregisterOnFinishPlayerTutorial(bindID)
  if self.OnFinishPlayerTutorial ~= nil then
    self.OnFinishPlayerTutorial:UnRegister(bindID)
  end
end

function s_CSM_PT_PlayerTutorialSystem:RegisterOnRefreshPlayerTutorial(luaobject, callback, ...)
  if self.OnRefreshPlayerTutorial ~= nil then
    return self.OnRefreshPlayerTutorial:Register(luaobject, callback, ...)
  end
  return nil
end

function s_CSM_PT_PlayerTutorialSystem:UnregisterOnRefreshPlayerTutorial(bindID)
  if self.OnRefreshPlayerTutorial ~= nil then
    self.OnRefreshPlayerTutorial:UnRegister(bindID)
  end
end

function s_CSM_PT_PlayerTutorialSystem:DebugDrawCurrentGroup()
  local groupIndex = self.CurrentTutorialGroupIndex or "nil"
  local currentGroup = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  local groupID = currentGroup and tostring(currentGroup.TutorialGroupID) or "nil"
  local msg = string.format("[PlayerTutorial] Group Switch => Index:%s GroupID:%s", tostring(groupIndex), groupID)
end

function s_CSM_PT_PlayerTutorialSystem:DebugDrawCurrentStep(StepID)
  local groupIndex = self.CurrentTutorialGroupIndex or "nil"
  local msg = string.format("[PlayerTutorial] Step Switch => GroupIndex:%s StepID:%s", tostring(groupIndex), tostring(StepID))
end

function s_CSM_PT_PlayerTutorialSystem:DebugDrawCurrentStepFailed(StepID)
  local groupIndex = self.CurrentTutorialGroupIndex or "nil"
  local msg = string.format("[PlayerTutorial] Step Failed ID:%s Reset to Group(%s) begin", tostring(StepID), tostring(groupIndex))
end

function s_CSM_PT_PlayerTutorialSystem:OnLogicKeyPressed(InputLogicKey)
  if InputLogicKey and self.LogicKeyTimestamps and self.GlobalTimeModule then
    self.LogicKeyTimestamps[InputLogicKey] = self.GlobalTimeModule:GetSPGameTimeInSeconds()
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnLogicKeyPressed - LogicKey: " .. tostring(InputLogicKey) .. " Timestamp: " .. tostring(self.LogicKeyTimestamps[InputLogicKey]))
  end
end

function s_CSM_PT_PlayerTutorialSystem:OnLogicKeyReleased(InputLogicKey)
  if InputLogicKey and self.LogicKeyTimestamps then
    self.LogicKeyTimestamps[InputLogicKey] = nil
    _SP.Logger.Log("s_CSM_PT_PlayerTutorialSystem:OnLogicKeyReleased - LogicKey: " .. tostring(InputLogicKey))
  end
end

function s_CSM_PT_PlayerTutorialSystem:GetLogicKeyPressedTimestamp(InputLogicKey)
  if InputLogicKey and self.LogicKeyTimestamps then
    return self.LogicKeyTimestamps[InputLogicKey]
  end
end

function s_CSM_PT_PlayerTutorialSystem:DebugDrawFinishPlayerTutorial()
  local msg = "[PlayerTutorial] Player Tutorial Finished"
end

function s_CSM_PT_PlayerTutorialSystem:DebugLog(msg)
  self.OnDebugLog:Broadcast(msg)
end

function s_CSM_PT_PlayerTutorialSystem:DebugError(msg)
  self.OnDebugError:Broadcast(msg)
end

return s_CSM_PT_PlayerTutorialSystem
