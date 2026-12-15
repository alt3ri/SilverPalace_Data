local SMC_Common_Claim = {}
SMC_Common_Claim.ClaimInstanceLuaTablePath = "Module/CommonSubModule/SubModule_Claim/ModuleSystem/Instances/lt_Common_Claim_Instance"
SMC_Common_Claim.ClaimObjectPoolSize = 20
SMC_Common_Claim.ClaimState = {
  Standed = 0,
  SittingDown = 1,
  Seated = 2,
  StandingUp = 3,
  Hiding = 4,
  Hidden = 5,
  EnterDoubSit = 11
}
SMC_Common_Claim.PauseTypes = {
  [UE.ESPGameSystemPauseType.UIOpen] = true,
  [UE.ESPGameSystemPauseType.EnterBattle] = true
}
SMC_Common_Claim.ClaimModuleName = "ClaimEditMode"
SMC_Common_Claim.DoubSitCharacterID = 311709007
SMC_Common_Claim.ActiveDis = 1000
SMC_Common_Claim.VignetteConfig = {
  FadeInTime = 0.5,
  FadeOutTime = 0.5,
  Intensity = 0.3,
  Opacity = 0.8,
  Softness = 0.25
}
SMC_Common_Claim.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadDistance = 6400,
      UnloadDistance = 7400,
      CullingCheckInterval = 0.1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadDistance = 5600,
      UnloadDistance = 6600,
      CullingCheckInterval = 0.1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadDistance = 4800,
      UnloadDistance = 5800,
      CullingCheckInterval = 0.1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadDistance = 4000,
      UnloadDistance = 5000,
      CullingCheckInterval = 0.1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadDistance = 3000,
      UnloadDistance = 4000,
      CullingCheckInterval = 0.1
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadDistance = 2500,
      UnloadDistance = 3000,
      CullingCheckInterval = 0.2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadDistance = 2100,
      UnloadDistance = 2500,
      CullingCheckInterval = 0.2
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadDistance = 1750,
      UnloadDistance = 2150,
      CullingCheckInterval = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadDistance = 1200,
      UnloadDistance = 1600,
      CullingCheckInterval = 0.25
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadDistance = 1200,
      UnloadDistance = 1600,
      CullingCheckInterval = 0.25
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      LoadDistance = 6400,
      UnloadDistance = 7400,
      CullingCheckInterval = 0.1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      LoadDistance = 5600,
      UnloadDistance = 6600,
      CullingCheckInterval = 0.1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      LoadDistance = 4800,
      UnloadDistance = 5800,
      CullingCheckInterval = 0.1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      LoadDistance = 4000,
      UnloadDistance = 5000,
      CullingCheckInterval = 0.1
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      LoadDistance = 3000,
      UnloadDistance = 4000,
      CullingCheckInterval = 0.1
    }
  },
  [-1] = {
    LoadDistance = 1200,
    UnloadDistance = 1400,
    CullingCheckInterval = 0.2
  }
}
local EClaimType = _SP.DataManager.DataEnumTypeConfig.EClaimType
if nil ~= EClaimType then
  SMC_Common_Claim.BehaviorLuaTablePath = {
    [EClaimType.Chair] = "Module/CommonSubModule/SubModule_Claim/ModuleSystem/Instances/Behaviors/lt_Common_Claim_Behavior_Chair",
    [EClaimType.Hideout] = "Module/CommonSubModule/SubModule_Claim/ModuleSystem/Instances/Behaviors/lt_Common_Claim_Behavior_Hideout"
  }
end
return SMC_Common_Claim
