local SMC_HD_HomeDecoration = {}
SMC_HD_HomeDecoration.WidgetPanelList = {}
SMC_HD_HomeDecoration.LoadState = {
  Idle = "Idle",
  Loading = "Loading",
  Ready = "Ready",
  ReadyWithErrors = "ReadyWithErrors",
  Destroying = "Destroying"
}
SMC_HD_HomeDecoration.SlotState = {
  Idle = "Idle",
  Loading = "Loading",
  Ready = "Ready",
  Replacing = "Replacing",
  Failed = "Failed",
  Destroying = "Destroying"
}
SMC_HD_HomeDecoration.SpawnRoute = {
  Invalid = 0,
  Hard = 1,
  Soft = 2
}
SMC_HD_HomeDecoration.OperationType = {InitialLoad = 1, ReplaceSoft = 2}
SMC_HD_HomeDecoration.SoftLoaderModuleName = "HomeDecoration"
SMC_HD_HomeDecoration.InteractionLogicEventKey = {
  Start = "HomeDecorationInteractionStart",
  Finish = "HomeDecorationInteractionFinish"
}
SMC_HD_HomeDecoration.HardLoadTag = "HomeDecorationHard"
SMC_HD_HomeDecoration.AppearanceLoadTag = "HomeDecorationAppearance"
SMC_HD_HomeDecoration.InitialLoadTimeoutSeconds = 30
SMC_HD_HomeDecoration.SlotActorOutlineStencilValue = 32
SMC_HD_HomeDecoration.RuntimeEditStateActorPath = "/Game/InteractableObjectActor/HomeSysterm/BP_HightLightOutlinePostprocessVolume.BP_HightLightOutlinePostprocessVolume_C"
SMC_HD_HomeDecoration.GScenarioBlackBoardStyleID = 1
SMC_HD_HomeDecoration.GScenarioBlackBoardFadeInTime = 0
SMC_HD_HomeDecoration.GScenarioBlackBoardFadeOutTime = 0.1
SMC_HD_HomeDecoration.GScenarioActorCreateTimeoutSeconds = 10
local HomeDecorationMountType = _SP.DataManager.DataEnumTypeConfig.HomeDecorationMountType
SMC_HD_HomeDecoration.HardMountTypes = {
  HomeDecorationMountType.Wall,
  HomeDecorationMountType.Floor,
  HomeDecorationMountType.Ceiling
}
SMC_HD_HomeDecoration.SitMountTypes = {
  HomeDecorationMountType.Chair,
  HomeDecorationMountType.Bench,
  HomeDecorationMountType.Sofa
}

function SMC_HD_HomeDecoration:IsSitMountType(MountType)
  if nil == MountType then
    return false
  end
  self.SitMountTypeMap = self.SitMountTypeMap or self:BuildMountTypeMap(self.SitMountTypes)
  return self.SitMountTypeMap[MountType] == true
end

SMC_HD_HomeDecoration.RuntimeEditHiddenMountTypes = {
  HomeDecorationMountType.AIButler,
  HomeDecorationMountType.NpcInvite
}
SMC_HD_HomeDecoration.InviteAIMountType = HomeDecorationMountType.NpcInvite
SMC_HD_HomeDecoration.AIButlerMountType = HomeDecorationMountType.AIButler
SMC_HD_HomeDecoration.AIButlerWidgetType = 35
SMC_HD_HomeDecoration.AIButlerTitleFallbackHeight = 180
SMC_HD_HomeDecoration.AIButlerTitleTopOffsetZ = 30

function SMC_HD_HomeDecoration:BuildMountTypeMap(MountTypes)
  local MountTypeMap = {}
  for _, MountType in ipairs(MountTypes or {}) do
    if type(MountType) == "number" then
      MountTypeMap[MountType] = true
    end
  end
  return MountTypeMap
end

function SMC_HD_HomeDecoration:ResolveInviteAIMountType()
  return self.InviteAIMountType
end

function SMC_HD_HomeDecoration:ResolveAIButlerMountType()
  return self.AIButlerMountType
end

function SMC_HD_HomeDecoration:ResolveAIButlerWidgetType()
  return self.AIButlerWidgetType
end

function SMC_HD_HomeDecoration:BuildRuntimeEditHiddenMountTypeMap()
  return self:BuildMountTypeMap(self.RuntimeEditHiddenMountTypes)
end

function SMC_HD_HomeDecoration:BuildHardMountTypeMap()
  return self:BuildMountTypeMap(self.HardMountTypes)
end

function SMC_HD_HomeDecoration:ResolveSpawnRoute(MountType)
  local HomeDecorationMountType = _SP.DataManager.DataEnumTypeConfig.HomeDecorationMountType
  if nil == HomeDecorationMountType or nil == MountType or MountType == HomeDecorationMountType.None then
    return self.SpawnRoute.Invalid
  end
  self.HardMountTypeMap = self.HardMountTypeMap or self:BuildHardMountTypeMap()
  return self.HardMountTypeMap[MountType] and self.SpawnRoute.Hard or self.SpawnRoute.Soft
end

function SMC_HD_HomeDecoration:IsRuntimeEditHiddenMountType(MountType)
  local HomeDecorationMountType = _SP.DataManager.DataEnumTypeConfig.HomeDecorationMountType
  if nil == HomeDecorationMountType or nil == MountType then
    return false
  end
  self.RuntimeEditHiddenMountTypeMap = self.RuntimeEditHiddenMountTypeMap or self:BuildRuntimeEditHiddenMountTypeMap()
  return self.RuntimeEditHiddenMountTypeMap[MountType] == true
end

SMC_HD_HomeDecoration.InteractionActionEvent = "HomeDecoration.InteractionActionTriggered"
SMC_HD_HomeDecoration.ScenarioActionType = _SP.DataManager.DataEnumTypeConfig.HomeDecorationInteractionActionType.Scenario
return SMC_HD_HomeDecoration
