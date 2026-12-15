local s_CSM_AC_AreaControlBoxDebug = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DebugColorList = {
  UE.FLinearColor(1, 0, 0, 1),
  UE.FLinearColor(0, 1, 0, 1),
  UE.FLinearColor(0, 0, 1, 1),
  UE.FLinearColor(1.0, 0.75, 0.8, 1.0),
  UE.FLinearColor(0.59, 0.29, 0.0, 1.0),
  UE.FLinearColor(0.4, 0.0, 0.4, 1.0),
  UE.FLinearColor(1.0, 0.55, 0.0, 1.0)
}
local MaxInstanceTextDistanceSqr = 9000000

function s_CSM_AC_AreaControlBoxDebug:OnConstruct()
end

function s_CSM_AC_AreaControlBoxDebug:OnInitialize()
  self.AreaControlSystem = self:GetSubModuleOtherSystem("AreaControl")
end

function s_CSM_AC_AreaControlBoxDebug:OnUnInitialize()
end

function s_CSM_AC_AreaControlBoxDebug:OnFastCoreTick(DeltaTime)
end

function s_CSM_AC_AreaControlBoxDebug:ApplyPanelData()
end

function s_CSM_AC_AreaControlBoxDebug:OnStartDebugClick(bEnableDebug)
  self.ParentSubModule:SetEnableDebug(bEnableDebug)
end

function s_CSM_AC_AreaControlBoxDebug:OnShowSolidDebugClick(bShowSolidDebug)
  self.bShowSolidDebug = bShowSolidDebug
end

function s_CSM_AC_AreaControlBoxDebug:OnFilterInstanceClick(InstanceFilterStr)
  self.InstanceFilterMap = self:ParseFilterMap(InstanceFilterStr)
end

function s_CSM_AC_AreaControlBoxDebug:OnFilterFunctionClick(FunctionFilterStr)
  self.FunctionFilterMap = self:ParseFilterMap(FunctionFilterStr)
end

function s_CSM_AC_AreaControlBoxDebug:ParseFilterMap(FilterStr)
  local FilterMap = {}
  for FilterValue in string.gmatch(FilterStr, "[^#]+") do
    local TrimmedFilterValue = string.match(FilterValue, "^%s*(.-)%s*$")
    if "" ~= TrimmedFilterValue then
      FilterMap[TrimmedFilterValue] = true
    end
  end
  return FilterMap
end

function s_CSM_AC_AreaControlBoxDebug:ShouldDrawInstance(InstanceID, Data)
  if next(self.InstanceFilterMap) ~= nil and not self.InstanceFilterMap[tostring(InstanceID)] then
    return false
  end
  if nil == next(self.FunctionFilterMap) then
    return true
  end
  local FunctionListList = {
    Data.EnableFunctionList,
    Data.DisableFunctionList
  }
  for _, FunctionList in ipairs(FunctionListList) do
    for Index = 1, FunctionList:Num() do
      local FunctionData = FunctionList:Get(Index)
      if self.FunctionFilterMap[tostring(FunctionData.SystemName)] then
        return true
      end
    end
  end
  return false
end

function s_CSM_AC_AreaControlBoxDebug:IsWithinInstanceTextDistance(Location, PlayerLocation)
  local DeltaX = Location.X - PlayerLocation.X
  local DeltaY = Location.Y - PlayerLocation.Y
  local DeltaZ = Location.Z - PlayerLocation.Z
  local DistanceSqr = DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ
  return DistanceSqr <= MaxInstanceTextDistanceSqr
end

function s_CSM_AC_AreaControlBoxDebug:DrawDebugSolidSplineSideFaces(World, TopPointList, BottomPointList, Color, LifeTime)
  local FaceColor = UE.FLinearColor(Color.R, Color.G, Color.B, 0.15)
  for Index, BottomStart in ipairs(BottomPointList) do
    local NextIndex = Index + 1 <= #BottomPointList and Index + 1 or 1
    local BottomEnd = BottomPointList[NextIndex]
    local TopStart = TopPointList[Index]
    local TopEnd = TopPointList[NextIndex]
    local EdgeX = BottomEnd.X - BottomStart.X
    local EdgeY = BottomEnd.Y - BottomStart.Y
    local EdgeLength = math.sqrt(EdgeX * EdgeX + EdgeY * EdgeY)
    if EdgeLength > 0 then
      local NormalX = EdgeY / EdgeLength
      local NormalY = -EdgeX / EdgeLength
      local FaceCenter = (BottomStart + BottomEnd + TopStart + TopEnd) * 0.25
      local PlaneW = NormalX * FaceCenter.X + NormalY * FaceCenter.Y
      local FaceHeight = (TopStart.Z - BottomStart.Z + (TopEnd.Z - BottomEnd.Z)) * 0.25
      local PlaneNormal = UE.FVector(NormalX, NormalY, 0)
      UE.USPFunctionLibrary.DrawDebugSolidPlane(World, PlaneNormal, PlaneW, FaceCenter, UE.FVector2D(EdgeLength * 0.5, FaceHeight), FaceColor, false, LifeTime, 0)
    end
  end
  local FirstBottomPoint = BottomPointList[1]
  if not FirstBottomPoint then
    return
  end
  local MinX = FirstBottomPoint.X
  local MaxX = FirstBottomPoint.X
  local MinY = FirstBottomPoint.Y
  local MaxY = FirstBottomPoint.Y
  local MinZ = FirstBottomPoint.Z
  local MaxZ = TopPointList[1].Z
  for Index, BottomPoint in ipairs(BottomPointList) do
    local TopPoint = TopPointList[Index]
    MinX = math.min(MinX, BottomPoint.X)
    MaxX = math.max(MaxX, BottomPoint.X)
    MinY = math.min(MinY, BottomPoint.Y)
    MaxY = math.max(MaxY, BottomPoint.Y)
    MinZ = math.min(MinZ, BottomPoint.Z)
    MaxZ = math.max(MaxZ, TopPoint.Z)
  end
  local PanelCenterX = (MinX + MaxX) * 0.5
  local PanelCenterY = (MinY + MaxY) * 0.5
  local PanelExtentX = (MaxX - MinX) * 0.5
  local PanelExtentY = (MaxY - MinY) * 0.5
  local TopPanelNormal = UE.FVector(0, 0, 1)
  local BottomPanelNormal = UE.FVector(0, 0, -1)
  local PanelExtents = UE.FVector2D(PanelExtentY, PanelExtentX)
  UE.USPFunctionLibrary.DrawDebugSolidPlane(World, TopPanelNormal, MaxZ, UE.FVector(PanelCenterX, PanelCenterY, MaxZ), PanelExtents, FaceColor, false, LifeTime, 0)
  UE.USPFunctionLibrary.DrawDebugSolidPlane(World, BottomPanelNormal, -MinZ, UE.FVector(PanelCenterX, PanelCenterY, MinZ), PanelExtents, FaceColor, false, LifeTime, 0)
end

function s_CSM_AC_AreaControlBoxDebug:DebugDrawBox(DeltaTime)
  local AreaControlSystem = self.AreaControlSystem
  if not AreaControlSystem.SPSystemFunctionController then
    return
  end
  local World = _SP.GetWorld()
  local Time = DeltaTime * 1.4
  local SPSysController = AreaControlSystem.SPSystemFunctionController
  local PlayerLocation
  if AreaControlSystem.RoleManagerSubModule ~= nil then
    local X, Y, Z = AreaControlSystem.RoleManagerSubModule:GetCurrentCharacterLocation()
    PlayerLocation = UE.FVector(X, Y, Z)
  end
  local DynInstanceMap = {}
  local DataMap = SPSysController.SystemFunctionControllerDataMap
  local CurInstanceList = SPSysController.CurrentLoadedSystemFunctionControllerData:ToTable()
  local CurDynInstanceList = SPSysController.CurrentDynamicSystemFunctionControllerData:ToTable()
  for _, InstanceID in ipairs(CurDynInstanceList) do
    DynInstanceMap[InstanceID] = true
    table.insert(CurInstanceList, InstanceID)
  end
  local DebugRegionList = {}
  for _, InstanceID in ipairs(CurInstanceList) do
    local Data = DataMap:FindRef(InstanceID)
    if self:ShouldDrawInstance(InstanceID, Data) then
      DebugRegionList[#DebugRegionList + 1] = {InstanceID = InstanceID, Data = Data}
    end
  end
  for _, DebugRegion in ipairs(DebugRegionList) do
    local InstanceID = DebugRegion.InstanceID
    local Data = DebugRegion.Data
    local Color = DebugColorList[InstanceID % #DebugColorList + 1]
    local DebugColor = Color:ToFColor(true)
    local DepthPriority = 0
    local TopPointList = {}
    local BottomPointList = {}
    local Num = Data.SplinePoints:Num()
    for Index = 1, Num do
      local Start = Data.SplinePoints:Get(Index)
      local End = Num >= Index + 1 and Data.SplinePoints:Get(Index + 1) or Data.SplinePoints:Get(1)
      UE.USPFunctionLibrary.DrawDebugLineWithDepth(Start, End, DebugColor, Time, DepthPriority, 5)
      local TopPoint = UE.FVector(Start.X, Start.Y, Start.Z + Data.BoxHeight)
      local BottomPoint = UE.FVector(Start.X, Start.Y, Start.Z)
      TopPointList[#TopPointList + 1] = TopPoint
      BottomPointList[#BottomPointList + 1] = BottomPoint
      UE.USPFunctionLibrary.DrawDebugLineWithDepth(TopPoint, BottomPoint, DebugColor, Time, DepthPriority, 5)
    end
    for Index, TopPoint in ipairs(TopPointList) do
      local End = Index + 1 <= #TopPointList and TopPointList[Index + 1] or TopPointList[1]
      UE.USPFunctionLibrary.DrawDebugLineWithDepth(TopPoint, End, DebugColor, Time, DepthPriority, 5)
    end
    for Index, BottomPoint in ipairs(BottomPointList) do
      local End = Index + 1 <= #BottomPointList and BottomPointList[Index + 1] or BottomPointList[1]
      UE.USPFunctionLibrary.DrawDebugLineWithDepth(BottomPoint, End, DebugColor, Time, DepthPriority, 5)
    end
    if self.bShowSolidDebug then
      self:DrawDebugSolidSplineSideFaces(World, TopPointList, BottomPointList, Color, Time)
    end
    local Center = UE.FVector(0, 0, 0)
    local BottomCenter = UE.FVector(0, 0, 0)
    for Index, BottomPoint in ipairs(BottomPointList) do
      Center = Center + BottomPoint + TopPointList[Index]
      BottomCenter = BottomCenter + BottomPoint
    end
    Center = Center / (#BottomPointList * 2)
    BottomCenter = BottomCenter / #BottomPointList
    if PlayerLocation and (AreaControlSystem.CurrentInRegionIDMap[InstanceID] or self:IsWithinInstanceTextDistance(Center, PlayerLocation)) then
      UE.USPFunctionLibrary.DrawDebugLineWithDepth(Center, BottomCenter, DebugColor, Time, 0, 2)
      local InstanceStr
      if DynInstanceMap[InstanceID] then
        InstanceStr = string.format("InstanceID: %d (Dyn)", InstanceID)
      else
        InstanceStr = string.format("InstanceID: %d", InstanceID)
      end
      UE.UKismetSystemLibrary.DrawDebugString(World, Center, InstanceStr, nil, Color, Time)
    end
  end
  local PlayerDebugColor = UE.FLinearColor(0, 1, 0, 1)
  if PlayerLocation then
    UE.UKismetSystemLibrary.DrawDebugBox(World, PlayerLocation, UE.FVector(20, 20, 20), PlayerDebugColor, UE.FRotator(0, 0, 0), Time, 0)
  end
end

return s_CSM_AC_AreaControlBoxDebug
