local SMC_Common_InstanceConflict = {
  InteractingPlotActorDTPath = "/Game/LogicRes/DevelopGame/InteractableObject/PlotConfig/DT_PlotInteractingActorConfig.DT_PlotInteractingActorConfig",
  UpstreamSystemNameIndexes = {
    UE.ESPLESystemType.WorldRegionEditMode
  },
  Priority = {
    None = 0,
    NormalTask = 10,
    AffinityAssistant = 40,
    FollowAssistant = 50,
    TrackTask = 100
  }
}
local P = SMC_Common_InstanceConflict.Priority
SMC_Common_InstanceConflict.SystemPriorityMap = {
  AffinityAssistant = P.AffinityAssistant,
  FollowAssistant = P.FollowAssistant
}
SMC_Common_InstanceConflict.InternalOccupancyName = "InternalOccupancy"
return SMC_Common_InstanceConflict
