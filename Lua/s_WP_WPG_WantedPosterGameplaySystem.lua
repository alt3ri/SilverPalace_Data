local s_WP_WPG_WantedPosterGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local string_format = string.format

function s_WP_WPG_WantedPosterGameplaySystem:OnConstruct()
  self.OnWPDataChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnUpdateWantedStepDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepBattleSuccessDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepBattleFailedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepRoleBattleStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepRoleBattleLeaveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Gameplay = nil
  self.GameMode = -1
  self.EntryID = nil
  self.SubLevelLoadHandles = {}
  if _SP.NetWork:IsNetMode() then
    self.OnRecvWantedGameplayDataHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_INSIDE_DATA.cmd, self, self.OnRecvWantedGameplayData)
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:OnInitializeNetworkData(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self.WaitForSubLevelsLoadedHandle = WaitingList:RegisterWaitingList("WaitForWantedPosterSubLevelsLoaded")
  self.WaitForWantedGameplayDataMsgHandle = WaitingList:RegisterWaitingList("WaitForWantedGameplayData")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_INSIDE_DATA, {}, false)
  self.WaitChildGameplayDataMsgHandle = WaitingList:RegisterWaitingList("WaitForWaitChildGameplayData")
end

function s_WP_WPG_WantedPosterGameplaySystem:OnInitialize()
  self.BattleSystem = self.ParentSubModule:GetSubModuleSystem("WantedPosterBattleSystem")
  self.ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
  if self.ConfirmAndPauseModule then
    local PopupDialogParam = {
      PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.WantedPoster,
      LuaObject = self,
      PauseButtonCallback = self.PauseButtonCallback,
      BattlePauseParamFuncLuaObject = self.BattleSystem,
      BattlePauseParamFunc = self.BattleSystem.GetPauseParam
    }
    self.PauseHandle = self.ConfirmAndPauseModule:SetPauseParam(PopupDialogParam)
  end
  if self.Gameplay then
    self.Gameplay:OnInitialize_Base()
  else
    _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:OnInitialize, self.Gameplay is nil!")
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:OnCoreTick(DeltaTime)
  if self.Gameplay then
    self.Gameplay:OnCoreTick(DeltaTime)
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:OnClear(WaitingList)
  if self.Gameplay then
    self.Gameplay:OnClear_Base(WaitingList)
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:OnUnInitialize()
  self:ClearSubLevelsData()
  self:UnloadSubLevels()
  self.EntryID = nil
  if self.PauseHandle and self.ConfirmAndPauseModule then
    self.ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
    self.PauseHandle = nil
  end
  self.ConfirmAndPauseModule = nil
  if self.Gameplay then
    self.Gameplay:OnUnInitialize_Base()
  end
  if nil ~= self.OnRecvWantedGameplayDataHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnRecvWantedGameplayDataHandle)
    self.OnRecvWantedGameplayDataHandle = nil
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:OnActive(WaitingList)
  if self.Gameplay then
    self.Gameplay:OnActive_Base(WaitingList)
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:StopWaitForWaitChildGameplayData()
  if self.WaitChildGameplayDataMsgHandle ~= nil then
    self.WaitChildGameplayDataMsgHandle:OnWaitingOver()
    self.WaitChildGameplayDataMsgHandle = nil
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:OnRecvWantedGameplayData(msg)
  _SP.NetWork:UnRegisterNetHandler(self.OnRecvWantedGameplayDataHandle)
  self.OnRecvWantedGameplayDataHandle = nil
  if 0 ~= msg.result then
    _SP.Logger.LogError(string_format("s_WP_WPG_WantedPosterGameplaySystem:OnRecvWantedGameplayData: result = %q !", msg.result))
    return
  end
  self.EntryID = msg.wanted_id
  self:LoadSubLevels()
  self.GameMode = self:GetWantedModeByEntryID(self.EntryID)
  if self.GameMode <= 0 then
    _SP.Logger.LogError(string_format("s_WP_WPG_WantedPosterGameplaySystem:OnRecvWantedGameplayData: error WantedMode[%d] config in P_WantedPosterTable!", self.GameMode))
    return
  end
  local ModeLuaPath = self.SubModuleConfig.GameModePath[self.GameMode]
  self.Gameplay = _SP.LuaClass_CustomConstruct(require(ModeLuaPath), "OnConstruct_Base").New(self, msg, self.GameMode)
  local RogueSubLevelSystem = self.ParentSubModule:GetRogueSubLevelSystem()
  RogueSubLevelSystem:BeginGameplay(self.EntryID, self.Gameplay:GetCurrentStepInfo(), self.Gameplay:GetCurrentNPCInfos())
  if self.WaitForWantedGameplayDataMsgHandle then
    self.WaitForWantedGameplayDataMsgHandle:OnWaitingOver()
    self.WaitForWantedGameplayDataMsgHandle = nil
  end
  if self.Gameplay:HasStartedWantedStep() then
    self:StopWaitForWaitChildGameplayData()
  end
  self.OnWPDataChangeDelegate:Broadcast(msg)
  _SP.Logger.Log(string_format("s_WP_WPG_WantedPosterGameplaySystem:OnRecvWantedGameplayData, wanted id:[%d] mode:[%d] play_id:[%s] ", self.EntryID, self.GameMode, tostring(msg.uniq_id)))
end

function s_WP_WPG_WantedPosterGameplaySystem:GetWantedModeByEntryID(InEntryID)
  local WantedPosterEntryRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, InEntryID)
  if nil == WantedPosterEntryRow then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", InEntryID, nil, "s_WP_WPG_WantedPosterGameplaySystem:GetWantedPosterRow: %d not exist in P_WantedPosterEntryTable!", InEntryID)
    return -1
  end
  local WantedPosterID = WantedPosterEntryRow.WantedPosterID
  local WantedPosterRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, WantedPosterID)
  if nil == WantedPosterRow then
    _SP.Logger.LogCfgError("P_WantedPosterTable", WantedPosterID, nil, "s_WP_WPG_WantedPosterGameplaySystem:GetWantedPosterRow: %d not exist in P_WantedPosterTable!", WantedPosterID)
    return -1
  end
  return WantedPosterRow.WantedMode
end

function s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels()
  local EntryConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.EntryID)
  if nil == EntryConfig then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", self.EntryID, nil, "s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels, entry config not found, EntryID: %d", self.EntryID)
    self:FinishWaitingForSubLevels()
    return
  end
  if nil == EntryConfig.SubLevel or nil == next(EntryConfig.SubLevel) then
    _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels, no configured sublevel, EntryID:%d", self.EntryID)
    self:FinishWaitingForSubLevels()
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels, start loading, EntryID:%d, ConfigCount:%d", self.EntryID, #EntryConfig.SubLevel)
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels, WorldRegionModule is nil")
    self:FinishWaitingForSubLevels()
    return
  end
  self.PendingSubLevelLoadHandles = {}
  self.PendingSubLevelLoadCount = 0
  for _, SubLevelID in ipairs(EntryConfig.SubLevel) do
    local LoadHandle, bIsLoaded = WorldRegionModule:LoadSubLevelDynamicByID(SubLevelID)
    if nil ~= LoadHandle then
      if bIsLoaded then
        _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels, already loaded, skip waiting, EntryID:%d, SubLevelID:%d", self.EntryID, SubLevelID)
      else
        if nil == self.PendingSubLevelLoadHandles[LoadHandle] then
          self.PendingSubLevelLoadCount = self.PendingSubLevelLoadCount + 1
        end
        self.PendingSubLevelLoadHandles[LoadHandle] = SubLevelID
        self.SubLevelLoadHandles[LoadHandle] = SubLevelID
        _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels, load requested, EntryID:%d, SubLevelID:%d", self.EntryID, SubLevelID)
      end
    else
      _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels, invalid LoadHandle, EntryID:%d, SubLevelID:%d", self.EntryID, SubLevelID)
    end
  end
  if nil ~= next(self.PendingSubLevelLoadHandles) then
    _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels, waiting for loaded, EntryID:%d, PendingCount:%d", self.EntryID, self.PendingSubLevelLoadCount)
    self.OnSubLevelLoadedHandle = WorldRegionModule:RegisterSubLevelLoadedDelegate(self, self.OnSubLevelLoaded)
  else
    _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WantedPosterGameplaySystem:LoadSubLevels, no sublevel needs waiting, EntryID:%d", self.EntryID)
    self:FinishWaitingForSubLevels()
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:OnSubLevelLoaded(LoadedHandles)
  for _, LoadedHandle in ipairs(LoadedHandles) do
    local SubLevelID = self.PendingSubLevelLoadHandles[LoadedHandle]
    if nil ~= SubLevelID then
      self.PendingSubLevelLoadHandles[LoadedHandle] = nil
      self.PendingSubLevelLoadCount = self.PendingSubLevelLoadCount - 1
      _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WantedPosterGameplaySystem:OnSubLevelLoaded, EntryID:%d, SubLevelID:%d, PendingCount:%d", self.EntryID, SubLevelID, self.PendingSubLevelLoadCount)
    end
  end
  if nil == next(self.PendingSubLevelLoadHandles) then
    self:FinishWaitingForSubLevels()
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:UnloadSubLevels()
  if self.SubLevelLoadHandles == nil or nil == next(self.SubLevelLoadHandles) then
    self.SubLevelLoadHandles = nil
    return
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:UnloadSubLevels, WorldRegionModule is nil, EntryID:%d", self.EntryID or 0)
    self.SubLevelLoadHandles = nil
    return
  end
  for LoadHandle, SubLevelID in pairs(self.SubLevelLoadHandles) do
    _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WantedPosterGameplaySystem:UnloadSubLevels, unload requested, EntryID:%d, SubLevelID:%d", self.EntryID or 0, SubLevelID)
    WorldRegionModule:UnloadSubLevelDynamic(LoadHandle)
  end
  self.SubLevelLoadHandles = nil
end

function s_WP_WPG_WantedPosterGameplaySystem:FinishWaitingForSubLevels()
  self:ClearSubLevelsData()
  if self.WaitForSubLevelsLoadedHandle ~= nil then
    _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WantedPosterGameplaySystem:FinishWaitingForSubLevels, release initialization waiting, EntryID:%d", self.EntryID or 0)
    self.WaitForSubLevelsLoadedHandle:OnWaitingOver()
    self.WaitForSubLevelsLoadedHandle = nil
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:ClearSubLevelsData()
  if self.OnSubLevelLoadedHandle ~= nil then
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if WorldRegionModule then
      WorldRegionModule:UnregisterSubLevelLoadedDelegate(self.OnSubLevelLoadedHandle)
    end
    self.OnSubLevelLoadedHandle = nil
  end
  self.PendingSubLevelLoadHandles = nil
  self.PendingSubLevelLoadCount = nil
end

function s_WP_WPG_WantedPosterGameplaySystem:GetGameplay()
  return self.Gameplay
end

function s_WP_WPG_WantedPosterGameplaySystem:GetInteractiveProcessor()
  return self.Gameplay.InteractiveProcessor
end

function s_WP_WPG_WantedPosterGameplaySystem:GetWantedMode()
  return self.GameMode
end

function s_WP_WPG_WantedPosterGameplaySystem:Rechallenge()
  if self.Gameplay then
    self.Gameplay:Rechallenge()
  else
    _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:Rechallenge, self.Gameplay is nil!")
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:ForceRechallenge()
  if self.Gameplay then
    self.Gameplay:ForceRechallenge()
  else
    _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:ForceRechallenge, self.Gameplay is nil!")
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:TryEndPlay(bRequestSettlement)
  if self.Gameplay then
    self.Gameplay:TryEndPlay(bRequestSettlement)
  else
    _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:TryEndPlay, self.Gameplay is nil!")
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:TryRequestSettlementWithConfirm()
  if self.Gameplay then
    self.Gameplay:TryRequestSettlementWithConfirm()
  else
    _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:TryRequestSettlementWithConfirm, self.Gameplay is nil!")
  end
end

function s_WP_WPG_WantedPosterGameplaySystem:GetWantedStepInfo()
  if self.Gameplay then
    return self.Gameplay:GetWantedStepInfo()
  end
  _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:GetWantedStepInfo, self.Gameplay is nil!")
  return {}
end

function s_WP_WPG_WantedPosterGameplaySystem:GetStepType()
  if self.Gameplay then
    return self.Gameplay:GetStepType()
  end
  _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:GetStepType, self.Gameplay is nil!")
  return self.SubModuleConfig.EWPStepType.Common
end

function s_WP_WPG_WantedPosterGameplaySystem:GetBattleFiledInfo()
  if self.Gameplay then
    return self.Gameplay:GetBattleFiledInfo()
  end
  _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:GetBattleFiledInfo, self.Gameplay is nil!")
  return -1
end

function s_WP_WPG_WantedPosterGameplaySystem:GetWantedUID()
  if self.Gameplay then
    return self.Gameplay:GetWantedUID()
  end
  _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:GetWantedUID, self.Gameplay is nil!")
  return -1
end

function s_WP_WPG_WantedPosterGameplaySystem:GetWantedPlayID()
  if self.Gameplay ~= nil and nil ~= self.Gameplay.BaseInfo then
    return self.Gameplay.BaseInfo.uniq_id or 0
  end
  return 0
end

function s_WP_WPG_WantedPosterGameplaySystem:GetWantedTypeID()
  if self.Gameplay then
    return self.Gameplay:GetWantedTypeID()
  end
  _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:GetWantedTypeID, self.Gameplay is nil!")
  return -1
end

function s_WP_WPG_WantedPosterGameplaySystem:GetWPMainControlOrNot()
  if self.Gameplay then
    return self.Gameplay:GetWPMainControlOrNot()
  end
  _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:GetWantedTypeID, self.Gameplay is nil!")
  return false
end

function s_WP_WPG_WantedPosterGameplaySystem:HasSettlementFinished()
  if self.Gameplay then
    return self.Gameplay:HasSettlementFinished()
  end
  _SP.Logger.LogError("s_WP_WPG_WantedPosterGameplaySystem:HasSettlementFinished, self.Gameplay is nil!")
  return false
end

function s_WP_WPG_WantedPosterGameplaySystem:PauseButtonCallback(PauseButtonEnum)
  if PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Save then
    self.ParentSubModule:QuitGameplayHalfway()
  end
end

return s_WP_WPG_WantedPosterGameplaySystem
