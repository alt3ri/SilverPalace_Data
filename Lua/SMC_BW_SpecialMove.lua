local SMC_BW_SpecialMove = {}
SMC_BW_SpecialMove.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {MaxActivatableDistance = 11000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {MaxActivatableDistance = 10000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {MaxActivatableDistance = 9000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {MaxActivatableDistance = 8000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {MaxActivatableDistance = 7000}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {MaxActivatableDistance = 5000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {MaxActivatableDistance = 4000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {MaxActivatableDistance = 3000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {MaxActivatableDistance = 2500},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {MaxActivatableDistance = 1600}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {MaxActivatableDistance = 11000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {MaxActivatableDistance = 10000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {MaxActivatableDistance = 9000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {MaxActivatableDistance = 8000},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {MaxActivatableDistance = 7000}
  }
}
local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
SMC_BW_SpecialMove.AllowedSpecialMoveTypeSet = {
  [UE.ESPSpecialMoveFunction.HookMove] = true,
  [UE.ESPSpecialMoveFunction.StepCross] = true,
  [UE.ESPSpecialMoveFunction.Vaulting] = true,
  [UE.ESPSpecialMoveFunction.Crouching] = true,
  [UE.ESPSpecialMoveFunction.ShortCrouching] = true,
  [UE.ESPSpecialMoveFunction.NarrowWalking] = true,
  [UE.ESPSpecialMoveFunction.TrackFlying] = true,
  [UE.ESPSpecialMoveFunction.SM_EnterFall] = true,
  [UE.ESPSpecialMoveFunction.SM_Mantle] = true,
  [UE.ESPSpecialMoveFunction.SM_RapidAscent] = true,
  [UE.ESPSpecialMoveFunction.SM_RapidDescent] = true,
  [UE.ESPSpecialMoveFunction.SM_JumpUp] = true
}
SMC_BW_SpecialMove.SystemFunction2SpecialMoveMap = {
  [SystemFunctionType.SM_HookMove] = {
    UE.ESPSpecialMoveFunction.HookMove
  },
  [SystemFunctionType.SM_StepCross] = {
    UE.ESPSpecialMoveFunction.StepCross
  },
  [SystemFunctionType.SM_Vaulting] = {
    UE.ESPSpecialMoveFunction.Vaulting
  },
  [SystemFunctionType.SM_Crouching] = {
    UE.ESPSpecialMoveFunction.Crouching
  },
  [SystemFunctionType.SM_ShortCrouching] = {
    UE.ESPSpecialMoveFunction.ShortCrouching
  },
  [SystemFunctionType.SM_NarrowWalking] = {
    UE.ESPSpecialMoveFunction.NarrowWalking
  },
  [SystemFunctionType.SM_TrackFlying] = {
    UE.ESPSpecialMoveFunction.TrackFlying
  },
  [SystemFunctionType.SM_EnterFall] = {
    UE.ESPSpecialMoveFunction.SM_EnterFall
  },
  [SystemFunctionType.SM_Mantle] = {
    UE.ESPSpecialMoveFunction.SM_Mantle
  },
  [SystemFunctionType.SM_RapidAscent] = {
    UE.ESPSpecialMoveFunction.SM_RapidAscent
  },
  [SystemFunctionType.SM_RapidDescent] = {
    UE.ESPSpecialMoveFunction.SM_RapidDescent
  }
}
SMC_BW_SpecialMove.SystemFunctionTrigger2SpecialMoveMap = {
  [SystemFunctionType.SM_JumpTrigger] = {
    UE.ESPSpecialMoveFunction.SM_JumpUp
  },
  [SystemFunctionType.SM_HookMoveTrigger] = {
    UE.ESPSpecialMoveFunction.HookMove
  },
  [SystemFunctionType.SM_StepCrossTrigger] = {
    UE.ESPSpecialMoveFunction.StepCross
  },
  [SystemFunctionType.SM_VaultingTrigger] = {
    UE.ESPSpecialMoveFunction.Vaulting
  },
  [SystemFunctionType.SM_CrouchingTrigger] = {
    UE.ESPSpecialMoveFunction.Crouching
  },
  [SystemFunctionType.SM_ShortCrouchingTrigger] = {
    UE.ESPSpecialMoveFunction.ShortCrouching
  },
  [SystemFunctionType.SM_NarrowWalkingTrigger] = {
    UE.ESPSpecialMoveFunction.NarrowWalking
  },
  [SystemFunctionType.SM_TrackFlyingTrigger] = {
    UE.ESPSpecialMoveFunction.TrackFlying
  },
  [SystemFunctionType.SM_EnterFallTrigger] = {
    UE.ESPSpecialMoveFunction.SM_EnterFall
  },
  [SystemFunctionType.SM_MantleTrigger] = {
    UE.ESPSpecialMoveFunction.SM_Mantle
  },
  [SystemFunctionType.SM_RapidAscentTrigger] = {
    UE.ESPSpecialMoveFunction.SM_RapidAscent
  },
  [SystemFunctionType.SM_RapidDescentTrigger] = {
    UE.ESPSpecialMoveFunction.SM_RapidDescent
  }
}
return SMC_BW_SpecialMove
