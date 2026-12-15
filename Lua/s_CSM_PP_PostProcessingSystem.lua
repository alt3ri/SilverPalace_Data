local s_CSM_PP_PostProcessingSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PP_PostProcessingSystem:OnConstruct(waitingList)
  _SP.Logger.Log("PostProcessingSystem:OnConstruct")
end

function s_CSM_PP_PostProcessingSystem:OnInitialize(waitingList)
  _SP.Logger.Log("PostProcessingSystem:OnInitialize")
end

function s_CSM_PP_PostProcessingSystem:OnActive()
end

function s_CSM_PP_PostProcessingSystem:OnClear(waitingList)
end

function s_CSM_PP_PostProcessingSystem:OnUnInitialize()
  _SP.Logger.Log("PostProcessingSystem:OnUnInitialize")
end

function s_CSM_PP_PostProcessingSystem:SetDynamicScalePlatform(ScalePlatform)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetDynamicScalePlatform(ScalePlatform)
  end
end

function s_CSM_PP_PostProcessingSystem:RequestDOFEffect(bActive, SensorWidth, FocalDistance)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:RequestDOFPostEffect(bActive, SensorWidth, FocalDistance)
  end
end

function s_CSM_PP_PostProcessingSystem:EnablePhotoMode()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    return self.PostProcessingSystem:EnablePhotoMode()
  end
  return false
end

function s_CSM_PP_PostProcessingSystem:SetPhotoModeDOF(bEnabled, aperture, FocalDistance)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    return self.PostProcessingSystem:SetPhotoModeDOF(bEnabled, aperture, FocalDistance)
  end
  return false
end

function s_CSM_PP_PostProcessingSystem:CancelPhotoMode()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:CancelPhotoMode()
  end
end

function s_CSM_PP_PostProcessingSystem:RequestToonCameraAngleOffsetEffect(bActive, Value)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:RequestToonCameraAngleOffsetEffect(bActive, Value)
  end
end

function s_CSM_PP_PostProcessingSystem:RequestBloomIntensityEffect(bActive, Value)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:RequestBloomIntensityEffect(bActive, Value)
  end
end

function s_CSM_PP_PostProcessingSystem:RequestSceneFringeIntensityEffect(bActive, Value)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:RequestSceneFringeIntensityEffect(bActive, Value)
  end
end

function s_CSM_PP_PostProcessingSystem:RequestChromaticAberrationEffect(bActive, Value)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:RequestChromaticAberrationEffect(bActive, Value)
  end
end

function s_CSM_PP_PostProcessingSystem:RequestSceneBlackEffect()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    local OverrideParamsCollection = UE.FSPPostProcessingOverrideParamsCollection()
    OverrideParamsCollection.OverrideDuration = 1000.0
    OverrideParamsCollection.bStretchPostCurve = true
    local retHandle = self.PostProcessingSystem:RequestPostProcessingEffect(UE.ESPPostProcessingProfileNameID.SceneBlack_OutFight, OverrideParamsCollection, UE.ESPSkillType.SkillType_Skill, UE.ESPGameEffectCallType.SPGECall_UnKnown)
    _SP.Logger.Log("RequestSceneBlackEffect " .. tostring(retHandle))
    return retHandle
  end
end

function s_CSM_PP_PostProcessingSystem:CancelPostProcessingEffect(EffectHandle)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil and EffectHandle > 0 then
    self.PostProcessingSystem:CancelPostProcessingEffect(EffectHandle)
  end
end

function s_CSM_PP_PostProcessingSystem:RequestPostProcessingEffect(PostProcessingProfileNameID, OverrideParamsCollection)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    return self.PostProcessingSystem:RequestPostProcessingEffect(PostProcessingProfileNameID, OverrideParamsCollection, UE.ESPSkillType.SkillType_Skill, UE.ESPGameEffectCallType.SPGECall_UnKnown)
  end
end

function s_CSM_PP_PostProcessingSystem:PausePostProcessingEffect(EffectHandle)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    local retHandle = self.PostProcessingSystem:PausePostProcessingEffect(EffectHandle)
    return retHandle
  end
end

function s_CSM_PP_PostProcessingSystem:UnPausePostProcessingEffect(EffectHandle)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:UnPausePostProcessingEffect(EffectHandle)
  end
end

function s_CSM_PP_PostProcessingSystem:ActiveCameraPostProcessOffset(InPPID)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ActiveCameraPostProcessOffset(InPPID)
  end
end

function s_CSM_PP_PostProcessingSystem:DeactivateCameraPostProcessOffset()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:DeactivateCameraPostProcessOffset()
  end
end

function s_CSM_PP_PostProcessingSystem:RequestVignetteEffect(bActive, FadeTime)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:RequestVignetteEffect(bActive, FadeTime, 1.0)
  end
end

function s_CSM_PP_PostProcessingSystem:RequestVignetteEffectWithParams(bActive, VignetteParams)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:RequestVignetteEffectWithParams(bActive, VignetteParams)
  end
end

function s_CSM_PP_PostProcessingSystem:RequestVignetteFadeOut(FadeOutTime)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:RequestVignetteFadeOut(FadeOutTime)
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsBGLightingParams(BGLightingParams)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsBGLightingParams(BGLightingParams)
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsDepthOfFieldSqueezeFactor(InDepthOfFieldSqueezeFactor)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsDepthOfFieldSqueezeFactor(InDepthOfFieldSqueezeFactor)
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsVignetteParams(VignetteParams)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsVignetteParams(VignetteParams)
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsAberrationParams(AberrationParams)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsAberrationParams(AberrationParams)
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsBloomParams(BloomParams)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsBloomParams(BloomParams)
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsBGLightingParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsBGLightingParams()
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsBarreldiStortionParams(BarreldiStortionParams)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsBarreldiStortionParams(BarreldiStortionParams)
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsBarreldiStortionParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsBarreldiStortionParams()
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsColorGradingGlobalParams(ColorGradingGlobalParams)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsColorGradingGlobalParams(ColorGradingGlobalParams)
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsColorGradingGlobalParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsColorGradingGlobalParams()
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsLensFlareParams(LensFlareParams)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsLensFlareParams(LensFlareParams)
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsLensFlareParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsLensFlareParams()
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsDepthOfFieldSqueezeFactor()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsDepthOfFieldSqueezeFactor()
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsToonCameraLightParams(ToonCameraLightParams)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsToonCameraLightParams(ToonCameraLightParams)
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsToonCameraLightParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsToonCameraLightParams()
  end
end

function s_CSM_PP_PostProcessingSystem:SetPPSettingsToonLightParams(ToonLightParams, SpeakerIdToPlotHandleMap)
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetPPSettingsToonLightParams(ToonLightParams, SpeakerIdToPlotHandleMap)
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsToonLightParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsToonLightParams()
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsVignetteParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsVignetteParams()
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsAberrationParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsAberrationParams()
  end
end

function s_CSM_PP_PostProcessingSystem:ResetPPSettingsBloomParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetPPSettingsBloomParams()
  end
end

function s_CSM_PP_PostProcessingSystem:SetTargetPPVPriorityToCTypeScenario()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetTargetPPVPriorityToCTypeScenario()
  end
end

function s_CSM_PP_PostProcessingSystem:SetTargetPPVPriorityToBase()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetTargetPPVPriorityToBase()
  end
end

function s_CSM_PP_PostProcessingSystem:SetCTypeScenarioPPSettingsToonLightDefaultParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:SetCTypeScenarioPPSettingsToonLightDefaultParams()
  end
end

function s_CSM_PP_PostProcessingSystem:ResetCTypeScenarioPPSettingsToonLightDefaultParams()
  self.PostProcessingSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UPostProcessingSystem.StaticClass())
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:ResetCTypeScenarioPPSettingsToonLightDefaultParams()
  end
end

return s_CSM_PP_PostProcessingSystem
