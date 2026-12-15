local lt_WP_WPG_Rogue = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/Gameplay/lt_WP_WPG_BaseMode")
local string_format = string.format
local LogicEventKey_Visible = "LogicEvent_Visible"

function lt_WP_WPG_Rogue:OnConstruct()
  self:Construct_Step()
  self:Construct_Interact()
end

function lt_WP_WPG_Rogue:OnInitialize()
  self:Initialize_Interact()
end

function lt_WP_WPG_Rogue:OnActive(WaitingList)
  self:Active_Interact()
  self:UpdateWantedStepInternal()
end

function lt_WP_WPG_Rogue:OnCoreTick(DeltaTime)
  self:CoreTick_Interact(DeltaTime)
end

function lt_WP_WPG_Rogue:OnClear(WaitingList)
end

function lt_WP_WPG_Rogue:OnUnInitialize()
  self:UnInitialize_Step()
  self:UnInitialize_Interact()
end

function lt_WP_WPG_Rogue:HasStartedWantedStep()
  local CurrentStepInfo = self.WantedStepInfo.CurrentStepInfo
  return nil ~= CurrentStepInfo and 0 ~= CurrentStepInfo.Step
end

function lt_WP_WPG_Rogue:GetEnterBattleCustomParams()
  return {
    InstanceID = self.InstanceID,
    StepNum = self.WantedStepInfo.CurrentStepInfo.Step,
    StepType = self.WantedStepInfo.CurrentStepInfo.Type,
    UnlimitedNum = self.WantedStepInfo.CurrentStepInfo.UnlimitedNum,
    EventID = self.WantedStepInfo.CurrentStepInfo.EventID
  }
end

function lt_WP_WPG_Rogue:IsSettlementWhenSuccess()
  if (self:GetStepType() == self.SubModuleConfig.EWPStepType.EliteChallenge or self:GetStepType() == self.SubModuleConfig.EWPStepType.UnlimitedChallenge) and self.UnlimitedMaxNum > 0 then
    return self.WantedStepInfo.CurrentStepInfo.UnlimitedNum >= self.UnlimitedMaxNum
  end
  return false
end

function lt_WP_WPG_Rogue:OnSettlement(msg)
  local SettlementModule = self:GetOtherSubModule("WantedPosterSettlement")
  local SettlementData = SettlementModule:ParseWPSettlementMsg(msg)
  SettlementModule:OpenWPSettlementUI(SettlementData)
end

function lt_WP_WPG_Rogue:OnRespondTransmitSuccess(InNPCID)
  return self.RogueTransmitManager ~= nil and self.RogueTransmitManager:OnRespondTransmitSuccess(InNPCID)
end

function lt_WP_WPG_Rogue:ShouldUsePortalTransmit()
  return self.RogueTransmitManager ~= nil and self.RogueTransmitManager:IsPortalFeatureEnabled()
end

function lt_WP_WPG_Rogue:GetTransmitTrans(InNPCID)
  return self.RogueTransmitManager ~= nil and self.RogueTransmitManager:GetTransmitTransform(InNPCID) or nil
end

function lt_WP_WPG_Rogue:GetCurRoomRebornTransform()
  local CurrentStepInfo = self.WantedStepInfo and self.WantedStepInfo.CurrentStepInfo
  if not (CurrentStepInfo and CurrentStepInfo.EventID) or CurrentStepInfo.EventID <= 0 then
    _SP.Logger.LogError(string_format("[%s][GetCurRoomRebornTransform]Invalid EventID.", self:GetLogPrefix()))
    return nil
  end
  local RogueTransmitManager = self.RogueTransmitManager
  if nil == RogueTransmitManager then
    _SP.Logger.LogError(string_format("[%s][GetCurRoomRebornTransform]RogueTransmitManager is nil.", self:GetLogPrefix()))
    return nil
  end
  return RogueTransmitManager:GetEventRebornTransform(CurrentStepInfo.EventID)
end

function lt_WP_WPG_Rogue:OnRechallengeTransmitFinish()
  self:ShowCreatedDefaultHiddenNPCs()
  self:PrepareForAppearanceBattleNPCs()
  self:ResetAndTryDirectExec()
end

function lt_WP_WPG_Rogue:TryRequestSettlementWithConfirm()
  local SettlementModule = self:GetOtherSubModule("WantedPosterSettlement")
  local HistoryCount = #self:GetWantedStepInfo().StepHistories
  local HistoryUnlimitedNum = self.WantedStepInfo.CurrentStepInfo.UnlimitedNum
  HistoryUnlimitedNum = HistoryUnlimitedNum > 0 and HistoryUnlimitedNum - 1 or HistoryUnlimitedNum
  _SP.Logger.Log(string_format("[%s][SettlementWithConfirm]HistoryCount:%d Step:%d.", self:GetLogPrefix(), HistoryCount, self.WantedStepInfo.CurrentStepInfo.Step))
  SettlementModule:OpenWPSettlementConfirmPopup(self.InstanceID, HistoryCount, HistoryUnlimitedNum)
end

function lt_WP_WPG_Rogue:GetWantedStepInfo()
  return self.WantedStepInfo
end

function lt_WP_WPG_Rogue:GetCurrentStepInfo()
  local WantedStepInfo = self:GetWantedStepInfo()
  return WantedStepInfo and WantedStepInfo.CurrentStepInfo
end

function lt_WP_WPG_Rogue:GetCurrentNPCInfos()
  return self.CurrentNPCIDs
end

function lt_WP_WPG_Rogue:BeginLoadingRoomTransition(Handle, TargetEventID, PortalInstanceID)
  return self.ParentSubModule:GetRogueSubLevelSystem():BeginLoadingRoomTransition(Handle, TargetEventID, PortalInstanceID)
end

function lt_WP_WPG_Rogue:BeginRoomTransition(TargetEventID)
  return self.ParentSubModule:GetRogueSubLevelSystem():BeginRoomTransition(TargetEventID)
end

function lt_WP_WPG_Rogue:CommitRoomTransition(TargetEventID)
  return self.ParentSubModule:GetRogueSubLevelSystem():CommitRoomTransition(TargetEventID)
end

function lt_WP_WPG_Rogue:AreGameplayRoomsReady()
  return self.ParentSubModule:GetRogueSubLevelSystem():AreGameplayRoomsReady()
end

function lt_WP_WPG_Rogue:GetStepType()
  return self.WantedStepInfo.CurrentStepInfo.Type
end

function lt_WP_WPG_Rogue:Construct_Step()
  self.OnUpdateWantedStepDelegate = self.ParentSystem.OnUpdateWantedStepDelegate
  self.WantedStepInfo = {}
  self.RouteStepData = {}
  self.UnlimitedMaxNum = 0
  if _SP.NetWork:IsNetMode() then
    self.OnUpdateWantedStepDataHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_STEP_NTF.cmd, self, self.OnUpdateWantedStepData)
  end
  self:InitGameplayData(self.BaseInfo)
end

function lt_WP_WPG_Rogue:UnInitialize_Step()
  if self.OnUpdateWantedStepDataHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.OnUpdateWantedStepDataHandle)
    self.OnUpdateWantedStepDataHandle = nil
  end
end

function lt_WP_WPG_Rogue:InitGameplayData(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError(string_format("[%s][InitGameplayData]Rresult = %q !", self:GetLogPrefix(), msg.result))
    return
  end
  self.WantedStepInfo.TotalStepProcess = msg.max_step
  self:InitRouteData(msg.router_id)
  self:ConvertStepData(msg.step_data)
  local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.InstanceID)
  self.UnlimitedMaxNum = EntryData and EntryData.EndlessMax or 0
  local ReviveModule = self:GetOtherSubModule("WantedPosterRevive")
  if ReviveModule then
    ReviveModule:UpdateReviveCount(msg.revive_count)
  end
  local StepHistories = {}
  _SP.CopyTable(msg.event_history, StepHistories)
  local HistoriesEventCount = #StepHistories
  if HistoriesEventCount > 1 and self.WantedStepInfo.CurrentStepInfo.Status == _SP.MsgEnum.EnmWantedStepStatus.ENM_WSS_START and self.WantedStepInfo.CurrentStepInfo.EventID == StepHistories[HistoriesEventCount] then
    table.remove(StepHistories, HistoriesEventCount)
  end
  self.WantedStepInfo.StepHistories = StepHistories
  _SP.Logger.Log(string_format("[%s][InitGameplayData]Wanted id:%d UnlimitedMaxNum:%d.", self:GetLogPrefix(), self.InstanceID, self.UnlimitedMaxNum))
end

function lt_WP_WPG_Rogue:InitRouteData(InRouterID)
  self.WantedStepInfo.RouterID = InRouterID
  local WP_ProcessTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterProcessTable)
  for _, ProcessCfg in pairs(WP_ProcessTable) do
    if ProcessCfg.RouteID == self.WantedStepInfo.RouterID then
      self.RouteStepData[ProcessCfg.StepCount] = ProcessCfg.StepType
    end
  end
end

function lt_WP_WPG_Rogue:OnUpdateWantedStepData(msg)
  self.ParentSystem:StopWaitForWaitChildGameplayData()
  self:ConvertStepData(msg.step_data)
  self.ParentSubModule:GetRogueSubLevelSystem():SetInitialRoomEvent(self.WantedStepInfo.CurrentStepInfo.EventID)
  local CurrentStepInfo = self.WantedStepInfo.CurrentStepInfo
  if CurrentStepInfo.Status == _SP.MsgEnum.EnmWantedStepStatus.ENM_WSS_FINISHED then
    local EventID = CurrentStepInfo.EventID
    local bCanAppendHistory = true
    for i, HEventID in ipairs(self.WantedStepInfo.StepHistories) do
      if HEventID == EventID then
        bCanAppendHistory = false
        break
      end
    end
    if bCanAppendHistory then
      table.insert(self.WantedStepInfo.StepHistories, EventID)
    end
  end
  self:UpdateWantedStepInternal()
  _SP.Logger.Log(string_format("[%s][OnUpdateWantedStepData]CurStep:%d, CurStatus:%d, EventID:%d", self:GetLogPrefix(), CurrentStepInfo.Step, CurrentStepInfo.Status, CurrentStepInfo.EventID))
  self.OnUpdateWantedStepDelegate:Broadcast(CurrentStepInfo)
end

function lt_WP_WPG_Rogue:UpdateWantedStepInternal()
  if self.RogueTransmitManager then
    self.RogueTransmitManager:UpdateNPCState()
  end
end

function lt_WP_WPG_Rogue:ConvertStepData(msgData)
  local CurrentStepInfo = {}
  CurrentStepInfo.Step = msgData.step
  CurrentStepInfo.Status = msgData.status
  CurrentStepInfo.EventID = msgData.event_id
  CurrentStepInfo.AwardInfoList = {}
  CurrentStepInfo.UnlimitedNum = msgData.unlimited_num or -1
  CurrentStepInfo.Type = self:GetStepTypeInternal(CurrentStepInfo.Step)
  _SP.Logger.Log(string_format("[%s][ConvertStepData]Entry:%d CurStep:%d, EventID:%d ,StepType:%d.", self:GetLogPrefix(), self.InstanceID, CurrentStepInfo.Step, CurrentStepInfo.EventID, CurrentStepInfo.Type))
  for _, awardData in ipairs(msgData.award_list) do
    local AwardInfo = {}
    AwardInfo.ID = awardData.id
    AwardInfo.Type = awardData.type
    AwardInfo.AwardIDs = _SP.SPUtil.clone(awardData.award_id, false)
    table.insert(CurrentStepInfo.AwardInfoList, AwardInfo)
  end
  self.WantedStepInfo.CurrentStepInfo = CurrentStepInfo
end

function lt_WP_WPG_Rogue:GetStepTypeInternal(InStep)
  if self.RouteStepData[InStep] == self.SubModuleConfig.EWPStepType.Common then
    return self.SubModuleConfig.EWPStepType.Common
  end
  if self.RouteStepData[InStep] == self.SubModuleConfig.EWPStepType.UnlimitedChallenge then
    local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.InstanceID)
    if EntryData then
      return 1 == EntryData.EndlessMax and self.SubModuleConfig.EWPStepType.EliteChallenge or self.SubModuleConfig.EWPStepType.UnlimitedChallenge
    end
  end
  _SP.Logger.LogWarn(string_format("[%s][GetStepType]Entry:%d CurStep:%d,step type config is not exist,use default(common) type.", self:GetLogPrefix(), self.InstanceID, InStep))
  return self.SubModuleConfig.EWPStepType.Common
end

function lt_WP_WPG_Rogue:RequestGetAwardFor3Choose1()
  local CurrentStepInfo = self.WantedStepInfo.CurrentStepInfo
  if not CurrentStepInfo then
    return
  end
  if CurrentStepInfo.Status ~= _SP.MsgEnum.EnmWantedStepStatus.ENM_WSS_FINISHED then
    return
  end
  if _SP.SPUtil.TableIsEmpty(CurrentStepInfo.AwardInfoList) then
    return
  end
  local AwardInfoCategoryMap = {}
  for _, AwardInfo in ipairs(CurrentStepInfo.AwardInfoList) do
    local CategoryList = AwardInfoCategoryMap[AwardInfo.Type]
    if not CategoryList then
      CategoryList = {}
      AwardInfoCategoryMap[AwardInfo.Type] = CategoryList
    end
    table.insert(CategoryList, AwardInfo)
  end
  local E3Choose1AwardType = self.SubModuleConfig.E3Choose1AwardType
  for AwardType, AwardInfoList in pairs(AwardInfoCategoryMap) do
    if AwardType == E3Choose1AwardType.Blessing then
      _SP.Logger.Log("lt_WP_WPG_Rogue:RequestGetAwardFor3Choose1, Blessing")
      local BlessingModule = self:GetOtherSubModule("Blessing")
      if BlessingModule then
        BlessingModule:DispatchNewBlessEvent(AwardInfoList)
      end
    elseif AwardType == E3Choose1AwardType.Relic then
      _SP.Logger.Log("lt_WP_WPG_Rogue:RequestGetAwardFor3Choose1, Relic")
      local RelicModule = self:GetOtherSubModule("Relic")
      if RelicModule then
        RelicModule:DispatchNewRelicEvent(AwardInfoList)
      end
    elseif AwardType == E3Choose1AwardType.Creature then
      _SP.Logger.Log("lt_WP_WPG_Rogue:RequestGetAwardFor3Choose1, Creature")
      local CreatureModule = self:GetOtherSubModule("WantedPosterCreature")
      if CreatureModule then
        CreatureModule:DispatchWPCreatureSelection(AwardInfoList)
      end
    elseif AwardType == E3Choose1AwardType.Gem then
      _SP.Logger.Log("lt_WP_WPG_Rogue:RequestGetAwardFor3Choose1, Gem")
      local GemModule = self:GetOtherSubModule("WantedPosterGemSystem")
      if GemModule then
        GemModule:DispatchNewGemSelectEvent(AwardInfoList)
      end
    else
      _SP.Logger.LogWarn("lt_WP_WPG_Rogue:RequestGetAwardFor3Choose1, Invalid award type, type: %d", AwardType)
    end
  end
end

function lt_WP_WPG_Rogue:Construct_Interact()
  self.WantedNPCType = _SP.DataManager.DataEnumTypeConfig.WantedNPCType
  self.InteractiveProcessor = nil
  self.GenerateIndex = 0
  self.InstanceIDToNPCData = {}
  self.InteractIDToNPCData = {}
  self.WantedPosterNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterNPC)
  self.WPNPCAppearanceTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPNPCAppearanceTable)
  if _SP.NetWork:IsNetMode() then
    self.OnUpdateWantedNPCDataHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_NPC_NTF.cmd, self, self.OnUpdateWantedNPCData)
  end
  self.CurrentNPCIDs = {}
  _SP.CopyTable(self.BaseInfo.npc_list, self.CurrentNPCIDs)
  _SP.Logger.Log(string_format("[%s][Construct_Interact]Npc'count:%d", self:GetLogPrefix(), #self.CurrentNPCIDs))
  self.RogueTransmitManager = _SP.LuaClass(require(self.SubModuleConfig.RogueTransmitManagerLuaPath)).New(self)
  self.DirectExecNPCID = nil
  self.DirectExecStep = -1
  self.bDirectExecPending = false
  self.PendingRemoveNPCIDs = nil
  self.PendingSpawnNPCs = nil
end

function lt_WP_WPG_Rogue:Initialize_Interact()
  self.bRestoreEntry = true
  self.InteractiveProcessor = _SP.LuaClass(require(self.SubModuleConfig.InteractiveProcessorLuaPath)).New(self)
  self.RogueTransmitManager:Initialize(true)
end

function lt_WP_WPG_Rogue:Active_Interact()
  self.RogueTransmitManager:Active()
  self:SpawnInteractObjects(self.CurrentNPCIDs)
end

function lt_WP_WPG_Rogue:CoreTick_Interact(DeltaTime)
  self.RogueTransmitManager:OnCoreTick(DeltaTime)
  if self.PendingSpawnNPCs and #self.PendingSpawnNPCs > 0 and not self:IsInFightWorldState() then
    _SP.Logger.Log(string_format("[%s][CoreTick_Interact]Flush defer spawned NPC. Count:%d", self:GetLogPrefix(), #self.PendingSpawnNPCs))
    self:FlushPendingSpawnNPCs()
  end
  if self.bDirectExecPending and self.DirectExecNPCID and self:IsReadyToStart(self.DirectExecNPCID) then
    self.bDirectExecPending = false
    _SP.Logger.Log(string_format("[%s][CoreTick_Interact]DirectExec deferred execute NPCID:%d", self:GetLogPrefix(), self.DirectExecNPCID))
    self:DirectExecNPCFunction(self.DirectExecNPCID)
  end
  if self.PendingRemoveNPCIDs and #self.PendingRemoveNPCIDs > 0 and self:IsAllowDeleteNPC() then
    _SP.Logger.Log(string_format("[%s][CoreTick_Interact]Start delete defer removed NPC. Count:%d", self:GetLogPrefix(), #self.PendingRemoveNPCIDs))
    self:DestoryInteractObjects(self.PendingRemoveNPCIDs)
    self.PendingRemoveNPCIDs = nil
  end
end

function lt_WP_WPG_Rogue:UnInitialize_Interact()
  if self.OnUpdateWantedNPCDataHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.OnUpdateWantedNPCDataHandle)
    self.OnUpdateWantedNPCDataHandle = nil
  end
  for InstanceID in pairs(self.InstanceIDToNPCData) do
    self:DestroyInteractObjectInternal(InstanceID)
  end
  self.RogueTransmitManager:UnInitialize()
  self.RogueTransmitManager = nil
  if self.DirectExecNPCID then
    self:OnInteractNPCDestroy(self.DirectExecNPCID)
    self.DirectExecNPCID = nil
    self.bDirectExecPending = false
  end
  self.PendingRemoveNPCIDs = nil
  self.PendingSpawnNPCs = nil
  self.CurrentNPCIDs = nil
  self.InteractIDToNPCData = nil
  self.InstanceIDToNPCData = nil
  self.bRestoreEntry = nil
end

function lt_WP_WPG_Rogue:OnUpdateWantedNPCData(msg)
  local RemoveCount = #msg.remove_ids
  _SP.Logger.Log(string_format("[%s][OnUpdateWantedNPCData]Add[%d] Remove[%d]", self:GetLogPrefix(), #msg.add_ids, RemoveCount))
  if RemoveCount > 0 then
    for i = 1, RemoveCount do
      self:RemovePendingSpawnNPC(msg.remove_ids[i])
    end
    if self:IsAllowDeleteNPC() then
      self:DestoryInteractObjects(msg.remove_ids)
    else
      _SP.Logger.Log(string_format("[%s][OnUpdateWantedNPCData]Transmit flow is not ready to remove, defer remove.", self:GetLogPrefix()))
      if not self.PendingRemoveNPCIDs then
        self.PendingRemoveNPCIDs = {}
      end
      for i = 1, RemoveCount do
        table.insert(self.PendingRemoveNPCIDs, msg.remove_ids[i])
      end
    end
  end
  local RealAdd = {}
  self.CurrentNPCIDs, RealAdd = self:ProccessNPCArray(self.CurrentNPCIDs, msg.add_ids, msg.remove_ids)
  self.ParentSubModule:GetRogueSubLevelSystem():UpdatePortalTargets(self.CurrentNPCIDs)
  if self.ParentSubModule.bIsActive then
    self:SpawnInteractObjects(RealAdd)
  end
end

function lt_WP_WPG_Rogue:ProccessNPCArray(SourceArr, AddArr, RemoveArr)
  local removeSet = {}
  local result = {}
  local realAdd = {}
  local resultSet = {}
  for i = 1, #RemoveArr do
    removeSet[RemoveArr[i]] = true
  end
  for i = 1, #SourceArr do
    local v = SourceArr[i]
    if not removeSet[v.id] then
      table.insert(result, v)
      resultSet[v.id] = true
    end
  end
  for i = 1, #AddArr do
    local v = AddArr[i]
    if not resultSet[v.id] then
      table.insert(result, v)
      table.insert(realAdd, v)
      resultSet[v.id] = true
    end
  end
  return result, realAdd
end

function lt_WP_WPG_Rogue:TestInteractObject()
  self:SpawnInteractObject(501)
end

function lt_WP_WPG_Rogue:GetWPNPCTableID(InteractingObjectInstanceID)
  local NPCData = self.InteractIDToNPCData[InteractingObjectInstanceID]
  if NPCData then
    return NPCData.NPCTableID or -1
  end
  return -1
end

function lt_WP_WPG_Rogue:IsBattleNPCType(npcType)
  return npcType == self.WantedNPCType.NormalBattle or npcType == self.WantedNPCType.EndlessBattle or npcType == self.WantedNPCType.ZombieBattle or npcType == self.WantedNPCType.UnInjuredBattle
end

function lt_WP_WPG_Rogue:HasNPCAppearance(NPCID)
  local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
  return nil ~= WantedPosterNPCData and nil ~= WantedPosterNPCData.Appearance
end

function lt_WP_WPG_Rogue:IsNPCAppearanceDefaultHidden(NPCID)
  local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
  return nil ~= WantedPosterNPCData and 1 == WantedPosterNPCData.HideState
end

function lt_WP_WPG_Rogue:IsCurrentStepFinished()
  local CurrentStepInfo = self.WantedStepInfo.CurrentStepInfo
  return nil ~= CurrentStepInfo and CurrentStepInfo.Status == _SP.MsgEnum.EnmWantedStepStatus.ENM_WSS_FINISHED
end

function lt_WP_WPG_Rogue:IsFinishedBattleNPC(NPCID)
  local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
  return nil ~= WantedPosterNPCData and self:IsBattleNPCType(WantedPosterNPCData.NPCType) and self:IsCurrentStepFinished()
end

function lt_WP_WPG_Rogue:ShowCreatedDefaultHiddenNPCs()
  local FunctionalNPCSystem = self:GetOtherSubModule("FunctionalNPCModule")
  for i = 1, #self.CurrentNPCIDs do
    local NPCID = self.CurrentNPCIDs[i].id
    local ExistingInstanceID, ExistingNPCData
    for InstanceID, NPCData in pairs(self.InstanceIDToNPCData) do
      if NPCData.NPCTableID == NPCID then
        ExistingInstanceID = InstanceID
        ExistingNPCData = NPCData
        break
      end
    end
    if self:IsNPCAppearanceDefaultHidden(NPCID) and not self:IsFinishedBattleNPC(NPCID) then
      if nil == ExistingInstanceID then
        self:SpawnInteractObject(NPCID, true)
      else
        ExistingNPCData.bShowDefaultHidden = true
        if nil ~= ExistingNPCData.InteractingObjectInstanceID then
          self:SetNPCVisible(ExistingInstanceID, true)
        end
      end
    end
    if FunctionalNPCSystem then
      local InteractObjectHandle = FunctionalNPCSystem:SendInteractingObjectLogicEvent(ExistingInstanceID, LogicEventKey_Visible)
    end
  end
end

function lt_WP_WPG_Rogue:PrepareForAppearanceBattleNPCs()
  if not self.CurrentNPCIDs then
    return
  end
  for i = 1, #self.CurrentNPCIDs do
    local NPCID = self.CurrentNPCIDs[i].id
    local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
    if self:HasNPCAppearance(NPCID) and self:IsBattleNPCType(WantedPosterNPCData.NPCType) then
      _SP.Logger.Log(string_format("[%s][PrepareForAppearanceBattleNPCs]NPCID:%d", self:GetLogPrefix(), NPCID))
      self:OnInteractNPCActive(NPCID)
    end
  end
end

function lt_WP_WPG_Rogue:PickDirectExecNPC(NPCArray, bShowDefaultHiddenNPC)
  local Candidate
  local CandidateIsBattle = false
  for i = 1, #NPCArray do
    local NPCID = NPCArray[i].id
    local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
    local bShouldDirectExec = nil ~= WantedPosterNPCData and (not self:HasNPCAppearance(NPCID) or self:IsNPCAppearanceDefaultHidden(NPCID) and not bShowDefaultHiddenNPC)
    if bShouldDirectExec then
      local IsBattle = self:IsBattleNPCType(WantedPosterNPCData.NPCType)
      if nil == Candidate or IsBattle and not CandidateIsBattle then
        Candidate = NPCID
        CandidateIsBattle = IsBattle
      end
    end
  end
  return Candidate
end

function lt_WP_WPG_Rogue:PreloadDirectExecNPC(NPCID)
  if not self:HasNPCAppearance(NPCID) or self:IsNPCAppearanceDefaultHidden(NPCID) then
    _SP.Logger.Log(string_format("[%s][PreloadDirectExecNPC]NPCID:%d", self:GetLogPrefix(), NPCID))
    self:OnInteractNPCActive(NPCID)
  end
end

function lt_WP_WPG_Rogue:DirectExecNPCFunction(NPCID)
  local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
  if nil == WantedPosterNPCData then
    _SP.Logger.LogError(string_format("[%s][DirectExecNPCFunction]NPCID:%d not exist in WantedPosterNPCTable!", self:GetLogPrefix(), NPCID))
    return
  end
  self.InteractiveProcessor:StartCommonInteraction(NPCID, true)
end

function lt_WP_WPG_Rogue:ResetAndTryDirectExec()
  self.DirectExecNPCID = nil
  self.DirectExecStep = -1
  self.bDirectExecPending = false
  local DirectExecNPCID = self:PickDirectExecNPC(self.CurrentNPCIDs, true)
  if not DirectExecNPCID then
    return
  end
  self.DirectExecNPCID = DirectExecNPCID
  self:PreloadDirectExecNPC(DirectExecNPCID)
  self.DirectExecStep = self.WantedStepInfo.CurrentStepInfo and self.WantedStepInfo.CurrentStepInfo.Step or -1
  if self:IsReadyToStart(DirectExecNPCID) then
    _SP.Logger.Log(string_format("[%s][ResetAndTryDirectExec]DirectExec NPCID:%d", self:GetLogPrefix(), DirectExecNPCID))
    self:DirectExecNPCFunction(DirectExecNPCID)
  else
    self.bDirectExecPending = true
    _SP.Logger.Log(string_format("[%s][ResetAndTryDirectExec]DirectExec pending NPCID:%d", self:GetLogPrefix(), DirectExecNPCID))
  end
end

function lt_WP_WPG_Rogue:IsReadyToStart(NPCID)
  if not self.ParentSubModule:GetRogueSubLevelSystem():AreGameplayRoomsReady() then
    return false
  end
  if not self:IsInNormal() then
    return false
  end
  local bIsWorldStateUISystem = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_UISystem
  if bIsWorldStateUISystem then
    return false
  end
  local WantedPosterNPCData = nil ~= NPCID and self.WantedPosterNPCTable[NPCID] or nil
  if nil == WantedPosterNPCData then
    _SP.Logger.LogError(string_format("[%s][IsReadyToStart]NPCID:%s not exist in WantedPosterNPCTable!", self:GetLogPrefix(), tostring(NPCID)))
    return false
  end
  if not self:IsBattleNPCType(WantedPosterNPCData.NPCType) then
    return true
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    local PlayerTrans = RoleManagerModule:GetCharacterTransform()
    if PlayerTrans then
      local PlayerLoc = PlayerTrans.Translation
      local BattleAreaModule = self:GetOtherSubModule("BattleAreaSubModule")
      if BattleAreaModule then
        local BattleAreaID = BattleAreaModule:FindBattleAreaByLocation(PlayerLoc, false)
        return BattleAreaID and 0 ~= BattleAreaID
      else
        _SP.Logger.LogError(string_format("[%s][IsReadyToStart]BattleAreaModule is nil!", self:GetLogPrefix()))
      end
    else
      _SP.Logger.LogError(string_format("[%s][IsReadyToStart]PlayerTrans is nil!", self:GetLogPrefix()))
    end
  else
    _SP.Logger.LogError(string_format("[%s][IsReadyToStart]RoleManagerModule is nil!", self:GetLogPrefix()))
  end
  return false
end

function lt_WP_WPG_Rogue:SpawnInteractObjects(NPCArray)
  _SP.Logger.Log(string_format("[%s][SpawnInteractObjects]Count:%d", self:GetLogPrefix(), #NPCArray))
  local bRestoreEntry = self.bRestoreEntry == true
  for i = 1, #NPCArray do
    local NPCID = NPCArray[i].id
    local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
    local bSkipDefaultHidden = not bRestoreEntry and nil ~= WantedPosterNPCData and 1 == WantedPosterNPCData.HideState and WantedPosterNPCData.NPCType ~= self.WantedNPCType.Transmit
    if not bSkipDefaultHidden then
      self:SpawnInteractObject(NPCID)
    end
  end
  local CurStep = self.WantedStepInfo.CurrentStepInfo and self.WantedStepInfo.CurrentStepInfo.Step or -1
  if self.DirectExecStep ~= CurStep then
    self.DirectExecNPCID = nil
    self.DirectExecStep = CurStep
  end
  if not self.DirectExecNPCID then
    local DirectExecNPCID = self:PickDirectExecNPC(NPCArray, bRestoreEntry)
    if DirectExecNPCID then
      self.DirectExecNPCID = DirectExecNPCID
      self:PreloadDirectExecNPC(DirectExecNPCID)
      if self:IsReadyToStart(DirectExecNPCID) then
        _SP.Logger.Log(string_format("[%s][SpawnInteractObjects]DirectExec NPCID:%d Step:%d", self:GetLogPrefix(), DirectExecNPCID, CurStep))
        self:DirectExecNPCFunction(DirectExecNPCID)
      else
        self.bDirectExecPending = true
        _SP.Logger.Log(string_format("[%s][SpawnInteractObjects]DirectExec pending, readiness conditions not met. NPCID:%d Step:%d State:%d", self:GetLogPrefix(), DirectExecNPCID, CurStep, self.State))
      end
    end
  end
  self.bRestoreEntry = false
end

function lt_WP_WPG_Rogue:DestoryInteractObjects(NPCArray)
  _SP.Logger.Log(string_format("[%s][DestoryInteractObjects]Count:%d", self:GetLogPrefix(), #NPCArray))
  for i = 1, #NPCArray do
    local NPCID = NPCArray[i]
    if self.DirectExecNPCID == NPCID then
      local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
      if WantedPosterNPCData and (not self:HasNPCAppearance(NPCID) or self:IsNPCAppearanceDefaultHidden(NPCID)) then
        self:OnInteractNPCDestroy(NPCID)
      else
        self:DestroyInteractObject(NPCID)
      end
      self.DirectExecNPCID = nil
      self.bDirectExecPending = false
      _SP.Logger.Log(string_format("[%s][DestoryInteractObjects]DirectExec NPC destroyed NPCID:%d", self:GetLogPrefix(), NPCID))
    else
      self:DestroyInteractObject(NPCID)
    end
  end
end

function lt_WP_WPG_Rogue:IsInFightWorldState()
  local WorldStateSystem = _SP.WorldStateSystem
  return WorldStateSystem:IsContainsTargetState(UE.EWorldState.EWS_PreFight) or WorldStateSystem:IsContainsTargetState(UE.EWorldState.EWS_Fight) or WorldStateSystem:IsContainsTargetState(UE.EWorldState.EWS_PostFight)
end

function lt_WP_WPG_Rogue:QueuePendingSpawnNPC(NPCID, bShowDefaultHidden)
  if not self.PendingSpawnNPCs then
    self.PendingSpawnNPCs = {}
  end
  for i = 1, #self.PendingSpawnNPCs do
    local PendingData = self.PendingSpawnNPCs[i]
    if PendingData.NPCID == NPCID then
      PendingData.bShowDefaultHidden = PendingData.bShowDefaultHidden or bShowDefaultHidden
      return
    end
  end
  self.PendingSpawnNPCs[#self.PendingSpawnNPCs + 1] = {NPCID = NPCID, bShowDefaultHidden = bShowDefaultHidden}
end

function lt_WP_WPG_Rogue:RemovePendingSpawnNPC(NPCID)
  if not self.PendingSpawnNPCs then
    return
  end
  for i = #self.PendingSpawnNPCs, 1, -1 do
    if self.PendingSpawnNPCs[i].NPCID == NPCID then
      table.remove(self.PendingSpawnNPCs, i)
    end
  end
end

function lt_WP_WPG_Rogue:FlushPendingSpawnNPCs()
  local PendingNPCs = self.PendingSpawnNPCs
  self.PendingSpawnNPCs = nil
  for i = 1, #PendingNPCs do
    self:SpawnInteractObject(PendingNPCs[i].NPCID, PendingNPCs[i].bShowDefaultHidden)
  end
end

function lt_WP_WPG_Rogue:SpawnInteractObject(NPCID, bShowDefaultHidden)
  local WantedPosterNPCData = self.WantedPosterNPCTable[NPCID]
  if nil == WantedPosterNPCData then
    _SP.Logger.LogError(string_format("[%s][SpawnInteractObject] %d not found in P_WantedPosterNPC.xlsx.", self:GetLogPrefix(), NPCID))
    return
  end
  if not self:HasNPCAppearance(NPCID) then
    _SP.Logger.LogWarn(string_format("[%s][SpawnInteractObject] %d no appearance, skip spawn.", self:GetLogPrefix(), NPCID))
    return
  end
  local WP_NPCAppearanceData = self.WPNPCAppearanceTable[WantedPosterNPCData.Appearance]
  if nil == WP_NPCAppearanceData then
    _SP.Logger.LogError(string_format("[%s][SpawnInteractObject] %d not found in C_WPNPCAppearanceTable.xlsx.", self:GetLogPrefix(), WantedPosterNPCData.Appearance))
    return
  end
  local FunctionalNPCSystem = self:GetOtherSubModule("FunctionalNPCModule")
  if nil == FunctionalNPCSystem then
    _SP.Logger.LogError(string_format("[%s][SpawnInteractObject]FunctionalNPCSystem is nil!", self:GetLogPrefix()))
    return
  end
  for k, NPCData in pairs(self.InstanceIDToNPCData) do
    if NPCData.NPCTableID == NPCID then
      _SP.Logger.LogWarn(string_format("[%s][SpawnInteractObject] %d already in pending spawned npc.", self:GetLogPrefix(), NPCID))
      return
    end
  end
  if self:IsInFightWorldState() then
    self:QueuePendingSpawnNPC(NPCID, self.bRestoreEntry == true or true == bShowDefaultHidden)
    _SP.Logger.Log(string_format("[%s][SpawnInteractObject]NPCID:%d defer spawn until leave fight world state.", self:GetLogPrefix(), NPCID))
    return
  end
  local NPCData = {
    NPCTableID = NPCID,
    Position = WP_NPCAppearanceData.Position,
    Rotation = WP_NPCAppearanceData.Rotation,
    Type = WP_NPCAppearanceData.Type,
    TemplateID = WP_NPCAppearanceData.TemplateID,
    NPCInfoID = WP_NPCAppearanceData.NPCInfoID,
    StartState = WP_NPCAppearanceData.StartState,
    bShowDefaultHidden = self.bRestoreEntry == true or true == bShowDefaultHidden
  }
  self.RogueTransmitManager:CreateTransmit(NPCData)
  local callback = {
    func = self.OnSpawnFinish,
    object = self
  }
  local InstanceID = self:GenerateInstanceID()
  NPCData.ID = InstanceID
  self.InstanceIDToNPCData[InstanceID] = NPCData
  self:OnInteractNPCActive(NPCID)
  local ExtraInfo = {
    InstanceInfo = {},
    ObjectHandleParams = {}
  }
  ExtraInfo.InstanceInfo.bCanBeAdsorbed = false
  _SP.Logger.Log(string_format("[%s][SpawnInteractObject]NPCID:%d InstanceID:%d Pos:%s", self:GetLogPrefix(), NPCID, InstanceID, tostring(NPCData.Position)))
  FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData, callback, ExtraInfo)
  FunctionalNPCSystem:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, callback)
  FunctionalNPCSystem:ToggleExtraFunctionalNPC(NPCData, true)
end

function lt_WP_WPG_Rogue:OnSpawnFinish(Id, InteractingObjectInstanceID)
  if self.InstanceIDToNPCData[Id] then
    _SP.Logger.Log(string_format("[%s][OnSpawnFinish]NPCID:%d InstanceID:%d InteractID:%d ", self:GetLogPrefix(), self.InstanceIDToNPCData[Id].NPCTableID, Id, InteractingObjectInstanceID))
    self.InstanceIDToNPCData[Id].InteractingObjectInstanceID = InteractingObjectInstanceID
    self.InteractIDToNPCData[InteractingObjectInstanceID] = self.InstanceIDToNPCData[Id]
    local NPCData = self.InstanceIDToNPCData[Id]
    local NPCID = NPCData.NPCTableID
    self.RogueTransmitManager:OnNPCSpawnFinish(NPCID, Id, InteractingObjectInstanceID)
    if self:IsNPCAppearanceDefaultHidden(NPCID) and not NPCData.bShowDefaultHidden then
      self:SetNPCVisible(Id, false)
    end
    NPCData.bShowDefaultHidden = nil
  else
    _SP.Logger.LogWarn(string_format("[%s][OnSpawnFinish]InstanceID:%d not exist in cache table. InteractID:%d ", self:GetLogPrefix(), Id, InteractingObjectInstanceID))
  end
end

function lt_WP_WPG_Rogue:SetNPCVisible(InstanceID, bVisible)
  local FunctionalNPCSystem = self:GetOtherSubModule("FunctionalNPCModule")
  if FunctionalNPCSystem then
    local NPCData = self.InstanceIDToNPCData[InstanceID]
    local NPCID = NPCData and NPCData.NPCTableID or -1
    _SP.Logger.Log(string_format("[%s][SetNPCVisible]NPCID:%d InstanceID:%d Visible:%s", self:GetLogPrefix(), NPCID, InstanceID, tostring(bVisible)))
    FunctionalNPCSystem:ToggleFunctionalNPCHide(InstanceID, not bVisible)
  end
end

function lt_WP_WPG_Rogue:DestroyInteractObject(NPCID)
  self.RogueTransmitManager:DestroyTransmit(NPCID)
  for InstanceID, NPCData in pairs(self.InstanceIDToNPCData) do
    if NPCData.NPCTableID == NPCID then
      self:DestroyInteractObjectInternal(InstanceID)
    end
  end
end

function lt_WP_WPG_Rogue:DestroyInteractObjectInternal(InstanceID)
  local NPCData = self.InstanceIDToNPCData[InstanceID]
  if NPCData then
    local NPCID = NPCData.NPCTableID
    local FunctionalNPCSystem = self:GetOtherSubModule("FunctionalNPCModule")
    if FunctionalNPCSystem then
      FunctionalNPCSystem:ToggleExtraFunctionalNPC(NPCData, false)
      self:OnInteractNPCDestroy(NPCID)
      local InteractingObjectInstanceID = self.InstanceIDToNPCData[InstanceID].InteractingObjectInstanceID
      if self.InteractIDToNPCData[InteractingObjectInstanceID] then
        self.InteractIDToNPCData[InteractingObjectInstanceID] = nil
      end
      self.InstanceIDToNPCData[InstanceID] = nil
      _SP.Logger.Log(string_format("[%s][DestroyInteractObjectInternal]NPCID:%d InstanceID:%d InteractID:%s ", self:GetLogPrefix(), NPCID, InstanceID, tostring(InteractingObjectInstanceID)))
    else
      _SP.Logger.LogError(string_format("[%s][DestroyInteractObjectInternal]NPCID:%d.FunctionalNPCSystem is nil!", self:GetLogPrefix(), NPCID))
    end
  else
    _SP.Logger.LogWarn(string_format("[%s][DestroyInteractObjectInternal]Not found instance Id:%d", self:GetLogPrefix(), InstanceID))
  end
end

function lt_WP_WPG_Rogue:OnInteractNPCActive(NPCTableID)
  if self.InteractiveProcessor then
    self.InteractiveProcessor:OnInteractNPCActive(NPCTableID)
  else
    _SP.Logger.LogError(string_format("[%s][OnInteractNPCActive]NPCID:%d.InteractiveProcessor is nil!", self:GetLogPrefix(), NPCTableID))
  end
end

function lt_WP_WPG_Rogue:OnInteractNPCDestroy(NPCTableID)
  if self.InteractiveProcessor then
    self.InteractiveProcessor:OnInteractNPCDestroy(NPCTableID)
  else
    _SP.Logger.LogError(string_format("[%s][OnInteractNPCDestroy]NPCID:%d.InteractiveProcessor is nil!", self:GetLogPrefix(), NPCTableID))
  end
end

function lt_WP_WPG_Rogue:GenerateInstanceID()
  self.GenerateIndex = self.GenerateIndex + 1
  return self.GenerateIndex
end

function lt_WP_WPG_Rogue:IsAllowDeleteNPC()
  if self:IsInRequestTransmit() or self:IsInTransmit() then
    return false
  end
  return self.RogueTransmitManager == nil or self.RogueTransmitManager:CanDestroyTransmit()
end

return lt_WP_WPG_Rogue
