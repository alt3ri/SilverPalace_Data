local RepeatableDungeonUtil = {}

function RepeatableDungeonUtil:OnConstruct(DungeonCommonSystem)
  self.DungeonCommonSystem = DungeonCommonSystem
  self.DungeonGroupTabIDCache = nil
  self.PendingEnterDungeonCheckContext = nil
  self.EnterDungeonCheckList = {
    {
      Name = "Stamina",
      Check = function(Util, DungeonData, ContinuousTimes)
        return Util:CheckStamina(DungeonData.DungeonTypeInstID, ContinuousTimes)
      end,
      TipsID = 1010610024,
      TrackResult = "2"
    },
    {
      Name = "ChallengeCount",
      Check = function(Util, DungeonData, ContinuousTimes)
        return Util:CheckChallengeCount(DungeonData.DungeonTypeInstID, ContinuousTimes)
      end,
      TipsID = 1010600018,
      TrackResult = "3"
    }
  }
end

function RepeatableDungeonUtil:OnUnInitialize()
  self.PendingEnterDungeonCheckContext = nil
  self.DungeonCommonSystem = nil
end

function RepeatableDungeonUtil:GetDungeonTabIDByGroupID(DungeonGroupID)
  if not self.DungeonGroupTabIDCache then
    local TabTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable)
    if not TabTable then
      return nil
    end
    self.DungeonGroupTabIDCache = {}
    for TabID, Config in pairs(TabTable) do
      for _, GroupID in pairs(Config.ListID or {}) do
        self.DungeonGroupTabIDCache[GroupID] = TabID
      end
    end
  end
  return self.DungeonGroupTabIDCache[DungeonGroupID]
end

function RepeatableDungeonUtil:GetDungeonTypeInstDataByGroupID(DungeonGroupID)
  local TabID = self:GetDungeonTabIDByGroupID(DungeonGroupID)
  if not TabID then
    return nil
  end
  local TabData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsTabTable, TabID)
  if not TabData then
    _SP.Logger.LogCfgError("C_RepeatableDungeonsTabTable", TabID, "ID", "[RepeatableDungeonSystem] RepeatableDungeonUtil:GetDungeonTypeInstDataByGroupID TabID:%q not found in C_RepeatableDungeonsTabTable", TabID)
    return nil
  end
  return self.DungeonCommonSystem:GetDungeonTypeInstData(TabData.DungeonTypeInst)
end

function RepeatableDungeonUtil:GetMaxContinuousTimes(DungeonID)
  local DungeonData = self.DungeonCommonSystem:GetDungeonData(DungeonID)
  if not DungeonData then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] RepeatableDungeonUtil:GetMaxContinuousTimes DungeonID %s not found", tostring(DungeonID))
    return 1
  end
  local TypeData = self.DungeonCommonSystem:GetDungeonTypeInstData(DungeonData.DungeonTypeInstID)
  if not TypeData then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] RepeatableDungeonUtil:GetMaxContinuousTimes DungeonTypeInstID %s not found", tostring(DungeonData.DungeonTypeInstID))
    return 1
  end
  if TypeData.Type == _SP.DataManager.DataEnumTypeConfig.DungeonType.Week then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] RepeatableDungeonUtil:GetMaxContinuousTimes DungeonID %s Type is Week, disable ContinuousTimes", tostring(DungeonID))
    return 1
  end
  local MaxTimes
  if TypeData.LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Week then
    MaxTimes = TypeData.CountWeek
  elseif TypeData.LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Day then
    MaxTimes = TypeData.CountDay
  else
    local DungeonTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonData.DungeonTypeInstID)
    if DungeonTypeConfig then
      MaxTimes = DungeonTypeConfig.MaxContinuousTimes
    end
  end
  return MaxTimes or 1
end

function RepeatableDungeonUtil:CheckStamina(DungeonTypeID, ContinuousTimes)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  local DungeonTypeInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonTypeID)
  if not DungeonTypeInfo then
    _SP.Logger.LogCfgError("P_DungeonsTypeTable", DungeonTypeID, nil, "[RepeatableDungeonSystem] RepeatableDungeonUtil:CheckStamina DungeonTypeID:%q not found in P_DungeonsTypeTable", DungeonTypeID)
    return false
  end
  local CurrentStamina = _SP.NetWork:GetStaminaCur()
  local Cost = (DungeonTypeInfo.VitalityCost or 0) * (ContinuousTimes or 1)
  if CurrentStamina >= Cost then
    return true
  end
  _SP.Logger.Log("[RepeatableDungeonSystem] RepeatableDungeonUtil:CheckStamina, Stamina not enough!")
  return false
end

function RepeatableDungeonUtil:IsDungeonHasScenario(DungeonID)
  local FunctionalNPCModule = self.DungeonCommonSystem:GetOtherSubModule("FunctionalNPCModule")
  if not FunctionalNPCModule then
    _SP.Logger.LogError("[RepeatableDungeonSystem] RepeatableDungeonUtil:IsDungeonHasScenario cant find FunctionalNPCModule")
    return false
  end
  local CurrentScenarioID, ScenarioLoc, ScenarioRot = FunctionalNPCModule:GetScenarioIDByDungeonID(DungeonID)
  if CurrentScenarioID and CurrentScenarioID > 0 then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] RepeatableDungeonUtil:IsDungeonHasScenario CurrentScenarioID = %d", CurrentScenarioID)
    return true
  end
  return false
end

function RepeatableDungeonUtil:CheckChallengeCount(DungeonTypeID, ContinuousTimes)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  local DungeonTypeInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonTypeID)
  if not DungeonTypeInfo then
    _SP.Logger.LogCfgError("P_DungeonsTypeTable", DungeonTypeID, nil, "[RepeatableDungeonSystem] RepeatableDungeonUtil:CheckChallengeCount DungeonTypeID:%q not found in P_DungeonsTypeTable", DungeonTypeID)
    return false
  end
  local DungeonTypeData = self.DungeonCommonSystem:GetDungeonTypeInstData(DungeonTypeID)
  if DungeonTypeInfo and DungeonTypeData then
    if DungeonTypeInfo.LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.None then
      return true
    elseif DungeonTypeInfo.LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Day then
      return (DungeonTypeData.CountDay or 0) >= (ContinuousTimes or 1)
    elseif DungeonTypeInfo.LimitType == _SP.DataManager.DataEnumTypeConfig.DungeonLimitType.Week then
      return (DungeonTypeData.CountWeek or 0) >= (ContinuousTimes or 1)
    end
  end
  return false
end

function RepeatableDungeonUtil:EnterDungeonByMethod(DungeonID)
  local DungeonData = self.DungeonCommonSystem:GetDungeonData(DungeonID)
  if not DungeonData then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] RepeatableDungeonUtil:EnterDungeonByMethod DungeonData is nil, DungeonID=%q", DungeonID)
    return false
  end
  local DungeonTypeData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, DungeonData.DungeonTypeInstID)
  if not DungeonTypeData then
    _SP.Logger.LogCfgError("P_DungeonsTypeTable", DungeonData.DungeonTypeInstID, nil, "[RepeatableDungeonSystem] RepeatableDungeonUtil:EnterDungeonByMethod DungeonTypeData is nil, DungeonTypeInstID=%q", DungeonData.DungeonTypeInstID)
    return false
  end
  if DungeonTypeData.DungeonTeamType == _SP.DataManager.DataEnumTypeConfig.DungeonTeamType.Current then
    self.DungeonCommonSystem:ReqEnterDungeon(DungeonID)
  else
    self.DungeonCommonSystem.ParentSubModule:OpenDungeonTeamUI(DungeonID)
  end
  return true
end

function RepeatableDungeonUtil:CheckEnterDungeonCondition(DungeonID, bAutoEnter, bTrackResult, DropID, LuaObject, ConfirmCallback, ContinuousTimes)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] RepeatableDungeonUtil:CheckEnterDungeonCondition, DungeonID=%q", DungeonID)
  if self.PendingEnterDungeonCheckContext then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] RepeatableDungeonUtil:CheckEnterDungeonCondition already waiting, DungeonID=%q", self.PendingEnterDungeonCheckContext.DungeonID)
    return
  end
  local DungeonData = self.DungeonCommonSystem:GetDungeonData(DungeonID)
  if not DungeonData then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] RepeatableDungeonUtil:CheckEnterDungeonCondition DungeonID %q not found", DungeonID)
    return
  end
  ContinuousTimes = ContinuousTimes or DungeonData.ContinuousTimes or 1
  DungeonData.ContinuousTimes = ContinuousTimes
  if DropID then
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] RepeatableDungeonUtil:CheckEnterDungeonCondition DropID ~= nil, Syncing DropID for DungeonID=%q DropID=%q", DungeonID, DropID)
    self.DungeonCommonSystem:SyncDungeonDrop(DungeonID, DropID, ContinuousTimes)
  end
  local Context = {
    DungeonID = DungeonID,
    bAutoEnter = true == bAutoEnter,
    bTrackResult = true == bTrackResult,
    ConfirmCallbackLuaObject = LuaObject,
    ConfirmCallback = ConfirmCallback,
    ContinuousTimes = ContinuousTimes,
    CheckIndex = 1,
    FailedCheckConfigList = {},
    FailedTrackResultList = {}
  }
  self.PendingEnterDungeonCheckContext = Context
  self:_RunEnterDungeonCheck(Context)
end

function RepeatableDungeonUtil:_RunEnterDungeonCheck(Context)
  local DungeonData = self.DungeonCommonSystem:GetDungeonData(Context.DungeonID)
  if not DungeonData then
    return
  end
  if 1 == Context.CheckIndex then
    for _, CheckConfig in ipairs(self.EnterDungeonCheckList) do
      if not CheckConfig.Check(self, DungeonData, Context.ContinuousTimes) then
        table.insert(Context.FailedCheckConfigList, CheckConfig)
        table.insert(Context.FailedTrackResultList, CheckConfig.TrackResult)
      end
    end
    if Context.bTrackResult then
      local TrackResult = #Context.FailedTrackResultList > 0 and table.concat(Context.FailedTrackResultList, ",") or "1"
      self:_TrackEnterDungeonCheckResult(Context.DungeonID, TrackResult)
    end
  end
  local FailedCheckConfig = Context.FailedCheckConfigList[Context.CheckIndex]
  if FailedCheckConfig then
    self:_OpenEnterDungeonCheckPopup(FailedCheckConfig)
    return
  end
  self.PendingEnterDungeonCheckContext = nil
  if Context.bAutoEnter then
    self:EnterDungeonByMethod(Context.DungeonID)
  end
  if Context.ConfirmCallback and Context.ConfirmCallbackLuaObject then
    Context.ConfirmCallback(Context.ConfirmCallbackLuaObject, Context.DungeonID)
  end
end

function RepeatableDungeonUtil:_OpenEnterDungeonCheckPopup(CheckConfig)
  local Popup = self.DungeonCommonSystem:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] RepeatableDungeonUtil:_OpenEnterDungeonCheckPopup PopupModule is nil")
    return
  end
  local Args = {
    title = _SP.MultiLanguageManager:GetLanguageTransData(1010600008),
    content = _SP.MultiLanguageManager:GetLanguageTransData(CheckConfig.TipsID),
    confirmCallBack = self._OnEnterDungeonCheckConfirmed,
    cancelCallBack = self._OnEnterDungeonCheckCancelled,
    luaObject = self
  }
  Popup:OnOpenDialog(Args)
end

function RepeatableDungeonUtil:_OnEnterDungeonCheckCancelled()
  self.PendingEnterDungeonCheckContext = nil
end

function RepeatableDungeonUtil:_OnEnterDungeonCheckConfirmed()
  local Context = self.PendingEnterDungeonCheckContext
  if not Context then
    return
  end
  Context.CheckIndex = Context.CheckIndex + 1
  self:_RunEnterDungeonCheck(Context)
end

function RepeatableDungeonUtil:_TrackEnterDungeonCheckResult(DungeonID, Result)
  local EventData = _SP.TrackSystem:GetEventDataFromPool()
  EventData.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideDungeon")
  EventData.stage_id = DungeonID
  EventData.result = Result
  local DungeonData = self.DungeonCommonSystem:GetDungeonData(DungeonID)
  if DungeonData then
    EventData.primary_category = tostring(DungeonData.DungeonTypeInstID)
    EventData.secondary_category = tostring(DungeonData.DungeonType)
  else
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] RepeatableDungeonUtil:_TrackEnterDungeonCheckResult DungeonID %q not found", DungeonID)
  end
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Dungeons, _SP.TrackSystem.Config.SubCategoryType.Enter_Trial_Click, EventData)
end

function RepeatableDungeonUtil:OpenChallengeCountMaxPopup(Args)
  local PopupModule = self.DungeonCommonSystem:GetOtherSubModule("Popup")
  if not PopupModule then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] s_CSM_DUID_DungeonUIDispatcher:ShowLimitReachPopup PopupModule is nil")
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010600080)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(1010600052)
  args.content = string.format(tips)
  args.confirmCallBack = self._Rechanllenge
  args.cancelCallBack = self.OnClickAbandon
  args.isNotShowClose = true
  args.isDisableQuickKeyClose = true
  args.luaObject = self
  args.ConfirmDescId = 1010610016
  args.CancelDescId = 1010610017
  local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
  PopupSystem:OnOpenDialog(args)
  self.CountMaxPopupArgs = Args
end

function RepeatableDungeonUtil:_Rechanllenge(Params)
  if not self.CountMaxPopupArgs then
    _SP.Logger.LogWarn("[RepeatableDungeonSystem] RepeatableDungeonUtil:_Rechanllenge CountMaxPopup is nil")
    return
  end
  _SP.Logger.Log("[RepeatableDungeonSystem] RepeatableDungeonUtil:_Rechanllenge DungeonID=%q", self.CountMaxPopupArgs.DungeonID)
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon then
    local DungeonModule = _SP.ModuleManager:GetSubModule("DungeonModule")
    if nil ~= DungeonModule then
      DungeonModule:ReChallenge()
    end
  else
    self.DungeonCommonSystem:ReqEnterDungeon(self.CountMaxPopupArgs.DungeonID)
  end
end

function RepeatableDungeonUtil:OpenPopup(Args)
  self.PauseUISwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("DungeonsRewardConfirmUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenDungeonsConfirmUI", {
    DungeonID = Args.DungeonID
  })
end

function RepeatableDungeonUtil:OnClickClose(Params)
  self.DungeonCommonSystem.ShowDungeonRewardConfirmUIDelegate:ExecuteIfBind(self.DungeonCommonSystem.SubModuleConfig.SelectOption.Close)
end

function RepeatableDungeonUtil:OnClickAbandon(Params)
  self.DungeonCommonSystem.ShowDungeonRewardConfirmUIDelegate:ExecuteIfBind(self.DungeonCommonSystem.SubModuleConfig.SelectOption.Abandon)
end

function RepeatableDungeonUtil:OnClickSingle(Params)
  self.DungeonCommonSystem.ShowDungeonRewardConfirmUIDelegate:ExecuteIfBind(self.DungeonCommonSystem.SubModuleConfig.SelectOption.Single)
end

function RepeatableDungeonUtil:OnClickDouble(Params)
  self.DungeonCommonSystem.ShowDungeonRewardConfirmUIDelegate:ExecuteIfBind(self.DungeonCommonSystem.SubModuleConfig.SelectOption.Multi, Params)
end

return RepeatableDungeonUtil
