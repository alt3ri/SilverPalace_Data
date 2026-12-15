local s_CSM_IME_IntelMonsterExposeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IME_IntelMonsterExposeSystem:OnConstruct()
  self.CurrentTrackManualID = nil
  self.RequestedTrackManualID = nil
  self.GoTrackModule = nil
  self.GoTrackHandle = nil
  self.NPCFlow = nil
  self.WorldRegionModule = nil
  self.SplineAllKilledBindID = nil
  self._AllKilledToastFrame = nil
  self.OnTrackTargetChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_IME_IntelMonsterExposeSystem:OnInitialize()
  local EnumConfig = _SP.DataManager.DataEnumTypeConfig
  local GoTrackType = EnumConfig.GoTrackType and EnumConfig.GoTrackType.IntelExpose
  local MapTagType = EnumConfig.MapTagType and EnumConfig.MapTagType.IntelExpose
  local NavType = EnumConfig.NavType and EnumConfig.NavType.IntelExpose
  if not (GoTrackType and MapTagType) or not NavType then
    _SP.Logger.LogError("s_CSM_IME_IntelMonsterExposeSystem:OnInitialize IntelExpose enum is not configured")
    return
  end
  self.NPCFlow = self:GetOtherSubModule("NPCFlow")
  if self.NPCFlow == nil then
    _SP.Logger.LogWarn("s_CSM_IME_IntelMonsterExposeSystem:OnInitialize NPCFlow is nil")
  else
    self.SplineAllKilledBindID = self.NPCFlow:RegisterOnSplineExposeMonsterAllKilled(self, self.OnSplineExposeMonsterAllKilled)
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == self.WorldRegionModule then
    _SP.Logger.LogWarn("s_CSM_IME_IntelMonsterExposeSystem:OnInitialize WorldRegionModule is nil")
  end
  self.GoTrackModule = self:GetOtherSubModule("GoTrack")
  if self.GoTrackModule then
    self.GoTrackHandle = self.GoTrackModule:RequestGoTrackHandle(GoTrackType)
    if self.GoTrackHandle then
      self.GoTrackHandle:AddListenTrackType(MapTagType, NavType)
      self.GoTrackHandle:RegisterOnPreCheckCanTrack(self, self.OnPreCheckCanTrack)
      self.GoTrackHandle:RegisterOnPrepareTrackData(self, self.OnPrepareTrackData)
      self.GoTrackHandle:RegisterOnAssignTrackTarget(self, self.OnAssignTrackTarget)
      self.GoTrackHandle:RegisterOnStartTrackTarget(self, self.OnStartTrackTarget)
      self.GoTrackHandle:RegisterOnCancelTrackTarget(self, self.OnCancelTrackTarget)
      self.GoTrackHandle:RegisterOnAllTargetFinished(self, self.OnAllTargetFinished)
      self.GoTrackHandle:RegisterOnEndGoTrack(self, self.OnEndGoTrack)
    end
  else
    _SP.Logger.LogWarn("s_CSM_IME_IntelMonsterExposeSystem:OnInitialize GoTrack is nil")
  end
end

function s_CSM_IME_IntelMonsterExposeSystem:OnUnInitialize()
  if self.NPCFlow and self.SplineAllKilledBindID then
    self.NPCFlow:UnRegisterOnSplineExposeMonsterAllKilled(self.SplineAllKilledBindID)
  end
  self.SplineAllKilledBindID = nil
  if self.GoTrackModule and self.GoTrackHandle then
    self.GoTrackModule:ReleaseGoTrackHandle(self.GoTrackHandle)
  end
  self.GoTrackHandle = nil
  self.GoTrackModule = nil
  self.NPCFlow = nil
  self.WorldRegionModule = nil
  self.CurrentTrackManualID = nil
  self.RequestedTrackManualID = nil
  self._AllKilledToastFrame = nil
  if self.OnTrackTargetChangedDelegate then
    self.OnTrackTargetChangedDelegate:RemoveAll()
    self.OnTrackTargetChangedDelegate = nil
  end
end

function s_CSM_IME_IntelMonsterExposeSystem:RegisterOnTrackTargetChangedDelegate(LuaObject, Callback, ...)
  return self.OnTrackTargetChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_IME_IntelMonsterExposeSystem:UnRegisterOnTrackTargetChangedDelegate(BindID)
  self.OnTrackTargetChangedDelegate:UnRegister(BindID)
end

function s_CSM_IME_IntelMonsterExposeSystem:GetManualRowList()
  local TableType = self.SubModuleConfig.ManualTableType
  local Table = _SP.DataManager:GetTable(TableType)
  if nil == Table then
    _SP.Logger.LogCfgError("C_IntelCenterMonsterExpose", nil, nil, "s_CSM_IME_IntelMonsterExposeSystem:GetManualRowList table not loaded")
    return {}
  end
  local List = {}
  for _, Row in pairs(Table) do
    table.insert(List, Row)
  end
  return List
end

function s_CSM_IME_IntelMonsterExposeSystem:GetManualRow(ManualID)
  if nil == ManualID then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(self.SubModuleConfig.ManualTableType, ManualID)
end

function s_CSM_IME_IntelMonsterExposeSystem:GetManualName(ManualID)
  local Row = self:GetManualRow(ManualID)
  return Row and Row[self.SubModuleConfig.ManualRowField.Name]
end

function s_CSM_IME_IntelMonsterExposeSystem:GetManualInfo(ManualID)
  local Row = self:GetManualRow(ManualID)
  return Row and Row[self.SubModuleConfig.ManualRowField.Info]
end

function s_CSM_IME_IntelMonsterExposeSystem:IsSplineExposeCompleted(SplineID)
  if nil == SplineID or SplineID <= 0 then
    return false
  end
  local NPCFlow = self.NPCFlow
  if nil == NPCFlow then
    _SP.Logger.LogWarn("s_CSM_IME_IntelMonsterExposeSystem:IsSplineExposeCompleted NPCFlow is nil")
    return false
  end
  if not NPCFlow:IsSplineInEnemyLimitMap(SplineID) then
    return false
  end
  return NPCFlow:IsSplineExposeMonsterAllKilled(SplineID)
end

function s_CSM_IME_IntelMonsterExposeSystem:_IsManualRowCompleted(Row)
  if nil == Row then
    return false
  end
  local Field = self.SubModuleConfig.ManualRowField
  local SplineID = Row[Field.SplineID]
  return self:IsSplineExposeCompleted(SplineID)
end

function s_CSM_IME_IntelMonsterExposeSystem:IsManualRowCompleted(ManualID)
  local Row = self:GetManualRow(ManualID)
  return self:_IsManualRowCompleted(Row)
end

function s_CSM_IME_IntelMonsterExposeSystem:GetUnfinishedManualRowList()
  local UnfinishedList = {}
  local RowList = self:GetManualRowList()
  for _, Row in ipairs(RowList) do
    if not self:_IsManualRowCompleted(Row) then
      table.insert(UnfinishedList, Row)
    end
  end
  return UnfinishedList
end

function s_CSM_IME_IntelMonsterExposeSystem:TryOpenNearestTrack()
  if not self.GoTrackModule or not self.GoTrackHandle then
    _SP.Logger.LogWarn("s_CSM_IME_IntelMonsterExposeSystem:TryOpenNearestTrack GoTrack is not initialized")
    return false
  end
  local SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "GoTrack", {
    IntArgs = {
      self.GoTrackHandle.GoTrackType
    }
  })
  if nil == SwitcherHandle then
    _SP.Logger.LogWarn("s_CSM_IME_IntelMonsterExposeSystem:TryOpenNearestTrack SwitchMutexGroup BigMapPanel failed")
    return false
  end
  return true
end

function s_CSM_IME_IntelMonsterExposeSystem:GetCurrentTrackManualID()
  return self.CurrentTrackManualID
end

function s_CSM_IME_IntelMonsterExposeSystem:ReportTargetMapPoint(ManualID, EventID)
  self:_ReportMapPointEvent(ManualID, EventID, _SP.TrackSystem.Config.SubCategoryType.Target_Map_Point)
end

function s_CSM_IME_IntelMonsterExposeSystem:ReportGotoMapPoint(ManualID, EventID)
  self:_ReportMapPointEvent(ManualID, EventID, _SP.TrackSystem.Config.SubCategoryType.Goto_Map_Point)
end

function s_CSM_IME_IntelMonsterExposeSystem:_ReportMapPointEvent(ManualID, EventID, SubCategory)
  local TrackSystem = _SP.TrackSystem
  if not TrackSystem or nil == EventID or nil == SubCategory then
    return
  end
  local Row = self:GetManualRow(ManualID)
  if nil == Row then
    return
  end
  local TrackConfig = TrackSystem.Config
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.action_id = TrackSystem:UpdateActionID("Intel_Center_Game_Goto_Map_Point")
  EventData.game_id = self.SubModuleConfig.GameplayEntryID
  EventData.monster_id = Row[self.SubModuleConfig.ManualRowField.ID]
  TrackSystem:ActiveFunctionalTrack(EventID, TrackConfig.CategoryType.Intel_Center_Game, SubCategory, EventData)
end

function s_CSM_IME_IntelMonsterExposeSystem:_TryShowAllKilledToast()
  local FrameNumber = UE.USPGameLuaFunctionLibrary.FrameNumber()
  if self._AllKilledToastFrame == FrameNumber then
    return
  end
  self._AllKilledToastFrame = FrameNumber
  self:ShowAllKilledToast()
end

function s_CSM_IME_IntelMonsterExposeSystem:ShowAllKilledToast()
  local ToastTransID = self.SubModuleConfig.AllKilledToastTransID
  if nil == ToastTransID or 0 == ToastTransID then
    _SP.Logger.Log("s_CSM_IME_IntelMonsterExposeSystem:ShowAllKilledToast toast id not configured")
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if nil == Popup then
    _SP.Logger.LogWarn("s_CSM_IME_IntelMonsterExposeSystem:ShowAllKilledToast Popup is nil")
    return
  end
  Popup:ShowToastWidgetByID(ToastTransID)
end

function s_CSM_IME_IntelMonsterExposeSystem:OnPreCheckCanTrack(PreCheckContext)
  local bCanTrack = #self:GetUnfinishedManualRowList() > 0
  PreCheckContext.bCanTrack = bCanTrack
  if not bCanTrack then
    self:_TryShowAllKilledToast()
  end
end

function s_CSM_IME_IntelMonsterExposeSystem:OnPrepareTrackData(PrepareContext)
  self.RequestedTrackManualID = not self.RequestedTrackManualID and PrepareContext.ExtraParam and PrepareContext.ExtraParam[1]
  local Field = self.SubModuleConfig.ManualRowField
  for _, Row in ipairs(self:GetUnfinishedManualRowList()) do
    local Position = Row[Field.Position]
    if nil == Position or nil == Position.x or nil == Position.y then
      _SP.Logger.LogCfgError("C_IntelCenterMonsterExpose", Row[Field.ID], Field.Position, "s_CSM_IME_IntelMonsterExposeSystem:OnPrepareTrackData Position or XY is missing")
    else
      local TrackParam = self.GoTrackHandle:GetTrackParam()
      TrackParam.TargetID = Row[Field.ID]
      TrackParam.LocationX = Position.x
      TrackParam.LocationY = Position.y
      TrackParam.LocationZ = Position.z or 0
      TrackParam.IconID = Row[Field.MapIconID] or 0
      TrackParam.MapTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.IntelExpose
      TrackParam.NavType = _SP.DataManager.DataEnumTypeConfig.NavType.IntelExpose
      TrackParam.SubRegionID = self.NPCFlow and Row[Field.SplineID] and self.NPCFlow:GetSubRegionIDBySplineID(Row[Field.SplineID]) or 0
      TrackParam.WorldID = self.WorldRegionModule:GetWorldID(TrackParam.SubRegionID)
      if Row[Field.Range] and Row[Field.Range] > 0 then
        TrackParam.NavRange = Row[Field.Range]
      end
      self.GoTrackHandle:SetTrackTarget(TrackParam)
    end
  end
end

function s_CSM_IME_IntelMonsterExposeSystem:OnAssignTrackTarget(AssignContext)
  local TargetID = self.RequestedTrackManualID
  self.RequestedTrackManualID = nil
  local RequestedRow = TargetID and self:GetManualRow(TargetID)
  if RequestedRow and not self:_IsManualRowCompleted(RequestedRow) then
    AssignContext:AddAssignTargetID(_SP.DataManager.DataEnumTypeConfig.MapTagType.IntelExpose, TargetID)
    return
  end
  TargetID = self.GoTrackHandle:CalcNearestTargetToPlayer(_SP.DataManager.DataEnumTypeConfig.MapTagType.IntelExpose)
  if TargetID then
    AssignContext:AddAssignTargetID(_SP.DataManager.DataEnumTypeConfig.MapTagType.IntelExpose, TargetID)
  end
end

function s_CSM_IME_IntelMonsterExposeSystem:OnStartTrackTarget(_, TargetID)
  self.CurrentTrackManualID = TargetID
  if self.OnTrackTargetChangedDelegate then
    self.OnTrackTargetChangedDelegate:Broadcast(TargetID)
  end
end

function s_CSM_IME_IntelMonsterExposeSystem:OnCancelTrackTarget(_, TargetID)
  if self.CurrentTrackManualID == TargetID then
    self.CurrentTrackManualID = nil
    if self.OnTrackTargetChangedDelegate then
      self.OnTrackTargetChangedDelegate:Broadcast(nil)
    end
  end
end

function s_CSM_IME_IntelMonsterExposeSystem:OnAllTargetFinished()
  self.CurrentTrackManualID = nil
  self:ShowAllKilledToast()
end

function s_CSM_IME_IntelMonsterExposeSystem:OnEndGoTrack()
  self.RequestedTrackManualID = nil
end

function s_CSM_IME_IntelMonsterExposeSystem:OnSplineExposeMonsterAllKilled(SplineID)
  if not SplineID or not self.GoTrackHandle then
    return
  end
  local Field = self.SubModuleConfig.ManualRowField
  local MapTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.IntelExpose
  for _, Row in ipairs(self:GetManualRowList()) do
    if Row[Field.SplineID] == SplineID then
      self.GoTrackHandle:FinishTarget(MapTagType, Row[Field.ID])
      return
    end
  end
end

return s_CSM_IME_IntelMonsterExposeSystem
