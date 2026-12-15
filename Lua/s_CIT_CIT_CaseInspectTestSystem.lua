local s_CIT_CIT_CaseInspectTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DEBUG_START_DELAY = 3.0
local DEBUG_ENVIRONMENT_WAIT_TIMEOUT = 15.0

function s_CIT_CIT_CaseInspectTestSystem:OnConstruct()
  self.CaseInspectSystem = self.ParentSubModule:GetOtherSubModule("CaseInspectModule")
  self.DebugSubLevelHandles = {}
  self.DebugTargetSubLevelIDs = {}
  self.DebugEnvironmentRequestID = 0
  self.DebugEnvironmentWaitElapsedTime = 0
  self.DebugTargetMapID = 0
  self.DebugAppliedPresetTOD = 0
  self.DebugBasePresetTOD = 0
  self.bDebugOwnsPresetTOD = false
  self.bDebugTODReady = true
  self.bDebugEnvironmentPending = false
  self.bStartDelayElapsed = false
  self.bCaseInspectStarted = false
  local CaseInspectDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseInspectTestDebugTable)
  if nil ~= CaseInspectDebugTable and nil ~= CaseInspectDebugTable[1] then
    self.CaseInspectID = CaseInspectDebugTable[1].CaseInspectID
    self.TargetMapID = CaseInspectDebugTable[1].TargetMapID
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CIT_CIT_CaseInspectTestSystem:OnInitialize()
  self.TODModule = self.ParentSubModule:GetOtherSubModule("TODModule")
  self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if self.CaseInspectID ~= nil then
    self.CaseInspectSystem:LoadCaseInspectInstance(self.CaseInspectID)
  end
  if type(self.TargetMapID) == "number" and self.TargetMapID > 0 then
    if self:IsSceneCaseInspect() then
      if not self:DebugApplySceneMapEnvironment(self.TargetMapID) then
        _SP.Logger.LogWarn(string.format("s_CIT_CIT_CaseInspectTestSystem:OnInitialize, failed to apply TargetMapID=%s", tostring(self.TargetMapID)))
      end
    else
      _SP.Logger.Log(string.format("s_CIT_CIT_CaseInspectTestSystem:OnInitialize, ignore TargetMapID=%s for non-Scene CaseInspectID=%s", tostring(self.TargetMapID), tostring(self.CaseInspectID)))
    end
  end
end

function s_CIT_CIT_CaseInspectTestSystem:OnActive(WaitingList)
  if self.StartTimer ~= nil then
    self.StartTimer:UnBind()
  end
  self.bStartDelayElapsed = false
  self.StartTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.StartTimer:Bind(self, self.OnStartTimer)
  self.StartTimer:Start(false, DEBUG_START_DELAY)
end

function s_CIT_CIT_CaseInspectTestSystem:OnCoreTick(DeltaTime)
  if self.StartTimer ~= nil then
    self.StartTimer:TickEvent(DeltaTime)
  end
  if self.bDebugEnvironmentPending then
    self.DebugEnvironmentWaitElapsedTime = self.DebugEnvironmentWaitElapsedTime + DeltaTime
    local PendingReason = self:GetDebugEnvironmentPendingReason()
    if "" == PendingReason then
      self.bDebugEnvironmentPending = false
      _SP.Logger.Log(string.format("s_CIT_CIT_CaseInspectTestSystem:OnCoreTick, map environment ready, MapID=%s, Elapsed=%.2f", tostring(self.DebugTargetMapID), self.DebugEnvironmentWaitElapsedTime))
    elseif self.DebugEnvironmentWaitElapsedTime >= DEBUG_ENVIRONMENT_WAIT_TIMEOUT then
      self.bDebugEnvironmentPending = false
      _SP.Logger.LogWarn(string.format("s_CIT_CIT_CaseInspectTestSystem:OnCoreTick, map environment wait timeout, MapID=%s, Timeout=%.2f, Pending=%s", tostring(self.DebugTargetMapID), DEBUG_ENVIRONMENT_WAIT_TIMEOUT, PendingReason))
    end
  end
  self:TryStartCaseInspectForDebug()
end

function s_CIT_CIT_CaseInspectTestSystem:OnStartTimer()
  self.bStartDelayElapsed = true
  if self.StartTimer ~= nil then
    self.StartTimer:UnBind()
    self.StartTimer = nil
  end
  self:TryStartCaseInspectForDebug()
end

function s_CIT_CIT_CaseInspectTestSystem:TryStartCaseInspectForDebug()
  if not (not self.bCaseInspectStarted and self.bStartDelayElapsed) or self.bDebugEnvironmentPending then
    return
  end
  if self.CaseInspectID ~= nil and nil ~= self.CaseInspectSystem then
    self.bCaseInspectStarted = true
    _SP.Logger.Log(string.format("s_CIT_CIT_CaseInspectTestSystem:TryStartCaseInspectForDebug, CaseInspectID=%s, TargetMapID=%s", tostring(self.CaseInspectID), tostring(self.TargetMapID)))
    _SP.WorldStateSystem:OnLittleGameStart()
    self.CaseInspectSystem:StartCaseInspectForDebug(self.CaseInspectID)
  end
end

function s_CIT_CIT_CaseInspectTestSystem:IsSceneCaseInspect()
  if self.CaseInspectID == nil then
    return false
  end
  local CaseInspectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseInspectTable)
  local TemplateData = CaseInspectTable and CaseInspectTable[self.CaseInspectID]
  return nil ~= TemplateData and TemplateData.Type == _SP.DataManager.DataEnumTypeConfig.CaseInspectType.Scene
end

function s_CIT_CIT_CaseInspectTestSystem:GetDebugTODSystem()
  return self.TODModule and self.TODModule.SubSystems and self.TODModule.SubSystems.TODSystem
end

function s_CIT_CIT_CaseInspectTestSystem:GetCurrentDebugTODPreset()
  local TODSystem = self:GetDebugTODSystem()
  if nil == TODSystem then
    return 0
  end
  local PresetTOD = TODSystem.TODPresetID or 0
  if PresetTOD <= 0 then
    PresetTOD = TODSystem.TODMapPresetID or 0
  end
  return PresetTOD
end

function s_CIT_CIT_CaseInspectTestSystem:ReleaseDebugTODOwnership()
  self.DebugAppliedPresetTOD = 0
  self.DebugBasePresetTOD = 0
  self.bDebugOwnsPresetTOD = false
end

function s_CIT_CIT_CaseInspectTestSystem:UnloadDebugSubLevels()
  if self.WorldRegionModule ~= nil then
    for _, LoadHandle in ipairs(self.DebugSubLevelHandles) do
      self.WorldRegionModule:UnloadSubLevelDynamic(LoadHandle)
    end
  end
  self.DebugSubLevelHandles = {}
  self.DebugTargetSubLevelIDs = {}
end

function s_CIT_CIT_CaseInspectTestSystem:BeginDebugEnvironmentRequest()
  self.DebugEnvironmentRequestID = self.DebugEnvironmentRequestID + 1
  self:UnloadDebugSubLevels()
  self.DebugEnvironmentWaitElapsedTime = 0
  self.bDebugTODReady = true
  self.bDebugEnvironmentPending = false
  return self.DebugEnvironmentRequestID
end

function s_CIT_CIT_CaseInspectTestSystem:RestoreDebugTOD(RequestID)
  if not self.bDebugOwnsPresetTOD then
    self.bDebugTODReady = true
    return
  end
  local TODSystem = self:GetDebugTODSystem()
  if self.TODModule == nil or nil == TODSystem then
    self:ReleaseDebugTODOwnership()
    self.bDebugTODReady = true
    return
  end
  local AppliedPresetTOD = self.DebugAppliedPresetTOD
  local CurrentPresetTOD = TODSystem.TODPresetID or 0
  if AppliedPresetTOD <= 0 or CurrentPresetTOD ~= AppliedPresetTOD then
    self:ReleaseDebugTODOwnership()
    self.bDebugTODReady = true
    return
  end
  local BasePresetTOD = self.DebugBasePresetTOD
  if BasePresetTOD <= 0 then
    self.TODModule:RemoveTODByPresetID(AppliedPresetTOD)
    if (TODSystem.TODPresetID or 0) == AppliedPresetTOD then
      self.bDebugTODReady = false
      _SP.Logger.LogWarn(string.format("s_CIT_CIT_CaseInspectTestSystem:RestoreDebugTOD, failed to remove PresetTOD=%d", AppliedPresetTOD))
    else
      self:ReleaseDebugTODOwnership()
      self.bDebugTODReady = true
    end
    return
  end
  if BasePresetTOD == CurrentPresetTOD then
    self:ReleaseDebugTODOwnership()
    self.bDebugTODReady = true
    return
  end
  self.bDebugTODReady = false
  self.TODModule:PreloadTODByPreset(BasePresetTOD, function()
    if self.DebugEnvironmentRequestID ~= RequestID then
      return
    end
    local CurrentTODSystem = self:GetDebugTODSystem()
    if nil == CurrentTODSystem or (CurrentTODSystem.TODPresetID or 0) ~= AppliedPresetTOD then
      self:ReleaseDebugTODOwnership()
      self.bDebugTODReady = true
      return
    end
    self.TODModule:SetTODByPreset(BasePresetTOD)
    if self:GetCurrentDebugTODPreset() == BasePresetTOD then
      self:ReleaseDebugTODOwnership()
      self.bDebugTODReady = true
      _SP.Logger.Log(string.format("s_CIT_CIT_CaseInspectTestSystem:RestoreDebugTOD, restored PresetTOD=%d", BasePresetTOD))
    else
      _SP.Logger.LogWarn(string.format("s_CIT_CIT_CaseInspectTestSystem:RestoreDebugTOD, failed to restore PresetTOD=%d", BasePresetTOD))
    end
  end)
end

function s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment(MapID)
  if not self:IsSceneCaseInspect() then
    self:DebugClearMapEnvironment()
    _SP.Logger.LogWarn(string.format("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, CaseInspectID=%s is not Scene", tostring(self.CaseInspectID)))
    return false
  end
  if type(MapID) ~= "number" or MapID <= 0 then
    self:DebugClearMapEnvironment()
    _SP.Logger.LogWarn(string.format("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, invalid MapID=%s", tostring(MapID)))
    return false
  end
  if self.WorldRegionModule == nil then
    self:DebugClearMapEnvironment()
    _SP.Logger.LogWarn("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, WorldRegionModule is invalid")
    return false
  end
  local MapData = self.WorldRegionModule:GetMapDataForID(MapID)
  if nil == MapData then
    self:DebugClearMapEnvironment()
    _SP.Logger.LogWarn(string.format("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, MapData is missing, MapID=%d", MapID))
    return false
  end
  local LevelStreamingManager = self.WorldRegionModule.SubSystems and self.WorldRegionModule.SubSystems.LevelStreamingManager
  if nil == LevelStreamingManager then
    self:DebugClearMapEnvironment()
    _SP.Logger.LogWarn("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, LevelStreamingManager is invalid")
    return false
  end
  local PresetTOD = MapData.PresetTOD or 0
  if PresetTOD > 0 and nil == self:GetDebugTODSystem() then
    self:DebugClearMapEnvironment()
    _SP.Logger.LogWarn("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, TODModule is invalid")
    return false
  end
  local RequestID = self:BeginDebugEnvironmentRequest()
  self.DebugTargetMapID = MapID
  for _, SubLevelID in ipairs(MapData.SubLevelIDs or {}) do
    local ExistingLoadInstance = LevelStreamingManager:GetLoadInstanceByID(SubLevelID)
    local LoadHandle = self.WorldRegionModule:LoadSubLevelDynamicByID(SubLevelID)
    if nil == LoadHandle then
      _SP.Logger.LogWarn(string.format("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, failed to load SubLevelID=%s, MapID=%d", tostring(SubLevelID), MapID))
      self:DebugClearMapEnvironment()
      return false
    end
    self.DebugTargetSubLevelIDs[#self.DebugTargetSubLevelIDs + 1] = SubLevelID
    if nil == ExistingLoadInstance then
      self.DebugSubLevelHandles[#self.DebugSubLevelHandles + 1] = LoadHandle
    end
  end
  local CurrentPresetTOD = self:GetCurrentDebugTODPreset()
  if PresetTOD > 0 and CurrentPresetTOD ~= PresetTOD then
    if not self.bDebugOwnsPresetTOD then
      self.DebugBasePresetTOD = CurrentPresetTOD
      self.bDebugOwnsPresetTOD = true
    end
    self.bDebugTODReady = false
    self.TODModule:PreloadTODByPreset(PresetTOD, function()
      if self.DebugEnvironmentRequestID ~= RequestID then
        return
      end
      self.TODModule:SetTODByPreset(PresetTOD)
      if self:GetCurrentDebugTODPreset() == PresetTOD then
        self.DebugAppliedPresetTOD = PresetTOD
        self.bDebugTODReady = true
        _SP.Logger.Log(string.format("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, TOD ready, MapID=%d, PresetTOD=%d", MapID, PresetTOD))
      else
        _SP.Logger.LogWarn(string.format("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, failed to set PresetTOD=%d, MapID=%d", PresetTOD, MapID))
      end
    end)
  elseif PresetTOD <= 0 then
    self:RestoreDebugTOD(RequestID)
  else
    self.DebugAppliedPresetTOD = PresetTOD
    self.bDebugTODReady = true
    if self.bDebugOwnsPresetTOD and PresetTOD == self.DebugBasePresetTOD then
      self:ReleaseDebugTODOwnership()
    end
  end
  local PendingReason = self:GetDebugEnvironmentPendingReason()
  self.bDebugEnvironmentPending = "" ~= PendingReason
  _SP.Logger.Log(string.format("s_CIT_CIT_CaseInspectTestSystem:DebugApplySceneMapEnvironment, MapID=%d, PresetTOD=%d, SubLevelCount=%d, Pending=%s", MapID, PresetTOD, #self.DebugTargetSubLevelIDs, "" == PendingReason and "none" or PendingReason))
  return true
end

function s_CIT_CIT_CaseInspectTestSystem:GetDebugEnvironmentPendingReason()
  local PendingItems = {}
  if not self.bDebugTODReady then
    PendingItems[#PendingItems + 1] = "TOD"
  end
  local LevelStreamingManager = self.WorldRegionModule and self.WorldRegionModule.SubSystems and self.WorldRegionModule.SubSystems.LevelStreamingManager
  if #self.DebugTargetSubLevelIDs > 0 and nil == LevelStreamingManager then
    PendingItems[#PendingItems + 1] = "LevelStreamingManager"
  elseif nil ~= LevelStreamingManager then
    for _, SubLevelID in ipairs(self.DebugTargetSubLevelIDs) do
      local LoadInstance = LevelStreamingManager:GetLoadInstanceByID(SubLevelID)
      if nil == LoadInstance or not LoadInstance.bIsLoaded then
        PendingItems[#PendingItems + 1] = string.format("SubLevel:%s", tostring(SubLevelID))
      end
    end
  end
  return table.concat(PendingItems, ",")
end

function s_CIT_CIT_CaseInspectTestSystem:DebugClearMapEnvironment()
  local RequestID = self:BeginDebugEnvironmentRequest()
  self.DebugTargetMapID = 0
  self:RestoreDebugTOD(RequestID)
end

function s_CIT_CIT_CaseInspectTestSystem:OnUnInitialize()
  self.DebugEnvironmentRequestID = self.DebugEnvironmentRequestID + 1
  self.bDebugEnvironmentPending = false
  self:UnloadDebugSubLevels()
  self:ReleaseDebugTODOwnership()
  if self.StartTimer ~= nil then
    self.StartTimer:UnBind()
    self.StartTimer = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

return s_CIT_CIT_CaseInspectTestSystem
