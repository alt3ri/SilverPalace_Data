local lt_Common_MUI_IndoorUIMgr = {}
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local GroupCandidateMap = {}
local GroupCandidateDistSqrMap = {}
local ValidIndoorMap = {}
local TargetIndoorMap = {}

function lt_Common_MUI_IndoorUIMgr:OnConstruct(MapViewMgr, MapType)
  self.MapViewMgr = MapViewMgr
  self.MapView = MapViewMgr.MapView
  self.MapSys = MapViewMgr.MapSys
  self.MapType = MapType
  self.MapUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("MapUISubModule")
  self.BindID_FloorLoadFinish = self.MapUIModule.Delegate_FloorLoadFinish:Register(self, self.OnFloorLoadFinish)
  self.IndoorModule = _SP.ModuleManager.CurrentModule:GetSubModule("IndoorModule")
  self.RoleManager = _SP.ModuleManager.CurrentModule:GetSubModule("RoleManager")
  self.WorldRegionModule = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  self.IndoorCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IndoorTable)
  self.bInited = false
  self.CurrentShowIndoorID = nil
  self.CurrentShowFloorID = nil
  self.TabIndoorIDList = {}
  self.ShowFloorNum = nil
  self.IndoorViewRatio = self.MapViewMgr.MapSys.IndoorViewRatio
  self.CheckInterval = 0.4
  self.CheckAccTime = 0
  self.bNeedCheckUpdate = false
  self.IndoorTags = {}
  self.TagsInFloor = {}
  self.IndoorMaxAlpha = self:GetIndoorMaxAlpha()
  self.CacheEntryFloorId = nil
  self.CacheLeaveFloorId = nil
  self.bIndoorInit = false
  self.ViewBox = _SP.BaseType.AABB2D:new()
  self.TagBox = _SP.BaseType.AABB2D:new()
end

function lt_Common_MUI_IndoorUIMgr:OnDestroy()
  if self.BindID_FloorLoadFinish then
    self.MapUIModule.Delegate_FloorLoadFinish:UnRegister(self.BindID_FloorLoadFinish)
    self.BindID_FloorLoadFinish = nil
  end
end

function lt_Common_MUI_IndoorUIMgr:FocusPlayerIndoorFloor()
  local CurrentFloorID = self.IndoorModule and self.IndoorModule:GetCurrentFloorID()
  if not CurrentFloorID then
    self:CloseIndoor(false)
    return
  end
  if self.CurrentShowFloorID == CurrentFloorID then
    return
  end
  local IndoorID = self.IndoorModule:GetIndoorIDByFloorID(CurrentFloorID)
  if not IndoorID then
    return
  end
  self.bNeedFocusPlayer = true
  if self.IndoorTags[IndoorID] then
    self:AddIndoorIDToTab(IndoorID, CurrentFloorID)
  else
    self.CacheEntryFloorId = CurrentFloorID
    self.CacheLeaveFloorId = nil
    self.bIndoorInit = false
  end
end

function lt_Common_MUI_IndoorUIMgr:AddIndoorTag(IndoorID, IconObject)
  self.IndoorTags[IndoorID] = IconObject
  if not self.CacheEntryFloorId and not self.CacheLeaveFloorId then
    return
  end
  local EnterIndoorID = self.CacheEntryFloorId and self.IndoorModule:GetIndoorIDByFloorID(self.CacheEntryFloorId) or nil
  local LeaveIndoorID = self.CacheLeaveFloorId and self.IndoorModule:GetIndoorIDByFloorID(self.CacheLeaveFloorId) or nil
  if self.CacheEntryFloorId and EnterIndoorID ~= IndoorID or self.CacheLeaveFloorId and LeaveIndoorID ~= IndoorID then
    return
  end
  if self.MapType == BigMapEnum and self.CacheEntryFloorId then
    self:AddIndoorIDToTab(IndoorID, self.CacheEntryFloorId)
  else
    self:OnMiniMapIndoorChange(self.CacheEntryFloorId, self.CacheLeaveFloorId, self.bIndoorInit)
  end
  self.CacheEntryFloorId = nil
  self.CacheLeaveFloorId = nil
  self.bIndoorInit = false
end

function lt_Common_MUI_IndoorUIMgr:RemoveIndoorTag(IndoorID)
  self.IndoorTags[IndoorID] = nil
  if self.MapType == BigMapEnum then
    local bHadTab = self:HasIndoorTab()
    self:CloseIndoor(true, nil, IndoorID)
    if bHadTab and not self:HasIndoorTab() then
      self:CloseIndoorTab()
    end
  else
    self:CheckAndUpdateIndoor()
  end
end

function lt_Common_MUI_IndoorUIMgr:AddTagInFloor(IndoorID, IconObject)
  if not self.TagsInFloor[IndoorID] then
    self.TagsInFloor[IndoorID] = {}
  end
  self.TagsInFloor[IndoorID][IconObject.TagInfoWrap.TagInfo.TagSign] = IconObject
end

function lt_Common_MUI_IndoorUIMgr:RemoveTagInFloor(IndoorID, IconObject)
  if not self.TagsInFloor[IndoorID] then
    return
  end
  self.TagsInFloor[IndoorID][IconObject.TagInfoWrap.TagInfo.TagSign] = nil
end

function lt_Common_MUI_IndoorUIMgr:OnTick(DeltaTime, ViewSize, bNeedRefreshTag)
  if not self.IndoorModule then
    return
  end
  if not self.bInited then
    self:TryInitMapIndoorStatus()
  end
  if self.MapType == BigMapEnum then
    self:CheckNeedShowFloorTab(DeltaTime, ViewSize, bNeedRefreshTag)
  end
  if self.MapType == MiniMapEnum then
    self:CheckAndUpdateIndoor()
  end
end

function lt_Common_MUI_IndoorUIMgr:CheckAndUpdateIndoor()
  local NewFloorID = self.IndoorModule:GetCurrentFloorID()
  if self.CurrentShowFloorID ~= NewFloorID then
    self:OnMiniMapIndoorChange(NewFloorID, self.CurrentShowFloorID, false)
  end
end

local function GetDistanceSqr(TargetPosX, TargetPosY, ViewCenterX, ViewCenterY)
  local DX = TargetPosX - ViewCenterX
  local DY = TargetPosY - ViewCenterY
  return DX * DX + DY * DY
end

function lt_Common_MUI_IndoorUIMgr:CheckNeedShowFloorTab(DeltaTime, ViewSize, bNeedRefreshTag)
  if bNeedRefreshTag then
    self.bNeedCheckUpdate = true
  end
  self.CheckAccTime = self.CheckAccTime + DeltaTime
  if self.CheckAccTime < self.CheckInterval then
    return
  end
  self.CheckAccTime = 0
  if not self.bNeedCheckUpdate then
    return
  end
  self.bNeedCheckUpdate = false
  local ViewCenterX, ViewCenterY = ViewSize.X / 2, ViewSize.Y / 2
  local WorldCenterX, WorldCenterY = self.MapViewMgr.MapStatus:PosMapToWorld(ViewCenterX, ViewCenterY)
  local WorldSizeX, WorldSizeY = self.MapViewMgr.MapStatus:SizeMapToWorld(ViewSize.X * self.IndoorViewRatio, ViewSize.Y * self.IndoorViewRatio)
  local ViewMinX, ViewMinY, ViewMaxX, ViewMaxY = self.MapSys:GetBounds(WorldCenterX, WorldCenterY, WorldSizeX, WorldSizeY)
  _SP.SPUtil.ResetTable(GroupCandidateMap)
  _SP.SPUtil.ResetTable(GroupCandidateDistSqrMap)
  _SP.SPUtil.ResetTable(ValidIndoorMap)
  for IndoorID, IconObject in pairs(self.IndoorTags) do
    local IndoorMapPosX, IndoorMapPosY = IconObject.TagInfoWrap.MapPosX, IconObject.TagInfoWrap.MapPosY
    local TaInfo = IconObject.TagInfo
    local TagMinX, TagMinY, TagMaxX, TagMaxY = TaInfo.MinX, TaInfo.MinY, TaInfo.MaxX, TaInfo.MaxY
    if self.MapSys:IsBoundsInteract(ViewMinX, ViewMinY, ViewMaxX, ViewMaxY, TagMinX, TagMinY, TagMaxX, TagMaxY) then
      local DistSqr = GetDistanceSqr(IndoorMapPosX, IndoorMapPosY, ViewCenterX, ViewCenterY)
      ValidIndoorMap[IndoorID] = true
      local IndoorCfg = self.IndoorCfgTable[IndoorID]
      local Group = IndoorCfg and IndoorCfg.IndoorGroup
      if Group then
        local CandidateIndoorID = GroupCandidateMap[Group]
        local CandidateDistSqr = GroupCandidateDistSqrMap[Group]
        if not CandidateIndoorID or DistSqr < CandidateDistSqr or DistSqr == CandidateDistSqr and IndoorID < CandidateIndoorID then
          GroupCandidateMap[Group] = IndoorID
          GroupCandidateDistSqrMap[Group] = DistSqr
        end
      end
    end
  end
  if self.CurrentShowFloorID and ValidIndoorMap[self.CurrentShowIndoorID] then
    local CurrentCfg = self.IndoorCfgTable[self.CurrentShowIndoorID]
    GroupCandidateMap[CurrentCfg.IndoorGroup] = self.CurrentShowIndoorID
  end
  _SP.SPUtil.ResetTable(TargetIndoorMap)
  for _, CandidateIndoorID in pairs(GroupCandidateMap) do
    TargetIndoorMap[CandidateIndoorID] = true
  end
  local bHadTab = #self.TabIndoorIDList > 0
  for Index = #self.TabIndoorIDList, 1, -1 do
    local OldIndoorID = self.TabIndoorIDList[Index]
    if not TargetIndoorMap[OldIndoorID] then
      self:CloseIndoor(true, nil, OldIndoorID)
    end
  end
  for IndoorID in pairs(TargetIndoorMap) do
    self:AddIndoorIDToTab(IndoorID)
  end
  if bHadTab and 0 == #self.TabIndoorIDList then
    self:CloseIndoorTab()
  end
end

function lt_Common_MUI_IndoorUIMgr:CheckZoomLevelToCloseTab()
  if not self.CurrentShowFloorID then
    return
  end
  local Level = self.MapViewMgr.MapStatus:GetCurZoomLevel()
  if Level < 4 then
    self:CloseIndoorTab(false)
  end
end

function lt_Common_MUI_IndoorUIMgr:CloseIndoorTab(bNeedZoom)
  if self.CurrentShowIndoorID then
    self:CloseIndoor(true, bNeedZoom, self.CurrentShowIndoorID)
  end
  _SP.SPUtil.ResetTable(self.TabIndoorIDList)
  self.MapUIModule.Delegate_OnHideIndoorTab:Broadcast()
  self.IndoorModule.Delegate_UpdateMapZoom:Broadcast()
end

function lt_Common_MUI_IndoorUIMgr:AddIndoorIDToTab(IndoorID, FloorID)
  if not self.IndoorTags[IndoorID] then
    _SP.Logger.LogError("lt_Common_MUI_IndoorUIMgr:AddIndoorIDToTab IndoorID not exist, IndoorID: %q", IndoorID)
    return
  end
  local TabIndoorIDList = self.TabIndoorIDList
  local bNeedAdd = true
  local IndoorGroup = self.IndoorCfgTable[IndoorID].IndoorGroup
  for Index = #TabIndoorIDList, 1, -1 do
    local ExistingIndoorID = TabIndoorIDList[Index]
    if ExistingIndoorID == IndoorID then
      bNeedAdd = false
    elseif self.IndoorCfgTable[ExistingIndoorID].IndoorGroup == IndoorGroup then
      self:CloseIndoor(false, false, ExistingIndoorID)
    end
  end
  if bNeedAdd then
    TabIndoorIDList[#TabIndoorIDList + 1] = IndoorID
    self.MapUIModule.Delegate_OnShowIndoorTab:Broadcast(TabIndoorIDList)
  end
  if FloorID then
    self:OnSelectFloor(IndoorID, FloorID)
  end
end

function lt_Common_MUI_IndoorUIMgr:CloseIndoor(bZoomInterp, bNeedZoom, IndoorID)
  local TargetIndoorID = IndoorID or self.CurrentShowIndoorID
  if not TargetIndoorID then
    return
  end
  local TabIndoorIDList = self.TabIndoorIDList
  local bRemoved = false
  for Index = #TabIndoorIDList, 1, -1 do
    if TabIndoorIDList[Index] == TargetIndoorID then
      table.remove(TabIndoorIDList, Index)
      bRemoved = true
      break
    end
  end
  if not bRemoved and TargetIndoorID ~= self.CurrentShowIndoorID then
    return
  end
  if TargetIndoorID == self.CurrentShowIndoorID then
    self:LeaveIndoor(bZoomInterp, bNeedZoom)
  else
    self.MapUIModule.Delegate_OnHideIndoor:Broadcast(TabIndoorIDList)
  end
end

function lt_Common_MUI_IndoorUIMgr:LeaveIndoor(bZoomInterp, bNeedZoom)
  if not self.CurrentShowFloorID then
    return
  end
  self.MapViewMgr:SetIndoorMaskVisible(false)
  local IndoorTag = self.IndoorTags[self.CurrentShowIndoorID]
  if IndoorTag then
    IndoorTag:LeaveIndoor()
  end
  if nil == bNeedZoom then
    bNeedZoom = nil ~= IndoorTag
  end
  self:ResetZoomLeaveIndoor(bNeedZoom, bZoomInterp)
  self:UpdateShowIndoorFloor(nil, nil)
  self.ShowFloorNum = nil
  self:CollapseTagMarkVisible()
  self.MapUIModule.Delegate_OnHideIndoor:Broadcast(self.TabIndoorIDList)
end

function lt_Common_MUI_IndoorUIMgr:OnSelectFloor(IndoorID, FloorID)
  local IndoorTag = self.IndoorTags[IndoorID]
  if not IndoorTag then
    return
  end
  if self.CurrentShowIndoorID and self.CurrentShowIndoorID ~= IndoorID then
    local PreviousTag = self.IndoorTags[self.CurrentShowIndoorID]
    if PreviousTag then
      PreviousTag:LeaveIndoor()
    end
  end
  self.MapViewMgr:SetIndoorMaskVisible(true)
  self.ShowFloorNum = self.IndoorModule:GetFloorCfg(FloorID).FloorNum
  self:UpdateShowIndoorFloor(IndoorID, FloorID)
  IndoorTag:ShowFloor(FloorID)
  if not self.bInited and self.MapType == BigMapEnum then
    self.bNeedFocusPlayer = true
  end
end

function lt_Common_MUI_IndoorUIMgr:UpdateShowIndoorFloor(IndoorID, FloorID)
  local OldIndoorID = self.CurrentShowIndoorID
  self.CurrentShowIndoorID = IndoorID
  self.CurrentShowFloorID = FloorID
  if OldIndoorID ~= IndoorID then
    local IndoorCfg = IndoorID and self.IndoorCfgTable[IndoorID] or nil
    if IndoorCfg and IndoorCfg.ShowIconInWorld then
      local WorldID = IndoorCfg.ShowIconInWorld
      self.MapViewMgr:UpdateQueryWorldID(WorldID)
    else
      self.MapViewMgr:UpdateQueryWorldID(nil)
    end
  end
end

function lt_Common_MUI_IndoorUIMgr:GetCurrentShowFloorID()
  return self.CurrentShowFloorID
end

function lt_Common_MUI_IndoorUIMgr:HasIndoorTab()
  return #self.TabIndoorIDList > 0
end

function lt_Common_MUI_IndoorUIMgr:OnFloorLoadFinish(FloorID, MapType)
  if MapType ~= self.MapType then
    return
  end
  if FloorID ~= self.CurrentShowFloorID then
    return
  end
  if self.MapType == BigMapEnum then
    self:OnBigMapFloorLoadFinish(FloorID)
  elseif self.MapType == MiniMapEnum then
    self:OnMiniMapFloorLoadFinish()
  end
end

function lt_Common_MUI_IndoorUIMgr:OnBigMapFloorLoadFinish(FloorID)
  local IndoorID = self.CurrentShowIndoorID
  local IndoorTag = self.IndoorTags[IndoorID]
  if not IndoorTag then
    return
  end
  local TagInfo = IndoorTag.TagInfoWrap.TagInfo
  self:UpdateZoomAfterSelectFloor(UE.FVector2D(TagInfo.LocationX, TagInfo.LocationY), true)
  IndoorTag:PlayFloorIn()
  self:UpdateTagsMark()
  self.MapUIModule.Delegate_OnShowIndoor:Broadcast(IndoorID, FloorID)
end

function lt_Common_MUI_IndoorUIMgr:OnMiniMapFloorLoadFinish()
  local IndoorTag = self.IndoorTags[self.CurrentShowIndoorID]
  if not IndoorTag then
    return
  end
  self:UpdateTagsMark()
  if self.bMiniMapEntering then
    self.MapViewMgr:SetIndoorMaskVisible(true)
    self:UpdateZoomEnterFloorInMiniMap(self.bMiniMapLoadInit)
    if not self.bMiniMapLoadInit then
      IndoorTag:PlayFloorIn()
    end
  end
  local IndoorCfg = self.CurrentShowIndoorID and self.IndoorCfgTable[self.CurrentShowIndoorID] or nil
  local ShowIconWorldID = IndoorCfg and IndoorCfg.ShowIconInWorld or nil
  self.MapUIModule.Delegate_MiniMapIndoorChange:Broadcast(true, self.CurrentShowIndoorID, ShowIconWorldID)
end

function lt_Common_MUI_IndoorUIMgr:OnMiniMapIndoorChange(EnterFloorID, LeaveFloorID, bInit)
  local EnterIndoorID = EnterFloorID and self.IndoorModule:GetIndoorIDByFloorID(EnterFloorID) or nil
  local LeaveIndoorID = LeaveFloorID and self.IndoorModule:GetIndoorIDByFloorID(LeaveFloorID) or nil
  if nil ~= EnterIndoorID and not self.IndoorTags[EnterIndoorID] then
    self.CacheEntryFloorId = EnterFloorID
    self.CacheLeaveFloorId = LeaveFloorID
    self.bIndoorInit = bInit
    return
  end
  self:UpdateShowIndoorFloor(EnterIndoorID, EnterFloorID)
  if nil ~= EnterIndoorID and self.IndoorTags[EnterIndoorID] then
    self.bMiniMapEntering = nil == LeaveFloorID
    self.bMiniMapLoadInit = bInit
    self.ShowFloorNum = self.IndoorModule:GetFloorCfg(EnterFloorID).FloorNum
    self.IndoorTags[EnterIndoorID]:ShowFloor(EnterFloorID)
  end
  if nil ~= LeaveIndoorID and nil == EnterIndoorID then
    self.MapViewMgr:SetIndoorMaskVisible(false)
    self:UpdateZoomLeaveFloorInMiniMap(bInit)
    self:CollapseTagMarkVisible()
    if self.IndoorTags[LeaveIndoorID] then
      self.IndoorTags[LeaveIndoorID]:LeaveIndoor()
    end
    self.MapUIModule.Delegate_MiniMapIndoorChange:Broadcast(false, LeaveIndoorID, nil)
  end
end

function lt_Common_MUI_IndoorUIMgr:PreHandleIndoorMapStatus()
  if not self.IndoorModule then
    return false
  end
  if not self.IndoorModule:IsCurrentIndoor() then
    return false
  end
  local CurrentFloorID = self.IndoorModule:GetCurrentFloorID()
  local IndoorID = self.IndoorModule:GetIndoorIDByFloorID(CurrentFloorID)
  if not IndoorID then
    return false
  end
  local IndoorCfg = self.IndoorCfgTable[IndoorID]
  if not IndoorCfg then
    return false
  end
  if not IndoorCfg.MapID then
    return false
  end
  local WorldID = self.WorldRegionModule:GetWorldID(IndoorCfg.MapID)
  local IndoorTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.Indoor
  local TagInfo = self.MapSys:GetTagData(WorldID, IndoorTagType, IndoorID)
  if not TagInfo then
    _SP.Logger.LogWithGFrameNumber("lt_Common_MUI_IndoorUIMgr:PreHandleIndoorMapStatus: TagInfo not found for IndoorID: %s ", tostring(IndoorID))
    return false
  end
  if not TagInfo.bUnlock then
    _SP.Logger.LogWithGFrameNumber("lt_Common_MUI_IndoorUIMgr:PreHandleIndoorMapStatus: TagInfo is locked for IndoorID: %s ", tostring(IndoorID))
    return false
  end
  if self.MapType == _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap then
    self:UpdateZoomEnterFloorInMiniMap(true)
  elseif IndoorCfg and IndoorCfg.WorldLocation then
    local WorldLocation = IndoorCfg.WorldLocation
    WorldLocation = UE.FVector(WorldLocation.x, WorldLocation.y, 0)
    self:UpdateZoomAfterSelectFloor(WorldLocation, false)
  else
    _SP.Logger.LogError("lt_Common_MUI_IndoorUIMgr:PreHandleIndoorMapStatus IndoorCfg not exist or have no WorldLocation, IndoorID: %q", IndoorID)
  end
  self:UpdateShowIndoorFloor(IndoorID, CurrentFloorID)
  return true
end

function lt_Common_MUI_IndoorUIMgr:TryInitMapIndoorStatus()
  if self.bInited then
    return
  end
  if not self.IndoorModule then
    self.bInited = true
    return
  end
  if not self.CurrentShowFloorID or not self.CurrentShowIndoorID then
    self.bInited = true
    return
  end
  if not self.IndoorTags[self.CurrentShowIndoorID] then
    self.CacheEntryFloorId = self.CurrentShowFloorID
    self.bInited = true
    return
  end
  if self.MapType == MiniMapEnum then
    self:OnMiniMapIndoorChange(self.CurrentShowFloorID, nil, true)
  end
  if self.MapType == BigMapEnum then
    self:AddIndoorIDToTab(self.CurrentShowIndoorID, self.CurrentShowFloorID)
  end
  self.bInited = true
end

function lt_Common_MUI_IndoorUIMgr:UpdateMaxAlpha(bIndoor)
  local CustomMaxAlpha = bIndoor and self.IndoorMaxAlpha or nil
  self.MapView:SetCustomMaxAlpha(CustomMaxAlpha)
end

function lt_Common_MUI_IndoorUIMgr:GetIndoorMaxAlpha()
  local MaxAlpha = self.MapViewMgr.MapStatus:GetAlphaByScaleValue(self.MapViewMgr.MapConfig.IndoorScaleMax)
  return MaxAlpha
end

function lt_Common_MUI_IndoorUIMgr:GetPlayerMapLocation()
  local WorldPos = self.RoleManager:GetCharacterTransform().translation
  return self.MapView:WorldPosToMapLocation(WorldPos)
end

function lt_Common_MUI_IndoorUIMgr:UpdateZoomEnterFloorInMiniMap(bInit)
  local IndoorMiniMapAlpha = self.MapViewMgr.MapConfig.IndoorMiniMapAlpha
  local Location = self:GetPlayerMapLocation()
  local InterpTime = bInit and 0 or self.MapSys.IndoorMiniMapZoomInterpTime
  self.MapView:SetCustomMaxAlpha(IndoorMiniMapAlpha)
  self.MapView:ForceStopTween()
  self.MapView:SetAlphaAtLocation(IndoorMiniMapAlpha, Location, InterpTime)
  self.MapView:RegisterUpdateZoomTweenLocation(self, self.GetPlayerMapLocation)
end

function lt_Common_MUI_IndoorUIMgr:UpdateZoomLeaveFloorInMiniMap(bInit)
  local MiniMapAlpha = self.MapViewMgr.MapConfig.MiniMapAlpha
  local Location = self:GetPlayerMapLocation()
  local InterpTime = bInit and 0 or self.MapSys.IndoorMiniMapZoomInterpTime
  self.MapView:SetCustomMaxAlpha(nil)
  self.MapView:ForceStopTween()
  self.MapView:SetAlphaAtLocation(MiniMapAlpha, Location, InterpTime)
  self.MapView:RegisterUpdateZoomTweenLocation(self, self.GetPlayerMapLocation)
end

function lt_Common_MUI_IndoorUIMgr:UpdateZoomAfterSelectFloor(WorldLocation, bZoomInterp)
  if self.bNeedFocusPlayer then
    local X, Y, Z = self:GetPlayerPosition()
    WorldLocation = UE.FVector(X, Y, Z)
    self.bNeedFocusPlayer = nil
  end
  self:UpdateMaxAlpha(true)
  local CenterPos = self.MapViewMgr.ViewSize / 2
  self.MapView:SetOffsetByCenterPos(WorldLocation, self.MapViewMgr.ViewSize, CenterPos, false, true)
  local Location = self.MapView:WidgetPosToMapLocation(CenterPos)
  self.MapView:SetAlphaAtLocation(self.IndoorMaxAlpha, Location, bZoomInterp and self.MapSys.IndoorBigMapZoomInterpTime or 0)
  self.IndoorModule.Delegate_UpdateMapZoom:Broadcast(self.IndoorMaxAlpha)
end

function lt_Common_MUI_IndoorUIMgr:ResetZoomLeaveIndoor(bNeedZoom, bZoomInterp)
  self:UpdateMaxAlpha(false)
  if bNeedZoom then
    local CurrentInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
    local Location
    if 2 == CurrentInputDeviceType then
      Location = self.MapView:WidgetPosToMapLocation(self.MapViewMgr.ViewSize / 2)
    else
      local IndoorCfg = self.IndoorCfgTable[self.CurrentShowIndoorID]
      if IndoorCfg and IndoorCfg.WorldLocation then
        local IndoorCfgPos = IndoorCfg.WorldLocation
        local TagWorldPos = UE.FVector(IndoorCfgPos.x, IndoorCfgPos.y, 0)
        Location = self.MapView:WorldPosToMapLocation(TagWorldPos)
      else
        Location = self.MapView:WidgetPosToMapLocation(self.MapViewMgr.ViewSize / 2)
        _SP.Logger.LogError("lt_Common_MUI_IndoorUIMgr:ResetZoomLeaveIndoor IndoorCfg not exist or have no WorldLocation, IndoorID: %q", self.CurrentShowIndoorID)
      end
    end
    self.MapView:SetAlphaAtLocation(1, Location, bZoomInterp and self.MapSys.IndoorBigMapZoomInterpTime or 0, true)
    self.IndoorModule.Delegate_UpdateMapZoom:Broadcast(1)
  end
end

function lt_Common_MUI_IndoorUIMgr:UpdateTagsMark()
  if not self.CurrentShowIndoorID then
    return
  end
  if not self.CurrentShowFloorID then
    return
  end
  local IndoorTags = self.TagsInFloor[self.CurrentShowIndoorID]
  if not IndoorTags then
    return
  end
  for _, IconObject in pairs(IndoorTags) do
    local FloorID = IconObject.TagInfoWrap.TagInfo.FloorID
    local FloorCfg = self.IndoorModule:GetFloorCfg(FloorID)
    if FloorCfg.FloorNum == self.ShowFloorNum then
      IconObject.Widget.Panel_Multilayer:SetVisibility(UE.ESlateVisibility.Collapsed)
    elseif FloorCfg.FloorNum > self.ShowFloorNum then
      IconObject.Widget.Switcher_Multilayer:SetActiveWidgetIndex(1)
      IconObject.Widget.Panel_Multilayer:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      IconObject.Widget.Switcher_Multilayer:SetActiveWidgetIndex(2)
      IconObject.Widget.Panel_Multilayer:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function lt_Common_MUI_IndoorUIMgr:CollapseTagMarkVisible()
  for _, IndoorTags in pairs(self.TagsInFloor) do
    for _, IconObject in pairs(IndoorTags) do
      IconObject.Widget.Panel_Multilayer:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function lt_Common_MUI_IndoorUIMgr:GetPlayerPosition()
  local RoleManager = _SP.ModuleManager.CurrentModule:GetSubModule("RoleManager")
  return RoleManager:GetCharacterLocation()
end

return lt_Common_MUI_IndoorUIMgr
