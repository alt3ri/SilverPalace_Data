local SMC_BW_SewerRegion = {}
SMC_BW_SewerRegion.WidgetPanelList = {}
SMC_BW_SewerRegion.WPSewerStreamingTuning = {
  ExitExpandDistance = 500,
  LIUnloadDelay = 3,
  GIReleaseDelay = 1,
  TransitionSampleInterval = 0.5,
  TransitionCommitDelay = 1.0,
  TransitionReverseCooldown = 1.0,
  MaxNewLoadRequestsPerUpdate = 1,
  GIDataLayerIndex = 0,
  WPGridArray = {
    "ProbeGIUnderground",
    "SewerEntrance",
    "HLOD0_64m_399m",
    "HLOD1_256m_599m",
    "MainGrid"
  }
}
SMC_BW_SewerRegion.SewerZoneEventType = {
  EnterSewer = "SewerZone.EnterSewer",
  ReturnSurface = "SewerZone.ReturnSurface"
}
SMC_BW_SewerRegion.TransmitWaitFrame = 10
SMC_BW_SewerRegion.TransmitTimeout = 30
SMC_BW_SewerRegion.InitialSpawnLITimeout = 45
SMC_BW_SewerRegion.InitialSpawnEnvTimeout = 10
SMC_BW_SewerRegion.InitialSpawnResolveTimeout = 30
return SMC_BW_SewerRegion
