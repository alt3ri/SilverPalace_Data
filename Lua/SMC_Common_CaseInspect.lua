local SMC_Common_CaseInspect = {}
SMC_Common_CaseInspect.CaseInspectState = {
  None = 1,
  SelectFile = 2,
  ViewPhoto = 3,
  InvestigateScene = 4,
  InspectItem = 5,
  ObserveNPC = 6,
  Settlement = 7,
  Enjoyment = 8
}
SMC_Common_CaseInspect.ObserveNPCAudioID = 30054
SMC_Common_CaseInspect.ThresholdAngle = 60
SMC_Common_CaseInspect.AlternateLightObjectID = 6301
SMC_Common_CaseInspect.AlternateLightModuleName = "CaseInspectAlternateLight"
SMC_Common_CaseInspect.AlternateLightStartState = 1
SMC_Common_CaseInspect.AlternateLightSampleRingCount = 4
SMC_Common_CaseInspect.AlternateLightDefaultNormalOuterConeAngle = 6
SMC_Common_CaseInspect.AlternateLightDefaultNormalInnerConeAngle = 4
SMC_Common_CaseInspect.AlternateLightDefaultInspectOuterConeAngle = 10
SMC_Common_CaseInspect.AlternateLightDefaultInspectInnerConeAngle = 8
SMC_Common_CaseInspect.AlternateLightDefaultNormalIntensity = 200
SMC_Common_CaseInspect.AlternateLightDefaultNormalAttenuationRadius = 1000
SMC_Common_CaseInspect.AlternateLightDefaultInspectIntensity = 100
SMC_Common_CaseInspect.AlternateLightDefaultInspectAttenuationRadius = 1000
SMC_Common_CaseInspect.AlternateLightNormalOuterConeAngleLimit = {Min = 1.0E-4, Max = 89}
SMC_Common_CaseInspect.AlternateLightNormalInnerConeAngleLimit = {Min = 0, Max = 89}
SMC_Common_CaseInspect.AlternateLightInspectOuterConeAngleLimit = {Min = 1.0E-4, Max = 89}
SMC_Common_CaseInspect.AlternateLightInspectInnerConeAngleLimit = {Min = 0, Max = 89}
SMC_Common_CaseInspect.AlternateLightNormalIntensityLimit = {
  Min = 0,
  Max = math.huge
}
SMC_Common_CaseInspect.AlternateLightNormalAttenuationRadiusLimit = {
  Min = 0.01,
  Max = math.huge
}
SMC_Common_CaseInspect.AlternateLightInspectIntensityLimit = {
  Min = 0,
  Max = math.huge
}
SMC_Common_CaseInspect.AlternateLightInspectAttenuationRadiusLimit = {
  Min = 0.01,
  Max = math.huge
}
SMC_Common_CaseInspect.AlternateLightState = {
  LightOff = 1,
  NormalLightOpening = 2,
  NormalLightOpened = 3,
  NormalLightClosing = 4,
  ItemLightOpening = 5,
  ItemLightOpened = 6,
  ItemLightClosing = 7,
  SwitchingToItemLight = 8,
  SwitchingToNormalLight = 9
}
SMC_Common_CaseInspect.AlternateLightLogicEventKey = {
  OpenNormalLight = "OpenNormalLight",
  OpenItemLight = "OpenItemLight",
  CloseLight = "CloseLight",
  SwitchLight = "SwitchLight"
}
SMC_Common_CaseInspect.AlternateLightMode = {Normal = 1, InspectItem = 2}
SMC_Common_CaseInspect.ExposureFinishLogicEventKey = "Revealed"
SMC_Common_CaseInspect.AlternateLightConfigSheetPrefix = "C_CI_ALSConfig_"
SMC_Common_CaseInspect.AlternateLightConfigKey = {
  NormalOuterConeAngle = "ALSNormalOuterConeAngle",
  NormalInnerConeAngle = "ALSNormalInnerConeAngle",
  InspectOuterConeAngle = "ALSInspectOuterConeAngle",
  InspectInnerConeAngle = "ALSInspectInnerConeAngle",
  NormalIntensity = "ALSNormalIntensity",
  NormalAttenuationRadius = "ALSNormalAttenuationRadius",
  InspectIntensity = "ALSInspectIntensity",
  InspectAttenuationRadius = "ALSInspectAttenuationRadius"
}
SMC_Common_CaseInspect.ObjectLightObjectID = 6330
SMC_Common_CaseInspect.ObjectLightModuleName = "CaseInspectObjectLight"
SMC_Common_CaseInspect.ObjectLightStartState = 0
SMC_Common_CaseInspect.ObjectLightLogicEventKey = {OpenLight = "OpenLight", CloseLight = "CloseLight"}
SMC_Common_CaseInspect.ObjectLightConfigSheetPrefix = "C_CI_OLConfig_"
SMC_Common_CaseInspect.ObjectLightConfigKey = {
  OuterConeAngle = "OuterConeAngle",
  InnerConeAngle = "InnerConeAngle",
  Intensity = "Intensity",
  AttenuationRadius = "AttenuationRadius"
}
SMC_Common_CaseInspect.ObjectLightDefaultOuterConeAngle = 6
SMC_Common_CaseInspect.ObjectLightDefaultInnerConeAngle = 4
SMC_Common_CaseInspect.ObjectLightDefaultIntensity = 200
SMC_Common_CaseInspect.ObjectLightDefaultAttenuationRadius = 1000
SMC_Common_CaseInspect.ObjectLightOuterConeAngleLimit = {Min = 1.0E-4, Max = 89}
SMC_Common_CaseInspect.ObjectLightInnerConeAngleLimit = {Min = 0, Max = 89}
SMC_Common_CaseInspect.ObjectLightIntensityLimit = {
  Min = 0,
  Max = math.huge
}
SMC_Common_CaseInspect.ObjectLightAttenuationRadiusLimit = {
  Min = 0.01,
  Max = math.huge
}
SMC_Common_CaseInspect.CaseInspectConfigKey = {
  RevealTime = "AlternateLightSourceRevealTime",
  HiddenClueCollisionBoxSide = "HiddenClueCollisionBoxSide"
}
SMC_Common_CaseInspect.AlternateLightClueShowType = "AlternateLightSource"
SMC_Common_CaseInspect.AlternateLightClueShowTypeDefaultValue = 1
SMC_Common_CaseInspect.ClueSheetNamePrefix = "C_CI_Clue_"
SMC_Common_CaseInspect.ClueUISheetNamePrefix = "C_CI_ClueUI_"
SMC_Common_CaseInspect.CaseInspectInstancePhotoLuaPath = "Module/CommonSubModule/SubModule_CaseInspect/ModuleSystem/Instance/lt_CSM_CI_CaseInspectInstance_Photo"
SMC_Common_CaseInspect.CaseInspectInstanceSceneLuaPath = "Module/CommonSubModule/SubModule_CaseInspect/ModuleSystem/Instance/lt_CSM_CI_CaseInspectInstance_Scene"
SMC_Common_CaseInspect.CaseInspectInstanceNPCLuaPath = "Module/CommonSubModule/SubModule_CaseInspect/ModuleSystem/Instance/lt_CSM_CI_CaseInspectInstance_NPC"
SMC_Common_CaseInspect.AudioIDs = {
  14302,
  14303,
  14053,
  14054
}
return SMC_Common_CaseInspect
