local lt_Common_Claim_Behavior_Hideout = _SP.MakeClass("Module/CommonSubModule/SubModule_Claim/ModuleSystem/Instances/Behaviors/lt_Common_Claim_Behavior_Base")

function lt_Common_Claim_Behavior_Hideout:GetPostProcessing()
  return _SP.ModuleManager:GetSubModule("PostProcessing")
end

function lt_Common_Claim_Behavior_Hideout:FadeInVignette()
  if self.bVignetteShown then
    return
  end
  local PostProcessing = self:GetPostProcessing()
  if nil == PostProcessing then
    _SP.Logger.LogWarn("lt_Common_Claim_Behavior_Hideout:FadeInVignette, empty PostProcessingModule")
    return
  end
  local VignetteConfig = self.Owner.ParentSystem.ParentSubModule.SubModuleConfig.VignetteConfig
  self.bVignetteShown = true
  PostProcessing:SetVignetteEffectWithParams(true, VignetteConfig.FadeInTime, VignetteConfig.Intensity, VignetteConfig.Opacity, VignetteConfig.Softness)
end

function lt_Common_Claim_Behavior_Hideout:FadeOutVignette()
  if not self.bVignetteShown then
    return
  end
  self.bVignetteShown = false
  local PostProcessing = self:GetPostProcessing()
  if nil == PostProcessing then
    _SP.Logger.LogWarn("lt_Common_Claim_Behavior_Hideout:FadeOutVignette, empty PostProcessingModule")
    return
  end
  local VignetteConfig = self.Owner.ParentSystem.ParentSubModule.SubModuleConfig.VignetteConfig
  local VignetteParams = UE.FPPSettingsParams_Vignette()
  VignetteParams.VignetteEnableAdvanced = true
  VignetteParams.VignetteIntensity = 0.5
  VignetteParams.VignetteOpacity = 0.8
  VignetteParams.VignetteSoftness = 0.25
  VignetteParams.VignetteColor = UE.FLinearColor()
  PostProcessing:SetPPSettingsVignetteParams(VignetteParams)
  PostProcessing:RequestVignetteFadeOut(VignetteConfig.FadeOutTime)
end

function lt_Common_Claim_Behavior_Hideout:FinishInteractive()
  local FunctionalNPCModule = _SP.ModuleManager.CurrentModule:GetSubModule("FunctionalNPCModule")
  local InteractiveSystem = FunctionalNPCModule and FunctionalNPCModule:GetSubModuleSystem("InteractiveSystem") or nil
  if InteractiveSystem and self.Owner.InteractingObjectHandle then
    InteractiveSystem:FinishInteractive(self.Owner.InteractingObjectHandle.InteractingObjectInstanceID, false)
  end
end

function lt_Common_Claim_Behavior_Hideout:OnInteractingObjectStateChange(LastState, CurrentState)
  local ClaimState = self.Owner.ParentSystem.ParentSubModule.SubModuleConfig.ClaimState
  if LastState == ClaimState.Standed and CurrentState == ClaimState.Hiding then
    local slots = self.Owner:GetSlotWorldTransforms()
    if 0 == #slots then
      _SP.Logger.LogError("lt_Common_Claim_Behavior_Hideout:OnInteractingObjectStateChange, invalid slot")
      return
    end
    local ClaimSlot = slots[1]
    local ViewSlot = slots[2]
    local OccupyID = self.Owner.InstanceData.OccupyID
    local SourceID = self.Owner.ID or -1
    if nil == OccupyID or "" == OccupyID then
      _SP.Logger.LogError(string.format("lt_Common_Claim_Behavior_Hideout: OccupyID is empty, ClaimID=%d", SourceID))
      return
    end
    if not ClaimSlot then
      _SP.Logger.LogError(string.format("lt_Common_Claim_Behavior_Hideout: ClaimSlot is empty, ClaimID=%d", SourceID))
      return
    end
    local CoverAbility = _SP.ModuleManager:GetSubModule("CoverAbility")
    if not CoverAbility then
      _SP.Logger.LogError("lt_Common_Claim_Behavior_Hideout: CoverAbility is nil")
      return
    end
    local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
    if not RoleManagerModule then
      _SP.Logger.LogError("lt_Common_Claim_Behavior_Hideout:OnInteractingObjectStateChange, empty RoleManagerModule")
      return
    end
    local _, _, FeetPosZ = RoleManagerModule:GetCurrentCharacterFeetLocation()
    local anchorTransform = _SP.TypeConversion.NewTransform(ClaimSlot.Position, ClaimSlot.Rotation)
    anchorTransform.Translation.Z = FeetPosZ
    local OccupyIDStruct = UE.FSPOccupyID()
    OccupyIDStruct.ID = OccupyID
    local occupyParam = UE.FInteractOccupyParam()
    occupyParam.AnchorTransform = anchorTransform
    occupyParam.OccupyID = OccupyIDStruct
    if ViewSlot then
      local ViewSlotTransform = _SP.TypeConversion.NewTransform(ViewSlot.Position, ViewSlot.Rotation)
      occupyParam.ViewPoint = UE.UKismetMathLibrary.MakeRelativeTransform(ViewSlotTransform, anchorTransform)
    else
      _SP.Logger.LogWarn("lt_Common_Claim_Behavior_Hideout:OnInteractingObjectStateChange, empty view slot")
    end
    local bSuccess, Reason = CoverAbility:TryEnterCover(occupyParam, SourceID)
    if not bSuccess then
      _SP.Logger.LogError(string.format("lt_Common_Claim_Behavior_Hideout: TryEnterCover failed, ClaimID=%d, Reason=%s", SourceID, tostring(Reason)))
      self:FinishInteractive()
      return
    end
    self:FadeInVignette()
  elseif LastState == ClaimState.Hidden and CurrentState == ClaimState.StandingUp then
    local CoverAbility = _SP.ModuleManager:GetSubModule("CoverAbility")
    if CoverAbility then
      local bSuccess, Reason = CoverAbility:TryExitCover(self.Owner.ID or -1)
      if not bSuccess then
        _SP.Logger.LogWarn(string.format("lt_Common_Claim_Behavior_Hideout: TryExitCover failed, ClaimID=%d, Reason=%s", self.Owner.ID or -1, tostring(Reason)))
      end
    else
      _SP.Logger.LogError("lt_Common_Claim_Behavior_Hideout: CoverAbility is nil on exit")
    end
  end
  if (LastState == ClaimState.Hiding or LastState == ClaimState.Hidden) and CurrentState ~= ClaimState.Hiding and CurrentState ~= ClaimState.Hidden then
    self:FadeOutVignette()
  end
end

function lt_Common_Claim_Behavior_Hideout:OnDestroy()
  self:FadeOutVignette()
  local CoverAbility = _SP.ModuleManager:GetSubModule("CoverAbility")
  if CoverAbility and CoverAbility:IsCoverRequested() then
    local bSuccess, Reason = CoverAbility:TryExitCover(self.Owner.ID)
    if not bSuccess and "source_mismatch" ~= Reason then
      _SP.Logger.LogWarn(string.format("lt_Common_Claim_Behavior_Hideout:OnDestroy, TryExitCover failed, ClaimID=%d, Reason=%s", self.Owner.ID, tostring(Reason)))
    end
  end
  self:FinishInteractive()
end

function lt_Common_Claim_Behavior_Hideout:GetEnableDebug()
  return false
end

return lt_Common_Claim_Behavior_Hideout
