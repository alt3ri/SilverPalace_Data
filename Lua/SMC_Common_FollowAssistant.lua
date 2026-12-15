local SMC_Common_FollowAssistant = {}
SMC_Common_FollowAssistant.FollowAssistantBasePath = "Module/CommonSubModule/SubModule_FollowAssistant/Instances/lt_Common_FollowAssistant_Base"
SMC_Common_FollowAssistant.ObjectPoolSize = 5
SMC_Common_FollowAssistant.IdleState = 0
SMC_Common_FollowAssistant.ControlledState = 1
SMC_Common_FollowAssistant.InteractState = 2
SMC_Common_FollowAssistant.AutoDestroyDistance = 3000
SMC_Common_FollowAssistant.SP_MIN_FLOOR_DIST = 1.9
SMC_Common_FollowAssistant.SP_MAX_FLOOR_DIST = 2.4
SMC_Common_FollowAssistant.SP_AVERAGE_FLOOR_DIST = 0
SMC_Common_FollowAssistant.HandHoldCapsuleRadius = 20
SMC_Common_FollowAssistant.HandHoldCapsuleHalfHeight = 70
SMC_Common_FollowAssistant.HandHoldMaxHeightDiff = 44
SMC_Common_FollowAssistant.HandHoldConfig = {
  ExtraPSMName = "SM_HandHold",
  ExtraLoadActions = {
    "RotateInPlace_L",
    "RotateInPlace_R"
  },
  bEnable = true
}
SMC_Common_FollowAssistant.AssistantType = {DuoSit = "DuoSit", Default = "Default"}
SMC_Common_FollowAssistant.AssistantClassMap = {
  [SMC_Common_FollowAssistant.AssistantType.DuoSit] = "Module/CommonSubModule/SubModule_FollowAssistant/Instances/lt_Common_FollowAssistant_DuoSit",
  [SMC_Common_FollowAssistant.AssistantType.Default] = "Module/CommonSubModule/SubModule_FollowAssistant/Instances/lt_Common_FollowAssistant_SeqPlayer"
}
SMC_Common_FollowAssistant.TemplateTypeMap = {
  [311709005] = SMC_Common_FollowAssistant.AssistantType.DuoSit
}
SMC_Common_FollowAssistant.SpecialHoladHandID = 311709003
SMC_Common_FollowAssistant.DuoSitConfig = {
  DuoSitSeqId = 79991,
  SourceInteractID = 311704003,
  OffsetTransform = {
    Location = {
      X = -25,
      Y = 40,
      Z = 0
    },
    Rotation = {
      Pitch = 0,
      Yaw = 90,
      Roll = 0
    }
  }
}
SMC_Common_FollowAssistant.HorizontalPlaneOffset = 5
SMC_Common_FollowAssistant.TransitionConfig = {
  PlayerFaceToActorDuration = 1.5,
  ActorFaceToPlayerDuration = 2,
  NPCRotateLimit = 0.1,
  NPCRotateBlendIn = 0.7,
  NPCRotateBlendOut = 0.7,
  AdjustDistanceTimeout = 0.5
}
return SMC_Common_FollowAssistant
