local s_WP_WM_WantedMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WM_WantedMap:OnConstruct()
  self.WantedMapFlowData = {
    CurStep = 0,
    TotalStepCount = 0,
    StepList = {}
  }
  self.EventID2StepData = {}
  self:InitTempMembers()
end

function s_WP_WM_WantedMap:OnInitialize()
  self.WantedModule = self:GetOtherSubModule("WantedPosterGameplay")
  if not self.WantedModule then
    _SP.Logger.LogError("s_WP_WM_WantedMap:OnInitialize Failed to get WantedPosterGameplay submodule")
  else
    self.EWantedStepStatus = self.ParentSubModule.SubModuleConfig.WantedStepStatus
    self.Bind_StepUpdate = self.WantedModule:RegisterStepUpdateEvent(self, self.OnUpdateWantedStep)
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if not self.WorldRegionModule then
    _SP.Logger.LogError("s_WP_WM_WantedMap:OnInitialize Failed to get WorldRegionModule submodule")
  end
  local MapModule = self:GetOtherSubModule("MapSubModule")
  if not MapModule then
    _SP.Logger.LogError("s_WP_WM_WantedMap:OnInitialize Failed to get MapSubModule")
  else
    self.MapSys = MapModule.SubSystems.Map
    self.MapSys:SetMapLayerFilter(_SP.DataManager.DataEnumTypeConfig.MapFilterType.WantedPoster)
  end
  self.GamepadFocusSpeed = math.floor(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "MapFocusMoveSpeed"))
  self:InitWantedMapData()
end

function s_WP_WM_WantedMap:OnUnInitialize()
  self.GamepadFocusSpeed = nil
  if self.Bind_StepUpdate then
    self.WantedModule:UnregisterStepUpdateEvent(self.Bind_StepUpdate)
    self.Bind_StepUpdate = nil
  end
end

function s_WP_WM_WantedMap:InitConfigTable(RouteID)
  self.WantedRoutePointCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterRouteTable)
  self.WantedEventCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterEventTable)
  self.WantedMapEventIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WantedPosterMapEventIcon)
  self.WantedProcessTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterProcessTable)
  self.Route2ProcessIDs = {}
  for _, ProcessCfg in pairs(self.WantedProcessTable) do
    if ProcessCfg.RouteID == RouteID then
      if not self.Route2ProcessIDs[ProcessCfg.RouteID] then
        self.Route2ProcessIDs[ProcessCfg.RouteID] = {}
      end
      table.insert(self.Route2ProcessIDs[ProcessCfg.RouteID], ProcessCfg.ID)
    end
  end
end

function s_WP_WM_WantedMap:InitTempMembers()
  self.TempPos = UE.FVector(0, 0, 0)
  self.TempMapPos = UE.FVector2D(0, 0)
  self.TempRotator = UE.FRotator(0, 0, 0)
end

function s_WP_WM_WantedMap:InitWantedMapData()
  if not (self.WantedModule and self.MapSys) or not self.WorldRegionModule then
    return
  end
  local WantedStepInfo = self.WantedModule:GetWantedStepInfo()
  if not WantedStepInfo then
    _SP.Logger.LogError("s_WP_WM_WantedMap:InitWantedMapData Failed to get WantedStepInfo")
    return
  end
  if not WantedStepInfo.CurrentStepInfo then
    _SP.Logger.LogError("s_WP_WM_WantedMap:InitWantedMapData CurrentStepInfo is nil")
    return
  end
  local RouteID = WantedStepInfo.RouterID
  self:InitConfigTable(RouteID)
  local RouteProcessIDs = self.Route2ProcessIDs[RouteID]
  if not RouteProcessIDs then
    _SP.Logger.LogError("s_WP_WM_WantedMap:InitWantedMapData RouteID %d has no ProcessIDs", RouteID)
    return
  end
  self.WorldID = self.WorldRegionModule:GetCurrentWorldID()
  self.WantedMapFlowData.RouteID = RouteID
  self.WantedMapFlowData.TotalStepCount = WantedStepInfo.TotalStepProcess
  self.WantedMapFlowData.StepList = {}
  for _, ProcessID in ipairs(RouteProcessIDs) do
    local ProcessCfg = self.WantedProcessTable[ProcessID]
    local Step = ProcessCfg.StepCount
    if not self.WantedMapFlowData.StepList[Step] then
      local StepData = {
        Step = Step,
        Status = self.EWantedStepStatus.ENM_None,
        DisplayEventType = ProcessCfg.WantedEventType,
        Events = {}
      }
      self.WantedMapFlowData.StepList[Step] = StepData
    else
      self.WantedMapFlowData.StepList[Step].DisplayEventType = _SP.DataManager.DataEnumTypeConfig.WantedEventType.Branch
    end
  end
  for _, StepInfo in ipairs(self.WantedMapFlowData.StepList) do
    for _, Event in ipairs(StepInfo.Events) do
      self:SetTagToMap(Event)
    end
  end
end

function s_WP_WM_WantedMap:HandleCurrentStep(NewCurStepInfo)
  if self.WantedMapFlowData.CurStep == NewCurStepInfo.Step then
    local CurStepInfo = self.WantedMapFlowData.StepList[NewCurStepInfo.Step]
    if not CurStepInfo then
      _SP.Logger.LogError("s_WP_WM_WantedMap:HandleCurrentStep CurStepInfo not found, Step: %q, StepListLen: %q", NewCurStepInfo.Step, #self.WantedMapFlowData.StepList)
      return
    end
    local RemoveEvents = {}
    for _, Event in ipairs(CurStepInfo.Events) do
      local Found = false
      for _, NewEvent in ipairs(NewCurStepInfo.EventInfoList) do
        if Event.EventID == NewEvent.EventID then
          Found = true
          break
        end
      end
      if not Found then
        table.insert(RemoveEvents, Event)
      end
    end
    for _, RemoveEvent in ipairs(RemoveEvents) do
      self:RemoveEventFromStep(CurStepInfo, RemoveEvent.EventID)
    end
    if CurStepInfo.Status ~= NewCurStepInfo.Status then
      CurStepInfo.Status = NewCurStepInfo.Status
      for _, Event in ipairs(CurStepInfo.Events) do
        self.ParentSubModule.EventStatusUpdateDelegate:Broadcast(Event.EventID, CurStepInfo.Status)
      end
      self:UpdateStepEventType(CurStepInfo)
    end
    return
  end
  local OldStep = self.WantedMapFlowData.CurStep
  self.WantedMapFlowData.CurStep = NewCurStepInfo.Step
  self:RemoveOldEventTrack(OldStep)
  local StepInfo = self.WantedMapFlowData.StepList[NewCurStepInfo.Step]
  if not StepInfo then
    _SP.Logger.LogError("s_WP_WM_WantedMap:HandleCurrentStep StepInfo not found, Step: %q, StepListLen: %q", NewCurStepInfo.Step, #self.WantedMapFlowData.StepList)
    return
  end
  StepInfo.Status = NewCurStepInfo.Status
  for _, Event in ipairs(NewCurStepInfo.EventInfoList) do
    self:AddEventToStep(StepInfo, {
      EventID = Event.EventID,
      ProcessID = Event.ProcessID
    })
  end
  self:UpdateStepEventType(StepInfo)
  for _, Event in ipairs(StepInfo.Events) do
    self:SetTagToMap(Event)
    if StepInfo.Status ~= self.EWantedStepStatus.ENM_AWARD_FINISHED then
      self.MapSys:SetTrackTag(_SP.DataManager.DataEnumTypeConfig.MapTrackType.Task, self.WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.WantedNPC, Event.EventID)
    end
  end
end

function s_WP_WM_WantedMap:UpdateStepEventType(StepInfo)
  if StepInfo.Status >= self.EWantedStepStatus.ENM_SELECT_EVENT then
    local Event = StepInfo.Events[1]
    if Event then
      local ProcessCfg = self.WantedProcessTable[Event.ProcessID]
      StepInfo.DisplayEventType = ProcessCfg.WantedEventType
    end
  end
end

function s_WP_WM_WantedMap:RemoveOldEventTrack(OldStep)
  local LastStepInfo = self.WantedMapFlowData.StepList[OldStep]
  if LastStepInfo then
    for _, Event in ipairs(LastStepInfo.Events) do
      self.MapSys:RemoveTrackTag(self.WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.WantedNPC, Event.EventID)
    end
  end
end

function s_WP_WM_WantedMap:SetTagToMap(Event)
  local EventCfg = self.WantedEventCfgTable[Event.EventID]
  if not EventCfg then
    _SP.Logger.LogError("s_WP_WM_WantedMap:InitWantedMapData EventCfg not found, EventID: %d", Event.EventID)
    return
  end
  local EventType = EventCfg.WantedEventType
  local IconCfg = self.WantedMapEventIconTable[EventType]
  if not IconCfg then
    _SP.Logger.LogError("s_WP_WM_WantedMap:SetTagToMap IconCfg not found, EventType: %d", EventType)
    return
  end
  local Param = self.MapSys:GetTagParam()
  Param.LocationX = EventCfg.Position.x
  Param.LocationY = EventCfg.Position.y
  Param.LocationZ = EventCfg.Position.z
  Param.IconPath = IconCfg.Normal_IconPath
  self.MapSys:SetTagData(self.WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.WantedNPC, Event.EventID, Param)
end

function s_WP_WM_WantedMap:OnUpdateWantedStep(CurrentStepInfo)
  self:HandleCurrentStep(CurrentStepInfo)
end

function s_WP_WM_WantedMap:AddEventToStep(StepInfo, Event)
  table.insert(StepInfo.Events, Event)
  self.EventID2StepData[Event.EventID] = StepInfo
end

function s_WP_WM_WantedMap:RemoveEventFromStep(StepInfo, EventID)
  for i = #StepInfo.Events, 1, -1 do
    if StepInfo.Events[i].EventID == EventID then
      table.remove(StepInfo.Events, i)
      self.MapSys:RemoveTagData(self.WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.WantedNPC, EventID, true)
      break
    end
  end
  self.EventID2StepData[EventID] = nil
end

function s_WP_WM_WantedMap:GetEventStatus(EventID)
  local StepData = self.EventID2StepData[EventID]
  if not StepData then
    _SP.Logger.LogError("s_WP_WM_WantedMap:GetEventStatus EventID not found in EventID2StepData, EventID: %q", EventID)
    return self.EWantedStepStatus.ENM_START
  end
  return StepData.Status
end

function s_WP_WM_WantedMap:GetFlowData()
  return self.WantedMapFlowData
end

function s_WP_WM_WantedMap:GetStartPointMapPosAndAngle(MapStatus)
  local Cfg = self.WantedRoutePointCfgTable[self.WantedMapFlowData.RouteID]
  self.TempMapPos.X, self.TempMapPos.Y = MapStatus:PosWorldToMap(Cfg.BirthPos.x, Cfg.BirthPos.y)
  self.TempRotator.Roll, self.TempRotator.Pitch, self.TempRotator.Yaw = Cfg.BirthRotation.roll, Cfg.BirthRotation.pitch, Cfg.BirthRotation.yaw
  local ForwardVec = UE.UKismetMathLibrary.Conv_RotatorToVector(self.TempRotator)
  local Radians = UE.UKismetMathLibrary.Vector_HeadingAngle(ForwardVec)
  local TargetAngle = UE.UKismetMathLibrary.RadiansToDegrees(Radians)
  return self.TempMapPos, TargetAngle
end

return s_WP_WM_WantedMap
