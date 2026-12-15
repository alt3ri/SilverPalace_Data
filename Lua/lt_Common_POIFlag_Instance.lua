local lt_Common_POIFlag_Instance = {}

function lt_Common_POIFlag_Instance:Init(InParentSystem, InID, InInstanceData)
  self.ParentSystem = InParentSystem
  self.ID = InID
  self.InstanceData = InInstanceData
  self.bIsLoaded = false
  self.bIsLoadedOver = false
  self.bIsCreated = false
  self.bIsCreatedOver = false
  self.InteractingObjectLoadHandle = nil
  self.InteractingObjectHandle = nil
  self.CoreTickHandle = nil
  self.bIconUpdated = false
  self.IconUpdateElapsed = 0
  self.IconUpdateInterval = 1
  self.bSceneWidgetVisible = false
  self.bHeightPass = false
  self:ProcessInteractingObject()
end

function lt_Common_POIFlag_Instance:OnCoreTick(DeltaTime)
  if self.InteractingObjectLoadHandle and self.bIsLoadedOver == false and self.InteractingObjectLoadHandle:GetIsLoadingFinish() then
    self.bIsLoaded = true
    self.bIsLoadedOver = true
    local trans = _SP.TypeConversion.NewTransform(self.InstanceData.Position, self.InstanceData.Rotation)
    self.InteractingObjectHandle = self.InteractingObjectLoadHandle:CreateLoadedInteractingObject(trans, 0)
    if self.InteractingObjectHandle then
      self.bIsCreated = true
    end
  end
  if self.InteractingObjectHandle and true == self.bIsCreated and false == self.bIsCreatedOver and self.InteractingObjectHandle:IsInteractingObjectCreated() then
    self.bIsCreatedOver = true
    self:CreateSceneWidget()
    self:UpdateSceneWidgetIcon()
  end
  if true == self.bIsCreatedOver then
    if not self.bIconUpdated then
      self.IconUpdateElapsed = self.IconUpdateElapsed + (DeltaTime or 0)
      if self.IconUpdateElapsed >= self.IconUpdateInterval then
        self.IconUpdateElapsed = 0
        self:UpdateSceneWidgetIcon()
      end
    end
    self:UpdateSceneWidgetVisibilityByDistanceAndHeight()
  end
end

function lt_Common_POIFlag_Instance:ProcessInteractingObject()
  local InteractingObjectSystem = self.ParentSystem:GetInteractingObjectSystem()
  if nil == InteractingObjectSystem then
    _SP.Logger.LogError("[POIFlag] InteractingObjectSystem is nil")
    return
  end
  local InteractingEntityID = self.ParentSystem.InteractingEntityID
  if nil == InteractingEntityID or 0 == InteractingEntityID then
    _SP.Logger.LogError("[POIFlag] InteractingEntityID is invalid")
    return
  end
  local LoadingHandle = InteractingObjectSystem:LoadInteractingObject(InteractingEntityID, self.ParentSystem.ParentSubModule.SubModuleConfig.ModuleName)
  if nil == LoadingHandle then
    _SP.Logger.LogError("[POIFlag] LoadInteractingObject returned nil")
    return
  end
  self.InteractingObjectLoadHandle = LoadingHandle
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function lt_Common_POIFlag_Instance:CreateSceneWidget()
  local SceneWidgetSubModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("SceneWidgetManager")
  if not SceneWidgetSubModule then
    return
  end
  local InteractingObjectInstanceID = self.InteractingObjectHandle and self.InteractingObjectHandle.InteractingObjectInstanceID or -1
  if InteractingObjectInstanceID < 0 then
    return
  end
  self.SceneWidgetCompID = SceneWidgetSubModule:CreateSceneWidget(34, UE.ESPActorType.e_at_Interacting, InteractingObjectInstanceID)
  if not self.SceneWidgetCompID then
    _SP.Logger.LogWarn("[POIFlag] CreateSceneWidget failed, WidgetType=34, ConsumerID=%s", tostring(InteractingObjectInstanceID))
  end
end

function lt_Common_POIFlag_Instance:UpdateSceneWidgetIcon()
  if not self.SceneWidgetCompID or not self.ParentSystem then
    return
  end
  local POITaskModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("POITaskModule")
  if not POITaskModule or not POITaskModule.GetPoiTaskTriggerInfo then
    return
  end
  local _, IconID = POITaskModule:GetPoiTaskTriggerInfo(self.ID)
  if nil == IconID or 0 == IconID then
    return
  end
  local IconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, IconID)
  local IconPath = IconCfg and IconCfg.TopIconPath
  if nil == IconPath or "" == IconPath then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("SceneWidgetManager")
  local NavigationPOIWidgetSystem = SceneWidgetSubModule and SceneWidgetSubModule:GetSubModuleSystem("NavigationPOIWidgetSystem")
  if not NavigationPOIWidgetSystem then
    return
  end
  NavigationPOIWidgetSystem:UpdateIcon(self.SceneWidgetCompID, IconPath)
  self.bIconUpdated = true
end

function lt_Common_POIFlag_Instance:DestroySceneWidget()
  if not self.SceneWidgetCompID then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("SceneWidgetManager")
  if SceneWidgetSubModule then
    SceneWidgetSubModule:RequestDestroySceneWidget(self.SceneWidgetCompID)
  end
  self.SceneWidgetCompID = nil
end

function lt_Common_POIFlag_Instance:UpdateSceneWidgetVisibilityByDistanceAndHeight()
  if not self.SceneWidgetCompID then
    return
  end
  if self.ParentSystem and self.ParentSystem:IsHideAllPOIFlag() then
    self:SetSceneWidgetVisibility(false)
    return
  end
  local RoleManagerSubModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if not RoleManagerSubModule then
    return
  end
  local PlayerX, PlayerY, PlayerZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  local ShowDistance = self.ParentSystem.ShowDistance
  local HideDistance = self.ParentSystem.HideDistance
  local CloseShowDistance = self.ParentSystem.CloseShowDistance
  local CloseHideDistance = self.ParentSystem.CloseHideDistance
  local ShowHeight = self.ParentSystem.ShowHeight
  local HideHeight = self.ParentSystem.HideHeight
  local ShowDistSq = ShowDistance * ShowDistance
  local HideDistSq = HideDistance * HideDistance
  local CloseShowDistSq = CloseShowDistance * CloseShowDistance
  local CloseHideDistSq = CloseHideDistance * CloseHideDistance
  local RelativePlayerZ = PlayerZ
  local WorldRegionModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("WorldRegionModule")
  if WorldRegionModule and WorldRegionModule.GetCurrentSubRegionAverageGroundSurface then
    local bSuccess, AverageGroundSurface = WorldRegionModule:GetCurrentSubRegionAverageGroundSurface()
    if bSuccess and type(AverageGroundSurface) == "number" then
      RelativePlayerZ = PlayerZ - AverageGroundSurface
    end
  end
  local bHeightEnabled = ShowHeight > 0 and HideHeight > 0
  local bHeightPass = true
  if bHeightEnabled then
    if ShowHeight >= HideHeight then
      if self.bHeightPass then
        bHeightPass = HideHeight <= RelativePlayerZ
      else
        bHeightPass = ShowHeight <= RelativePlayerZ
      end
    elseif self.bHeightPass then
      bHeightPass = HideHeight >= RelativePlayerZ
    else
      bHeightPass = ShowHeight >= RelativePlayerZ
    end
  end
  self.bHeightPass = bHeightPass
  local Pos = self.InstanceData.Position
  local dx = Pos.x - PlayerX
  local dy = Pos.y - PlayerY
  local distSq = dx * dx + dy * dy
  local bShouldVisible = self.bSceneWidgetVisible
  if self.bSceneWidgetVisible then
    if HideDistSq < distSq or CloseHideDistSq > distSq or false == bHeightPass then
      bShouldVisible = false
    end
  elseif ShowDistSq >= distSq and CloseShowDistSq <= distSq and bHeightPass then
    bShouldVisible = true
  end
  if bShouldVisible ~= self.bSceneWidgetVisible then
    self:SetSceneWidgetVisibility(bShouldVisible)
  end
end

function lt_Common_POIFlag_Instance:Destroy()
  self:DestroySceneWidget()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.InteractingObjectHandle then
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle:DestroyInteractingObject()
    self.InteractingObjectHandle = nil
  end
  if nil ~= self.InteractingObjectLoadHandle then
    self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    self.InteractingObjectLoadHandle:Cancel()
    self.InteractingObjectLoadHandle:OnUnInitialize()
    self.InteractingObjectLoadHandle = nil
  end
  self.ID = nil
  self.InstanceData = nil
  self.ParentSystem = nil
  self.bSceneWidgetVisible = nil
  self.bIconUpdated = nil
  self.IconUpdateElapsed = nil
  self.IconUpdateInterval = nil
end

function lt_Common_POIFlag_Instance:SetSceneWidgetVisibility(bVisible)
  if not self.SceneWidgetCompID then
    return
  end
  local SceneWidgetSubModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("SceneWidgetManager")
  local NavigationPOIWidgetSystem = SceneWidgetSubModule and SceneWidgetSubModule:GetSubModuleSystem("NavigationPOIWidgetSystem")
  if NavigationPOIWidgetSystem then
    NavigationPOIWidgetSystem:UpdateVisibleByAnimation(self.SceneWidgetCompID, bVisible)
    self.bSceneWidgetVisible = bVisible
  end
end

return lt_Common_POIFlag_Instance
