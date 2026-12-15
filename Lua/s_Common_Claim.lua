local s_Common_Claim = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_Claim:OnConstruct()
  _SP.Logger.Log("s_Common_Claim:OnConstruct")
  self.RawClaimTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_Claim)
  self.SystemNameIndex = nil
  self.InstanceStateChangeBindID = nil
  self.ClaimRecords = {}
  self.PendingList = {}
  self.InstancePool = {}
  self.HomeDecorationChairs = {}
  self.HomeDecorationChairInstances = {}
  self.ClaimTypeEnabled = {
    [_SP.DataManager.DataEnumTypeConfig.EClaimType.Hideout] = false
  }
  self.CurrentScaleConfig = nil
  self.DynamicScaleChangeEventID = nil
  self.RoleManagerSubModule = nil
  self.VisibilityModule = nil
  self.CoreTickHandle = nil
  self.CullingCheckTimer = 0
  self.bDebugDraw = false
  self.DebugDrawTickHandle = nil
end

function s_Common_Claim:OnInitialize()
  self.RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  self.VisibilityModule = self.ParentSubModule.MainModule:GetSubModule("VisibilityModule")
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  _SP.Logger.Log(string.format("s_Common_Claim:OnInitialize, InstanceSystem=%s", tostring(nil ~= InstanceSystem)))
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.ClaimEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
    _SP.Logger.Log(string.format("s_Common_Claim:OnInitialize, SystemNameIndex=%s, BindID=%s", tostring(self.SystemNameIndex), tostring(self.InstanceStateChangeBindID)))
  end
  self.InteractingObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("InteractingObjectSubModule")
  if nil ~= _SP.DynamicScaleSystem then
    self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
    self:OnDynamicScaleChange()
  end
  self:CreateObjectPool()
end

function s_Common_Claim:OnActive()
  if self.CoreTickHandle == nil then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function s_Common_Claim:OnClear()
  local Groups = {}
  for _, Group in pairs(self.HomeDecorationChairs) do
    table.insert(Groups, Group)
  end
  for _, Group in ipairs(Groups) do
    self:UnbindChair(Group)
  end
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.DebugDrawTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.DebugDrawTickHandle)
    self.DebugDrawTickHandle = nil
  end
  self.bDebugDraw = false
end

function s_Common_Claim:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.ClaimObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ClaimInstanceLuaTablePath).New()
    table.insert(self.InstancePool, Object)
  end
end

function s_Common_Claim:OnUnInitialize()
  self:OnClear()
  if self.DynamicScaleChangeEventID ~= nil then
    if nil ~= _SP.DynamicScaleSystem then
      _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
    end
    self.DynamicScaleChangeEventID = nil
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= self.InstanceStateChangeBindID then
    if nil ~= InstanceSystem then
      InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    end
    self.InstanceStateChangeBindID = nil
  end
  for InstanceID in pairs(self.HomeDecorationChairs) do
    self:UnbindChair(InstanceID)
  end
  for _, ClaimRecord in pairs(self.ClaimRecords) do
    if nil ~= ClaimRecord.Instance then
      ClaimRecord.Instance:Destroy_Base()
    end
  end
  self.ClaimRecords = {}
  self.InstancePool = {}
  self.CurrentScaleConfig = nil
  self.RoleManagerSubModule = nil
  self.VisibilityModule = nil
  self.SystemNameIndex = nil
  self.PendingList = {}
end

function s_Common_Claim:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  for _, id in pairs(InstanceIDs) do
    local ClaimData = self.RawClaimTable[id]
    local ClaimRecord = self.ClaimRecords[id]
    if nil ~= ClaimData then
      if nil == ClaimRecord then
        ClaimRecord = {
          ID = id,
          ClaimData = ClaimData,
          InstanceState = InstanceState,
          bDistanceCulled = false,
          Instance = nil
        }
        self.ClaimRecords[id] = ClaimRecord
      else
        ClaimRecord.ClaimData = ClaimData
        ClaimRecord.InstanceState = InstanceState
      end
      self.PendingList[id] = true
    else
      if nil ~= ClaimRecord and InstanceState == SwitchState.Unload then
        ClaimRecord.InstanceState = InstanceState
        self.PendingList[id] = true
      else
      end
    end
  end
end

function s_Common_Claim:LoadClaim(id, ClaimData)
  local InteractingEntityID = ClaimData.InteractingEntityID
  if nil == InteractingEntityID or 0 == InteractingEntityID then
    _SP.Logger.LogError(string.format("s_Common_Claim:LoadClaim, InteractingEntityID is invalid for Claim ID=%d", id))
    return nil
  end
  local instance = table.remove(self.InstancePool)
  if nil == instance then
    instance = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ClaimInstanceLuaTablePath).New()
  end
  instance:OnConstruct_Base(self, id, ClaimData)
  return instance
end

function s_Common_Claim:UnloadClaim(id)
  local ClaimRecord = self.ClaimRecords[id]
  local instance = ClaimRecord and ClaimRecord.Instance or nil
  if nil ~= instance then
    ClaimRecord.Instance = nil
    instance:Destroy_Base()
    table.insert(self.InstancePool, instance)
  end
end

function s_Common_Claim:OnDynamicScaleChange()
  local ScaleConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig
  local LevelConfig
  if nil ~= ScaleConfig and nil ~= _SP.DynamicScaleSystem then
    local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
    local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
    local PlatformConfig = ScaleConfig[ScalePlatform]
    if nil ~= PlatformConfig then
      LevelConfig = PlatformConfig[ScaleLevel]
    end
    if nil == LevelConfig then
      LevelConfig = ScaleConfig[-1]
    end
  end
  self.CurrentScaleConfig = LevelConfig
  self.CullingCheckTimer = 0
  if nil == self.CurrentScaleConfig or self.CurrentScaleConfig.CullingCheckInterval <= 0 then
    self:ResetDistanceCulling()
  end
end

function s_Common_Claim:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_Common_Claim:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  local CullingCheckInterval = self.CurrentScaleConfig and self.CurrentScaleConfig.CullingCheckInterval or 0
  if CullingCheckInterval > 0 then
    self.CullingCheckTimer = self.CullingCheckTimer + (DeltaTime or 0)
    if CullingCheckInterval <= self.CullingCheckTimer then
      self.CullingCheckTimer = 0
      if not self:RunDistanceCulling() then
        self:ResetDistanceCulling()
      end
      self:ProcessPendingClaims()
    end
  else
    self:ProcessPendingClaims()
  end
end

function s_Common_Claim:TryCreateClaim(ClaimRecord)
  if ClaimRecord.Instance == nil then
    ClaimRecord.Instance = self:LoadClaim(ClaimRecord.ID, ClaimRecord.ClaimData)
    if ClaimRecord.Instance == nil then
      _SP.Logger.LogError(string.format("[Claim] s_Common_Claim:TryCreateClaim, Claim ID=%d, load failed", ClaimRecord.ID))
    end
  end
  return ClaimRecord.Instance
end

function s_Common_Claim:ApplyClaimInstanceState(ClaimRecord)
  local instance = ClaimRecord.Instance
  if nil == instance then
    return
  end
  if ClaimRecord.InstanceState == UE.ESPLEInstancesState.Active then
    if not instance:IsActive() then
      instance:Activate()
    else
      _SP.Logger.LogFormat("[Claim] s_Common_Claim:ApplyClaimInstanceState, Claim ID=%d, is already active", ClaimRecord.ID)
    end
  elseif ClaimRecord.InstanceState == UE.ESPLEInstancesState.Deactive then
    if instance:IsActive() then
      instance:Deactivate()
    else
      _SP.Logger.LogFormat("[Claim] s_Common_Claim:ApplyClaimInstanceState, Claim ID=%d, is already deactive", ClaimRecord.ID)
    end
  end
end

function s_Common_Claim:IsClaimTypeEnabled(ClaimType)
  return self.ClaimTypeEnabled[ClaimType or _SP.DataManager.DataEnumTypeConfig.EClaimType.Chair] ~= false
end

function s_Common_Claim:SetClaimTypeEnabled(ClaimType, bEnabled)
  if self:IsClaimTypeEnabled(ClaimType) == bEnabled then
    return
  end
  self.ClaimTypeEnabled[ClaimType] = bEnabled
  for id, ClaimRecord in pairs(self.ClaimRecords) do
    local RecordType = ClaimRecord.ClaimData.ClaimType or _SP.DataManager.DataEnumTypeConfig.EClaimType.Chair
    if RecordType == ClaimType then
      self.PendingList[id] = true
    end
  end
end

function s_Common_Claim:ProcessPendingClaims()
  if next(self.PendingList) == nil then
    return
  end
  local PendingIDs = {}
  for id in pairs(self.PendingList) do
    table.insert(PendingIDs, id)
  end
  for _, id in ipairs(PendingIDs) do
    if self.PendingList[id] == true then
      self.PendingList[id] = nil
      local ClaimRecord = self.ClaimRecords[id]
      if nil ~= ClaimRecord then
        local InstanceState = ClaimRecord.InstanceState
        if InstanceState == UE.ESPLEInstancesState.Unload then
          if nil ~= ClaimRecord.Instance then
            ClaimRecord.Instance:Deactivate()
            self:UnloadClaim(id)
          end
          self.ClaimRecords[id] = nil
        elseif ClaimRecord.bDistanceCulled or not self:IsClaimTypeEnabled(ClaimRecord.ClaimData.ClaimType) then
          if nil ~= ClaimRecord.Instance then
            ClaimRecord.Instance:Deactivate()
            self:UnloadClaim(id)
          end
        else
          self:TryCreateClaim(ClaimRecord)
          self:ApplyClaimInstanceState(ClaimRecord)
        end
      end
    end
  end
end

function s_Common_Claim:SetDistanceCulled(id, ClaimRecord, bDistanceCulled)
  if ClaimRecord.bDistanceCulled == bDistanceCulled then
    return
  end
  ClaimRecord.bDistanceCulled = bDistanceCulled
  self.PendingList[id] = true
end

function s_Common_Claim:ResetDistanceCulling()
  for id, ClaimRecord in pairs(self.ClaimRecords) do
    if ClaimRecord.bDistanceCulled then
      self:SetDistanceCulled(id, ClaimRecord, false)
    end
  end
end

function s_Common_Claim:IsClaimVisible(id, Position, VisibilityDistance)
  if nil == Position or type(VisibilityDistance) ~= "number" or nil == self.VisibilityModule or type(self.VisibilityModule.CheckStaticObjectVisibility) ~= "function" or nil == self.SystemNameIndex or "number" ~= type(Position.z) then
    return true
  end
  local IsVisible = self.VisibilityModule:CheckStaticObjectVisibility(id, self.SystemNameIndex, Position.x, Position.y, Position.z, VisibilityDistance)
  return false ~= IsVisible
end

function s_Common_Claim:UpdateClaimCullingState(id, ClaimRecord, PlayerX, PlayerY, LoadDistanceSquared, UnloadDistanceSquared)
  local Position = ClaimRecord.ClaimData and ClaimRecord.ClaimData.Position
  if not self.CurrentScaleConfig or not Position then
    _SP.Logger.LogWarn(string.format("[Claim] s_Common_Claim:UpdateClaimCullingState, Claim ID=%d, Position is invalid", id))
    self:SetDistanceCulled(id, ClaimRecord, false)
    return
  end
  local DeltaX = PlayerX - Position.x
  local DeltaY = PlayerY - Position.y
  local DistanceSquared = DeltaX * DeltaX + DeltaY * DeltaY
  local bDistanceCulled = false
  if ClaimRecord.Instance == nil then
    bDistanceCulled = LoadDistanceSquared < DistanceSquared
  elseif ClaimRecord.bDistanceCulled then
    bDistanceCulled = LoadDistanceSquared < DistanceSquared
  else
    bDistanceCulled = UnloadDistanceSquared <= DistanceSquared
  end
  if not bDistanceCulled then
    local VisibilityDistance = self.CurrentScaleConfig.LoadDistance
    if ClaimRecord.Instance ~= nil and not ClaimRecord.bDistanceCulled then
      VisibilityDistance = self.CurrentScaleConfig.UnloadDistance
    end
    bDistanceCulled = not self:IsClaimVisible(id, Position, VisibilityDistance)
  end
  self:SetDistanceCulled(id, ClaimRecord, bDistanceCulled)
end

function s_Common_Claim:RunDistanceCulling()
  if self.CurrentScaleConfig == nil then
    return
  end
  if nil == self.RoleManagerSubModule or type(self.RoleManagerSubModule.GetCurrentCharacterLocation) ~= "function" then
    return
  end
  local PlayerX, PlayerY = self.RoleManagerSubModule:GetCurrentCharacterLocation()
  if type(PlayerX) ~= "number" or type(PlayerY) ~= "number" then
    return
  end
  local LoadDistance = self.CurrentScaleConfig.LoadDistance
  local UnloadDistance = self.CurrentScaleConfig.UnloadDistance
  if type(LoadDistance) ~= "number" or type(UnloadDistance) ~= "number" or LoadDistance >= UnloadDistance then
    return
  end
  local LoadDistanceSquared = LoadDistance * LoadDistance
  local UnloadDistanceSquared = UnloadDistance * UnloadDistance
  for id, ClaimRecord in pairs(self.ClaimRecords) do
    if ClaimRecord.InstanceState == UE.ESPLEInstancesState.Unload then
      self.PendingList[id] = true
    elseif ClaimRecord.InstanceState == UE.ESPLEInstancesState.Load or ClaimRecord.InstanceState == UE.ESPLEInstancesState.Active or ClaimRecord.InstanceState == UE.ESPLEInstancesState.Deactive then
      self:UpdateClaimCullingState(id, ClaimRecord, PlayerX, PlayerY, LoadDistanceSquared, UnloadDistanceSquared)
    end
  end
  return true
end

function s_Common_Claim:GetInteractingObjectSystem()
  if self.InteractingObjectModule then
    return self.InteractingObjectModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return nil
end

function s_Common_Claim:BindChair(EntryID, ObjectHandle)
  local InstanceID = type(ObjectHandle) == "table" and ObjectHandle.InteractingObjectInstanceID or nil
  if type(EntryID) ~= "number" or EntryID <= 0 or type(InstanceID) ~= "number" or InstanceID <= 0 or ObjectHandle.StateFlowItem == nil or type(ObjectHandle.GetInteractingObjectActor) ~= "function" then
    _SP.Logger.LogError(string.format("[Claim] s_Common_Claim=>BindChair  Invalid input, EntryID=%s, InstanceID=%s", tostring(EntryID), tostring(InstanceID)))
    return nil
  end
  local Actor = ObjectHandle:GetInteractingObjectActor()
  local Loader = self:GetInteractingObjectSystem()
  if not (nil ~= Actor and Actor:IsValid()) or nil == Loader or Loader:GetTargetObjectHandle(InstanceID) ~= ObjectHandle then
    return nil
  end
  local Binding = require("Module/CommonSubModule/SubModule_Claim/ModuleSystem/Instances/lt_Common_Claim_ChairBinding")
  return Binding.New(self, EntryID, ObjectHandle)
end

function s_Common_Claim:UnbindChair(BindingHandle)
  local InstanceID = type(BindingHandle) == "table" and BindingHandle.InstanceID or BindingHandle
  local Group = self.HomeDecorationChairs[InstanceID]
  if nil == Group or type(BindingHandle) == "table" and Group ~= BindingHandle then
    return false
  end
  Group.Callback = nil
  Group.CallbackOwner = nil
  Group:Destroy()
  return true
end

function s_Common_Claim:LeaveChair()
  for _, ClaimRecord in pairs(self.ClaimRecords) do
    local instance = ClaimRecord.Instance
    if nil ~= instance and instance.Behavior and instance.Behavior.LeaveChair then
      instance.Behavior:LeaveChair()
      return
    end
  end
end

function s_Common_Claim:DebugDraw()
end

function s_Common_Claim:OnDebugDrawTick()
end

return s_Common_Claim
