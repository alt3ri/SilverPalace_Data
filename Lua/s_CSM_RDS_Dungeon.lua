local s_CSM_RDS_Dungeon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RDS_Dungeon:OnConstruct()
  self.DungeonCommonSystem = self:GetSubModuleOtherSystem("Common")
end

function s_CSM_RDS_Dungeon:OnInitialize()
  self.bReadyToTravelMap = nil
end

function s_CSM_RDS_Dungeon:OnUnInitialize()
  local DungeonModule = self:GetOtherSubModule("DungeonModule")
  if DungeonModule then
    if self.OnDungeonBattleStartHandle then
      DungeonModule:UnRegisterDungeonBattleStart(self.OnDungeonBattleStartHandle)
    end
    if self.OnDungeonBattleEndHandle then
      DungeonModule:UnRegisterDungeonBattleEnd(self.OnDungeonBattleEndHandle)
    end
    if self.OnAbyssBattleStartHandle then
      DungeonModule:UnRegisterAbyssBattleStart(self.OnAbyssBattleStartHandle)
    end
    if self.OnAbyssBattleEndHandle then
      DungeonModule:UnRegisterAbyssBattleEnd(self.OnAbyssBattleEndHandle)
    end
    if self.OnDungeonFinishHandle then
      DungeonModule:UnRegisterDungeonFinish(self.OnDungeonFinishHandle)
    end
  end
  self.bReadyToTravelMap = nil
end

function s_CSM_RDS_Dungeon:OnActive()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.BigWorld then
    local TeamShowID = _SP.SystemFunctionController:GetSystemParam("RepeatableDungeonsAutoOpen_TeamShow")
    local DungeonFinishID = _SP.SystemFunctionController:GetSystemParam("RepeatableDungeonsAutoOpen_DungeonFinish")
    _SP.SystemFunctionController:SetSystemParam("RepeatableDungeonsAutoOpen_TeamShow", nil)
    _SP.SystemFunctionController:SetSystemParam("RepeatableDungeonsAutoOpen_DungeonFinish", nil)
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:OnActive TeamShowID=%q, DungeonFinishID=%q", TeamShowID, DungeonFinishID)
    if self:TryRestoreActivityCharacterTrial(DungeonFinishID) then
      return
    end
    local DungeonData = self.DungeonCommonSystem:GetDungeonData(tonumber(DungeonFinishID))
    if not DungeonData then
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:OnActive DungeonID %s not found", tostring(DungeonFinishID))
      return
    end
    if nil ~= TeamShowID and TeamShowID == DungeonFinishID then
      local DungeonGroupData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, DungeonData.DungeonGroup)
      if not DungeonGroupData or DungeonGroupData.bHidden == true then
        return
      end
      _SP.SystemFunctionController:SwitchMutexGroup("DungeonsLvSelectUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", {
        DungeonData.DungeonGroup,
        DungeonData.ID
      }, false)
      _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:OnActive open DungeonLvSelectUI by DungeonID=%q", DungeonFinishID)
    elseif DungeonData.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.CharacterTutorial then
      if DungeonData.DungeonTypeInstID == self.SubModuleConfig.CharacterTutorialDungeonTypeInst then
        _SP.SystemFunctionController:ExecuteSystemJump(10110, _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
      elseif DungeonData.DungeonTypeInstID == self.SubModuleConfig.BattleTutorialDungeonTypeInst then
        _SP.SystemFunctionController:ExecuteSystemJump(10111, _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
      end
    end
  end
end

function s_CSM_RDS_Dungeon:TryRestoreActivityCharacterTrial(DungeonFinishID)
  local Context = _SP.SystemFunctionController:GetSystemParam("ActivityCharacterTrialAutoOpen")
  if nil == Context then
    return false
  end
  _SP.SystemFunctionController:SetSystemParam("ActivityCharacterTrialAutoOpen", nil)
  if type(Context) ~= "table" then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:TryRestoreActivityCharacterTrial invalid context type:%s", type(Context))
    return false
  end
  local ActivityID = tonumber(Context.ActivityID) or 0
  local TaskID = tonumber(Context.TaskID) or 0
  local DungeonID = tonumber(Context.DungeonID) or 0
  local FinishDungeonID = tonumber(DungeonFinishID) or 0
  if ActivityID <= 0 or DungeonID <= 0 or DungeonID ~= FinishDungeonID then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:TryRestoreActivityCharacterTrial dungeon mismatch, ContextDungeonID=%q, DungeonFinishID=%q", tostring(Context.DungeonID), tostring(DungeonFinishID))
    return false
  end
  if not self.DungeonCommonSystem:GetDungeonData(DungeonID) then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:TryRestoreActivityCharacterTrial dungeon data not found, DungeonID=%q", tostring(DungeonID))
    return false
  end
  local SwitchHandle = _SP.SystemFunctionController:SwitchMutexGroup("ActivityMainEntry", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "ActivityMainEntry", {ActivityID = ActivityID, TaskID = TaskID}, false)
  if nil == SwitchHandle then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:TryRestoreActivityCharacterTrial switch rejected, ActivityID=%q, TaskID=%q", tostring(ActivityID), tostring(TaskID))
    return false
  end
  _SP.SystemFunctionController:SetSystemParam("RepeatableDungeonsAutoOpen_DungeonFinish", nil)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:TryRestoreActivityCharacterTrial restore ActivityMainEntry by ActivityID=%q, TaskID=%q, DungeonID=%q", tostring(ActivityID), tostring(TaskID), tostring(DungeonID))
  return true
end

function s_CSM_RDS_Dungeon:OnReceiveEvent(EventName, Param)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:OnReceiveEvent, EventName = %q", EventName)
  if "OnSystemSet" == EventName then
    local DungeonModule = self:GetOtherSubModule("DungeonModule")
    if not DungeonModule then
      return
    end
    if not self.OnDungeonBattleStartHandle then
      self.OnDungeonBattleStartHandle = DungeonModule:RegisterDungeonBattleStart(self, self.HandleBattleStart)
    end
    if not self.OnDungeonBattleEndHandle then
      self.OnDungeonBattleEndHandle = DungeonModule:RegisterDungeonBattleEnd(self, self.HandleBattleEnd)
    end
    if not self.OnAbyssBattleStartHandle then
      self.OnAbyssBattleStartHandle = DungeonModule:RegisterAbyssBattleStart(self, self.HandleBattleStart)
    end
    if not self.OnAbyssBattleEndHandle then
      self.OnAbyssBattleEndHandle = DungeonModule:RegisterAbyssBattleEnd(self, self.HandleBattleEnd)
    end
    if not self.OnDungeonFinishHandle then
      self.OnDungeonFinishHandle = DungeonModule:RegisterDungeonFinish(self, self.HandleDungeonFinish)
    end
    if Param.DungeonID then
      self.DungeonCommonSystem:SetCurrentDungeonID(Param.DungeonID)
      _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_Dungeon", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", {
        Param.DungeonID
      })
    end
  elseif "EnterDungeon" == EventName then
    self:EnterDungeon(Param.DungeonID)
    self.DungeonCommonSystem:SetCurrentDungeonID(Param.DungeonID)
  elseif "CanEnter" == EventName then
    local bInTravelMap = self.bReadyToTravelMap == true
    return not bInTravelMap
  end
end

function s_CSM_RDS_Dungeon:HandleBattleStart(BattleID)
  self.DungeonCommonSystem:BroadcastDungeonBattleStart(BattleID)
end

function s_CSM_RDS_Dungeon:HandleBattleEnd()
  self.DungeonCommonSystem:BroadcastDungeonBattleEnd()
end

function s_CSM_RDS_Dungeon:HandleDungeonFinish(bSuccess)
  self.DungeonCommonSystem:BroadcastDungeonFinish(bSuccess)
end

function s_CSM_RDS_Dungeon:EnterDungeon(DungeonID)
  local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
  if not DungeonData then
    _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", DungeonID, nil, "[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:OnDungeonEnter, dungeonID=%d invalid", DungeonID)
    return
  end
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if WorldRegionModule then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:OnDungeonEnter switch map by %q", DungeonID)
    self.bReadyToTravelMap = WorldRegionModule:TravelToMap(DungeonData.MapID)
  end
end

function s_CSM_RDS_Dungeon:OpenDungeonTeamUI(DungeonID)
  _SP.Logger.Log("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:OpenDungeonTeamUI")
  local SystemFunctionControllerModule = self:GetOtherSubModule("SystemFunctionController")
  if not SystemFunctionControllerModule then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_RDS_Dungeon:OpenDungeonTeamUI SystemFunctionControllerModule not found")
    return
  end
  local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, DungeonID)
  if DungeonData then
    local DungeonsClientData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, DungeonID)
    if DungeonsClientData then
      local SwitchParamTable = {
        TmpTeamType = _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_DUNGEON,
        TmpTeamID = DungeonData.DungeonTypeID,
        TmpTeamData = {
          DungeonID = DungeonID,
          RecommendLevel = DungeonsClientData.RecommendLevel
        }
      }
      _SP.SystemFunctionController:SwitchMutexGroup("MainMenu_TeamShow_Dungeon", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TmpTeamShow", SwitchParamTable, false)
      _SP.SystemFunctionController:SetSystemParam("RepeatableDungeonsAutoOpen_TeamShow", DungeonID)
    end
  end
end

return s_CSM_RDS_Dungeon
