local s_CSM_P_PhotoDetectionSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local bInScreen, screenPosX, screenPosY, viewPosX, viewPosY
local DetectionScreenPos = _SP.BaseType.FVector2D:new(0, 0)

function s_CSM_P_PhotoDetectionSystem:OnConstruct(waitingList)
  self.OnPhotoDetectionDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_P_PhotoDetectionSystem:OnInitialize(waitingList)
end

function s_CSM_P_PhotoDetectionSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_PhotoDetectionSystem:OnActive()
end

function s_CSM_P_PhotoDetectionSystem:OnClear(waitingList)
end

function s_CSM_P_PhotoDetectionSystem:OnUnInitialize()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function s_CSM_P_PhotoDetectionSystem:OnFastCoreTick(deltaTime)
  if not self.DetectionGroupID then
    return
  end
  local bDetectionSuccess = true
  for i = 1, #self.DetectionTargetList do
    local DetectionPointList = self.DetectionTargetList[i].DetectionPoints
    if DetectionPointList then
      for j = 1, #DetectionPointList do
        bInScreen, screenPosX, screenPosY = UE.USPGameLuaFunctionLibrary.ProjectWorldPositionToScreenPosition_CPP(DetectionPointList[j].x, DetectionPointList[j].y, DetectionPointList[j].z)
        if not bInScreen then
          bDetectionSuccess = false
          break
        end
        viewPosX, viewPosY = UE.USPGameLuaFunctionLibrary.ScreenToViewport_CPP(screenPosX, screenPosY)
        DetectionScreenPos.x = viewPosX
        DetectionScreenPos.y = viewPosY
        if not self.BoundRange or not self.BoundRange:Contains(DetectionScreenPos) then
          bDetectionSuccess = false
          break
        end
      end
    end
  end
  self:UpdateDetectionResult(bDetectionSuccess)
end

function s_CSM_P_PhotoDetectionSystem:RegisterOnPhotoDetectionDelegate(luaObject, callback, ...)
  return self.OnPhotoDetectionDelegate:Register(luaObject, callback, ...)
end

function s_CSM_P_PhotoDetectionSystem:UnRegisterOnPhotoDetectionDelegate(bindID)
  self.OnPhotoDetectionDelegate:UnRegister(bindID)
end

function s_CSM_P_PhotoDetectionSystem:InitDetectionData(DetectionGroupID)
  if not self.PhotoDetectionGroupTable then
    self.PhotoDetectionGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PhotoDetectionGroupTable)
  end
  if not self.PhotoDetectionTargetTable then
    self.PhotoDetectionTargetTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PhotoDetectionTargetTable)
  end
  local groupData = self.PhotoDetectionGroupTable[DetectionGroupID]
  if not groupData then
    return
  end
  self.DetectionGroupID = DetectionGroupID
  self.Description = groupData.Description
  self.DetectionTargetList = {}
  for i = 1, #groupData.TargetID do
    self.DetectionTargetList[i] = {}
    self.DetectionTargetList[i].TargetID = groupData.TargetID[i]
    local targetData = self.PhotoDetectionTargetTable[groupData.TargetID[i]]
    if targetData then
      self.DetectionTargetList[i].TipPoint = targetData.TipPoint
      if self.ParentSubModule.bEnableDebug then
        UE.UKismetSystemLibrary.DrawDebugPoint(_SP.GetWorld(), _SP.TypeConversion.toUEVector(targetData.TipPoint), 50, _SP.TypeConversion.toUELinearColor(_SP.BaseType.FLinearColor.Green()), 20)
      end
      self.DetectionTargetList[i].DetectionPoints = targetData.DetectionPoint
      if self.ParentSubModule.bEnableDebug then
        for j = 1, #targetData.DetectionPoint do
          UE.UKismetSystemLibrary.DrawDebugPoint(_SP.GetWorld(), _SP.TypeConversion.toUEVector(targetData.DetectionPoint[j]), 50, _SP.TypeConversion.toUELinearColor(_SP.BaseType.FLinearColor.Red()), 20)
        end
      end
    end
  end
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_CSM_P_PhotoDetectionSystem:ClearDetectionData()
  self.DetectionGroupID = nil
  self.Description = nil
  self.DetectionTargetList = nil
  self.BoundRange = nil
  self.bDetectionSuccess = nil
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
end

function s_CSM_P_PhotoDetectionSystem:UpdateDetectionResult(bDetectionSuccess)
  if self.bDetectionSuccess == bDetectionSuccess then
    return
  end
  self.bDetectionSuccess = bDetectionSuccess
  self.OnPhotoDetectionDelegate:Broadcast(self.bDetectionSuccess)
  _SP.Logger.LogFormat("s_CSM_P_PhotoDetectionSystem : UpdateDetectionResult is %s", tostring(self.bDetectionSuccess))
end

function s_CSM_P_PhotoDetectionSystem:GetDetectionResult()
  return self.bDetectionSuccess
end

function s_CSM_P_PhotoDetectionSystem:GetDetectionDescription()
  return self.Description
end

function s_CSM_P_PhotoDetectionSystem:GetDetectionTargetList()
  if not self.DetectionGroupID then
    return
  end
  if not self.PhotoDetectionGroupTable[self.DetectionGroupID] then
    return
  end
  return self.PhotoDetectionGroupTable[self.DetectionGroupID].TargetID
end

function s_CSM_P_PhotoDetectionSystem:GetDetectionTipPoints()
  return self.DetectionTargetList
end

function s_CSM_P_PhotoDetectionSystem:SetDetectionRange(leftTop, rightBottom)
  self.BoundRange = _SP.BaseType.AABB2D:new(leftTop, rightBottom)
  self.bDetectionSuccess = nil
end

function s_CSM_P_PhotoDetectionSystem:GetDetectionTargetLocation()
  if not self.DetectionTargetList then
    return
  end
  local minBound, maxBound
  for i = 1, #self.DetectionTargetList do
    local DetectionPointList = self.DetectionTargetList[i].DetectionPoints
    if DetectionPointList and #DetectionPointList > 0 then
      if not minBound or not maxBound then
        local firstPoint = UE.FVector(DetectionPointList[1].x, DetectionPointList[1].y, DetectionPointList[1].z)
        minBound = firstPoint
        maxBound = firstPoint
      end
      for j = 1, #DetectionPointList do
        local curPoint = UE.FVector(DetectionPointList[j].x, DetectionPointList[j].y, DetectionPointList[j].z)
        minBound = UE.UKismetMathLibrary.Vector_ComponentMin(minBound, curPoint)
        maxBound = UE.UKismetMathLibrary.Vector_ComponentMax(maxBound, curPoint)
      end
    end
  end
  if minBound and maxBound then
    return (minBound + maxBound) / 2
  end
  _SP.Logger.LogWarn("s_CSM_P_PhotoDetectionSystem:GetDetectionTargetLocation Bounds is not valid.")
end

function s_CSM_P_PhotoDetectionSystem:LookAtDetectionTarget()
  local TargetLocation = self:GetDetectionTargetLocation()
  if TargetLocation then
    _SP.CameraSystem:SetCameraLookAt(TargetLocation)
  end
end

return s_CSM_P_PhotoDetectionSystem
