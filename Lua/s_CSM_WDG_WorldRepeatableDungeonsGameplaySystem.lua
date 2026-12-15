local s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DungeonState = {
  None = 0,
  Init = 1,
  Fighting = 2
}

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnConstruct()
  self.CurrentDungeonID = 0
  self.CurrentMonsterClusterID = 0
  self.OnPreStartBattle = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurrentDungeonState = DungeonState.None
  self.IsScenarioBattlePath = false
  self.CurrentContinuousFightCount = 1
  self.EffectiveLimitTime = 0
  self.bNetDisconnected = false
  self.PendingFinishBody = nil
  self.PendingSettlementFlushTickHandle = nil
  self.NetOnEstablishEventID = nil
  self.NetHandler_NetDisConnected = nil
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetworkDisConnected)
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnNetworkDisConnected()
  _SP.Logger.Log("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnDisConnected")
  self.bNetDisconnected = true
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnEstablish()
  _SP.Logger.Log("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnEstablish")
  self.bNetDisconnected = false
  if self.PendingFinishBody ~= nil then
    self:RequestDeferredSettlementFlush("OnEstablish")
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:RequestDeferredSettlementFlush(Reason)
  if self.PendingSettlementFlushTickHandle ~= nil then
    return
  end
  self.PendingSettlementFlushTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnDeferredSettlementFlushTick)
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:CancelDeferredSettlementFlush()
  if self.PendingSettlementFlushTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.PendingSettlementFlushTickHandle)
    self.PendingSettlementFlushTickHandle = nil
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnDeferredSettlementFlushTick(DeltaTime)
  self:CancelDeferredSettlementFlush()
  if self.PendingFinishBody == nil then
    return
  end
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnDeferredSettlementFlushTick, resend settlement, DungeonID=%s", tostring(self.PendingFinishBody.dungeons_id)))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_FINISH, self.PendingFinishBody, false)
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon(DungeonID, DungeonBattleInfo, ContinuousFightCount)
  _SP.Logger.Log(string.format("[WDG] Start world repeatable dungeon, DungeonID = %d ContinuousFightCount = %s", DungeonID, tostring(ContinuousFightCount)))
  if self.CurrentDungeonState ~= DungeonState.None then
    _SP.Logger.LogError(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon Error Repetition Start CurDungeonID = %d", self.CurrentDungeonID))
    return false
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if not FunctionalNPCModule then
    _SP.Logger.LogError("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon cant find FunctionalNPCModule")
    return false
  end
  local CurrentMonsterClusterID = FunctionalNPCModule:GetMonsterClusterIDByDungeonID(DungeonID)
  if CurrentMonsterClusterID then
    _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon CurrentMonsterClusterID = %d", CurrentMonsterClusterID))
  else
    _SP.Logger.Log("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon No Cluster")
  end
  if CurrentMonsterClusterID and CurrentMonsterClusterID > 0 and not FunctionalNPCModule:IsDungeonClusterLoaded(DungeonID) then
    _SP.Logger.Log("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon, DungeonID No Load")
    if self:GetOtherSubModule("Popup") then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010610013)
    else
      _SP.Logger.LogWarn("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon self:GetOtherSubModule(Popup) is nil")
    end
    return false
  end
  self.CurrentMonsterClusterID = CurrentMonsterClusterID
  local CurrentScenarioID, ScenarioLoc, ScenarioRot = FunctionalNPCModule:GetScenarioIDByDungeonID(DungeonID)
  if CurrentScenarioID and CurrentScenarioID > 0 then
    _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon CurrentScenarioID = %d", CurrentScenarioID))
  end
  self.CurrentScenarioID = CurrentScenarioID or 0
  self.CurrentScenarioLoc = ScenarioLoc
  self.CurrentScenarioRot = ScenarioRot
  self.CurrentDungeonID = DungeonID
  self.CurrentDungeonBattleData = DungeonBattleInfo
  self.CurrentDungeonState = DungeonState.Init
  self.PendingFinishBody = nil
  self.CurrentContinuousFightCount = ContinuousFightCount or 1
  if self.CurrentContinuousFightCount < 1 then
    _SP.Logger.LogWarn(string.format("[WDG] Start world repeatable dungeon Invalid ContinuousFightCount = %s, clamp to 1", tostring(ContinuousFightCount)))
    self.CurrentContinuousFightCount = 1
  end
  self.EffectiveLimitTime = (DungeonBattleInfo.LimitTime or 0) * self.CurrentContinuousFightCount
  _SP.Logger.Log(string.format("[WDG] Start world repeatable dungeon EffectiveLimitTime = %d = LimitTime %d x ContinuousFightCount %d", self.EffectiveLimitTime, DungeonBattleInfo.LimitTime or 0, self.CurrentContinuousFightCount))
  local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
  if DungeonData then
    self.MonsterLevel = DungeonData.MonsterLevel
  end
  if 0 == self.CurrentScenarioID then
    self.bUseLoadingTransition = true
    self.bAnimInEnded = false
    self.bBattleFieldLoaded = false
    self.LoadingTransitionID = _SP.UIManager:StartTransition(_SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.Bird, nil, "WorldRepeatableDungeons:StartWorldRepeatableDungeon")
    if self.LoadingTransitionID then
      _SP.UIManager:SetTransitionDelegate(self.LoadingTransitionID, self, self.OnTransAnimInEnd, self.OnTransAnimOutEnd)
    end
    _SP.Logger.Log(" s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon StartTransition")
  end
  self.BattleFieldAssetLoadHandle = nil
  local GameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
  if GameplayFightModule then
    local ExtraMonsterIDs
    if self.CurrentMonsterClusterID and self.CurrentMonsterClusterID > 0 then
      local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
      if NPCMonsterModule and NPCMonsterModule.SubSystems.NPCMonsterManager then
        local NPCMonsterManager = NPCMonsterModule.SubSystems.NPCMonsterManager:GetNPCMonsterManager()
        if nil ~= NPCMonsterManager then
          local PatrolIDs = UE.TArray(0)
          local MonsterIDs = UE.TArray(0)
          local bSuccess = NPCMonsterManager:GetNPCMonsterBattleInfoByClusterID(self.CurrentMonsterClusterID, UE.ENPCMonsterClusterType.Dungeon, UE.ENPCMonsterCategory.Patrol, nil, nil, nil, PatrolIDs, MonsterIDs)
          if bSuccess then
            MonsterIDs = _SP.TypeConversion.toLuaTArray(MonsterIDs)
            if #MonsterIDs > 0 then
              ExtraMonsterIDs = UE.TArray(0)
              for _, battleMonsterID in ipairs(MonsterIDs) do
                if battleMonsterID > 0 then
                  ExtraMonsterIDs:Add(battleMonsterID)
                end
              end
            end
          end
        else
          _SP.Logger.LogError("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon NPCMonsterManager is nil")
        end
      else
        _SP.Logger.LogError("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon NPCMonsterModule or NPCMonsterManager is nil")
      end
    end
    self.BattleFieldAssetLoadHandle = GameplayFightModule:LoadBattleAssets(self.CurrentDungeonBattleData.BattleFieldID, self, self.OnBattleFieldLoadFinish, true, ExtraMonsterIDs, "WorldRepeatableDungeonsGameplaySystem", _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WORLD_DUNGEON, DungeonID)
  else
    _SP.Logger.LogError("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartWorldRepeatableDungeon cant find GameplayFightModule")
    return false
  end
  return true
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartCustomBattle(CustomBattleID)
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartCustomBattle, CustomBattleID = %d", CustomBattleID))
  if self.CurrentDungeonState ~= DungeonState.None then
    _SP.Logger.LogError(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartCustomBattle Error Repetition Start CurDungeonID = %d", self.CurrentDungeonID))
    self:NotifyPreStartBattle("StartCustomBattleDungeonStateBusy")
    return
  end
  local CustomBattleData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CustomWorldBattle, CustomBattleID)
  if not CustomBattleData then
    _SP.Logger.LogCfgError("C_CustomWorldBattle", CustomBattleID, nil, "s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartCustomBattle cant find C_CustomWorldBattle row, CustomBattleID = %d", CustomBattleID)
    self:NotifyPreStartBattle("StartCustomBattleConfigMissing")
    return
  end
  self.CurrentDungeonID = 0
  self.CurrentMonsterClusterID = 0
  self.PendingFinishBody = nil
  self.CurrentScenarioID = 0
  self.CurrentScenarioLoc = nil
  self.CurrentScenarioRot = nil
  self.MonsterLevel = nil
  self.CurrentContinuousFightCount = 1
  self.CurrentDungeonBattleData = {
    BattleFieldID = CustomBattleData.BattleFieldID,
    BattleAreaID = CustomBattleData.BattleAreaID,
    LimitTime = CustomBattleData.LimitTime,
    BattlePlayID = CustomBattleID
  }
  self.EffectiveLimitTime = CustomBattleData.LimitTime or 0
  self.CurrentDungeonState = DungeonState.Init
  self.BattleFieldAssetLoadHandle = nil
  local GameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
  if GameplayFightModule then
    self.BattleFieldAssetLoadHandle = GameplayFightModule:LoadBattleAssets(self.CurrentDungeonBattleData.BattleFieldID, self, self.OnBattleFieldLoadFinish, true, nil, "WorldRepeatableDungeonsGameplaySystem", _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WORLD_DUNGEON, CustomBattleID)
    if nil == self.BattleFieldAssetLoadHandle and not GameplayFightModule:IsGameplayFight(self.CurrentDungeonBattleData.BattleFieldID) then
      _SP.Logger.LogError(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartCustomBattle LoadBattleAssets returned nil handle, BattleFieldID = %d", self.CurrentDungeonBattleData.BattleFieldID))
      self:NotifyPreStartBattle("StartCustomBattleLoadFailed")
      self:ResetDungeonBattleState()
    end
  else
    _SP.Logger.LogError("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartCustomBattle cant find GameplayFightModule")
    self:NotifyPreStartBattle("StartCustomBattleNoGameplayFight")
    self:ResetDungeonBattleState()
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:ResetDungeonBattleState()
  self.CurrentDungeonID = 0
  self.CurrentDungeonBattleData = nil
  self.CurrentDungeonState = DungeonState.None
  self.CurrentMonsterClusterID = 0
  self.CurrentScenarioID = 0
  self.CurrentScenarioLoc = nil
  self.CurrentScenarioRot = nil
  self.MonsterLevel = nil
  self.IsScenarioBattlePath = false
  self.CurrentContinuousFightCount = 1
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnBattleFieldLoadFinish(BattleFieldID, AssetLoadHandle)
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnBattleFieldLoadFinish, DungeonID = %d  AssetLoadHandle = %d, BattleFieldID = %d", self.CurrentDungeonID, AssetLoadHandle, BattleFieldID))
  if self.BattleFieldAssetLoadHandle == AssetLoadHandle then
    self:StartBattle()
    if self.bUseLoadingTransition then
      self.bBattleFieldLoaded = true
      _SP.Logger.LogWithGFrameNumber("s_CSM_WDG:OnBattleFieldLoadFinish transition state bAnimInEnded=%s bBattleFieldLoaded=%s", tostring(self.bAnimInEnded), tostring(self.bBattleFieldLoaded))
      if self.bAnimInEnded and self.LoadingTransitionID then
        _SP.Logger.Log(" s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnBattleFieldLoadFinish EndTransition")
        _SP.UIManager:EndTransition(self.LoadingTransitionID, nil, "WorldRepeatableDungeons:OnBattleFieldLoadFinish")
      else
        _SP.Logger.Log(" s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnBattleFieldLoadFinish wait OnTransAnimInEnd before EndTransition")
      end
    end
    if self.CurrentScenarioID > 0 then
      local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
      if RepeatableDungeonSystemModule then
        RepeatableDungeonSystemModule:CloseWorldDungeonUI()
      end
    end
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnTransAnimInEnd()
  self.bAnimInEnded = true
  _SP.Logger.LogWithGFrameNumber("s_CSM_WDG:OnTransAnimInEnd bBattleFieldLoaded=%s bUseLoadingTransition=%s", tostring(self.bBattleFieldLoaded), tostring(self.bUseLoadingTransition))
  local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if RepeatableDungeonSystemModule then
    RepeatableDungeonSystemModule:CloseWorldDungeonUI()
  end
  if self.bBattleFieldLoaded and self.LoadingTransitionID then
    _SP.Logger.Log(" s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnTransAnimInEnd EndTransition")
    _SP.UIManager:EndTransition(self.LoadingTransitionID, nil, "WorldRepeatableDungeons:OnTransAnimInEnd")
  else
    _SP.Logger.Log(" s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnTransAnimInEnd wait OnBattleFieldLoadFinish before EndTransition")
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnTransAnimOutEnd()
  _SP.Logger.LogWithGFrameNumber("s_CSM_WDG:OnTransAnimOutEnd bUseLoadingTransition=%s", tostring(self.bUseLoadingTransition))
  self.bUseLoadingTransition = false
  self.bAnimInEnded = false
  self.bBattleFieldLoaded = false
  self.LoadingTransitionID = nil
  _SP.Logger.Log("wtl:Dun prefight EndTransition finish")
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:NotifyPreStartBattle(Reason)
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:NotifyPreStartBattle, Reason=%s DungeonID=%s BattlePlayID=%s", tostring(Reason), tostring(self.CurrentDungeonID), tostring(self.CurrentDungeonBattleData and self.CurrentDungeonBattleData.BattlePlayID)))
  self.OnPreStartBattle:Broadcast()
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartBattle()
  self:NotifyPreStartBattle("StartBattle")
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartBattle, DungeonID = %d", self.CurrentDungeonID))
  local bSuccessStartBattle = false
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if not WorldEnemyEncounterModule then
    _SP.Logger.LogError("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartBattle, WorldEnemyEncounterModule is nil")
    return
  end
  local BattlePlayID = self.CurrentDungeonBattleData.BattlePlayID or self.CurrentDungeonID
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartBattle, BattlePlayID = %s, ScenarioID = %s, ClusterID = %s", tostring(BattlePlayID), tostring(self.CurrentScenarioID), tostring(self.CurrentMonsterClusterID)))
  local BattleOverrideParam = {
    BattleAreaID = self.CurrentDungeonBattleData.BattleAreaID,
    BattleFieldID = self.CurrentDungeonBattleData.BattleFieldID,
    BattlePlayID = BattlePlayID,
    OverrideMonsterLevel = self.MonsterLevel,
    BattleAssetLoadHandle = self.BattleFieldAssetLoadHandle,
    ContinuousFightCount = self.CurrentContinuousFightCount
  }
  if self.CurrentScenarioID > 0 then
    local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
    if ScenarioSubModule then
      local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
      if ScenarioSystem then
        _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartBattle, Start playing scenario %d", self.CurrentScenarioID))
        local PlayerParams = ScenarioSystem:GetPlayerParams()
        PlayerParams.ScenarioInstanceIDs = {
          self.CurrentScenarioID
        }
        PlayerParams.PlayReason = "HorseRacePlayScenarioList"
        PlayerParams.LuaObj = self
        PlayerParams.LuaCallBack = self.OnScenarioPlayFinish
        PlayerParams.OverrideClapperPos = self.CurrentScenarioLoc
        PlayerParams.OverrideClapperRot = self.CurrentScenarioRot
        ScenarioSystem:ControllerPlay(PlayerParams)
      end
    end
    local NPCEnterBattleModule = self:GetOtherSubModule("NPCEnterBattle")
    if NPCEnterBattleModule then
      local bSuccess, _ = WorldEnemyEncounterModule:TryStartBattle_WorldDungeon(BattleOverrideParam, false, true)
      bSuccessStartBattle = bSuccess
      self.IsScenarioBattlePath = bSuccess
    else
      _SP.Logger.LogWarn("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartBattle, NPCEnterBattle is nil")
    end
  else
    self.IsScenarioBattlePath = false
    if self.CurrentMonsterClusterID and self.CurrentMonsterClusterID > 0 then
      bSuccessStartBattle = WorldEnemyEncounterModule:TryStartBattle_PatrolDungeon(self.CurrentMonsterClusterID, UE.ENPCMonsterClusterType.Dungeon, BattleOverrideParam)
      self.CurrentMonsterClusterID = 0
    else
      bSuccessStartBattle = WorldEnemyEncounterModule:TryStartBattle_WorldDungeon(BattleOverrideParam)
    end
  end
  if bSuccessStartBattle then
    self.OnDungeonStart:Broadcast(self.CurrentDungeonID, true)
    if self.CurrentDungeonID > 0 then
      if self.OnDungeonFinishRspHandle ~= nil then
        _SP.NetWork:UnRegisterNetHandler(self.OnDungeonFinishRspHandle)
        self.OnDungeonFinishRspHandle = nil
      end
      self.OnDungeonFinishRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_FINISH.cmd, self, self.OnDungeonFinishRsp)
    end
    self.OnBattleStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnBattleStateChange)
    local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if WorldEnemyEncounterModule then
      self.WorldBattleResultHandle = WorldEnemyEncounterModule:RegisterOnWorldBattleFinished(self, self.FinishDungeonBattle)
      self.OnEndDungeonBattle = WorldEnemyEncounterModule:RegisterOnWorldBattleEnded(self, self.EndDungeonBattle)
    end
    self.CurrentDungeonState = DungeonState.Fighting
    _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartBattle, Successfully started battle for DungeonID = %d", self.CurrentDungeonID))
  else
    _SP.Logger.LogError(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartBattle, Failed to start battle for DungeonID = %d", self.CurrentDungeonID))
    local GameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
    if GameplayFightModule and self.CurrentDungeonBattleData then
      GameplayFightModule:UnloadBattleAssets(self.CurrentDungeonBattleData.BattleFieldID, self.BattleFieldAssetLoadHandle)
    end
    if self.bUseLoadingTransition then
      self.bBattleFieldLoaded = true
      if self.bAnimInEnded then
        _SP.Logger.Log(" s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:StartBattle EndTransition for failure")
        _SP.UIManager:EndTransition(self.LoadingTransitionID, nil, "WorldRepeatableDungeons:StartBattle_Failed")
      end
    end
    self.CurrentDungeonID = 0
    self.CurrentDungeonBattleData = nil
    self.CurrentDungeonState = DungeonState.None
    self.CurrentMonsterClusterID = 0
    self.CurrentScenarioID = 0
    self.CurrentScenarioLoc = nil
    self.CurrentScenarioRot = nil
    self.MonsterLevel = nil
    self.IsScenarioBattlePath = false
    self.CurrentContinuousFightCount = 1
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnScenarioPlayFinish()
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnScenarioPlayFinish, DungeonID = %d", self.CurrentDungeonID))
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnCoreTick(DeltaTime)
  if (self.CurrentDungeonState == DungeonState.Init or self.CurrentDungeonState == DungeonState.Fighting) and self.BattleFieldModule then
    local CurTime = self.BattleFieldModule:GetDungeonBattleTime()
    if CurTime <= 0 then
      return
    end
    local UILeftTime = self.EffectiveLimitTime - CurTime
    local DungeonUIDispatcherModule = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
    if DungeonUIDispatcherModule and UILeftTime then
      DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTime, UILeftTime)
    else
      _SP.Logger.LogError("s_BW_WEE_WorldEnemyEncounter:ConditionTick_TimeOut, DungeonUIDispatcherModule is nil")
    end
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:NotifyStartTimer()
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:IsBattleTimeOut()
  if self.BattleFieldModule then
    local CurTime = self.BattleFieldModule:GetDungeonBattleTime()
    local UILeftTime = self.EffectiveLimitTime - CurTime
    return not (UILeftTime > 0)
  end
  return false
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnDungeonFinishRsp(MsgInfo)
  if self.PendingFinishBody == nil then
    _SP.Logger.Log("WorldRepeatableDungeons:OnDungeonFinishRsp, no pending settlement, ignore rsp")
    return
  end
  if nil ~= MsgInfo and nil ~= MsgInfo.horde_data then
    _SP.Logger.Log("WorldRepeatableDungeons:OnDungeonFinishRsp, ignore horde rsp")
    return
  end
  self.PendingFinishBody = nil
  if MsgInfo and MsgInfo.result then
    local UIParamTable = {
      DungeonType = _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldRepeatableDungeons,
      Result = MsgInfo.result,
      DungeonID = self.CurrentDungeonID,
      ContinuousTimes = MsgInfo.continuous_times
    }
    if 0 == MsgInfo.result then
      _SP.Logger.Log("WorldRepeatableDungeons:OnDungeonFinishRsp, Dungeon finished successfully")
      UIParamTable.Victory = true
      UIParamTable.RewardList = _SP.CopyTable(MsgInfo.reward_list, {})
    elseif MsgInfo.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_COUNT_MAX then
      _SP.Logger.Log("WorldRepeatableDungeons:OnDungeonFinishRsp, Dungeon count reached maximum")
      UIParamTable.Victory = true
    elseif MsgInfo.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_STAMINA_NOT_ENOUGH then
      _SP.Logger.Log("WorldRepeatableDungeons:OnDungeonFinishRsp, Stamina not enough")
      UIParamTable.Victory = true
    elseif MsgInfo.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_FAIL then
      _SP.Logger.Log("WorldRepeatableDungeons:OnDungeonFinishRsp, Dungeon failed")
    else
      _SP.Logger.Log("WorldRepeatableDungeons:OnDungeonFinishRsp, Error code: %s", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    end
    if nil ~= self.OnDungeonFinishRspHandle then
      _SP.NetWork:UnRegisterNetHandler(self.OnDungeonFinishRspHandle)
      self.OnDungeonFinishRspHandle = nil
    end
    self.CurrentDungeonBattleData = nil
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnBattleStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_PreFight then
    if self.CurrentDungeonBattleData and self.EffectiveLimitTime and self.EffectiveLimitTime > 0 then
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
    end
    local DungeonUIDispatcherModule = self.ParentSubModule:GetOtherSubModule("DungeonUIDispatcher")
    if DungeonUIDispatcherModule then
      DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTimeVisibility, true)
    end
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:FinishDungeonBattle(BattleType, Result)
  if self.OnBattleStateChangeHandle ~= nil then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnBattleStateChangeHandle)
    self.OnBattleStateChangeHandle = nil
  end
  if nil ~= self.WorldBattleResultHandle then
    _SP.ModuleManager:GetSubModule("WorldEnemyEncounter"):UnRegisterOnWorldBattleFinished(self.WorldBattleResultHandle)
    self.WorldBattleResultHandle = nil
  end
  if self.CurrentDungeonID > 0 then
    local SettlementBody = {
      dungeons_id = self.CurrentDungeonID,
      victory = Result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS and true or false,
      leave = false
    }
    self.PendingFinishBody = SettlementBody
    if self.bNetDisconnected then
      _SP.Logger.LogWarn(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:FinishDungeonBattle, net disconnected, cache settlement for DungeonID=%s", tostring(self.CurrentDungeonID)))
    elseif _SP.NetWork:IsNetMode() and SettlementBody then
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_FINISH, SettlementBody, false)
    end
  else
    self.CurrentDungeonID = 0
    self.CurrentDungeonBattleData = nil
  end
  self.OnDungeonFinish:Broadcast(self.CurrentDungeonID, Result)
  self.CurrentDungeonState = DungeonState.None
  local DungeonUIDispatcherModule = self:GetOtherSubModule("DungeonUIDispatcher")
  if DungeonUIDispatcherModule then
    DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.SetDungeonCountDownTimeVisibility, false)
    if Result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL then
      local CurUIParam = {
        Victory = false,
        DungeonID = self.CurrentDungeonID
      }
      DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.ShowDungeonSettlementUI, CurUIParam)
    end
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  local GameplayFightModule = _SP.ModuleManager:GetSubModule("GameplayFightModule")
  if GameplayFightModule and self.CurrentDungeonBattleData then
    GameplayFightModule:UnloadBattleAssets(self.CurrentDungeonBattleData.BattleFieldID, self.BattleFieldAssetLoadHandle)
  end
  self.BattleFieldAssetLoadHandle = nil
  self.CurrentMonsterClusterID = 0
  self.CurrentScenarioID = 0
  self.CurrentScenarioLoc = nil
  self.CurrentScenarioRot = nil
  self.MonsterLevel = nil
  self.IsScenarioBattlePath = false
  self.CurrentContinuousFightCount = 1
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:EndDungeonBattle(BattleType, Result)
  _SP.Logger.Log(string.format("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:EndDungeonBattle, DungeonID = %d", self.CurrentDungeonID))
  if 1 == Result then
    local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
    if RepeatableDungeonSystemModule then
      RepeatableDungeonSystemModule:AddWorldDungeonExpireTick(self.CurrentDungeonID)
    end
  end
  self.OnDungeonEnd:Broadcast(self.CurrentDungeonID, Result)
  self.CurrentDungeonID = 0
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if WorldEnemyEncounterModule and self.OnEndDungeonBattle then
    self.OnEndDungeonBattle = WorldEnemyEncounterModule:UnRegisterOnWorldBattleEnded(self.OnEndDungeonBattle)
    self.OnEndDungeonBattle = nil
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnInitialize()
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  self.BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if not self.BattleFieldModule then
    _SP.Logger.LogError("s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnInitialize cant find BattleFieldModule")
  end
end

function s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem:OnUnInitialize()
  self.GlobalTimeModule = nil
  self.BattleFieldModule = nil
  if nil ~= self.OnDungeonFinishRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnDungeonFinishRspHandle)
    self.OnDungeonFinishRspHandle = nil
  end
  if nil ~= self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
  if nil ~= self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.PendingFinishBody = nil
  self.bNetDisconnected = false
  self:CancelDeferredSettlementFlush()
end

return s_CSM_WDG_WorldRepeatableDungeonsGameplaySystem
