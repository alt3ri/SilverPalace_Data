local BattleTestHandler_Dun_SoullessOne_P = _SP.MakeClass("Module/MainModule_CommonBattleTest/BattleTestHandler/BattleTestHandler_Base")
local COMMON_BATTLE_TEST_DEBUG_PANEL_NAME = "Dun_SoullessOne_P"
local ENTER_LEVEL_SEQUENCE_ID = 100010
local MONSTER_DIED_SEQUENCE_ID = 100011
local SOULLESS_ONE_ARCHETYPE_ID = 83001
local PRELOAD_SEQUENCE_IDS = {ENTER_LEVEL_SEQUENCE_ID, MONSTER_DIED_SEQUENCE_ID}

function BattleTestHandler_Dun_SoullessOne_P:OnConstruct()
  self.SequenceManager = nil
  self.MainUnitTestSystem = nil
  self.CommonUISubModule = nil
  self.RoleManagerSubModule = nil
  self.BattleMonsterSubModule = nil
  self.BattleMonsterDiedHandle = nil
  self.SequenceStopCallbackHandle = nil
  self.SequenceLoadCallbackHandles = {}
  self.SequenceLoadWaitingHandles = {}
  self.PendingSequenceID = nil
  self.CurrentManagedSequenceID = nil
  self.bGamePausedForSequence = false
  self.bRoleInputDisabled = false
  self.bCurrentCharacterHiddenForSequence = false
  self.bAllHUDHidden = false
  self.bGroupAIPausedForSequence = false
  self.bReleasingRuntimeResources = false
  self.bWaitingToStartBattleField = false
end

function BattleTestHandler_Dun_SoullessOne_P:OnInitializeNetworkData(WaitingList)
end

function BattleTestHandler_Dun_SoullessOne_P:OnInitialize(WaitingList)
  local SPSequenceManagerSubModule = self:GetOtherSubModule("SPSequenceManager")
  if nil ~= SPSequenceManagerSubModule then
    self.SequenceManager = SPSequenceManagerSubModule:GetSubModuleSystem("SPSequenceManager")
  end
  if nil ~= self.SequenceManager then
    self.SequenceStopCallbackHandle = self.SequenceManager:RegisterSPSequenceStopedCallback(self, self.OnSPSequenceStoped)
  end
  local MainUnitTestSubModule = self:GetOtherSubModule("MainUnitTest")
  if nil ~= MainUnitTestSubModule then
    self.MainUnitTestSystem = MainUnitTestSubModule:GetSubModuleSystem("MainSystem")
  end
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  self.RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  self.BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if nil ~= self.BattleMonsterSubModule then
    self.BattleMonsterDiedHandle = self.BattleMonsterSubModule:RegisterOnBattleMonsterDied(self, self.OnBattleMonsterDied)
  end
  self:RegisterDebugPanel()
  for _, SequenceID in ipairs(PRELOAD_SEQUENCE_IDS) do
    self:PreloadSequence(SequenceID, WaitingList)
  end
end

function BattleTestHandler_Dun_SoullessOne_P:OnActive(WaitingList)
  if self.GameFlowSystem == nil then
    self:PlaySequence(ENTER_LEVEL_SEQUENCE_ID)
    return
  end
  self.GameFlowSystem:DeferConfiguredBattleFieldStart()
  self.bWaitingToStartBattleField = true
  if self:PlaySequence(ENTER_LEVEL_SEQUENCE_ID) ~= true then
    self.bWaitingToStartBattleField = false
    self.GameFlowSystem:CancelConfiguredBattleFieldStartDeferred()
  end
end

function BattleTestHandler_Dun_SoullessOne_P:RegisterDebugPanel()
  local DebugPanel = require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel")
  if nil == DebugPanel then
    return
  end
  DebugPanel:AddButton({
    COMMON_BATTLE_TEST_DEBUG_PANEL_NAME,
    "\232\183\179\232\191\135Sequence",
    self,
    self.SkipCurrentSequence
  })
end

function BattleTestHandler_Dun_SoullessOne_P:SkipCurrentSequence()
  if self.SequenceManager == nil then
    return
  end
  local SequenceID = self.CurrentManagedSequenceID
  if nil == SequenceID then
    SequenceID = self.SequenceManager:GetCurrentPlayingExclusiveSPSequenceID()
  end
  if nil == SequenceID or SequenceID <= 0 then
    return
  end
  self:StopSequence(SequenceID)
end

function BattleTestHandler_Dun_SoullessOne_P:OnClear(WaitingList)
  self:ReleaseRuntimeResources()
end

function BattleTestHandler_Dun_SoullessOne_P:OnUnInitialize()
  self:ReleaseRuntimeResources()
  self:ReleaseSequenceStopCallback()
  self.SequenceManager = nil
  self.MainUnitTestSystem = nil
  self.CommonUISubModule = nil
  self.RoleManagerSubModule = nil
  self.BattleMonsterSubModule = nil
  self.GameFlowSystem = nil
  self.BattleTestConfig = nil
end

function BattleTestHandler_Dun_SoullessOne_P:ReleaseRuntimeResources()
  self.bReleasingRuntimeResources = true
  self.bWaitingToStartBattleField = false
  if self.GameFlowSystem ~= nil then
    self.GameFlowSystem:CancelConfiguredBattleFieldStartDeferred()
  end
  self.PendingSequenceID = nil
  self:StopSequence(self.CurrentManagedSequenceID)
  self:ReleaseBattleMonsterDiedDelegate()
  self:ReleaseSequenceLoadCallbacks()
  self.bReleasingRuntimeResources = false
end

function BattleTestHandler_Dun_SoullessOne_P:ReleaseSequenceStopCallback()
  if self.SequenceStopCallbackHandle ~= nil and nil ~= self.SequenceManager then
    self.SequenceManager:UnRegisterSPSequenceStopedCallback(self.SequenceStopCallbackHandle)
  end
  self.SequenceStopCallbackHandle = nil
end

function BattleTestHandler_Dun_SoullessOne_P:PreloadSequence(SequenceID, WaitingList)
  if self.SequenceManager == nil then
    return false
  end
  if self.SequenceManager:HasSPSequenceLoaded(SequenceID) == true then
    return true
  end
  if nil ~= self.SequenceLoadCallbackHandles[SequenceID] then
    return true
  end
  if nil ~= WaitingList then
    local WaitingKey = string.format("BattleTestHandler_Dun_SoullessOne_P:LoadSequence:%d", SequenceID)
    self.SequenceLoadWaitingHandles[SequenceID] = WaitingList:RegisterWaitingList(WaitingKey)
  end
  local CallbackHandle = self.SequenceManager:RegisterSPSequenceLoadedCallback(SequenceID, self, self.OnSequenceLoaded)
  if nil == CallbackHandle then
    self:CompleteSequenceLoad(SequenceID)
    return false
  end
  self.SequenceLoadCallbackHandles[SequenceID] = CallbackHandle
  local bLoadStarted = self.SequenceManager:LoadSPSequence(SequenceID, "CommonBattleTest")
  if true ~= bLoadStarted then
    self:CompleteSequenceLoad(SequenceID)
    return false
  end
  return true
end

function BattleTestHandler_Dun_SoullessOne_P:OnSequenceLoaded(SequenceID)
  self:CompleteSequenceLoad(SequenceID)
  if self.PendingSequenceID == SequenceID then
    self.PendingSequenceID = nil
    self:PlaySequence(SequenceID)
  end
end

function BattleTestHandler_Dun_SoullessOne_P:CompleteSequenceLoad(SequenceID)
  local CallbackHandle = self.SequenceLoadCallbackHandles[SequenceID]
  if nil ~= CallbackHandle and nil ~= self.SequenceManager then
    self.SequenceManager:UnRegisterSPSequenceLoadedCallback(SequenceID, CallbackHandle)
  end
  self.SequenceLoadCallbackHandles[SequenceID] = nil
  local WaitingHandle = self.SequenceLoadWaitingHandles[SequenceID]
  if nil ~= WaitingHandle then
    WaitingHandle:OnWaitingOver()
  end
  self.SequenceLoadWaitingHandles[SequenceID] = nil
end

function BattleTestHandler_Dun_SoullessOne_P:ReleaseSequenceLoadCallbacks()
  if self.SequenceLoadCallbackHandles ~= nil then
    for SequenceID, CallbackHandle in pairs(self.SequenceLoadCallbackHandles) do
      if nil ~= CallbackHandle and nil ~= self.SequenceManager then
        self.SequenceManager:UnRegisterSPSequenceLoadedCallback(SequenceID, CallbackHandle)
      end
    end
  end
  self.SequenceLoadCallbackHandles = {}
  if nil ~= self.SequenceLoadWaitingHandles then
    for _, WaitingHandle in pairs(self.SequenceLoadWaitingHandles) do
      if nil ~= WaitingHandle then
        WaitingHandle:OnWaitingOver()
      end
    end
  end
  self.SequenceLoadWaitingHandles = {}
end

function BattleTestHandler_Dun_SoullessOne_P:ReleaseBattleMonsterDiedDelegate()
  if self.BattleMonsterDiedHandle ~= nil and nil ~= self.BattleMonsterSubModule then
    self.BattleMonsterSubModule:UnregisterOnBattleMonsterDied(self.BattleMonsterDiedHandle)
  end
  self.BattleMonsterDiedHandle = nil
end

function BattleTestHandler_Dun_SoullessOne_P:OnBattleMonsterDied(MonsterUniqueID, InstanceID, ArchetypeID)
  if ArchetypeID ~= SOULLESS_ONE_ARCHETYPE_ID and InstanceID ~= SOULLESS_ONE_ARCHETYPE_ID then
    return
  end
  self:ReleaseBattleMonsterDiedDelegate()
  self:PlaySequence(MONSTER_DIED_SEQUENCE_ID)
end

function BattleTestHandler_Dun_SoullessOne_P:PlaySequence(SequenceID)
  if self.SequenceManager == nil or nil == self.MainUnitTestSystem or nil == SequenceID or SequenceID <= 0 then
    return false
  end
  if self.SequenceManager:HasSPSequenceLoaded(SequenceID) ~= true then
    self.PendingSequenceID = SequenceID
    local bLoadRequested = self:PreloadSequence(SequenceID, nil)
    if true ~= bLoadRequested and self.PendingSequenceID == SequenceID then
      self.PendingSequenceID = nil
    end
    return bLoadRequested
  end
  self.PendingSequenceID = nil
  if nil ~= self.CurrentManagedSequenceID then
    if self.CurrentManagedSequenceID == SequenceID then
      return false
    end
    self:StopSequence(self.CurrentManagedSequenceID)
  end
  self:PrepareSequenceState(SequenceID)
  self.MainUnitTestSystem:PlaySPSequence(SequenceID)
  return true
end

function BattleTestHandler_Dun_SoullessOne_P:StopSequence(SequenceID)
  if nil == SequenceID then
    self:RestoreSequenceState()
    return
  end
  if nil ~= self.SequenceManager then
    self.SequenceManager:StopSPSequence(SequenceID)
  end
  if self.CurrentManagedSequenceID == SequenceID then
    self:RestoreSequenceState()
  end
  if nil ~= self.SequenceManager then
    self.SequenceManager:UnLoadSPSequence(SequenceID)
  end
end

function BattleTestHandler_Dun_SoullessOne_P:PrepareSequenceState(SequenceID)
  self.CurrentManagedSequenceID = SequenceID
  if SequenceID == ENTER_LEVEL_SEQUENCE_ID then
    self:StopGroupAIForSequence()
    if self.RoleManagerSubModule ~= nil and self.bCurrentCharacterHiddenForSequence == false then
      self.RoleManagerSubModule:HideCurrentCharacter()
      self.bCurrentCharacterHiddenForSequence = true
    end
  end
  local TimeDilation = self:GetOtherSubModule("TimeDilation")
  if nil ~= TimeDilation and false == self.bGamePausedForSequence then
    TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.Scenario)
    self.bGamePausedForSequence = true
  end
  if self.RoleManagerSubModule ~= nil and false == self.bRoleInputDisabled then
    self.RoleManagerSubModule:DisableAllInputAction(true)
    self.bRoleInputDisabled = true
  end
  if nil ~= self.CommonUISubModule and false == self.bAllHUDHidden then
    self.CommonUISubModule:DebugHideShowCurrentUI(true)
    self.bAllHUDHidden = true
  end
end

function BattleTestHandler_Dun_SoullessOne_P:OnSPSequenceStoped(SequenceID)
  if self.CurrentManagedSequenceID == nil or SequenceID ~= self.CurrentManagedSequenceID then
    return
  end
  self:RestoreSequenceState()
end

function BattleTestHandler_Dun_SoullessOne_P:RestoreSequenceState()
  local SequenceID = self.CurrentManagedSequenceID
  self:RestoreGroupAIForSequence()
  if self.bGamePausedForSequence == true then
    local TimeDilation = self:GetOtherSubModule("TimeDilation")
    if nil ~= TimeDilation then
      TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.Scenario)
    end
    self.bGamePausedForSequence = false
  end
  if true == self.bRoleInputDisabled then
    if nil ~= self.RoleManagerSubModule then
      self.RoleManagerSubModule:DisableAllInputAction(false)
    end
    self.bRoleInputDisabled = false
  end
  if true == self.bCurrentCharacterHiddenForSequence then
    if nil ~= self.RoleManagerSubModule then
      self.RoleManagerSubModule:ShowCurrentCharacter()
    end
    self.bCurrentCharacterHiddenForSequence = false
  end
  if true == self.bAllHUDHidden then
    if nil ~= self.CommonUISubModule then
      self.CommonUISubModule:DebugHideShowCurrentUI(false)
    end
    self.bAllHUDHidden = false
  end
  self.CurrentManagedSequenceID = nil
  if SequenceID == ENTER_LEVEL_SEQUENCE_ID and true == self.bWaitingToStartBattleField and true ~= self.bReleasingRuntimeResources then
    self.bWaitingToStartBattleField = false
    if nil ~= self.GameFlowSystem then
      self.GameFlowSystem:ResumeConfiguredBattleFieldStart()
    end
  end
end

function BattleTestHandler_Dun_SoullessOne_P:SendGroupAICommand(CommandType)
  local NPCDebugSystem = _SP.GetSPGameSystem(UE.USPNPCDebugSystem)
  if nil == NPCDebugSystem then
    _SP.Logger.LogWarn("BattleTestHandler_Dun_SoullessOne_P:SendGroupAICommand NPCDebugSystem is nil")
    return false
  end
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = CommandType
  NPCDebugSystem:HandlePlayerInput(CommandInfo)
  return true
end

function BattleTestHandler_Dun_SoullessOne_P:StopGroupAIForSequence()
  if self.bGroupAIPausedForSequence == true then
    return
  end
  if true == self:SendGroupAICommand(UE.ENPCDebugCommand.StopGroupAI) then
    self.bGroupAIPausedForSequence = true
  end
end

function BattleTestHandler_Dun_SoullessOne_P:RestoreGroupAIForSequence()
  if self.bGroupAIPausedForSequence ~= true then
    return
  end
  self.bGroupAIPausedForSequence = false
  if true == self.bReleasingRuntimeResources then
    return
  end
  self:SendGroupAICommand(UE.ENPCDebugCommand.StartGroupAI)
end

return BattleTestHandler_Dun_SoullessOne_P
