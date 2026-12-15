local lt_Common_MUI_MiniMapMgr = {}
local LocX, LocY, LocZ = 0, 0, 0
local LocLuaVector
local IsNearlyZero = _SP.BaseTypeUtil.UEVectorIsNearlyZero
local IsNearlyEqual = _SP.BaseTypeUtil.UEVectorIsNearlyEqual
local VectorCopyInPlace = _SP.BaseTypeUtil.UEVectorCopyInPlace
local SAFE_Y = 0.3
local SPUILib = UE.USPUIFunctionLibrary
local MapRotateMode_Rotate = 1
local MapRotateMode_Fixed = 2
local Handle_EnableMiniMapStream = 1
local Handle_RefreshMiniMapCache = 2
local Handle_WaitInitFinished = 3
local Handle_EmptyHandle = 10

function lt_Common_MUI_MiniMapMgr:OnConstruct()
  local CurMainModule = _SP.ModuleManager.CurrentModule
  self.RoleManager = CurMainModule:GetSubModule("RoleManager")
  self.WorldRegion = CurMainModule:GetSubModule("WorldRegionModule")
  self.MapSubModule = CurMainModule:GetSubModule("MapSubModule")
  self.MapSys = self.MapSubModule.SubSystems.Map
  self.MapUIModule = CurMainModule:GetSubModule("MapUISubModule")
  self.MapUISys = self.MapUIModule:GetSubModuleSystem("MapUI")
  self.WaitInitHandle = nil
  self.HandleQueue = _SP.BaseType.LuaQueue:new()
  self.PlayerLocation = UE.FVector(0, 0, 0)
  self.LastPosition = UE.FVector(0, 0, 0)
  self.CacheY = 0
  self.CacheRoleY = 0
  self.MapRotateMode = MapRotateMode_Rotate
  self.MiniMapDataMode = self.MapUIModule.SubModuleConfig.MiniMapDataMode.NormalMiniMap
end

function lt_Common_MUI_MiniMapMgr:UnInitialize()
end

function lt_Common_MUI_MiniMapMgr:InitNormalMiniMap(MapViewMgr, ViewSize, ViewPos, WaitingList)
  self.MapViewMgr = MapViewMgr
  self.ViewSize = ViewSize
  self.ViewPos = ViewPos
  self.MapView = self.MapViewMgr.MapView
  self.MapConfig = MapViewMgr.MapConfig
  self.MiniMapDataMode = self.MapUIModule.SubModuleConfig.MiniMapDataMode.NormalMiniMap
  self.MapView:SetAlpha(self.MapConfig.MiniMapAlpha)
  self.WaitInitHandle = WaitingList:RegisterWaitingList("SmallMapInitData")
  self.HandleQueue:Enqueue(Handle_EnableMiniMapStream)
  self.HandleQueue:Enqueue(Handle_EmptyHandle)
  self.HandleQueue:Enqueue(Handle_RefreshMiniMapCache)
end

function lt_Common_MUI_MiniMapMgr:InitBattleRadarMiniMap(MapViewMgr, ViewSize, ViewPos, WaitingList)
  self.MapViewMgr = MapViewMgr
  self.ViewSize = ViewSize
  self.ViewPos = ViewPos
  self.MapView = self.MapViewMgr.MapView
  self.MapConfig = MapViewMgr.MapConfig
  self.MiniMapDataMode = self.MapUIModule.SubModuleConfig.MiniMapDataMode.BattleRadar
  self.MapView:SetAlpha(self.MapConfig.MiniMapAlpha)
  self.WaitInitHandle = WaitingList:RegisterWaitingList("BattleRadarInitData")
  self.HandleQueue:Enqueue(Handle_RefreshMiniMapCache)
end

function lt_Common_MUI_MiniMapMgr:UpdateMapView(DeltaTime)
  if not self.MapViewMgr then
    return
  end
  self:UpdatePlayerLocation()
  if not IsNearlyEqual(self.PlayerLocation, self.LastPosition) then
    self.MapView:SetOffsetByCenterPos(self.PlayerLocation, self.ViewSize, self.ViewPos, false)
  end
  self.MapViewMgr:RefreshMapView(DeltaTime)
  VectorCopyInPlace(self.LastPosition, self.PlayerLocation)
end

function lt_Common_MUI_MiniMapMgr:HandleEnableMiniMapStream()
  local MapWorldSizeX, MapWorldSizeY = self.MapViewMgr.MapStatus:SizeMapToWorld(self.ViewSize.X * 1.1, self.ViewSize.Y * 1.1)
  self.MapSubModule:EnableMiniMapStream(MapWorldSizeX, MapWorldSizeY)
end

function lt_Common_MUI_MiniMapMgr:HandleRefreshMiniMapCache(MiniMapDataMode)
  self:UpdatePlayerLocation()
  if IsNearlyZero(self.PlayerLocation) then
    _SP.Logger.Log("lt_Common_MUI_MiniMapMgr:InitNormalMiniMap Character Position is nearly zero")
  end
  self.MapView:SetOffsetByCenterPos(self.PlayerLocation, self.ViewSize, self.ViewPos, false)
  self:UpdateMiniMapDataModeCacheParam(MiniMapDataMode)
end

function lt_Common_MUI_MiniMapMgr:UpdateMiniMapDataModeCacheParam(MiniMapDataMode)
  if not self.MapViewMgr then
    return
  end
  self.MapViewMgr.MapUISys:SetMiniMapDataModeCacheParam(MiniMapDataMode, self.MapUISys.QueryWorldID, self.MapViewMgr.MapType, self.ViewPos, self.ViewSize)
  self.MapViewMgr.MapUISys:RefreshMiniMapCache(0.1)
end

function lt_Common_MUI_MiniMapMgr:TickInit(DeltaTime)
  if not self.MapViewMgr then
    return
  end
  if not self.WaitInitHandle then
    return
  end
  local HandleType = self.HandleQueue:Dequeue()
  if not HandleType then
    return
  end
  if HandleType == Handle_EnableMiniMapStream then
    self:HandleEnableMiniMapStream()
    _SP.Logger.LogWithGFrameNumber("lt_Common_MUI_MiniMapMgr:TickInit EnableMiniMapStream handled, MapType: %d", self.MapViewMgr.MapType)
  elseif HandleType == Handle_RefreshMiniMapCache then
    self:HandleRefreshMiniMapCache(self.MiniMapDataMode)
    self:UpdateMapTags(DeltaTime)
    self.HandleQueue:Enqueue(Handle_WaitInitFinished)
    _SP.Logger.LogWithGFrameNumber("lt_Common_MUI_MiniMapMgr:TickInit RefreshMiniMapCache handled, MapType: %d", self.MapViewMgr.MapType)
  elseif HandleType == Handle_WaitInitFinished then
    self:UpdateMapTags(DeltaTime)
    if self.MapViewMgr:IsInitFinished() then
      self.WaitInitHandle:OnWaitingOver()
      self.WaitInitHandle = nil
      _SP.Logger.LogWithGFrameNumber("lt_Common_MUI_MiniMapMgr:TickInit InitFinished handled, MapType: %d", self.MapViewMgr.MapType)
    else
      self.HandleQueue:Enqueue(Handle_WaitInitFinished)
    end
  end
end

function lt_Common_MUI_MiniMapMgr:UpdateMapTags(DeltaTime)
  if not self.MapViewMgr then
    return
  end
  if self.MiniMapDataMode ~= self.MapUISys.CurMapDataMode then
    return
  end
  self.MapViewMgr:Refresh(DeltaTime, self.ViewPos, self.ViewSize)
end

function lt_Common_MUI_MiniMapMgr:UpdateMapRotateMode(MiniMapWidgetBP, MapRotateMode)
  self.MapRotateMode = MapRotateMode
  if self.MapRotateMode == MapRotateMode_Rotate then
    MiniMapWidgetBP.Hero.View:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif self.MapViewMgr then
    self.MapViewMgr:SetTargetRotation(0)
    MiniMapWidgetBP.Hero.View:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    for TagType, v in pairs(self.MapViewMgr.TagWidgetTable) do
      local TagTypeConfig = self.MapSys:GetTagTypeConfig(TagType)
      if TagTypeConfig.NeedFixRotate then
        for TagID, TagWidgetData in pairs(v) do
          SPUILib.SetRenderTransformAngle(TagWidgetData.Widget, 0)
        end
      end
    end
    for TagType, v in pairs(self.MapViewMgr.TrackTagWidgetTable) do
      for TagID, TagWidgetData in pairs(v) do
        SPUILib.SetRenderTransformAngle(TagWidgetData.Widget, 0)
      end
    end
  end
  self:UpdateIconRotate(MiniMapWidgetBP, true)
end

function lt_Common_MUI_MiniMapMgr:UpdateBattleRadarRotate(MiniMapWidgetBP)
  local _, _, _, _, CamYaw, _ = self.RoleManager:GetCameraLocationRotation()
  local _, RoleYaw, _ = self.RoleManager:GetCharacterRotation()
  if math.abs(self.CacheY - CamYaw) > SAFE_Y then
    self.CacheY = CamYaw
  else
    return
  end
  local TargetRotY = self.CacheY + 90
  SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.CanvasPanel_View, -TargetRotY)
  if MiniMapWidgetBP.Hero then
    SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.Hero.Img_Pointer, RoleYaw - TargetRotY + 90)
  end
end

function lt_Common_MUI_MiniMapMgr:UpdateIconRotate(MiniMapWidgetBP, bForce)
  local _, _, _, _, CamYaw, _ = self.RoleManager:GetCameraLocationRotation()
  local _, RoleYaw, _ = self.RoleManager:GetCharacterRotation()
  local CamYawChanged = math.abs(self.CacheY - CamYaw) > SAFE_Y
  if CamYawChanged then
    self.CacheY = CamYaw
  end
  local RoleYawChanged = math.abs(self.CacheRoleY - RoleYaw) > SAFE_Y
  if RoleYawChanged then
    self.CacheRoleY = RoleYaw
  end
  if bForce then
    self.CacheY = CamYaw
    self.CacheRoleY = RoleYaw
    CamYawChanged = true
    RoleYawChanged = true
  end
  if not CamYawChanged and not RoleYawChanged then
    return
  end
  local TargetRotY = self.CacheY + 90
  if self.MapRotateMode == MapRotateMode_Rotate then
    if CamYawChanged then
      SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.CanvasPanel_View, -TargetRotY)
      if self.MapViewMgr then
        self.MapViewMgr:SetTargetRotation(TargetRotY)
        for TagType, v in pairs(self.MapViewMgr.TagWidgetTable) do
          if self.MapSys:GetTagTypeConfig(TagType).NeedFixRotate then
            for _, TagWidgetData in pairs(v) do
              SPUILib.SetRenderTransformAngle(TagWidgetData.Widget, TargetRotY)
            end
          end
        end
        for _, v in pairs(self.MapViewMgr.TrackTagWidgetTable) do
          for _, TagWidgetData in pairs(v) do
            SPUILib.SetRenderTransformAngle(TagWidgetData.Widget, TargetRotY)
          end
        end
      end
    end
    if RoleYawChanged then
      SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.Pointer, self.CacheRoleY + 90)
    end
  else
    SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.CanvasPanel_View, 0)
    if RoleYawChanged then
      SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.Pointer, self.CacheRoleY + 90)
    end
    SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.Hero.View, self.CacheY - self.CacheRoleY)
  end
end

function lt_Common_MUI_MiniMapMgr:UpdateBattleRadarIconRotate(MiniMapWidgetBP)
  local _, _, _, _, CamYaw, _ = self.RoleManager:GetCameraLocationRotation()
  local _, RoleYaw, _ = self.RoleManager:GetCharacterRotation()
  if math.abs(self.CacheY - CamYaw) > SAFE_Y then
    self.CacheY = CamYaw
  end
  local TargetRotY = self.CacheY + 90
  if self.MapRotateMode == MapRotateMode_Rotate then
    SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.CanvasPanel_View, -TargetRotY)
    SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.Pointer, -TargetRotY + RoleYaw + 90)
    if self.MapViewMgr then
      self.MapViewMgr:SetTargetRotation(TargetRotY)
      for TagType, v in pairs(self.MapViewMgr.TagWidgetTable) do
        if self.MapSys:GetTagTypeConfig(TagType).NeedFixRotate then
          for _, TagWidgetData in pairs(v) do
            SPUILib.SetRenderTransformAngle(TagWidgetData.Widget, TargetRotY)
          end
        end
      end
      for _, v in pairs(self.MapViewMgr.TrackTagWidgetTable) do
        for _, TagWidgetData in pairs(v) do
          SPUILib.SetRenderTransformAngle(TagWidgetData.Widget, TargetRotY)
        end
      end
    end
  else
    SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.CanvasPanel_View, 0)
    SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.Pointer, RoleYaw)
    SPUILib.SetRenderTransformAngle(MiniMapWidgetBP.Hero.View, self.CacheY - RoleYaw)
  end
end

function lt_Common_MUI_MiniMapMgr:UpdatePlayerLocation()
  LocX, LocY, LocZ = self.RoleManager:GetCharacterLocation()
  if 0 == LocX and 0 == LocY and 0 == LocZ and self.WorldRegion then
    LocLuaVector = self.WorldRegion:GetCharacterSpawnLocation()
    if LocLuaVector then
      LocX, LocY, LocZ = LocLuaVector.x, LocLuaVector.y, LocLuaVector.z
    end
    LocLuaVector = nil
  end
  self.PlayerLocation.X, self.PlayerLocation.Y, self.PlayerLocation.Z = LocX, LocY, LocZ
end

return lt_Common_MUI_MiniMapMgr
