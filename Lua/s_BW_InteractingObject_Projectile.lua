local s_BW_InteractingObject_Projectile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_InteractingObject_Projectile:OnConstruct()
  self.LoadingHandleMap = {}
  self.ObjectHandleMap = {}
  self.LocationMap = {}
  self.CurrentLogicID = 0
  self.ProjectileState = 0
  self.ComplexTestBlockLoadingHandle = nil
  self.ComplexTestBlockObjectHandle = nil
  self.ComplexTestTargetLoadingHandleMap = {}
  self.ComplexTestTargetIndexMap = {}
  self.ComplexTestTargetObjectHandleMap = {}
  self.PlatformCenterPos = nil
  self.PlatformPlacements = nil
end

function s_BW_InteractingObject_Projectile:OnInitialize()
end

function s_BW_InteractingObject_Projectile:OnUnInitialize()
end

function s_BW_InteractingObject_Projectile:CreateInteractionObject(InID)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:CreateTestProjectile" .. InID)
  local LoaderSystem = self.ParentSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  self.CurrentLogicID = self.CurrentLogicID + 1
  local ID = self.CurrentLogicID
  local LoadingHandle = LoaderSystem:LoadInteractingObject(InID)
  LoadingHandle.OnLoadingOver:Bind(self, self.OnLoadingOver, ID)
  self.LoadingHandleMap[ID] = LoadingHandle
end

function s_BW_InteractingObject_Projectile:CreateInteractingObjectByLoaction(InID, InLocation)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:CreateInteractingObjectByLoaction" .. InID)
  local LoaderSystem = self.ParentSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  self.CurrentLogicID = self.CurrentLogicID + 1
  local ID = self.CurrentLogicID
  local LoadingHandle = LoaderSystem:LoadInteractingObject(InID)
  if nil == LoadingHandle then
    return
  end
  LoadingHandle.OnLoadingOver:Bind(self, self.OnLoadingOverNoActive, ID)
  self.LoadingHandleMap[ID] = LoadingHandle
  self.LocationMap[ID] = InLocation
end

function s_BW_InteractingObject_Projectile:CreateTemplateItem(id)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:CreateTemplateItem")
  self:CreateInteractionObject(id)
end

function s_BW_InteractingObject_Projectile:CreatePhysicsBaseItem()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:CreatePhysicsBaseItem")
  self:CreateInteractionObject(1904)
end

function s_BW_InteractingObject_Projectile:CreatePhysicsPuzzleItem()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:CreatePhysicsPuzzleItem")
  self:CreateInteractionObject(1905)
end

function s_BW_InteractingObject_Projectile:CreateUnPhysicsPuzzleItem()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:CreateUnPhysicsPuzzleItem")
  self:CreateInteractionObject(4801)
end

function s_BW_InteractingObject_Projectile:ClearPhysicsItem()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ClearPhysicsItem")
  self:ClearAll()
end

function s_BW_InteractingObject_Projectile:CreateTestProjectile()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:CreateTestProjectile")
  self:CreateInteractionObject(1901)
end

function s_BW_InteractingObject_Projectile:ChangeProjectileBySimulate()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ChangeProjectileBySimulate")
  for key, item in pairs(self.ObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor:SetUsePhysics(false)
    end
  end
end

function s_BW_InteractingObject_Projectile:ChangeProjectileByPhysics()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ChangeProjectileByPhysics")
  for key, item in pairs(self.ObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor:SetUsePhysics(true)
    end
  end
end

function s_BW_InteractingObject_Projectile:TestApplyForce()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:TestApplyForce")
  for key, item in pairs(self.ObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      local x = math.random() * 2 - 1
      local y = math.random() * 2 - 1
      local z = math.random()
      local ActorLocation = item.StateFlowItem.InteractingObjectActor:K2_GetActorLocation()
      local SweepResult = UE.FHitResult()
      item.StateFlowItem.InteractingObjectActor:K2_SetActorLocation(UE.FVector(ActorLocation.X, ActorLocation.Y, ActorLocation.Z + 200), false, SweepResult, false)
      item.StateFlowItem.InteractingObjectActor:FireInDirection(UE.FVector(x, y, z))
    end
  end
end

function s_BW_InteractingObject_Projectile:TestOpenPhysics()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:TestOpenPhysics")
  for key, item in pairs(self.ObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor:SetUsePhysics(true)
      item.StateFlowItem.InteractingObjectActor:OpenPhysics(true)
    end
  end
end

function s_BW_InteractingObject_Projectile:TestClosePhysics()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:TestClosePhysics")
  for key, item in pairs(self.ObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor:SetUsePhysics(true)
      item.StateFlowItem.InteractingObjectActor:OpenPhysics(false)
    end
  end
end

function s_BW_InteractingObject_Projectile:ProjectileTestOpenCCD()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ProjectileTestOpenCCD")
  for key, item in pairs(self.ObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor:SetPhysicsCCD(true)
    end
  end
  for key, item in pairs(self.ComplexTestTargetObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor:SetPhysicsCCD(true)
    end
  end
end

function s_BW_InteractingObject_Projectile:ProjectileTestCloseCCD()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ProjectileTestCloseCCD")
  for key, item in pairs(self.ObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor:SetPhysicsCCD(false)
    end
  end
  for key, item in pairs(self.ComplexTestTargetObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor:SetPhysicsCCD(false)
    end
  end
end

function s_BW_InteractingObject_Projectile:ProjectileSetSpeed(speed)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ProjectileSetSpeed")
  for key, item in pairs(self.ObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor.InitSpeed = speed
    end
  end
end

function s_BW_InteractingObject_Projectile:ProjectileSetImpulse(impulse)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ProjectileSetImpulse")
  for key, item in pairs(self.ObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      item.StateFlowItem.InteractingObjectActor.InitImpulse = impulse
    end
  end
end

function s_BW_InteractingObject_Projectile:OnLoadingOver(InstanceID, LogicID)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:OnLoadingOver")
  local LoadingHandle = self.LoadingHandleMap[LogicID]
  if nil ~= LoadingHandle then
    local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if nil ~= RoleManagerModule then
      local SpawnLocation = self.LocationMap[LogicID]
      if nil == SpawnLocation then
        local X, Y, Z = RoleManagerModule:GetCharacterLocation()
        local FX, FY, FZ = RoleManagerModule:GetCharacterDirection()
        local PlayerLocation = UE.FVector(X, Y, Z)
        local PlayerForward = UE.FVector(FX, FY, FZ)
        SpawnLocation = PlayerLocation + PlayerForward * 100.0 + UE.FVector(0, 0, 50.0)
      end
      local trans = _SP.TypeConversion.NewTransform(SpawnLocation, _SP.BaseType.FRotator:new(0, 0, 0))
      self.ObjectHandleMap[LogicID] = LoadingHandle:CreateLoadedInteractingObject(trans, 0, true)
      self.ObjectHandleMap[LogicID].Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver, LogicID)
    end
  end
end

function s_BW_InteractingObject_Projectile:OnLoadingOverNoActive(InstanceID, LogicID)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:OnLoadingOverNoActive")
  local LoadingHandle = self.LoadingHandleMap[LogicID]
  if nil ~= LoadingHandle then
    local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if nil ~= RoleManagerModule then
      local SpawnLocation = self.LocationMap[LogicID]
      if nil == SpawnLocation then
        local X, Y, Z = RoleManagerModule:GetCharacterLocation()
        local FX, FY, FZ = RoleManagerModule:GetCharacterDirection()
        local PlayerLocation = UE.FVector(X, Y, Z)
        local PlayerForward = UE.FVector(FX, FY, FZ)
        SpawnLocation = PlayerLocation + PlayerForward * 100.0 + UE.FVector(0, 0, 50.0)
      end
      local trans = _SP.TypeConversion.NewTransform(SpawnLocation, _SP.BaseType.FRotator:new(0, 0, 0))
      self.ObjectHandleMap[LogicID] = LoadingHandle:CreateLoadedInteractingObject(trans, 0, false)
      self.ObjectHandleMap[LogicID].Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver, LogicID)
    end
  end
end

function s_BW_InteractingObject_Projectile:OnInteractingObjectCreateOver(InstanceID, LogicID)
  self.ObjectHandleMap[LogicID].Delegate_OnInteractingCreateOver:UnBind()
  self.ObjectHandleMap[LogicID].Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingObjectStateChange, LogicID)
end

function s_BW_InteractingObject_Projectile:OnInteractingObjectStateChange(InteractingObjectInstanceID, LastState, CurrentState, LogicID)
  if -1 ~= LastState or 0 == CurrentState then
  end
end

function s_BW_InteractingObject_Projectile:CreateProjectileComplexTestScene(num)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:CreateProjectileComplexTestScene")
  self:ProjectileComplexTest_Clear()
  local LoaderSystem = self.ParentSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  self.CurrentLogicID = self.CurrentLogicID + 1
  local ID = self.CurrentLogicID
  self.ComplexTestBlockLoadingHandle = LoaderSystem:LoadInteractingObject(1903)
  self.ComplexTestBlockLoadingHandle.OnLoadingOver:Bind(self, self.OnBlockLoadingOver, ID)
  for index = 1, num do
    self.CurrentLogicID = self.CurrentLogicID + 1
    local ID = self.CurrentLogicID
    local LoadingHandle = LoaderSystem:LoadInteractingObject(1901)
    LoadingHandle.OnLoadingOver:Bind(self, self.OnTargetLoadingOver, ID)
    self.ComplexTestTargetLoadingHandleMap[ID] = LoadingHandle
    self.ComplexTestTargetIndexMap[ID] = index
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil ~= RoleManagerModule then
    local X, Y, Z = RoleManagerModule:GetCharacterLocation()
    local FX, FY, FZ = RoleManagerModule:GetCharacterDirection()
    local PlayerLocation = UE.FVector(X, Y, Z)
    local PlayerForward = UE.FVector(FX, FY, FZ)
    self.PlatformCenterPos = PlayerLocation + PlayerForward * 400.0 + UE.FVector(0, 0, 25)
    self.PlatformPlacements = UE.UInteractingObjectManager.GeneratePlatformPlacements(num, self.PlatformCenterPos, 250, 250, 48, -15, 10, 60)
  end
end

function s_BW_InteractingObject_Projectile:OnBlockLoadingOver(InstanceID, LogicID)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:OnBlockLoadingOver")
  local LoadingHandle = self.ComplexTestBlockLoadingHandle
  if nil ~= LoadingHandle then
    local trans = _SP.TypeConversion.NewTransform(self.PlatformCenterPos, _SP.BaseType.FRotator:new(0, 0, 0))
    self.ComplexTestBlockObjectHandle = LoadingHandle:CreateLoadedInteractingObject(trans, 0, true)
  end
end

function s_BW_InteractingObject_Projectile:OnTargetLoadingOver(InstanceID, LogicID)
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:OnTargetLoadingOver")
  local LoadingHandle = self.ComplexTestTargetLoadingHandleMap[LogicID]
  local Index = self.ComplexTestTargetIndexMap[LogicID]
  if nil ~= LoadingHandle then
    local Pos = self.PlatformPlacements[Index]
    local trans = _SP.TypeConversion.NewTransform(Pos, _SP.BaseType.FRotator:new(0, 0, 0))
    self.ComplexTestTargetObjectHandleMap[LogicID] = LoadingHandle:CreateLoadedInteractingObject(trans, 0, true)
  end
end

function s_BW_InteractingObject_Projectile:ProjectileComplexTest_SinglePhysics(impulse)
  if type(impulse) ~= "number" then
    impulse = 1500
  end
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ProjectileComplexTest_SingleKinematics %d", impulse)
  for key, item in pairs(self.ComplexTestTargetObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      local x = math.random() * 2 - 1
      local y = math.random() * 2 - 1
      item.StateFlowItem.InteractingObjectActor.InitImpulse = impulse
      item.StateFlowItem.InteractingObjectActor:SetUsePhysics(true)
      item.StateFlowItem.InteractingObjectActor:FireInDirection(UE.FVector(x, y, 0))
      break
    end
  end
end

function s_BW_InteractingObject_Projectile:ProjectileComplexTest_MultiplePhysics(impulse)
  if type(impulse) ~= "number" then
    impulse = 1500
  end
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ProjectileComplexTest_MultiplePhysics %d", impulse)
  for key, item in pairs(self.ComplexTestTargetObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      local x = math.random() * 2 - 1
      local y = math.random() * 2 - 1
      item.StateFlowItem.InteractingObjectActor.InitImpulse = impulse
      item.StateFlowItem.InteractingObjectActor:SetUsePhysics(true)
      item.StateFlowItem.InteractingObjectActor:FireInDirection(UE.FVector(x, y, 0))
    end
  end
end

function s_BW_InteractingObject_Projectile:ProjectileComplexTest_SingleKinematics(speed)
  if type(speed) ~= "number" then
    speed = 1500
  end
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ProjectileComplexTest_SingleKinematics %d", speed)
  for key, item in pairs(self.ComplexTestTargetObjectHandleMap) do
    if item.StateFlowItem.InteractingObjectActor ~= nil then
      local x = math.random() * 2 - 1
      local y = math.random() * 2 - 1
      item.StateFlowItem.InteractingObjectActor.InitSpeed = speed
      item.StateFlowItem.InteractingObjectActor:SetUsePhysics(false)
      item.StateFlowItem.InteractingObjectActor:FireInDirection(UE.FVector(x, y, 0))
      break
    end
  end
end

function s_BW_InteractingObject_Projectile:ProjectileComplexTest_Clear()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ProjectileComplexTest_Clear")
  self:ClearAll()
end

function s_BW_InteractingObject_Projectile:DestroyItem(InItem)
  if InItem:IsInteractingObjectCreated() then
    InItem:DestroyInteractingObject()
  else
    InItem:MarkAsDestroy()
  end
end

function s_BW_InteractingObject_Projectile:CreateAllInteractingObjectTest()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn(string.format("CreateAllInteractingObjectTest RoleManagerModule is nil"))
    return
  end
  local AllInteractingIds = self:GetAllInteractingId()
  local forward = UE.FVector(1, 0, 0)
  local right = UE.FVector(0, 1, 0)
  local X, Y, Z = RoleManagerModule:GetCharacterLocation()
  local PlayerLocation = UE.FVector(X, Y, Z)
  local ForwardOffset = 100.0
  local XSpacing = 400.0
  local YSpacing = 400.0
  local MatrixOrigin = PlayerLocation + forward * ForwardOffset + UE.FVector(0, 0, -50.0)
  local TotalCount = #AllInteractingIds
  local ColCount = math.ceil(math.sqrt(TotalCount))
  local RowCount = math.ceil(TotalCount / ColCount)
  local HalfWidth = (ColCount - 1) * XSpacing * 0.5
  local HalfHeight = (RowCount - 1) * YSpacing * 0.5
  local Index = 1
  for Row = 0, RowCount - 1 do
    for Col = 0, ColCount - 1 do
      if TotalCount < Index then
        return
      end
      local InteractingId = AllInteractingIds[Index]
      local OffsetX = Col * XSpacing - HalfWidth
      local OffsetY = Row * YSpacing - HalfHeight
      local SpawnLocation = MatrixOrigin + right * OffsetX + forward * OffsetY
      self:CreateInteractingObjectByLoaction(InteractingId, SpawnLocation)
      Index = Index + 1
    end
  end
end

function s_BW_InteractingObject_Projectile:GetAllInteractingId()
  local IdList = {}
  local TableData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_InteractingObjectEntryTable)
  for _, v in pairs(TableData) do
    table.insert(IdList, v.ID)
  end
  return IdList
end

function s_BW_InteractingObject_Projectile:ClearAll()
  _SP.Logger.Log("s_BW_InteractingObject_Projectile:ProjectileComplexTest_Clear")
  for key, item in pairs(self.ObjectHandleMap) do
    self:DestroyItem(item)
  end
  if self.ComplexTestBlockObjectHandle ~= nil then
    self:DestroyItem(self.ComplexTestBlockObjectHandle)
  end
  self.ComplexTestBlockLoadingHandle = nil
  self.ComplexTestBlockObjectHandle = nil
  for key, item in pairs(self.ComplexTestTargetObjectHandleMap) do
    self:DestroyItem(item)
  end
  self.ObjectHandleMap = {}
  self.ComplexTestTargetLoadingHandleMap = {}
  self.ComplexTestTargetIndexMap = {}
  self.ComplexTestTargetObjectHandleMap = {}
  self.PlatformCenterPos = nil
  self.PlatformPlacements = nil
end

return s_BW_InteractingObject_Projectile
