local s_CSM_A_AffinityInteraction = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_A_AffinityInteraction:OnConstruct()
  self.OnAnimationStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAnimationStop = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEnterRomanticDate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnExitRomanticDate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEnterAppointment = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnExitAppointment = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AffinitySystem = nil
  self.AppointmentDateTaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  self._DateTaskIDToCharacterID = {}
  self._UnlockTaskIDToCharacterIDs = {}
  self._AppointmentUnlockCache = {}
  self.AppointmentLockReason = {
    None = "None",
    Level = "Level",
    UnlockTask = "UnlockTask",
    Config = "Config"
  }
  self._ScenarioIDToAnimationID = {}
  self._AppointmentReadSet = {}
  self.BindIDRomanticDateFlowStateChanged = nil
  self.BindIDRomanticDateInteractionChanged = nil
  self.BindIDFollowAssistantOnScenarioStart = nil
  self.BindIDFollowAssistantOnScenarioPlayOver = nil
  self.BindIDTaskStart = nil
  self.BindIDTaskFinished = nil
  self.BindIDTaskReset = nil
  self._RomanticDateCurrentCharacterID = 0
  self._RomanticDateFollowStartTime = 0
  self._LastTogetherInteractionType = nil
end

function s_CSM_A_AffinityInteraction:OnInitialize()
  self.AffinitySystem = self.ParentSubModule:GetAffinitySystem()
  if not self.AffinitySystem then
    _SP.Logger.LogError("[AffinityInteraction] s_CSM_A_AffinityInteraction:OnInitialize AffinitySystem is nil")
  end
  self:_BuildDateTaskReverseLookup()
  local C_AffinityAnimation = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityAnimation)
  if not C_AffinityAnimation then
    _SP.Logger.LogCfgError("C_AffinityAnimation", nil, nil, "[AffinityInteraction] OnInitialize C_AffinityAnimation is nil, _ScenarioIDToAnimationID will be empty")
  else
    for AnimationID, ConfigRow in pairs(C_AffinityAnimation) do
      local ScenarioID = ConfigRow.ScenarioID or 0
      if ScenarioID > 0 then
        if self._ScenarioIDToAnimationID[ScenarioID] then
          _SP.Logger.LogWarn("[AffinityInteraction] OnInitialize ScenarioID conflict ScenarioID:%d AnimationID_prev:%d AnimationID_new:%d", ScenarioID, self._ScenarioIDToAnimationID[ScenarioID], AnimationID)
        end
        self._ScenarioIDToAnimationID[ScenarioID] = AnimationID
      end
    end
  end
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if RomanticDateModule then
    self.BindIDRomanticDateFlowStateChanged = RomanticDateModule:RegisterRomanticDateFlowStateChanged(self, self._OnRomanticDateFlowStateChanged)
    self.BindIDRomanticDateInteractionChanged = RomanticDateModule:RegisterRomanticDateInteractionChanged(self, self._OnRomanticDateInteractionChanged)
  else
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:OnInitialize RomanticDate module is nil")
  end
  local FollowAssistantModule = self:GetOtherSubModule("FollowAssistantModule")
  if FollowAssistantModule then
    if type(FollowAssistantModule.RegisterOnScenarioStart) == "function" then
      self.BindIDFollowAssistantOnScenarioStart = FollowAssistantModule:RegisterOnScenarioStart(self, self._OnFollowAssistantScenarioStart)
    else
      _SP.Logger.LogWarn("[AffinityInteraction] OnInitialize FollowAssistant RegisterOnScenarioStart not found")
    end
    if "function" == type(FollowAssistantModule.RegisterOnScenarioPlayOver) then
      self.BindIDFollowAssistantOnScenarioPlayOver = FollowAssistantModule:RegisterOnScenarioPlayOver(self, self._OnFollowAssistantScenarioPlayOver)
    else
      _SP.Logger.LogWarn("[AffinityInteraction] OnInitialize FollowAssistant RegisterOnScenarioPlayOver not found")
    end
  else
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:OnInitialize FollowAssistantModule is nil")
  end
  local GameTaskSystem = self:GetOtherSubModule("GameTaskSystem")
  if GameTaskSystem then
    self.BindIDTaskStart = GameTaskSystem:RegisterTaskStartDelegate(self, self._OnTaskStart)
    self.BindIDTaskFinished = GameTaskSystem:RegisterTaskFinishedDelegate(self, self._OnTaskFinished)
    self.BindIDTaskReset = GameTaskSystem:RegisterTaskResetDelegate(self, self._OnTaskReset)
    _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:OnInitialize BindIDTaskStart:%s, BindIDTaskFinished:%s, BindIDTaskReset:%s", tostring(self.BindIDTaskStart), tostring(self.BindIDTaskFinished), tostring(self.BindIDTaskReset))
  else
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:OnInitialize GameTaskSystem is nil; OnEnter/OnExitAppointment \228\184\141\228\188\154\232\167\166\229\143\145")
  end
end

function s_CSM_A_AffinityInteraction:OnUnInitialize()
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if RomanticDateModule then
    if self.BindIDRomanticDateFlowStateChanged then
      RomanticDateModule:UnRegisterRomanticDateFlowStateChanged(self.BindIDRomanticDateFlowStateChanged)
    end
    if self.BindIDRomanticDateInteractionChanged then
      RomanticDateModule:UnRegisterRomanticDateInteractionChanged(self.BindIDRomanticDateInteractionChanged)
    end
  end
  self.BindIDRomanticDateFlowStateChanged = nil
  self.BindIDRomanticDateInteractionChanged = nil
  local FollowAssistantModule = self:GetOtherSubModule("FollowAssistantModule")
  if FollowAssistantModule then
    if self.BindIDFollowAssistantOnScenarioStart then
      if type(FollowAssistantModule.UnRegisterOnScenarioStart) == "function" then
        FollowAssistantModule:UnRegisterOnScenarioStart(self.BindIDFollowAssistantOnScenarioStart)
      else
        _SP.Logger.LogError("[AffinityInteraction] OnUnInitialize UnRegisterOnScenarioStart not found, BindID leaked:%s", tostring(self.BindIDFollowAssistantOnScenarioStart))
      end
    end
    if self.BindIDFollowAssistantOnScenarioPlayOver then
      if "function" == type(FollowAssistantModule.UnRegisterOnScenarioPlayOver) then
        FollowAssistantModule:UnRegisterOnScenarioPlayOver(self.BindIDFollowAssistantOnScenarioPlayOver)
      else
        _SP.Logger.LogError("[AffinityInteraction] OnUnInitialize UnRegisterOnScenarioPlayOver not found, BindID leaked:%s", tostring(self.BindIDFollowAssistantOnScenarioPlayOver))
      end
    end
  end
  self.BindIDFollowAssistantOnScenarioStart = nil
  self.BindIDFollowAssistantOnScenarioPlayOver = nil
  local GameTaskSystem = self:GetOtherSubModule("GameTaskSystem")
  if GameTaskSystem then
    if self.BindIDTaskStart then
      GameTaskSystem:UnRegisterTaskStartDelegate(self.BindIDTaskStart)
    end
    if self.BindIDTaskFinished then
      GameTaskSystem:UnRegisterTaskFinishedDelegate(self.BindIDTaskFinished)
    end
    if self.BindIDTaskReset then
      GameTaskSystem:UnregisterTaskResetDelegate(self.BindIDTaskReset)
    end
  end
  self.BindIDTaskStart = nil
  self.BindIDTaskFinished = nil
  self.BindIDTaskReset = nil
  if self.OnAnimationStart then
    self.OnAnimationStart:RemoveAll()
  end
  if self.OnAnimationStop then
    self.OnAnimationStop:RemoveAll()
  end
  if self.OnEnterRomanticDate then
    self.OnEnterRomanticDate:RemoveAll()
  end
  if self.OnExitRomanticDate then
    self.OnExitRomanticDate:RemoveAll()
  end
  if self.OnEnterAppointment then
    self.OnEnterAppointment:RemoveAll()
  end
  if self.OnExitAppointment then
    self.OnExitAppointment:RemoveAll()
  end
  self._DateTaskIDToCharacterID = {}
  self._UnlockTaskIDToCharacterIDs = {}
  self._AppointmentUnlockCache = {}
  self._AppointmentReadSet = {}
  self._ScenarioIDToAnimationID = {}
  self._RomanticDateCurrentCharacterID = 0
  self._RomanticDateFollowStartTime = 0
  self.AffinitySystem = nil
end

function s_CSM_A_AffinityInteraction:RegisterOnAnimationStart(LuaObject, Callback, ...)
  return self.OnAnimationStart:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AffinityInteraction:UnRegisterOnAnimationStart(BindID)
  self.OnAnimationStart:UnRegister(BindID)
end

function s_CSM_A_AffinityInteraction:RegisterOnAnimationStop(LuaObject, Callback, ...)
  return self.OnAnimationStop:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AffinityInteraction:UnRegisterOnAnimationStop(BindID)
  self.OnAnimationStop:UnRegister(BindID)
end

function s_CSM_A_AffinityInteraction:RegisterOnEnterRomanticDate(LuaObject, Callback, ...)
  return self.OnEnterRomanticDate:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AffinityInteraction:UnRegisterOnEnterRomanticDate(BindID)
  self.OnEnterRomanticDate:UnRegister(BindID)
end

function s_CSM_A_AffinityInteraction:RegisterOnExitRomanticDate(LuaObject, Callback, ...)
  return self.OnExitRomanticDate:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AffinityInteraction:UnRegisterOnExitRomanticDate(BindID)
  self.OnExitRomanticDate:UnRegister(BindID)
end

function s_CSM_A_AffinityInteraction:RegisterOnEnterAppointment(LuaObject, Callback, ...)
  return self.OnEnterAppointment:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AffinityInteraction:UnRegisterOnEnterAppointment(BindID)
  self.OnEnterAppointment:UnRegister(BindID)
end

function s_CSM_A_AffinityInteraction:RegisterOnExitAppointment(LuaObject, Callback, ...)
  return self.OnExitAppointment:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AffinityInteraction:UnRegisterOnExitAppointment(BindID)
  self.OnExitAppointment:UnRegister(BindID)
end

function s_CSM_A_AffinityInteraction:_GetAnimationConfigRow(AnimationID)
  if not AnimationID or AnimationID <= 0 then
    return nil
  end
  local C_AffinityAnimation = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityAnimation)
  if not C_AffinityAnimation then
    _SP.Logger.LogCfgError("C_AffinityAnimation", nil, nil, "[AffinityInteraction] s_CSM_A_AffinityInteraction:_GetAnimationConfigRow C_AffinityAnimation is nil")
    return nil
  end
  return C_AffinityAnimation[AnimationID]
end

function s_CSM_A_AffinityInteraction:_GetUnlockAnimationLevelMap(CharacterID)
  local Result = {}
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "[AffinityInteraction] s_CSM_A_AffinityInteraction:_GetUnlockAnimationLevelMap P_AffinityLevel is nil")
    return Result
  end
  for _, ConfigRow in pairs(P_AffinityLevel) do
    if ConfigRow.CharacterID == CharacterID and ConfigRow.UnlockAnimation then
      local UnlockList = ConfigRow.UnlockAnimation
      if type(UnlockList) == "table" then
        for _, AnimationID in ipairs(UnlockList) do
          if AnimationID and AnimationID > 0 then
            Result[AnimationID] = ConfigRow.Level or 0
          end
        end
      end
    end
  end
  return Result
end

function s_CSM_A_AffinityInteraction:_GetUnlockAppointmentLevelMap(CharacterID)
  local Result = {}
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "[AffinityInteraction] s_CSM_A_AffinityInteraction:_GetUnlockAppointmentLevelMap P_AffinityLevel is nil")
    return Result
  end
  for _, ConfigRow in pairs(P_AffinityLevel) do
    if ConfigRow.CharacterID == CharacterID then
      local UnlockList = ConfigRow.UnlockAppointment or 100401
      if type(UnlockList) == "table" then
        for _, AppointmentID in ipairs(UnlockList) do
          if AppointmentID and AppointmentID > 0 then
            Result[AppointmentID] = ConfigRow.Level or 0
          end
        end
      end
    end
  end
  return Result
end

function s_CSM_A_AffinityInteraction:_GetAppointmentRewardRow(AppointmentID)
  if not AppointmentID or AppointmentID <= 0 then
    return nil
  end
  local P_AffinityInteractionReward = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityInteractionReward)
  if not P_AffinityInteractionReward then
    _SP.Logger.LogCfgError("P_AffinityInteractionReward", nil, nil, "[AffinityInteraction] s_CSM_A_AffinityInteraction:_GetAppointmentRewardRow P_AffinityInteractionReward is nil")
    return nil
  end
  return P_AffinityInteractionReward[AppointmentID]
end

function s_CSM_A_AffinityInteraction:_GetAppointmentUnlockTaskIDs(AppointmentID)
  local Result = {}
  local RewardRow = self:_GetAppointmentRewardRow(AppointmentID)
  if not RewardRow then
    return Result
  end
  local RawTaskIDs = RewardRow.UnlockTaskID
  if type(RawTaskIDs) ~= "table" then
    return Result
  end
  local Seen = {}
  for _, RawTaskID in ipairs(RawTaskIDs) do
    local TaskID = tonumber(RawTaskID) or 0
    if TaskID > 0 and not Seen[TaskID] then
      Seen[TaskID] = true
      Result[#Result + 1] = TaskID
    end
  end
  return Result
end

function s_CSM_A_AffinityInteraction:_IsAppointmentTaskStateUnavailable()
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if RomanticDateModule and RomanticDateModule:IsInRomanticDateState() then
    return true
  end
  return self:GetOtherSubModule("GameTaskSystem") == nil
end

function s_CSM_A_AffinityInteraction:_IsAnyUnlockTaskFinished(TaskIDs)
  if self:_IsAppointmentTaskStateUnavailable() then
    return nil
  end
  local TaskSystem = self:GetOtherSubModule("GameTaskSystem")
  if not TaskSystem then
    return nil
  end
  for _, TaskID in ipairs(TaskIDs) do
    if TaskSystem:IsTaskFinished(self.AppointmentDateTaskType, TaskID) then
      return true
    end
  end
  return false
end

function s_CSM_A_AffinityInteraction:_EvaluateAppointmentUnlock(CharacterID, AppointmentID, CurrentLevel, UnlockAffinityLevel)
  local LockReason = self.AppointmentLockReason
  local TaskIDs = self:_GetAppointmentUnlockTaskIDs(AppointmentID)
  if #TaskIDs <= 0 then
    _SP.Logger.LogCfgError("P_AffinityInteractionReward", nil, nil, "[AffinityInteraction] _EvaluateAppointmentUnlock missing UnlockTaskID")
    _SP.Logger.LogWarn("[AffinityInteraction] _EvaluateAppointmentUnlock missing UnlockTaskID CharacterID:%d AppointmentID:%d", CharacterID or 0, AppointmentID or 0)
    return false, LockReason.Config, false, false
  end
  if (CurrentLevel or 0) < (UnlockAffinityLevel or 0) then
    return false, LockReason.Level, false, false
  end
  local bTaskFinished = self:_IsAnyUnlockTaskFinished(TaskIDs)
  if nil == bTaskFinished then
    local CharacterCache = self._AppointmentUnlockCache[CharacterID]
    local Cached = CharacterCache and CharacterCache[AppointmentID]
    if Cached then
      _SP.Logger.LogWarn("[AffinityInteraction] _EvaluateAppointmentUnlock task module unavailable, use cache CharacterID:%d AppointmentID:%d", CharacterID, AppointmentID)
      if Cached.bUnlockTaskReady then
        return true, LockReason.None, true, false
      end
      return false, LockReason.UnlockTask, false, false
    end
    return false, LockReason.UnlockTask, false, false
  end
  if bTaskFinished then
    return true, LockReason.None, true, true
  end
  return false, LockReason.UnlockTask, false, true
end

function s_CSM_A_AffinityInteraction:_CacheAppointmentUnlock(CharacterID, AppointmentID, bUnlockTaskReady)
  if not (CharacterID and not (CharacterID <= 0) and AppointmentID) or AppointmentID <= 0 then
    return
  end
  local CharacterCache = self._AppointmentUnlockCache[CharacterID]
  if not CharacterCache then
    CharacterCache = {}
    self._AppointmentUnlockCache[CharacterID] = CharacterCache
  end
  CharacterCache[AppointmentID] = {
    bUnlockTaskReady = true == bUnlockTaskReady
  }
end

function s_CSM_A_AffinityInteraction:_GetDisplayOnlyAppointmentID(CharacterID)
  local CharacterBaseInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterID)
  local DisplayOnlyAppointmentID = CharacterBaseInfo and CharacterBaseInfo.DisplayOnlyAppointment or 0
  if type(DisplayOnlyAppointmentID) ~= "number" or DisplayOnlyAppointmentID <= 0 then
    return 0
  end
  return DisplayOnlyAppointmentID
end

function s_CSM_A_AffinityInteraction:GetAppointmentData(CharacterID, AppointmentID)
  CharacterID = CharacterID or 0
  AppointmentID = AppointmentID or 0
  if CharacterID <= 0 or AppointmentID <= 0 then
    return nil
  end
  local AppointmentList = self:GetAppointmentListByCharacterID(CharacterID)
  for _, AppointmentData in ipairs(AppointmentList) do
    if AppointmentData.ID == AppointmentID then
      return AppointmentData
    end
  end
  return nil
end

function s_CSM_A_AffinityInteraction:GetAnimationListByCharacterID(CharacterID)
  local Result = {}
  CharacterID = CharacterID or 0
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:GetAnimationListByCharacterID invalid CharacterID:%d", CharacterID)
    return Result
  end
  local CurrentLevel = 0
  if self.AffinitySystem then
    local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
    if AffinityData then
      CurrentLevel = AffinityData.Level or 0
    end
  end
  local UnlockMap = self:_GetUnlockAnimationLevelMap(CharacterID)
  for AnimationID, UnlockAffinityLevel in pairs(UnlockMap) do
    local ConfigRow = self:_GetAnimationConfigRow(AnimationID)
    if ConfigRow then
      local AnimationData = {
        ID = AnimationID,
        Name = ConfigRow.Name or 0,
        IconPath = ConfigRow.IconPath or "",
        ScenarioID = ConfigRow.ScenarioID or 0,
        AnimType = ConfigRow.AnimType or 1,
        InteractionType = ConfigRow.InteractionType or 0,
        CheckRadius = ConfigRow.CheckRadius or 0,
        CheckHeight = ConfigRow.CheckHeight or 0,
        OffsetDistance = ConfigRow.OffsetDistance or 0,
        OffsetYaw = ConfigRow.OffsetYaw or 0,
        bUnlock = UnlockAffinityLevel <= CurrentLevel,
        UnlockMemoirID = ConfigRow.UnlockMemoirID or 0,
        UnlockAffinityLevel = UnlockAffinityLevel
      }
      Result[#Result + 1] = AnimationData
    else
      _SP.Logger.LogCfgError("C_AffinityAnimation", AnimationID, nil, "[AffinityInteraction] s_CSM_A_AffinityInteraction:GetAnimationListByCharacterID cant find C_AffinityAnimation row AnimationID:%d", AnimationID)
    end
  end
  table.sort(Result, function(A, B)
    if A.bUnlock ~= B.bUnlock then
      return A.bUnlock == true
    end
    return A.ID < B.ID
  end)
  return Result
end

function s_CSM_A_AffinityInteraction:GetUnlockedAnimationListByInteractID(InteractID)
  local Result = {}
  InteractID = InteractID or 0
  local CharacterID = self:_GetCharacterIDByInteractID(InteractID)
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:GetUnlockedAnimationListByInteractID cant find CharacterID InteractID:%d", InteractID)
    return Result
  end
  local AnimationList = self:GetAnimationListByCharacterID(CharacterID)
  if not _SP.NetWork:IsNetMode() then
    return AnimationList
  end
  for _, AnimationData in ipairs(AnimationList) do
    if AnimationData.bUnlock then
      Result[#Result + 1] = AnimationData
    end
  end
  return Result
end

function s_CSM_A_AffinityInteraction:GetAnimationListByInteractID(InteractID)
  local Result = {}
  InteractID = InteractID or 0
  local CharacterID = self:_GetCharacterIDByInteractID(InteractID)
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:GetAnimationListByInteractID cant find CharacterID InteractID:%d", InteractID)
    return Result
  end
  local AnimationList = self:GetAnimationListByCharacterID(CharacterID)
  if not _SP.NetWork:IsNetMode() then
    return AnimationList
  end
  for _, AnimationData in ipairs(AnimationList) do
    Result[#Result + 1] = AnimationData
  end
  return Result
end

function s_CSM_A_AffinityInteraction:GetAppointmentListByCharacterID(CharacterID)
  local Result = {}
  CharacterID = CharacterID or 0
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:GetAppointmentListByCharacterID invalid CharacterID:%d", CharacterID)
    return Result
  end
  local CurrentLevel = 0
  local CompletedSet = {}
  if self.AffinitySystem then
    local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
    if AffinityData then
      CurrentLevel = AffinityData.Level or 0
      if AffinityData.CompletedDateTaskIDs and type(AffinityData.CompletedDateTaskIDs) == "table" then
        for _, TaskID in ipairs(AffinityData.CompletedDateTaskIDs) do
          CompletedSet[TaskID] = true
        end
      end
    end
  end
  local C_AffinityAppointment = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityAppointment)
  if not C_AffinityAppointment then
    _SP.Logger.LogCfgError("C_AffinityAppointment", nil, nil, "[AffinityInteraction] s_CSM_A_AffinityInteraction:GetAppointmentListByCharacterID C_AffinityAppointment is nil")
    return Result
  end
  local DisplayOnlyAppointmentID = self:_GetDisplayOnlyAppointmentID(CharacterID)
  local UnlockMap = self:_GetUnlockAppointmentLevelMap(CharacterID)
  for AppointmentID, UnlockAffinityLevel in pairs(UnlockMap) do
    if AppointmentID ~= DisplayOnlyAppointmentID then
      local ConfigRow = C_AffinityAppointment[AppointmentID]
      if ConfigRow then
        local RewardRow = self:_GetAppointmentRewardRow(AppointmentID)
        local DateTaskIDList = self:_GetAppointmentDateTaskIDs(AppointmentID)
        local TaskID = DateTaskIDList[1] or 0
        local RewardList = {}
        local UnlockMemoirID = 0
        local UnlockTaskIDList = {}
        if RewardRow then
          RewardList = RewardRow.DateReward or {}
          UnlockMemoirID = RewardRow.TaskMemoirPhotoID or 0
          if "table" == type(RewardRow.UnlockTaskID) then
            for _, UnlockTaskID in ipairs(RewardRow.UnlockTaskID) do
              UnlockTaskIDList[#UnlockTaskIDList + 1] = UnlockTaskID
            end
          end
        end
        local bUnlock, LockReason, bUnlockTaskReady, bTaskStateAvailable = self:_EvaluateAppointmentUnlock(CharacterID, AppointmentID, CurrentLevel, UnlockAffinityLevel)
        if bTaskStateAvailable then
          self:_CacheAppointmentUnlock(CharacterID, AppointmentID, bUnlockTaskReady)
        end
        local AppointmentData = {
          ID = AppointmentID,
          Name = ConfigRow.Name or "",
          IconPath = ConfigRow.IconPath or "",
          TaskID = TaskID,
          RewardList = RewardList,
          Location = ConfigRow.Location or 0,
          Desc = ConfigRow.Desc or 0,
          bUnlock = bUnlock,
          LockReason = LockReason,
          bUnlockTaskReady = bUnlockTaskReady,
          UnlockTaskIDList = UnlockTaskIDList,
          UnlockTaskID = UnlockTaskIDList[1] or 0,
          UnlockMemoirID = UnlockMemoirID,
          UnlockAffinityLevel = UnlockAffinityLevel,
          DateTaskIDList = DateTaskIDList,
          bComplete = self:_IsAppointmentTaskListCompleted(DateTaskIDList, CompletedSet),
          bRead = self:IsAppointmentRead(CharacterID, AppointmentID),
          bInProgress = self:GetAppointmentInProgressTaskID(AppointmentID) > 0,
          bDisplayOnly = false
        }
        Result[#Result + 1] = AppointmentData
      else
        _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:GetAppointmentListByCharacterID cant find C_AffinityAppointment row AppointmentID:%d", AppointmentID)
      end
    end
  end
  table.sort(Result, function(A, B)
    return A.ID < B.ID
  end)
  if DisplayOnlyAppointmentID > 0 then
    local ConfigRow = C_AffinityAppointment[DisplayOnlyAppointmentID]
    if ConfigRow then
      local DisplayOnlyAppointmentData = {
        ID = DisplayOnlyAppointmentID,
        Name = ConfigRow.Name or "",
        IconPath = ConfigRow.IconPath or "",
        TaskID = 0,
        RewardList = {},
        Location = ConfigRow.Location or 0,
        Desc = ConfigRow.Desc or 0,
        bUnlock = false,
        LockReason = "ComingSoon",
        bUnlockTaskReady = false,
        UnlockTaskIDList = {},
        UnlockTaskID = 0,
        UnlockMemoirID = 0,
        UnlockAffinityLevel = 0,
        DateTaskIDList = {},
        bRead = false,
        bInProgress = false,
        bComplete = false,
        bDisplayOnly = true
      }
      Result[#Result + 1] = DisplayOnlyAppointmentData
    else
      _SP.Logger.LogCfgError("C_AffinityAppointment", DisplayOnlyAppointmentID, "ID", "[AffinityInteraction] s_CSM_A_AffinityInteraction:GetAppointmentListByCharacterID display-only appointment config row is missing CharacterID:%d AppointmentID:%d", CharacterID, DisplayOnlyAppointmentID)
    end
  end
  return Result
end

function s_CSM_A_AffinityInteraction:IsAppointmentCompleted(CharacterUID, AppointmentID)
  CharacterUID = CharacterUID or 0
  AppointmentID = AppointmentID or 0
  if CharacterUID <= 0 or AppointmentID <= 0 then
    return false
  end
  local RewardRow = self:_GetAppointmentRewardRow(AppointmentID)
  if not RewardRow then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:IsAppointmentCompleted AppointmentID not in P_AffinityInteractionReward AppointmentID:%d", AppointmentID)
    return false
  end
  local DateTaskIDList = self:_GetAppointmentDateTaskIDs(AppointmentID)
  if #DateTaskIDList <= 0 then
    return false
  end
  if not self.AffinitySystem then
    return false
  end
  local AffinityData = self.AffinitySystem:GetAffinityData(CharacterUID)
  if not AffinityData then
    return false
  end
  if not AffinityData.CompletedDateTaskIDs or type(AffinityData.CompletedDateTaskIDs) ~= "table" then
    return false
  end
  local CompletedSet = {}
  for _, TaskID in ipairs(AffinityData.CompletedDateTaskIDs) do
    CompletedSet[TaskID] = true
  end
  return self:_IsAppointmentTaskListCompleted(DateTaskIDList, CompletedSet)
end

function s_CSM_A_AffinityInteraction:_GetAppointmentDateTaskIDs(AppointmentID)
  local Result = {}
  local RewardRow = self:_GetAppointmentRewardRow(AppointmentID)
  if not RewardRow then
    return Result
  end
  local RawTaskIDs = RewardRow.DateTaskID
  local RawList = RawTaskIDs
  if type(RawList) ~= "table" then
    RawList = {RawTaskIDs}
  end
  local Seen = {}
  for _, RawValue in ipairs(RawList) do
    local TaskID = tonumber(RawValue) or 0
    if TaskID > 0 and not Seen[TaskID] then
      Seen[TaskID] = true
      Result[#Result + 1] = TaskID
    end
  end
  return Result
end

function s_CSM_A_AffinityInteraction:_IsAppointmentTaskListCompleted(TaskIDs, CompletedSet)
  if type(TaskIDs) ~= "table" or #TaskIDs <= 0 then
    return false
  end
  for _, TaskID in ipairs(TaskIDs) do
    if not CompletedSet or not CompletedSet[TaskID] then
      return false
    end
  end
  return true
end

function s_CSM_A_AffinityInteraction:GetAppointmentInProgressTaskID(AppointmentID)
  if not AppointmentID or AppointmentID <= 0 then
    return 0
  end
  local TaskSystem = self:GetOtherSubModule("GameTaskSystem")
  if not TaskSystem then
    return 0
  end
  local DateTaskIDList = self:_GetAppointmentDateTaskIDs(AppointmentID)
  for _, DateTaskID in ipairs(DateTaskIDList) do
    if TaskSystem:IsTaskProcessing(self.AppointmentDateTaskType, DateTaskID) then
      return DateTaskID
    end
  end
  return 0
end

function s_CSM_A_AffinityInteraction:IsAppointmentInProgress(CharacterUID, AppointmentID)
  if not (CharacterUID and not (CharacterUID <= 0) and AppointmentID) or AppointmentID <= 0 then
    return false
  end
  return self:GetAppointmentInProgressTaskID(AppointmentID) > 0
end

function s_CSM_A_AffinityInteraction:IsInAppointment(CharacterUID)
  if not CharacterUID or CharacterUID <= 0 then
    return false
  end
  if not self.AffinitySystem then
    return false
  end
  local AffinityData = self.AffinitySystem:GetAffinityData(CharacterUID)
  if not AffinityData then
    return false
  end
  local AppointmentList = self:GetAppointmentListByCharacterID(AffinityData.CharacterID)
  for _, AppointmentData in ipairs(AppointmentList) do
    if AppointmentData.bInProgress then
      return true
    end
  end
  return false
end

function s_CSM_A_AffinityInteraction:_GetAppointmentReadSet(CharacterID)
  local Cached = self._AppointmentReadSet[CharacterID]
  if Cached then
    return Cached
  end
  local LocalCacheManager = _SP.LocalCacheManager
  if not LocalCacheManager or type(LocalCacheManager.GetLCUserSetting) ~= "function" then
    return {}
  end
  local CacheKey = self.ParentSubModule.SubModuleConfig.AppointmentReadCacheKeyPrefix .. tostring(CharacterID)
  local CacheValue = LocalCacheManager:GetLCUserSetting(self.ParentSubModule.SubModuleConfig.AppointmentReadCacheVersion, self.ParentSubModule.SubModuleConfig.AppointmentReadCacheSystem, CacheKey)
  local ReadSet = {}
  if type(CacheValue) == "string" then
    for RawAppointmentID in string.gmatch(CacheValue, "[^,]+") do
      local AppointmentID = tonumber(RawAppointmentID) or 0
      if AppointmentID > 0 and 0 == AppointmentID % 1 then
        ReadSet[AppointmentID] = true
      end
    end
  end
  self._AppointmentReadSet[CharacterID] = ReadSet
  return ReadSet
end

function s_CSM_A_AffinityInteraction:IsAppointmentRead(CharacterID, AppointmentID)
  if type(CharacterID) ~= "number" or CharacterID <= 0 or 0 ~= CharacterID % 1 or type(AppointmentID) ~= "number" or AppointmentID <= 0 or 0 ~= AppointmentID % 1 then
    return false
  end
  return self:_GetAppointmentReadSet(CharacterID)[AppointmentID] == true
end

function s_CSM_A_AffinityInteraction:MarkAppointmentRead(CharacterID, AppointmentID)
  if type(CharacterID) ~= "number" or CharacterID <= 0 or 0 ~= CharacterID % 1 or type(AppointmentID) ~= "number" or AppointmentID <= 0 or 0 ~= AppointmentID % 1 or self:IsAppointmentRead(CharacterID, AppointmentID) then
    return false
  end
  local LocalCacheManager = _SP.LocalCacheManager
  if not LocalCacheManager or type(LocalCacheManager.SaveUserSetting) ~= "function" then
    _SP.Logger.LogWarn("[AffinityInteraction] MarkAppointmentRead LocalCacheManager unavailable CharacterID:%d AppointmentID:%d", CharacterID, AppointmentID)
    return false
  end
  local ReadSet = self:_GetAppointmentReadSet(CharacterID)
  ReadSet[AppointmentID] = true
  local AppointmentIDs = {}
  for ReadAppointmentID in pairs(ReadSet) do
    AppointmentIDs[#AppointmentIDs + 1] = ReadAppointmentID
  end
  table.sort(AppointmentIDs)
  local SerializedIDs = {}
  for _, ReadAppointmentID in ipairs(AppointmentIDs) do
    SerializedIDs[#SerializedIDs + 1] = tostring(ReadAppointmentID)
  end
  local CacheKey = self.ParentSubModule.SubModuleConfig.AppointmentReadCacheKeyPrefix .. tostring(CharacterID)
  local bSaved = LocalCacheManager:SaveUserSetting(self.ParentSubModule.SubModuleConfig.AppointmentReadCacheVersion, self.ParentSubModule.SubModuleConfig.AppointmentReadCacheSystem, CacheKey, table.concat(SerializedIDs, ","))
  if not bSaved then
    ReadSet[AppointmentID] = nil
    _SP.Logger.LogWarn("[AffinityInteraction] MarkAppointmentRead SaveUserSetting failed CharacterID:%d AppointmentID:%d", CharacterID, AppointmentID)
    return false
  end
  self:_RefreshAppointmentRedDotByCharacterID(CharacterID)
  return true
end

function s_CSM_A_AffinityInteraction:ClearAllAppointmentRead()
  local LocalCacheManager = _SP.LocalCacheManager
  if not LocalCacheManager or type(LocalCacheManager.GetLCUserSysSetting) ~= "function" or "function" ~= type(LocalCacheManager.SaveUserSysSetting) then
    _SP.Logger.LogError("[AffinityInteraction] ClearAllAppointmentRead LocalCacheManager unavailable")
    return false
  end
  local RedDotSystem = self.ParentSubModule:GetSubModuleSystem("AffinityRedDot")
  if not RedDotSystem or "function" ~= type(RedDotSystem.RefreshAllCharacterRedDots) then
    _SP.Logger.LogError("[AffinityInteraction] ClearAllAppointmentRead AffinityRedDot System unavailable")
    return false
  end
  local CacheSystem = LocalCacheManager:GetLCUserSysSetting(self.ParentSubModule.SubModuleConfig.AppointmentReadCacheVersion, self.ParentSubModule.SubModuleConfig.AppointmentReadCacheSystem)
  local ChangedParams = {}
  local ClearedCount = 0
  for _, Param in pairs(CacheSystem and CacheSystem.params or {}) do
    local ParamName = Param and Param.param
    if type(ParamName) == "string" and string.sub(ParamName, 1, #self.ParentSubModule.SubModuleConfig.AppointmentReadCacheKeyPrefix) == self.ParentSubModule.SubModuleConfig.AppointmentReadCacheKeyPrefix then
      ChangedParams[#ChangedParams + 1] = {
        Param = Param,
        OldValue = Param.paramValue
      }
      Param.paramValue = ""
      ClearedCount = ClearedCount + 1
    end
  end
  if ClearedCount > 0 then
    local bSaved = LocalCacheManager:SaveUserSysSetting(self.ParentSubModule.SubModuleConfig.AppointmentReadCacheSystem, CacheSystem)
    if not bSaved then
      for _, ChangedParam in ipairs(ChangedParams) do
        ChangedParam.Param.paramValue = ChangedParam.OldValue
      end
      _SP.Logger.LogError("[AffinityInteraction] ClearAllAppointmentRead SaveUserSysSetting failed")
      return false
    end
  end
  self._AppointmentReadSet = {}
  RedDotSystem:RefreshAllCharacterRedDots()
  _SP.Logger.LogFormat("[AffinityInteraction] ClearAllAppointmentRead completed clearedCharacterCount:%d", ClearedCount)
  return true
end

function s_CSM_A_AffinityInteraction:ReqPlayAnimation(CharacterUID, AnimationID)
  CharacterUID = CharacterUID or 0
  AnimationID = AnimationID or 0
  if CharacterUID <= 0 or AnimationID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqPlayAnimation invalid params CharacterUID:%d, AnimationID:%d", CharacterUID, AnimationID)
    return
  end
  local ConfigRow = self:_GetAnimationConfigRow(AnimationID)
  if not ConfigRow then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqPlayAnimation AnimationID not in C_AffinityAnimation AnimationID:%d", AnimationID)
    return
  end
  local ScenarioID = ConfigRow.ScenarioID or 0
  local InteractionType = ConfigRow.InteractionType or 0
  if InteractionType > _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.HoldHand and ScenarioID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqPlayAnimation ScenarioID invalid AnimationID:%d, ScenarioID:%d, InteractionType:%d", AnimationID, ScenarioID, InteractionType)
    return
  end
  if not self.AffinitySystem then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqPlayAnimation AffinitySystem is nil, CharacterUID:%d", CharacterUID)
    return
  end
  local AffinityData = self.AffinitySystem:GetAffinityData(CharacterUID)
  if not AffinityData then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqPlayAnimation cant find AffinityData, CharacterUID:%d", CharacterUID)
    return
  end
  local UnlockMap = self:_GetUnlockAnimationLevelMap(AffinityData.CharacterID)
  local UnlockAffinityLevel = UnlockMap and UnlockMap[AnimationID]
  if not UnlockAffinityLevel then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqPlayAnimation AnimationID not in unlock map of CharacterID:%d, AnimationID:%d", AffinityData.CharacterID, AnimationID)
    return
  end
  if UnlockAffinityLevel > (AffinityData.Level or 0) then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqPlayAnimation animation locked, CharacterID:%d, AnimationID:%d, CurrentLevel:%d, RequiredLevel:%d", AffinityData.CharacterID, AnimationID, AffinityData.Level or 0, UnlockAffinityLevel)
    return
  end
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if not RomanticDateModule then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqPlayAnimation RomanticDate module is nil CharacterUID:%d AnimationID:%d", CharacterUID, AnimationID)
    return
  end
  _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqPlayAnimation CharacterUID:%d, AnimationID:%d, ScenarioID:%d", CharacterUID, AnimationID, ScenarioID)
  RomanticDateModule:StartRomanticDateAction(AnimationID)
end

function s_CSM_A_AffinityInteraction:ReqStopAnimation(CharacterUID)
  CharacterUID = CharacterUID or 0
  if CharacterUID <= 0 then
    return
  end
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if not RomanticDateModule then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqStopAnimation RomanticDate module is nil, CharacterUID:%d", CharacterUID)
    return
  end
  _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqStopAnimation CharacterUID:%d", CharacterUID)
  RomanticDateModule:StopRomanticDateAction()
end

function s_CSM_A_AffinityInteraction:_CheckRomanticDateSystemAvailable()
  local RomanticDateType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  RomanticDateType = RomanticDateType and RomanticDateType.RomanticDate
  if not RomanticDateType then
    return true
  end
  local Controller = _SP.SystemFunctionController
  if not Controller then
    _SP.Logger.LogWarn("[AffinityInteraction] _CheckRomanticDateSystemAvailable SystemFunctionController unavailable")
    return true
  end
  if Controller:IsSystemFunctionUnlock(RomanticDateType) and Controller:IsSystemFunctionEnable(RomanticDateType) then
    return true
  end
  local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if SystemStateObserver and type(SystemStateObserver.TryShowSystemFunctionDisableToast) == "function" then
    SystemStateObserver:TryShowSystemFunctionDisableToast(RomanticDateType)
  else
    _SP.Logger.LogWarn("[AffinityInteraction] _CheckRomanticDateSystemAvailable SystemStateObserver unavailable")
  end
  _SP.Logger.LogFormat("[AffinityInteraction] _CheckRomanticDateSystemAvailable RomanticDate system unavailable, block entry")
  return false
end

function s_CSM_A_AffinityInteraction:ReqEnterRomanticDate(CharacterUID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
  if not self:_CheckRomanticDateSystemAvailable() then
    return
  end
  CharacterUID = CharacterUID or 0
  if CharacterUID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDate invalid CharacterUID:%d", CharacterUID)
    return
  end
  if not self.AffinitySystem then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDate AffinitySystem is nil CharacterUID:%d", CharacterUID)
    return
  end
  local AffinityData = self.AffinitySystem:GetAffinityData(CharacterUID)
  if not AffinityData then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDate AffinityData is nil CharacterUID:%d", CharacterUID)
    return
  end
  local CharacterID = AffinityData.CharacterID
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if not RomanticDateModule then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDate RomanticDate module is nil CharacterUID:%d", CharacterUID)
    return
  end
  local SpawnSourceConfig = self.ParentSubModule.SubModuleConfig.RomanticDateSpawnSource
  if RomanticDateModule:IsInRomanticDateState() and RomanticDateModule:GetCharacterID() == CharacterID and SpawnSource ~= SpawnSourceConfig.Chair then
    self.ParentSubModule:ShowRomanticDateConflictToast(CharacterID)
    return
  end
  local TogetherButtonName = ""
  if SpawnSource == SpawnSourceConfig.UI then
    TogetherButtonName = "1"
  elseif SpawnSource == SpawnSourceConfig.AffinityAssistant or SpawnSource == SpawnSourceConfig.AssistantSequenceOnly then
    TogetherButtonName = "2"
  elseif SpawnSource == SpawnSourceConfig.Chair then
    TogetherButtonName = "3"
  end
  if self.ParentSubModule:CheckAndShowNpcOccupied(CharacterID) then
    self.ParentSubModule:TrackDataReport_Affinity_Together({
      fav_character_id = CharacterID,
      button_name = TogetherButtonName,
      result = 0,
      message = "1"
    })
    return
  end
  if RomanticDateModule:IsInRomanticDateGameplay() then
    local FollowAssistantModule = self:GetOtherSubModule("FollowAssistantModule")
    if FollowAssistantModule then
      local CurrentLocation, CurrentRotation = FollowAssistantModule:GetCurrentInstanceLocationRot()
      SpawnLocation = CurrentLocation or SpawnLocation
      SpawnRotation = CurrentRotation or SpawnRotation
    end
    local AffinityMainUIModule = self:GetOtherSubModule("AffinityMainUI")
    local AffinityMainUISystem = AffinityMainUIModule and AffinityMainUIModule:GetAffinityMainUISystem()
    if AffinityMainUISystem then
      AffinityMainUISystem:TryExitSystemToCriticalGroup()
    end
  end
  _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDate CharacterUID:%d CharacterID:%d SpawnSource:%s", CharacterUID, CharacterID, tostring(SpawnSource))
  if SpawnSource ~= SpawnSourceConfig.UI then
    self.ParentSubModule:UpdateTrackActionID()
  end
  self.ParentSubModule:TrackDataReport_Affinity_Together({
    fav_character_id = CharacterID,
    button_name = TogetherButtonName,
    result = 1
  })
  RomanticDateModule:EnterRomanticDate(CharacterID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
end

function s_CSM_A_AffinityInteraction:ReqEnterRomanticDateByInteractID(InteractID, NpcInstanceID, InitActionID)
  InteractID = InteractID or 0
  local CharacterID = self:_GetCharacterIDByInteractID(InteractID)
  if CharacterID <= 0 then
    _SP.Logger.LogError("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDateByInteractID cant find CharacterID InteractID:%d", InteractID)
    return
  end
  if not self.AffinitySystem then
    _SP.Logger.LogError("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDateByInteractID AffinitySystem is nil InteractID:%d", InteractID)
    return
  end
  local CharacterAffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if not CharacterAffinityData then
    _SP.Logger.LogError("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDateByInteractID cant find CharacterAffinityData CharacterID:%d InteractID:%d", CharacterID, InteractID)
    return
  end
  local SpawnSourceConfig = self.ParentSubModule.SubModuleConfig.RomanticDateSpawnSource
  local SpawnSource = SpawnSourceConfig.AssistantSequenceOnly
  local AnimationConfig = self:_GetAnimationConfigRow(InitActionID)
  if AnimationConfig then
    local InteractionTypeConfig = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType
    if AnimationConfig.InteractionType == InteractionTypeConfig.Follow or AnimationConfig.InteractionType == InteractionTypeConfig.HoldHand then
      SpawnSource = SpawnSourceConfig.AffinityAssistant
    end
  end
  local SpawnLocation, SpawnRotation
  NpcInstanceID = NpcInstanceID or 0
  if NpcInstanceID > 0 then
    local InteractingObjectSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
    if InteractingObjectSubModule then
      local Transform = InteractingObjectSubModule:GetInteractingObjectTransform(NpcInstanceID)
      if Transform then
        SpawnLocation = Transform.Translation
        SpawnRotation = Transform.Rotation:ToRotator()
      else
        _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDateByInteractID GetInteractingObjectTransform nil NpcInstanceID:%d", NpcInstanceID)
      end
    end
  end
  _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRomanticDateByInteractID InteractID:%d CharacterUID:%d CharacterID:%d", InteractID, CharacterAffinityData.UniqueID, CharacterID)
  self:ReqEnterRomanticDate(CharacterAffinityData.UniqueID, SpawnSource, SpawnLocation, SpawnRotation, InitActionID)
end

function s_CSM_A_AffinityInteraction:_GetCharacterIDByInteractID(InteractID)
  InteractID = InteractID or 0
  if InteractID < 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:_GetCharacterIDByInteractID invalid InteractID:%d", InteractID)
    return 0
  end
  if 0 == InteractID then
    return 0
  end
  local C_AffinityCharacterBaseInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if not C_AffinityCharacterBaseInfo then
    _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", nil, nil, "[AffinityInteraction] s_CSM_A_AffinityInteraction:_GetCharacterIDByInteractID cant find C_AffinityCharacterBaseInfo InteractID:%d", InteractID)
    return 0
  end
  for _, ConfigRow in pairs(C_AffinityCharacterBaseInfo) do
    if ConfigRow.InteractID == InteractID then
      return ConfigRow.ID
    end
  end
  return 0
end

function s_CSM_A_AffinityInteraction:_GetCharacterIDByFollowAssistantID(FollowAssistantID)
  FollowAssistantID = FollowAssistantID or 0
  if FollowAssistantID <= 0 then
    return 0
  end
  local C_AffinityCharacterBaseInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if not C_AffinityCharacterBaseInfo then
    _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", nil, nil, "[AffinityInteraction] s_CSM_A_AffinityInteraction:_GetCharacterIDByFollowAssistantID cant find C_AffinityCharacterBaseInfo FollowAssistantID:%d", FollowAssistantID)
    return 0
  end
  for _, ConfigRow in pairs(C_AffinityCharacterBaseInfo) do
    if ConfigRow.FollowAssistantID == FollowAssistantID then
      return ConfigRow.ID
    end
  end
  return 0
end

function s_CSM_A_AffinityInteraction:_GetCharacterName(CharacterID)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    return PlayerDetailDataModule:GetCharacterName(CharacterID)
  end
  return nil
end

function s_CSM_A_AffinityInteraction:_ShowToastByID(ToastID, ...)
  if not ToastID or ToastID <= 0 then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:ShowToastWidgetByID(ToastID, nil, ...)
  end
end

function s_CSM_A_AffinityInteraction:IsRelyOnUnlocked(InteractID)
  InteractID = InteractID or 0
  if InteractID <= 0 then
    return false
  end
  if not _SP.NetWork:IsNetMode() then
    return true
  end
  if not self.ParentSubModule:IsAffinityUnlocked() then
    return false
  end
  local CharacterID = self:_GetCharacterIDByInteractID(InteractID)
  if CharacterID <= 0 then
    return false
  end
  if not self.AffinitySystem then
    return false
  end
  local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if not AffinityData then
    return false
  end
  local CurrentLevel = AffinityData.Level or 0
  if CurrentLevel <= 0 then
    return false
  end
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    return false
  end
  local C_AffinityAnimation = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityAnimation)
  if not C_AffinityAnimation then
    return false
  end
  local RelyOnType = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.RelyOn
  for _, ConfigRow in pairs(P_AffinityLevel) do
    local ConfigLevel = ConfigRow.Level or 0
    if ConfigRow.CharacterID == CharacterID and CurrentLevel >= ConfigLevel then
      local UnlockList = ConfigRow.UnlockAnimation
      if type(UnlockList) == "table" then
        for _, AnimationID in ipairs(UnlockList) do
          local AnimationConfig = C_AffinityAnimation[AnimationID]
          if AnimationConfig and AnimationConfig.InteractionType == RelyOnType then
            return true
          end
        end
      end
    end
  end
  return false
end

function s_CSM_A_AffinityInteraction:CanEnterRelyOn(InteractID)
  InteractID = InteractID or 0
  if not self:_CheckRomanticDateSystemAvailable() then
    return false
  end
  local CharacterID = self:_GetCharacterIDByInteractID(InteractID)
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:CanEnterRelyOn cant find CharacterID InteractID:%d", InteractID)
    return false
  end
  if not self.ParentSubModule:IsAffinityUnlocked() then
    self:_ShowToastByID(self.ParentSubModule.SubModuleConfig.AffinityLockedToastID)
    return false
  end
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:CanEnterRelyOn offline mode pass by default CharacterID:%d InteractID:%d", CharacterID, InteractID)
    return true
  end
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if not RomanticDateModule then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:CanEnterRelyOn RomanticDate module is nil InteractID:%d", InteractID)
    return false
  end
  if not self.AffinitySystem then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:CanEnterRelyOn AffinitySystem is nil InteractID:%d", InteractID)
    return false
  end
  local RelyOnType = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.RelyOn
  local bHasRelyOn = false
  local bRelyOnUnlocked = false
  local RequiredLevel = 0
  for _, AnimationData in ipairs(self:GetAnimationListByCharacterID(CharacterID)) do
    if AnimationData.InteractionType == RelyOnType then
      bHasRelyOn = true
      if AnimationData.bUnlock then
        bRelyOnUnlocked = true
        break
      end
      local UnlockLevel = AnimationData.UnlockAffinityLevel or 0
      if RequiredLevel <= 0 or UnlockLevel > 0 and RequiredLevel > UnlockLevel then
        RequiredLevel = UnlockLevel
      end
    end
  end
  local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if not AffinityData then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:CanEnterRelyOn cant find AffinityData CharacterID:%d InteractID:%d", CharacterID, InteractID)
    self:_ShowToastByID(self.ParentSubModule.SubModuleConfig.NoCharacterToastID, self:_GetCharacterName(CharacterID), RequiredLevel)
    return false
  end
  if self.ParentSubModule:CheckAndShowNpcOccupied(CharacterID) then
    return false
  end
  if not bHasRelyOn then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:CanEnterRelyOn no RelyOn animation CharacterID:%d InteractID:%d", CharacterID, InteractID)
    return false
  end
  if not bRelyOnUnlocked then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:CanEnterRelyOn RelyOn animation locked CharacterID:%d InteractID:%d RequiredLevel:%d", CharacterID, InteractID, RequiredLevel)
    self:_ShowToastByID(self.ParentSubModule.SubModuleConfig.RelyOnLevelNotEnoughToastID, self:_GetCharacterName(CharacterID), RequiredLevel)
    return false
  end
  return true
end

function s_CSM_A_AffinityInteraction:ReqEnterRelyOn(InteractID)
  InteractID = InteractID or 0
  if not self:CanEnterRelyOn(InteractID) then
    return false
  end
  local CharacterID = self:_GetCharacterIDByInteractID(InteractID)
  if CharacterID <= 0 then
    return false
  end
  if not self.AffinitySystem then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRelyOn AffinitySystem is nil CharacterID:%d InteractID:%d", CharacterID, InteractID)
    return false
  end
  local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if not (AffinityData and AffinityData.UniqueID) or 0 == AffinityData.UniqueID then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRelyOn AffinityData nil CharacterID:%d InteractID:%d", CharacterID, InteractID)
    return false
  end
  _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqEnterRelyOn enter CharacterID:%d CharacterUID:%d InteractID:%d", CharacterID, AffinityData.UniqueID, InteractID)
  self:ReqEnterRomanticDate(AffinityData.UniqueID, self.ParentSubModule.SubModuleConfig.RomanticDateSpawnSource.Chair, nil, nil)
  return true
end

function s_CSM_A_AffinityInteraction:ReqExitRomanticDate()
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if not RomanticDateModule then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqExitRomanticDate RomanticDate module is nil")
    return
  end
  if not RomanticDateModule:IsInRomanticDateState() then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:ReqExitRomanticDate not in RomanticDate, skip")
    return
  end
  RomanticDateModule:ExitRomanticDate()
end

function s_CSM_A_AffinityInteraction:UnlockFollowAssistantInteraction()
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if not RomanticDateModule then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:UnlockFollowAssistantInteraction RomanticDate module is nil")
    return
  end
  RomanticDateModule:UnlockFollowAssistantInteraction()
end

function s_CSM_A_AffinityInteraction:EnterAppointment(CharacterUID, AppointmentID)
  CharacterUID = CharacterUID or 0
  if CharacterUID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment invalid CharacterUID:%d", CharacterUID)
    return false
  end
  AppointmentID = AppointmentID or 0
  if AppointmentID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment invalid AppointmentID:%d", AppointmentID)
    return false
  end
  if not self.AffinitySystem then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment AffinitySystem is nil")
    return false
  end
  local AffinityData = self.AffinitySystem:GetAffinityData(CharacterUID)
  if not AffinityData then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment AffinityData not found CharacterUID:%d", CharacterUID)
    return false
  end
  local DisplayOnlyAppointmentID = self:_GetDisplayOnlyAppointmentID(AffinityData.CharacterID)
  if AppointmentID == DisplayOnlyAppointmentID then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment display-only appointment is not enterable CharacterID:%d AppointmentID:%d", AffinityData.CharacterID, AppointmentID)
    return false
  end
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if RomanticDateModule and RomanticDateModule:IsInRomanticDateState() then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment already in RomanticDate CharacterUID:%d CharacterID:%d", CharacterUID, AffinityData.CharacterID)
    self.ParentSubModule:ShowRomanticDateConflictToast(1)
    return false
  end
  local UnlockMap = self:_GetUnlockAppointmentLevelMap(AffinityData.CharacterID)
  local UnlockLevel = UnlockMap[AppointmentID]
  if not UnlockLevel then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment AppointmentID:%d not configured for CharacterID:%d", AppointmentID, AffinityData.CharacterID)
    return false
  end
  local RewardRow = self:_GetAppointmentRewardRow(AppointmentID)
  if not RewardRow then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment AppointmentID:%d not found in P_AffinityInteractionReward", AppointmentID)
    return false
  end
  local bUnlock, LockReason, bUnlockTaskReady, bTaskStateAvailable = self:_EvaluateAppointmentUnlock(AffinityData.CharacterID, AppointmentID, AffinityData.Level, UnlockLevel)
  if bTaskStateAvailable then
    self:_CacheAppointmentUnlock(AffinityData.CharacterID, AppointmentID, bUnlockTaskReady)
  end
  if not bUnlock then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment locked AppointmentID:%d LockReason:%s needLevel:%d currentLevel:%d", AppointmentID, tostring(LockReason), UnlockLevel, AffinityData.Level)
    return false
  end
  self.ParentSubModule:TrackDataReport_Affinity_EngagementLocation({
    fav_character_id = AffinityData.CharacterID,
    location_id = AppointmentID
  })
  local InProgressTaskID = self:GetAppointmentInProgressTaskID(AppointmentID)
  if InProgressTaskID > 0 then
    local TaskSystem = self:GetOtherSubModule("GameTaskSystem")
    if TaskSystem then
      local TaskState = TaskSystem:GetTaskState(self.AppointmentDateTaskType, InProgressTaskID)
      if TaskState and TaskState < TaskSystem.SubModuleConfig.TaskState.Finished then
        _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment DateTaskID:%d in progress", InProgressTaskID)
        local PopupModule = self:GetOtherSubModule("Popup")
        if PopupModule then
          PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.AppointmentInProgressToastID)
        end
        return false
      end
    end
  end
  _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:EnterAppointment CharacterUID:%d AppointmentID:%d FirstDateTaskID:%d", CharacterUID, AppointmentID, self:_GetAppointmentDateTaskIDs(AppointmentID)[1] or 0)
  self.AffinitySystem:ReqAcceptDateTask(AppointmentID)
  return true
end

function s_CSM_A_AffinityInteraction:_OnRomanticDateFlowStateChanged(FlowState, CharacterID)
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if not RomanticDateModule then
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:_OnRomanticDateFlowStateChanged RomanticDate module is nil")
    return
  end
  local FlowStateEnum = RomanticDateModule.SubModuleConfig.RomanticDateFlowState
  CharacterID = CharacterID or 0
  local CharacterUID = 0
  if self.AffinitySystem and CharacterID > 0 then
    local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
    if AffinityData then
      CharacterUID = AffinityData.UniqueID
    else
      _SP.Logger.LogError("[AffinityInteraction] s_CSM_A_AffinityInteraction:_OnRomanticDateFlowStateChanged cant find AffinityData CharacterID:%d", CharacterID)
    end
  end
  if _SP.NetWork:IsNetMode() and CharacterUID <= 0 then
    _SP.Logger.LogError("[AffinityInteraction] s_CSM_A_AffinityInteraction:_OnRomanticDateFlowStateChanged invalid CharacterUID CharacterID:%d FlowState:%d", CharacterID, FlowState)
    if FlowState == FlowStateEnum.Start then
      self._RomanticDateCurrentCharacterID = CharacterID
      self:ReqExitRomanticDate()
    elseif FlowState == FlowStateEnum.Finish then
      self:_ReportFollowDurationIfNeeded(CharacterID)
      self._AppointmentUnlockCache[CharacterID] = nil
      self._RomanticDateCurrentCharacterID = 0
    end
    return
  end
  if FlowState == FlowStateEnum.Start then
    self._RomanticDateCurrentCharacterID = CharacterID
    _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:_OnRomanticDateFlowStateChanged Start CharacterID:%d CharacterUID:%d", CharacterID, CharacterUID)
    self.OnEnterRomanticDate:Broadcast(CharacterUID)
  elseif FlowState == FlowStateEnum.Finish then
    _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:_OnRomanticDateFlowStateChanged Finish CharacterID:%d CharacterUID:%d", CharacterID, CharacterUID)
    self:_ReportFollowDurationIfNeeded(CharacterID)
    self.OnExitRomanticDate:Broadcast(CharacterUID)
    self._AppointmentUnlockCache[CharacterID] = nil
    self:_RefreshAppointmentRedDotByCharacterID(CharacterID)
    self._RomanticDateCurrentCharacterID = 0
    self._LastTogetherInteractionType = nil
  end
end

function s_CSM_A_AffinityInteraction:_ReportFollowDurationIfNeeded(CharacterID)
  if self._RomanticDateFollowStartTime <= 0 then
    return
  end
  CharacterID = CharacterID or 0
  if _SP.GameTimeClockSystem and _SP.GameTimeClockSystem:IsServerTimeValid() then
    local EndTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    local Duration = math.floor(EndTime - self._RomanticDateFollowStartTime)
    if Duration > 0 then
      _SP.ReporterUtil:ReportEvent(_SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_CharacterFollowMinute, {
        tostring(CharacterID),
        tostring(Duration)
      })
      _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:_ReportFollowDurationIfNeeded report CharacterID:%d duration:%ds", CharacterID, Duration)
    end
  else
    _SP.Logger.LogWarn("[AffinityInteraction] s_CSM_A_AffinityInteraction:_ReportFollowDurationIfNeeded server time invalid, skip report CharacterID:%d", CharacterID)
  end
  self._RomanticDateFollowStartTime = 0
end

function s_CSM_A_AffinityInteraction:_OnRomanticDateInteractionChanged(InteractionType, CharacterID)
  CharacterID = CharacterID or self._RomanticDateCurrentCharacterID
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if not RomanticDateModule then
    return
  end
  local InteractionTypeEnum = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType
  if InteractionType == InteractionTypeEnum.Follow then
    if _SP.GameTimeClockSystem and _SP.GameTimeClockSystem:IsServerTimeValid() then
      self._RomanticDateFollowStartTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    end
    _SP.Logger.LogFormat("[AffinityInteraction] s_CSM_A_AffinityInteraction:_OnRomanticDateInteractionChanged Follow start CharacterID:%d startTime:%.0f", CharacterID, self._RomanticDateFollowStartTime)
  else
    self:_ReportFollowDurationIfNeeded(CharacterID)
  end
  local bIsMotionType = InteractionType == InteractionTypeEnum.Follow or InteractionType == InteractionTypeEnum.HoldHand or InteractionType == InteractionTypeEnum.RelyOn
  if self._LastTogetherInteractionType and self._LastTogetherInteractionType ~= InteractionType then
    local LastAnimationID = self:_GetAnimationIDByInteractionType(CharacterID, self._LastTogetherInteractionType)
    self.ParentSubModule:TrackDataReport_Affinity_TogetherRemove({fav_character_id = CharacterID, motion_id = LastAnimationID})
    self._LastTogetherInteractionType = nil
  end
  if bIsMotionType then
    self:_ReportInteractionActionComplete(CharacterID, InteractionType)
    local AnimationID = self:_GetAnimationIDByInteractionType(CharacterID, InteractionType)
    self.ParentSubModule:TrackDataReport_Affinity_TogetherMotion({fav_character_id = CharacterID, motion_id = AnimationID})
    self._LastTogetherInteractionType = InteractionType
  end
end

function s_CSM_A_AffinityInteraction:_ReportInteractionActionComplete(CharacterID, InteractionType)
  if not self.AffinitySystem then
    return
  end
  local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if not AffinityData or (AffinityData.UniqueID or 0) <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] _ReportInteractionActionComplete AffinityData not found CharacterID:%d InteractionType:%d", CharacterID, InteractionType)
    return
  end
  local AnimationList = self:GetAnimationListByCharacterID(CharacterID)
  for _, AnimationData in ipairs(AnimationList) do
    if AnimationData.InteractionType == InteractionType and AnimationData.AnimType == _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Couple then
      _SP.Logger.LogFormat("[AffinityInteraction] _ReportInteractionActionComplete report CharacterUID:%d AnimationID:%d InteractionType:%d", AffinityData.UniqueID, AnimationData.ID, InteractionType)
      self.AffinitySystem:ReqCoupleAction(AffinityData.UniqueID, AnimationData.ID)
    end
  end
end

function s_CSM_A_AffinityInteraction:_GetAnimationIDByInteractionType(CharacterID, InteractionType)
  local AnimationList = self:GetAnimationListByCharacterID(CharacterID)
  for _, AnimationData in ipairs(AnimationList) do
    if AnimationData.InteractionType == InteractionType and AnimationData.ID then
      return AnimationData.ID
    end
  end
  return 0
end

function s_CSM_A_AffinityInteraction:_OnFollowAssistantScenarioStart(FollowAssistantID, ScenarioID)
  FollowAssistantID = FollowAssistantID or 0
  ScenarioID = ScenarioID or 0
  local AnimationID = self._ScenarioIDToAnimationID[ScenarioID]
  if not AnimationID then
    _SP.Logger.LogWarn("[AffinityInteraction] _OnFollowAssistantScenarioStart ScenarioID not in map ScenarioID:%d", ScenarioID)
    return
  end
  if not self.AffinitySystem then
    _SP.Logger.LogWarn("[AffinityInteraction] _OnFollowAssistantScenarioStart AffinitySystem is nil")
    return
  end
  local CharacterID = self:_GetCharacterIDByFollowAssistantID(FollowAssistantID)
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] _OnFollowAssistantScenarioStart FollowAssistantID not in C_AffinityCharacterBaseInfo FollowAssistantID:%d ScenarioID:%d", FollowAssistantID, ScenarioID)
    return
  end
  local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if not AffinityData or (AffinityData.UniqueID or 0) <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] _OnFollowAssistantScenarioStart AffinityData not found CharacterID:%d ScenarioID:%d", CharacterID, ScenarioID)
    return
  end
  _SP.Logger.LogFormat("[AffinityInteraction] OnAnimationStart broadcast CharacterUID:%d AnimationID:%d", AffinityData.UniqueID, AnimationID)
  self.OnAnimationStart:Broadcast(AffinityData.UniqueID, AnimationID)
  self.ParentSubModule:TrackDataReport_Affinity_TogetherMotion({fav_character_id = CharacterID, motion_id = AnimationID})
end

function s_CSM_A_AffinityInteraction:_OnFollowAssistantScenarioPlayOver(FollowAssistantID, ScenarioID)
  FollowAssistantID = FollowAssistantID or 0
  ScenarioID = ScenarioID or 0
  local AnimationID = self._ScenarioIDToAnimationID[ScenarioID]
  if not AnimationID then
    _SP.Logger.LogWarn("[AffinityInteraction] _OnFollowAssistantScenarioPlayOver ScenarioID not in map ScenarioID:%d", ScenarioID)
    return
  end
  if not self.AffinitySystem then
    _SP.Logger.LogWarn("[AffinityInteraction] _OnFollowAssistantScenarioPlayOver AffinitySystem is nil")
    return
  end
  local CharacterID = self:_GetCharacterIDByFollowAssistantID(FollowAssistantID)
  if CharacterID <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] _OnFollowAssistantScenarioPlayOver FollowAssistantID not in C_AffinityCharacterBaseInfo FollowAssistantID:%d ScenarioID:%d", FollowAssistantID, ScenarioID)
    return
  end
  local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if not AffinityData or (AffinityData.UniqueID or 0) <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] _OnFollowAssistantScenarioPlayOver AffinityData not found CharacterID:%d ScenarioID:%d", CharacterID, ScenarioID)
    return
  end
  local AnimationData = self:_GetAnimationConfigRow(AnimationID)
  if not AnimationData then
    _SP.Logger.LogWarn("[AffinityInteraction] _OnFollowAssistantScenarioPlayOver AnimationData not found AnimationID:%d", AnimationID)
    return
  end
  if AnimationData.AnimType == _SP.DataManager.DataEnumTypeConfig.AffinityAnimationType.Couple and AnimationData.InteractionType == _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.SeqPerform then
    self.AffinitySystem:ReqCoupleAction(AffinityData.UniqueID, AnimationID)
  end
  _SP.Logger.LogFormat("[AffinityInteraction] OnAnimationStop broadcast CharacterUID:%d AnimationID:%d bWasInterrupted:false", AffinityData.UniqueID, AnimationID)
  self.OnAnimationStop:Broadcast(AffinityData.UniqueID, AnimationID, false)
  self.ParentSubModule:TrackDataReport_Affinity_TogetherRemove({fav_character_id = CharacterID, motion_id = AnimationID})
end

function s_CSM_A_AffinityInteraction:_BuildDateTaskReverseLookup()
  self._DateTaskIDToCharacterID = {}
  self._DateTaskIDToAppointmentID = {}
  self._UnlockTaskIDToCharacterIDs = {}
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "[AffinityInteraction] _BuildDateTaskReverseLookup P_AffinityLevel is nil; reverse lookup table empty")
    return
  end
  local P_AffinityInteractionReward = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityInteractionReward)
  if not P_AffinityInteractionReward then
    _SP.Logger.LogCfgError("P_AffinityInteractionReward", nil, nil, "[AffinityInteraction] _BuildDateTaskReverseLookup P_AffinityInteractionReward is nil; reverse lookup table empty")
    return
  end
  for _, ConfigRow in pairs(P_AffinityLevel) do
    local CharacterID = ConfigRow.CharacterID or 0
    local UnlockList = ConfigRow.UnlockAppointment or 100401
    if CharacterID > 0 and type(UnlockList) == "table" then
      for _, AppointmentID in ipairs(UnlockList) do
        if AppointmentID and AppointmentID > 0 then
          local RewardRow = P_AffinityInteractionReward[AppointmentID]
          if RewardRow then
            local DateTaskIDList = self:_GetAppointmentDateTaskIDs(AppointmentID)
            for _, DateTaskID in ipairs(DateTaskIDList) do
              self._DateTaskIDToCharacterID[DateTaskID] = CharacterID
              self._DateTaskIDToAppointmentID[DateTaskID] = AppointmentID
            end
            local UnlockTaskIDs = RewardRow.UnlockTaskID
            if type(UnlockTaskIDs) == "table" then
              for _, RawUnlockTaskID in ipairs(UnlockTaskIDs) do
                local UnlockTaskID = tonumber(RawUnlockTaskID) or 0
                if UnlockTaskID > 0 then
                  local CharacterIDs = self._UnlockTaskIDToCharacterIDs[UnlockTaskID]
                  if not CharacterIDs then
                    CharacterIDs = {}
                    self._UnlockTaskIDToCharacterIDs[UnlockTaskID] = CharacterIDs
                  end
                  CharacterIDs[CharacterID] = true
                end
              end
            end
          else
            _SP.Logger.LogWarn("[AffinityInteraction] _BuildDateTaskReverseLookup P_AffinityInteractionReward missing AppointmentID:%d (CharacterID:%d)", AppointmentID, CharacterID)
          end
        end
      end
    end
  end
end

function s_CSM_A_AffinityInteraction:_ResolveAppointmentCharacterUID(EventName, TaskType, TaskID)
  if TaskType ~= self.AppointmentDateTaskType then
    return 0, false
  end
  local CharacterID = self._DateTaskIDToCharacterID[TaskID]
  if not CharacterID then
    return 0, false
  end
  if not self.AffinitySystem then
    _SP.Logger.LogWarn("[AffinityInteraction] %s AffinitySystem is nil TaskID:%d", EventName, TaskID)
    return 0, false
  end
  local AffinityData = self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if not AffinityData or (AffinityData.UniqueID or 0) <= 0 then
    _SP.Logger.LogWarn("[AffinityInteraction] %s AffinityData nil CharacterID:%d TaskID:%d", EventName, CharacterID, TaskID)
    return 0, false
  end
  return AffinityData.UniqueID, true
end

function s_CSM_A_AffinityInteraction:_RefreshAppointmentRedDotByCharacterID(CharacterID)
  if not CharacterID or CharacterID <= 0 then
    return 0
  end
  local AffinityData = self.AffinitySystem and self.AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  local CharacterUID = AffinityData and (AffinityData.UniqueID or 0) or 0
  if CharacterUID <= 0 then
    return 0
  end
  local RedDotSystem = self.ParentSubModule:GetSubModuleSystem("AffinityRedDot")
  if RedDotSystem then
    RedDotSystem:RefreshCharacterRedDot(CharacterUID)
  end
  return CharacterUID
end

function s_CSM_A_AffinityInteraction:_OnUnlockTaskStateChanged(EventName, CharacterIDs, TaskID)
  if type(CharacterIDs) ~= "table" then
    return
  end
  local bTaskStateAvailable = not self:_IsAppointmentTaskStateUnavailable()
  for CharacterID in pairs(CharacterIDs) do
    if type(CharacterID) == "number" and CharacterID > 0 then
      if bTaskStateAvailable and self._AppointmentUnlockCache[CharacterID] then
        self._AppointmentUnlockCache[CharacterID] = nil
      end
      local CharacterUID = self:_RefreshAppointmentRedDotByCharacterID(CharacterID)
      _SP.Logger.LogFormat("[AffinityInteraction] %s UnlockTaskID changed, no appointment event CharacterID:%d CharacterUID:%d TaskID:%d", EventName, CharacterID, CharacterUID, TaskID or 0)
    end
  end
end

function s_CSM_A_AffinityInteraction:_RefreshAppointmentRedDotsForTaskStateChange(EventName, TaskType, TaskID)
  if TaskType ~= self.AppointmentDateTaskType then
    return 0
  end
  if type(self._DateTaskIDToCharacterID) ~= "table" or "table" ~= type(self._UnlockTaskIDToCharacterIDs) then
    _SP.Logger.LogWarn("[AffinityInteraction] %s task reverse lookup is unavailable; rebuild before red-dot refresh TaskID:%s", EventName, tostring(TaskID))
    self:_BuildDateTaskReverseLookup()
  end
  local DateCharacterID = self._DateTaskIDToCharacterID[TaskID or 0]
  local UnlockCharacterIDs = self:_GetUnlockTaskCharacterIDsByTaskID(TaskID, EventName)
  local RefreshedCharacterIDs = {}
  if type(UnlockCharacterIDs) == "table" then
    self:_OnUnlockTaskStateChanged(EventName, UnlockCharacterIDs, TaskID)
    for CharacterID in pairs(UnlockCharacterIDs) do
      if type(CharacterID) == "number" and CharacterID > 0 then
        RefreshedCharacterIDs[CharacterID] = true
      end
    end
  end
  if type(DateCharacterID) == "number" and DateCharacterID > 0 and not RefreshedCharacterIDs[DateCharacterID] then
    self:_RefreshAppointmentRedDotByCharacterID(DateCharacterID)
    RefreshedCharacterIDs[DateCharacterID] = true
  end
  local CharacterCount = 0
  for _ in pairs(RefreshedCharacterIDs) do
    CharacterCount = CharacterCount + 1
  end
  return CharacterCount
end

function s_CSM_A_AffinityInteraction:_OnTaskStart(TaskType, TaskID)
  local CharacterUID, ok = self:_ResolveAppointmentCharacterUID("TaskStart", TaskType or 0, TaskID or 0)
  if not ok then
    local UnlockCharacterIDs = TaskType == self.AppointmentDateTaskType and self:_GetUnlockTaskCharacterIDsByTaskID(TaskID, "TaskStart") or nil
    if UnlockCharacterIDs then
      self:_OnUnlockTaskStateChanged("TaskStart", UnlockCharacterIDs, TaskID)
    end
    return
  end
  _SP.Logger.LogFormat("[AffinityInteraction] TaskStart broadcast OnEnterAppointment CharacterUID:%d TaskID:%d", CharacterUID, TaskID)
  self.OnEnterAppointment:Broadcast(CharacterUID)
  local RedDotSystem = self.ParentSubModule:GetSubModuleSystem("AffinityRedDot")
  if RedDotSystem then
    RedDotSystem:RefreshCharacterRedDot(CharacterUID)
  end
  self.ParentSubModule:TrackDataReport_Affinity_EngagementStart({
    fav_character_id = self._DateTaskIDToCharacterID[TaskID],
    location_id = self._DateTaskIDToAppointmentID[TaskID]
  })
end

function s_CSM_A_AffinityInteraction:_OnTaskFinished(TaskType, TaskID)
  _SP.Logger.LogFormat("[AffinityInteraction] _OnTaskFinished received TaskType:%s TaskID:%s BindID:%s", tostring(TaskType), tostring(TaskID), tostring(self.BindIDTaskFinished))
  local RedDotCharacterCount = self:_RefreshAppointmentRedDotsForTaskStateChange("TaskFinished", TaskType, TaskID)
  _SP.Logger.LogFormat("[AffinityInteraction] _OnTaskFinished red-dot routing complete TaskID:%s CharacterCount:%d", tostring(TaskID), RedDotCharacterCount)
  local CharacterUID, ok = self:_ResolveAppointmentCharacterUID("TaskFinished", TaskType or 0, TaskID or 0)
  if not ok then
    return
  end
  _SP.Logger.LogFormat("[AffinityInteraction] TaskFinished broadcast OnExitAppointment CharacterUID:%d TaskID:%d", CharacterUID, TaskID)
  self.OnExitAppointment:Broadcast(CharacterUID)
  self.ParentSubModule:TrackDataReport_Affinity_EngagementEnd({
    fav_character_id = self._DateTaskIDToCharacterID[TaskID],
    location_id = self._DateTaskIDToAppointmentID[TaskID]
  })
end

function s_CSM_A_AffinityInteraction:_OnTaskReset(TaskType, TaskID, result)
  _SP.Logger.LogFormat("[AffinityInteraction] _OnTaskReset received TaskType:%s TaskID:%s BindID:%s", tostring(TaskType), tostring(TaskID), tostring(self.BindIDTaskReset))
  local RedDotCharacterCount = self:_RefreshAppointmentRedDotsForTaskStateChange("TaskReset", TaskType, TaskID)
  _SP.Logger.LogFormat("[AffinityInteraction] _OnTaskReset red-dot routing complete TaskID:%s CharacterCount:%d", tostring(TaskID), RedDotCharacterCount)
  local CharacterUID, ok = self:_ResolveAppointmentCharacterUID("TaskReset", TaskType or 0, TaskID or 0)
  if not ok then
    return
  end
  _SP.Logger.LogFormat("[AffinityInteraction] TaskReset broadcast OnExitAppointment CharacterUID:%d TaskID:%d", CharacterUID, TaskID)
  self.OnExitAppointment:Broadcast(CharacterUID)
end

function s_CSM_A_AffinityInteraction:_GetUnlockTaskCharacterIDsByTaskID(TaskID, EventName)
  if type(self._UnlockTaskIDToCharacterIDs) ~= "table" then
    _SP.Logger.LogWarn("[AffinityInteraction] %s _UnlockTaskIDToCharacterIDs is unavailable; rebuild reverse lookup TaskID:%s", EventName, tostring(TaskID))
    self:_BuildDateTaskReverseLookup()
  end
  local UnlockTaskIDToCharacterIDs = self._UnlockTaskIDToCharacterIDs
  if type(UnlockTaskIDToCharacterIDs) ~= "table" then
    _SP.Logger.LogError("[AffinityInteraction] %s failed to rebuild _UnlockTaskIDToCharacterIDs TaskID:%s", EventName, tostring(TaskID))
    return nil
  end
  return UnlockTaskIDToCharacterIDs[TaskID or 0]
end

return s_CSM_A_AffinityInteraction
