local SMC_HD_HomeDecoration = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/SMC_HD_HomeDecoration")
local lt_HD_SoftDecoration_Instance = {}
lt_HD_SoftDecoration_Instance.__index = lt_HD_SoftDecoration_Instance

function lt_HD_SoftDecoration_Instance:New(ObjectLoader, InteractingObjectInstanceID, ObjectHandle, ConfigSnapshot)
  return setmetatable({
    ObjectLoader = ObjectLoader,
    InteractingObjectInstanceID = InteractingObjectInstanceID,
    ObjectHandle = ObjectHandle,
    ConfigSnapshot = ConfigSnapshot,
    SceneWidgetManager = nil,
    SceneWidgetComponentID = nil,
    IgnoreDitherPlotHandle = nil,
    bIsAIButlerSlot = false,
    bDestroyed = false
  }, lt_HD_SoftDecoration_Instance)
end

function lt_HD_SoftDecoration_Instance:OnSpawnCompleted(SpawnSpec, Dependencies)
  if not self:IsValid() or nil == SpawnSpec or nil == SpawnSpec.MountType then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>OnSpawnCompleted  Invalid instance or spawn specification, InstanceID=%s", tostring(self.InteractingObjectInstanceID)))
    return false
  end
  self.bIsAIButlerSlot = SpawnSpec.IsAIButlerSlot == true
  self:CreateAIButlerSceneWidget(SpawnSpec)
  if self:IsScenarioDitherMountType(SpawnSpec.MountType) then
    self:AddIgnoreDither()
  end
  if SMC_HD_HomeDecoration:IsSitMountType(SpawnSpec.MountType) then
    local ClaimSystem = Dependencies and Dependencies.ClaimSystem
    _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>OnSpawnCompleted  Sit mount type, begin chair binding, EntryID=%s, InstanceID=%s, MountType=%s, ClaimSystemReady=%s", tostring(SpawnSpec.EntryID), tostring(self.InteractingObjectInstanceID), tostring(SpawnSpec.MountType), tostring(nil ~= ClaimSystem)))
    self:BindChair(SpawnSpec.EntryID, ClaimSystem)
  end
  return true
end

function lt_HD_SoftDecoration_Instance:IsScenarioDitherMountType(MountType)
  MountType = tonumber(MountType)
  if nil == MountType then
    return false
  end
  if MountType == SMC_HD_HomeDecoration:ResolveAIButlerMountType() then
    return true
  end
  return MountType == SMC_HD_HomeDecoration:ResolveInviteAIMountType()
end

function lt_HD_SoftDecoration_Instance:GetPlotActorManagerSystem()
  if _SP.OwningGameInstance == nil then
    return nil
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    return nil
  end
  return GameSystemManager:GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
end

function lt_HD_SoftDecoration_Instance:AddIgnoreDither()
  if self.IgnoreDitherPlotHandle ~= nil then
    return true
  end
  if nil == self.ObjectHandle or nil == self.ObjectHandle.StateFlowItem then
    return false
  end
  local Actor = self.ObjectHandle.StateFlowItem.InteractingObjectActor
  if nil == Actor or not Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>AddIgnoreDither  actor is not a plot actor, InstanceID=%s", tostring(self.InteractingObjectInstanceID)))
    return false
  end
  local PlotHandle = tonumber(Actor.PlotActorInstanceID)
  if nil == PlotHandle or PlotHandle <= 0 then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>AddIgnoreDither  invalid plot actor instance id, InstanceID=%s, PlotActorInstanceID=%s", tostring(self.InteractingObjectInstanceID), tostring(Actor.PlotActorInstanceID)))
    return false
  end
  local PlotMgr = self:GetPlotActorManagerSystem()
  if nil == PlotMgr then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>AddIgnoreDither  plot actor manager unavailable, InstanceID=%s, PlotActorInstanceID=%s", tostring(self.InteractingObjectInstanceID), tostring(PlotHandle)))
    return false
  end
  PlotMgr:EnableScenarioDitherMode(PlotHandle, true)
  self.IgnoreDitherPlotHandle = PlotHandle
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>AddIgnoreDither  enabled, InstanceID=%s, PlotActorInstanceID=%s", tostring(self.InteractingObjectInstanceID), tostring(PlotHandle)))
  return true
end

function lt_HD_SoftDecoration_Instance:RemoveIgnoreDither()
  local PlotHandle = self.IgnoreDitherPlotHandle
  if nil == PlotHandle then
    return
  end
  self.IgnoreDitherPlotHandle = nil
  local PlotMgr = self:GetPlotActorManagerSystem()
  if nil == PlotMgr then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>RemoveIgnoreDither  plot actor manager unavailable, InstanceID=%s, PlotActorInstanceID=%s", tostring(self.InteractingObjectInstanceID), tostring(PlotHandle)))
    return
  end
  PlotMgr:EnableScenarioDitherMode(PlotHandle, false)
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>RemoveIgnoreDither  disabled, InstanceID=%s, PlotActorInstanceID=%s", tostring(self.InteractingObjectInstanceID), tostring(PlotHandle)))
end

function lt_HD_SoftDecoration_Instance:ResolveAIButlerTitleTopLocation(Actor)
  if nil == Actor or not Actor:IsValid() then
    return nil, false
  end
  local TopLocation = UE.FVector(0, 0, 0)
  UE.USPHomeDecorationFunctionLibrary.GetDecorationActorTopLocation(Actor, TopLocation)
  TopLocation = UE.FVector(TopLocation.X, TopLocation.Y, TopLocation.Z + SMC_HD_HomeDecoration.AIButlerTitleTopOffsetZ)
  return TopLocation, true
end

function lt_HD_SoftDecoration_Instance:CreateAIButlerSceneWidget(SpawnSpec)
  local AIButlerMountType = SMC_HD_HomeDecoration:ResolveAIButlerMountType()
  local bAIButlerMount = nil ~= SpawnSpec and nil ~= AIButlerMountType and SpawnSpec.MountType == AIButlerMountType
  if not bAIButlerMount or SpawnSpec.IsAIButlerSlot ~= true or nil ~= self.SceneWidgetComponentID or not self:IsValid() then
    if bAIButlerMount and SpawnSpec.IsAIButlerSlot ~= true then
      _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>CreateAIButlerSceneWidget  skip, slot is not AIButler, InstanceID=%s, MountType=%s", tostring(self.InteractingObjectInstanceID), tostring(SpawnSpec.MountType)))
    elseif bAIButlerMount then
      _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>CreateAIButlerSceneWidget  Skip, InstanceID=%s, HasWidget=%s, IsValid=%s, MountType=%s", tostring(self.InteractingObjectInstanceID), tostring(nil ~= self.SceneWidgetComponentID), tostring(self:IsValid()), tostring(SpawnSpec.MountType)))
    end
    return false
  end
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule or nil
  local SceneWidgetManager = self.SceneWidgetManager
  if nil == SceneWidgetManager and nil ~= CurrentModule then
    if nil ~= CurrentModule.GetSubModule then
      SceneWidgetManager = CurrentModule:GetSubModule("SceneWidgetManager")
    end
    if nil == SceneWidgetManager and nil ~= CurrentModule.SubModules then
      SceneWidgetManager = CurrentModule.SubModules.SceneWidgetManager
    end
  end
  local WidgetType = SMC_HD_HomeDecoration:ResolveAIButlerWidgetType()
  local World = nil ~= _SP.GetWorld and _SP.GetWorld() or nil
  local Actor = self.ObjectHandle and self.ObjectHandle:GetInteractingObjectActor() or nil
  if nil == SceneWidgetManager or nil == SceneWidgetManager.CreateSceneWidgetWithActor or nil == WidgetType or nil == World or nil == Actor or not Actor:IsValid() then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>CreateAIButlerSceneWidget, dependency unavailable, InstanceID=%s", tostring(self.InteractingObjectInstanceID)))
    return false
  end
  local WidgetTransform = Actor:GetTransform()
  local TopLocation, bFallback = self:ResolveAIButlerTitleTopLocation(Actor)
  if nil ~= TopLocation then
    WidgetTransform.Translation = TopLocation
  end
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>CreateAIButlerSceneWidget, InstanceID=%s, Fallback=%s, TopLocation=%s, WidgetTransform=%s", tostring(self.InteractingObjectInstanceID), tostring(bFallback), tostring(TopLocation), tostring(WidgetTransform)))
  local SceneWidgetComponentID = SceneWidgetManager:CreateSceneWidgetWithActor(World, WidgetType, WidgetTransform)
  if type(SceneWidgetComponentID) ~= "number" or SceneWidgetComponentID <= 0 then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>CreateAIButlerSceneWidget, create failed, InstanceID=%s, WidgetType=%s", tostring(self.InteractingObjectInstanceID), tostring(WidgetType)))
    return false
  end
  self.SceneWidgetManager = SceneWidgetManager
  self.SceneWidgetComponentID = SceneWidgetComponentID
  return true
end

function lt_HD_SoftDecoration_Instance:DestroyAIButlerSceneWidget()
  local SceneWidgetManager = self.SceneWidgetManager
  local SceneWidgetComponentID = self.SceneWidgetComponentID
  self.SceneWidgetManager = nil
  self.SceneWidgetComponentID = nil
  if nil ~= SceneWidgetManager and nil ~= SceneWidgetComponentID then
    SceneWidgetManager:RequestDestroySceneWidget(SceneWidgetComponentID)
  end
end

function lt_HD_SoftDecoration_Instance:SetSceneWidgetVisibility(bVisible)
  if not (type(bVisible) == "boolean" and self:IsValid()) or not self.bIsAIButlerSlot then
    return false
  end
  local AIButlerMountType = SMC_HD_HomeDecoration:ResolveAIButlerMountType()
  local MountType = self.ConfigSnapshot and tonumber(self.ConfigSnapshot.MountType) or nil
  if nil == AIButlerMountType or MountType ~= AIButlerMountType then
    return false
  end
  local SceneWidgetComponentID = self.SceneWidgetComponentID
  if nil == SceneWidgetComponentID then
    _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>SetSceneWidgetVisibility  scene widget not created, InstanceID=%s, bVisible=%s", tostring(self.InteractingObjectInstanceID), tostring(bVisible)))
    return false
  end
  local SceneWidgetManager = self.SceneWidgetManager
  if nil == SceneWidgetManager or nil == SceneWidgetManager.UpdateSceneWidgetVisibility then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>SetSceneWidgetVisibility  scene widget manager unavailable, InstanceID=%s, SceneWidgetComponentID=%s", tostring(self.InteractingObjectInstanceID), tostring(SceneWidgetComponentID)))
    return false
  end
  SceneWidgetManager:UpdateSceneWidgetVisibility(SceneWidgetComponentID, bVisible)
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>SetSceneWidgetVisibility  applied, InstanceID=%s, SceneWidgetComponentID=%s, bVisible=%s", tostring(self.InteractingObjectInstanceID), tostring(SceneWidgetComponentID), tostring(bVisible)))
  return true
end

function lt_HD_SoftDecoration_Instance:BindChair(EntryID, ClaimSystem)
  if not self:IsValid() or nil == ClaimSystem then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>BindChair  Invalid input, EntryID=%s, InstanceID=%s, ClaimSystemReady=%s", tostring(EntryID), tostring(self.InteractingObjectInstanceID), tostring(nil ~= ClaimSystem)))
    return false
  end
  if nil ~= self.ChairBindingHandle then
    return self.ClaimSystem == ClaimSystem and self.ChairBindingHandle.EntryID == EntryID and self.ChairBindingHandle.Status == "Ready"
  end
  local BindingHandle = ClaimSystem:BindChair(EntryID, self.ObjectHandle)
  if nil == BindingHandle then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>BindChair  Binding failed, EntryID=%s, InstanceID=%s", tostring(EntryID), tostring(self.InteractingObjectInstanceID)))
    return false
  end
  self.ClaimSystem = ClaimSystem
  self.ChairBindingHandle = BindingHandle
  return true
end

function lt_HD_SoftDecoration_Instance:UnbindChair()
  local ClaimSystem = self.ClaimSystem
  local BindingHandle = self.ChairBindingHandle
  self.ClaimSystem = nil
  self.ChairBindingHandle = nil
  if nil == BindingHandle then
    return true
  end
  local bUnbound = nil ~= ClaimSystem and ClaimSystem:UnbindChair(BindingHandle) == true
  if not bUnbound then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_SoftDecoration_Instance=>UnbindChair  Binding not found, InstanceID=%s", tostring(self.InteractingObjectInstanceID)))
  end
  return bUnbound
end

function lt_HD_SoftDecoration_Instance:ActivateInteractionActions(Slot)
  if not self:IsValid() or nil == Slot or Slot.bDestroyed or Slot.CurrentHandle ~= self then
    return
  end
  if self.InteractionSlot == Slot then
    return
  end
  if nil == self.ConfigSnapshot or Slot.Config:IsSitMountType(self.ConfigSnapshot.MountType) then
    return
  end
  local Delegate = self.ObjectHandle.Delegate_OnInteractingStateChange
  if Delegate:IsBinded() then
    _SP.Logger.LogError(string.format("[HomeDecoration] ActivateInteractionActions state delegate already bound, SlotID=%s", tostring(Slot:GetSlotID())))
    return
  end
  self.InteractionSlot = Slot
  Delegate:Bind(self, self.OnInteractionStateChanged)
  self:OnInteractionStateChanged(self.InteractingObjectInstanceID, nil, self.ObjectHandle:GetCurrentInteractingObjectState())
end

function lt_HD_SoftDecoration_Instance:OnInteractionStateChanged(InstanceID, LastState, CurrentState)
  local Slot = self.InteractionSlot
  if not (InstanceID == self.InteractingObjectInstanceID and self:IsValid()) or nil == Slot or Slot.bDestroyed or Slot.CurrentHandle ~= self then
    return
  end
  if nil == CurrentState or self.LastObservedInteractionState == CurrentState then
    return
  end
  self.LastObservedInteractionState = CurrentState
  local Snapshot = self.ConfigSnapshot
  if nil == Snapshot then
    return
  end
  local ActionType = Snapshot.InteractionActionType or 0
  if 0 == ActionType or CurrentState ~= Snapshot.InteractionTriggerState then
    return
  end
  local SlotID = Slot:GetSlotID()
  local DecorationItemID = Slot:GetCurrentDecorationItemID()
  local Owner = Slot.Dependencies.ResultOwner
  Owner.ParentSubModule.MainModule.EventDispatcher:DispatchEvent(SMC_HD_HomeDecoration.InteractionActionEvent, ActionType, SlotID, DecorationItemID, Snapshot.InteractionActionParam1)
end

function lt_HD_SoftDecoration_Instance:GetSpawnRoute()
  return SMC_HD_HomeDecoration.SpawnRoute.Soft
end

function lt_HD_SoftDecoration_Instance:GetConfigSnapshot()
  return self.ConfigSnapshot
end

function lt_HD_SoftDecoration_Instance:IsCharacterAllowed(CharacterID)
  CharacterID = tonumber(CharacterID)
  if nil == CharacterID or CharacterID <= 0 or nil == self.ConfigSnapshot then
    return true
  end
  local ForbiddenSet = self.ConfigSnapshot.InteractionForbiddenCharacterIDSet
  return nil == ForbiddenSet or true ~= ForbiddenSet[CharacterID]
end

function lt_HD_SoftDecoration_Instance:IsValid()
  if self.bDestroyed or self.ObjectLoader == nil or nil == self.ObjectHandle then
    return false
  end
  return self.ObjectLoader:GetTargetObjectHandle(self.InteractingObjectInstanceID) == self.ObjectHandle
end

function lt_HD_SoftDecoration_Instance:IsSoftMaterialActorReady()
  local Actor = self.ObjectHandle and self.ObjectHandle:GetInteractingObjectActor() or nil
  return nil ~= Actor and Actor:IsA(UE.ASPHomeDecorationSoftActor.StaticClass())
end

function lt_HD_SoftDecoration_Instance:ApplyWorldTransform(WorldTransform)
  if not self:IsValid() or nil == WorldTransform then
    return false
  end
  self.ObjectHandle:SetActorTransform(WorldTransform, true)
  return true
end

function lt_HD_SoftDecoration_Instance:ApplyParentRuleTransform(ParentActor, Semantic)
  if not self:IsValid() or nil == ParentActor or nil == Semantic or nil == tonumber(Semantic) then
    return false
  end
  local Actor = self.ObjectHandle:GetInteractingObjectActor()
  if nil == Actor or not Actor:IsValid() then
    return false
  end
  local FunctionLibrary = UE.USPHomeDecorationFunctionLibrary
  if nil == FunctionLibrary or nil == FunctionLibrary.ApplyDecorationParentRuleTransform then
    _SP.Logger.LogWarn("[HomeDecoration] lt_HD_SoftDecoration_Instance=>ApplyParentRuleTransform, ApplyDecorationParentRuleTransform is unavailable; skip parent transform update")
    return false
  end
  return FunctionLibrary.ApplyDecorationParentRuleTransform(Actor, ParentActor, tonumber(Semantic)) == true
end

function lt_HD_SoftDecoration_Instance:SetAttachmentModel(SlotID, DecorationItemID, SlotIndex, AttachmentItemID, BPClassPath)
  if not self:IsValid() then
    return false
  end
  local Actor = self.ObjectHandle:GetInteractingObjectActor()
  if not (nil ~= Actor and Actor:IsValid()) or not Actor:IsA(UE.ASPHomeDecorationSoftActor.StaticClass()) then
    return false
  end
  return Actor:SetAttachmentModel(tonumber(SlotID) or 0, tonumber(DecorationItemID) or 0, tonumber(SlotIndex) or 0, tonumber(AttachmentItemID) or 0, type(BPClassPath) == "string" and BPClassPath or "") == true
end

function lt_HD_SoftDecoration_Instance:SetMaterialScheme(ConfigSnapshot, Dependencies)
  if not self:IsValid() then
    return false
  end
  if nil == ConfigSnapshot then
    return false
  end
  if nil == Dependencies or nil == Dependencies.TypeConversion then
    return false
  end
  local Actor = self.ObjectHandle:GetInteractingObjectActor()
  if nil == Actor or not Actor:IsValid() then
    return false
  end
  if not self:IsSoftMaterialActorReady() then
    self.ConfigSnapshot = ConfigSnapshot
    return true
  end
  local ColorConfigs = UE.TArray(UE.FSPHomeDecorationSoftColorConfig())
  for _, ColorConfig in ipairs(ConfigSnapshot.ColorConfigs) do
    local ResolvedConfig = UE.FSPHomeDecorationSoftColorConfig()
    ResolvedConfig.MaterialSlotName = ColorConfig.MaterialSlotName or ""
    ResolvedConfig.ColorR = Dependencies.TypeConversion.toUELinearColorFromVector4(ColorConfig.ColorR)
    ResolvedConfig.ColorG = Dependencies.TypeConversion.toUELinearColorFromVector4(ColorConfig.ColorG)
    ResolvedConfig.ColorB = Dependencies.TypeConversion.toUELinearColorFromVector4(ColorConfig.ColorB)
    ResolvedConfig.ColorA = Dependencies.TypeConversion.toUELinearColorFromVector4(ColorConfig.ColorA)
    ColorConfigs:Add(ResolvedConfig)
  end
  self.ConfigSnapshot = ConfigSnapshot
  local bAccepted = Actor:RequestSoftMaterialVariant(ColorConfigs, SMC_HD_HomeDecoration.AppearanceLoadTag) == true
  return bAccepted
end

function lt_HD_SoftDecoration_Instance:Destroy()
  if self.bDestroyed then
    return
  end
  local ObjectHandle = self.ObjectHandle
  local bCanDestroy = self:IsValid()
  self:DestroyAIButlerSceneWidget()
  self:RemoveIgnoreDither()
  local Delegate = ObjectHandle and ObjectHandle.Delegate_OnInteractingStateChange
  if nil ~= Delegate and nil ~= Delegate.callbackinfo and Delegate.callbackinfo.luaobject == self then
    Delegate:UnBind()
  end
  self.InteractionSlot = nil
  self.LastObservedInteractionState = nil
  self.bDestroyed = true
  self:UnbindChair()
  self.ObjectLoader = nil
  self.InteractingObjectInstanceID = 0
  self.ObjectHandle = nil
  self.ConfigSnapshot = nil
  if bCanDestroy then
    ObjectHandle:DestroyInteractingObject()
  end
end

return lt_HD_SoftDecoration_Instance
