local SM_Common_PostProcessing = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PostProcessing.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PostProcessing/SMC_Common_PostProcessing"):New()
SM_Common_PostProcessing.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PostProcessing/SL_Common_PostProcessing"):New()

function SM_Common_PostProcessing:OnInitialize(MainModuleConfig)
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
end

function SM_Common_PostProcessing:OnUnInitialize()
  if self.DynamicScaleChangeEventID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
    self.DynamicScaleChangeEventID = nil
  end
end

function SM_Common_PostProcessing:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  if self.SubSystems.PostProcessingSystem then
    self.SubSystems.PostProcessingSystem:SetDynamicScalePlatform(ScalePlatform)
  end
end

function SM_Common_PostProcessing:RequestDOFEffectForOtherSystem(bActive, SensorWidth, FocalDistance)
  self.SubSystems.PostProcessingSystem:RequestDOFEffect(bActive, SensorWidth, FocalDistance)
end

function SM_Common_PostProcessing:EnablePhotoMode()
  if self.SubSystems.PostProcessingSystem then
    return self.SubSystems.PostProcessingSystem:EnablePhotoMode()
  end
  return false
end

function SM_Common_PostProcessing:SetPhotoModeDOF(bEnabled, aperture, focalDistanceCm)
  if self.SubSystems.PostProcessingSystem then
    return self.SubSystems.PostProcessingSystem:SetPhotoModeDOF(bEnabled, aperture, focalDistanceCm)
  end
  return false
end

function SM_Common_PostProcessing:CancelPhotoMode()
  if self.SubSystems.PostProcessingSystem then
    self.SubSystems.PostProcessingSystem:CancelPhotoMode()
  end
end

function SM_Common_PostProcessing:RequestToonCameraAngleForOtherSystem(bActive, Value)
  self.SubSystems.PostProcessingSystem:RequestToonCameraAngleOffsetEffect(bActive, Value)
end

function SM_Common_PostProcessing:RequestBloomIntensityForOtherSystem(bActive, Value)
  self.SubSystems.PostProcessingSystem:RequestBloomIntensityEffect(bActive, Value)
end

function SM_Common_PostProcessing:RequestSceneFringeIntensityForOtherSystem(bActive, Value)
  self.SubSystems.PostProcessingSystem:RequestSceneFringeIntensityEffect(bActive, Value)
end

function SM_Common_PostProcessing:RequestChromaticAberrationForOtherSystem(bActive, Value)
  self.SubSystems.PostProcessingSystem:RequestChromaticAberrationEffect(bActive, Value)
end

function SM_Common_PostProcessing:RequestSceneBlackEffect()
  local RetHandle = self.SubSystems.PostProcessingSystem:RequestSceneBlackEffect()
  return RetHandle
end

function SM_Common_PostProcessing:CancelPostProcessingEffect(EffectHandle)
  self.SubSystems.PostProcessingSystem:CancelPostProcessingEffect(EffectHandle)
end

function SM_Common_PostProcessing:RequestPostProcessingEffect(PostProcessingProfileNameID, OverrideParamsCollection)
  local RetHandle = self.SubSystems.PostProcessingSystem:RequestPostProcessingEffect(PostProcessingProfileNameID, OverrideParamsCollection)
  return RetHandle
end

function SM_Common_PostProcessing:PausePostProcessingEffect(Handle)
  self.SubSystems.PostProcessingSystem:PausePostProcessingEffect(Handle)
end

function SM_Common_PostProcessing:UnPausePostProcessingEffect(Handle)
  self.SubSystems.PostProcessingSystem:UnPausePostProcessingEffect(Handle)
end

function SM_Common_PostProcessing:ActiveCameraPostProcessOffset(InPPID)
  self.SubSystems.PostProcessingSystem:ActiveCameraPostProcessOffset(InPPID)
end

function SM_Common_PostProcessing:DeactivateCameraPostProcessOffset()
  self.SubSystems.PostProcessingSystem:DeactivateCameraPostProcessOffset()
end

function SM_Common_PostProcessing:RequestVignetteEffect(bActive, FadeTime)
  self.SubSystems.PostProcessingSystem:RequestVignetteEffect(bActive, FadeTime)
end

function SM_Common_PostProcessing:SetVignetteEffectWithParams(bActive, FadeInTime, VignetteIntensity, VignetteOpacity, VignetteSoftness)
  local VignetteParams = UE.FPPSettingsParams_Vignette()
  if bActive then
    VignetteParams.FadeInTime = FadeInTime
    VignetteParams.VignetteIntensity = VignetteIntensity
    VignetteParams.VignetteOpacity = VignetteOpacity
    VignetteParams.VignetteSoftness = VignetteSoftness
  end
  self.SubSystems.PostProcessingSystem:RequestVignetteEffectWithParams(bActive, VignetteParams)
end

function SM_Common_PostProcessing:RequestVignetteFadeOut(FadeOutTime)
  self.SubSystems.PostProcessingSystem:RequestVignetteFadeOut(FadeOutTime)
end

function SM_Common_PostProcessing:SetPPSettingsBGLightingParams(BGLightingParams)
  self.SubSystems.PostProcessingSystem:SetPPSettingsBGLightingParams(BGLightingParams)
end

function SM_Common_PostProcessing:ResetPPSettingsBGLightingParams()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsBGLightingParams()
end

function SM_Common_PostProcessing:SetPPSettingsDepthOfFieldSqueezeFactor(InDepthOfFieldSqueezeFactor)
  self.SubSystems.PostProcessingSystem:SetPPSettingsDepthOfFieldSqueezeFactor(InDepthOfFieldSqueezeFactor)
end

function SM_Common_PostProcessing:ResetPPSettingsDepthOfFieldSqueezeFactor()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsDepthOfFieldSqueezeFactor()
end

function SM_Common_PostProcessing:SetPPSettingsVignetteParams(VignetteParams)
  self.SubSystems.PostProcessingSystem:SetPPSettingsVignetteParams(VignetteParams)
end

function SM_Common_PostProcessing:ResetPPSettingsVignetteParams()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsVignetteParams()
end

function SM_Common_PostProcessing:SetPPSettingsAberrationParams(AberrationParams)
  self.SubSystems.PostProcessingSystem:SetPPSettingsAberrationParams(AberrationParams)
end

function SM_Common_PostProcessing:ResetPPSettingsAberrationParams()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsAberrationParams()
end

function SM_Common_PostProcessing:SetPPSettingsBloomParams(BloomParams)
  self.SubSystems.PostProcessingSystem:SetPPSettingsBloomParams(BloomParams)
end

function SM_Common_PostProcessing:ResetPPSettingsBloomParams()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsBloomParams()
end

function SM_Common_PostProcessing:SetPPSettingsBarreldiStortionParams(BarreldiStortionParams)
  self.SubSystems.PostProcessingSystem:SetPPSettingsBarreldiStortionParams(BarreldiStortionParams)
end

function SM_Common_PostProcessing:ResetPPSettingsBarreldiStortionParams()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsBarreldiStortionParams()
end

function SM_Common_PostProcessing:SetPPSettingsColorGradingGlobalParams(ColorGradingGlobalParams)
  self.SubSystems.PostProcessingSystem:SetPPSettingsColorGradingGlobalParams(ColorGradingGlobalParams)
end

function SM_Common_PostProcessing:ResetPPSettingsColorGradingGlobalParams()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsColorGradingGlobalParams()
end

function SM_Common_PostProcessing:SetPPSettingsLensFlareParams(LensFlareParams)
  self.SubSystems.PostProcessingSystem:SetPPSettingsLensFlareParams(LensFlareParams)
end

function SM_Common_PostProcessing:ResetPPSettingsLensFlareParams()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsLensFlareParams()
end

function SM_Common_PostProcessing:SetPPSettingsToonCameraLightParams(ToonCameraLightParams)
  self.SubSystems.PostProcessingSystem:SetPPSettingsToonCameraLightParams(ToonCameraLightParams)
end

function SM_Common_PostProcessing:ResetPPSettingsToonCameraLightParams()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsToonCameraLightParams()
end

function SM_Common_PostProcessing:SetPPSettingsToonLightParams(ToonLightParams, SpeakerIdToPlotHandleMap)
  self.SubSystems.PostProcessingSystem:SetPPSettingsToonLightParams(ToonLightParams, SpeakerIdToPlotHandleMap)
end

function SM_Common_PostProcessing:ResetPPSettingsToonLightParams()
  self.SubSystems.PostProcessingSystem:ResetPPSettingsToonLightParams()
end

function SM_Common_PostProcessing:SetTargetPPVPriorityToCTypeScenario()
  self.SubSystems.PostProcessingSystem:SetTargetPPVPriorityToCTypeScenario()
end

function SM_Common_PostProcessing:SetTargetPPVPriorityToBase()
  self.SubSystems.PostProcessingSystem:SetTargetPPVPriorityToBase()
end

function SM_Common_PostProcessing:SetCTypeScenarioPPSettingsToonLightDefaultParams()
  self.SubSystems.PostProcessingSystem:SetCTypeScenarioPPSettingsToonLightDefaultParams()
end

function SM_Common_PostProcessing:ResetCTypeScenarioPPSettingsToonLightDefaultParams()
  self.SubSystems.PostProcessingSystem:ResetCTypeScenarioPPSettingsToonLightDefaultParams()
end

return SM_Common_PostProcessing
