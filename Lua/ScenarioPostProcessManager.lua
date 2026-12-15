local ScenarioPostProcessManager = _SP.LuaClass()
local ScenarioDOFRuntime = {
  DOFConfig = nil,
  DurationTime = 2.0,
  FocusDistanceMaxTime = 0.0,
  ApertureMaxTime = 0.0,
  RunningTime = 0.0,
  bRunning = false
}
local ScenarioToonCameraVectorHorizontalAngleOffset = {
  Config = nil,
  bRunning = false,
  RunningTime = 0.0,
  MaxTime = 0.0
}
local ScenarioBloomIntensity = {
  Config = nil,
  bRunning = false,
  RunningTime = 0.0,
  MaxTime = 0.0
}
local SceneFringeIntensity = {
  Config = nil,
  bRunning = false,
  RunningTime = 0.0,
  MaxTime = 0.0
}
local SceneChromaticAberrationStartOffset = {
  Config = nil,
  bRunning = false,
  RunningTime = 0.0,
  MaxTime = 0.0
}

function ScenarioPostProcessManager:OnConstruct(ScenarioModule)
  self.ScenarioModule = ScenarioModule
  self.ScenarioIDNameID2Handle = {}
end

function ScenarioPostProcessManager:OnInitialize()
  local PostProcessingSystem = self.ScenarioModule:GetOtherSubModule("PostProcessing")
  if nil ~= PostProcessingSystem then
    self.PostProcessingSystem = PostProcessingSystem
  end
  self.ScenarioPlayerManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UScenarioPlayerManager.StaticClass())
end

function ScenarioPostProcessManager:OnClear()
  self.ScenarioPlayerManager = nil
  self.PostProcessingSystem = nil
  self.ScenarioModule = nil
end

function ScenarioPostProcessManager:ActiveCameraPostProcessOffset(CameraPostProcessID)
  if not self.PostProcessingSystem then
    return
  end
  self.PostProcessingSystem:ActiveCameraPostProcessOffset(CameraPostProcessID)
end

function ScenarioPostProcessManager:RequestScenarioPostProcessingEffect(ScenarioInstanceID, PostProcessingProfileNameIDs, PostProcessingConfigIDs, NodeContentSpeedScale)
  if not self.PostProcessingSystem then
    return
  end
  local PostProcessingParams = self.ScenarioPlayerManager:RequestScenarioPostProcessingEffectParams(ScenarioInstanceID, _SP.TypeConversion.toUETArray(PostProcessingProfileNameIDs, _SP.TypeConversion.CppBaseType.int), _SP.TypeConversion.toUETArray(PostProcessingConfigIDs, _SP.TypeConversion.CppBaseType.int))
  if not PostProcessingParams then
    return
  end
  PostProcessingParams = PostProcessingParams:ToTable()
  if #PostProcessingParams ~= PostProcessingProfileNameIDs:Length() then
    return
  end
  PostProcessingProfileNameIDs:ForEach(function(Index, ProfileNameID)
    local PostProcessingParam = PostProcessingParams[Index]
    if self.ScenarioIDNameID2Handle[ScenarioInstanceID] == nil then
      self.ScenarioIDNameID2Handle[ScenarioInstanceID] = {}
    end
    if ProfileNameID == UE.ESPPostProcessingProfileNameID.BGLighting then
      self.PostProcessingSystem:SetPPSettingsBGLightingParams(PostProcessingParam.BGLightingParams)
    elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.ColorGradingGlobal then
      self.PostProcessingSystem:SetPPSettingsColorGradingGlobalParams(PostProcessingParam.ColorGradingGlobalParams)
    elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.LensFlare then
      self.PostProcessingSystem:SetPPSettingsLensFlareParams(PostProcessingParam.LensFlareParams)
    elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.ToonCameraLight then
      self:RequestScenarioToonCameraAngleOffset(PostProcessingParam, NodeContentSpeedScale)
      self.PostProcessingSystem:SetPPSettingsToonCameraLightParams(PostProcessingParam.ToonCameraLightParams)
    elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.ToonLight then
      local SpeakerID2UID = UE.TMap(0, 0)
      self.ScenarioPlayerManager:GetSpeakerID2UID(ScenarioInstanceID, SpeakerID2UID)
      self.PostProcessingSystem:SetPPSettingsToonLightParams(PostProcessingParam.ToonLightParams, SpeakerID2UID)
    elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.Vignette then
      self.PostProcessingSystem:SetPPSettingsVignetteParams(PostProcessingParam.VignetteParams)
    elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.Aberration then
      self:RequestSceneFringeIntensity(PostProcessingParam, NodeContentSpeedScale)
      self:RequestSceneChromaticAberrationStartOffset(PostProcessingParam, NodeContentSpeedScale)
      self.PostProcessingSystem:SetPPSettingsAberrationParams(PostProcessingParam.AberrationParams)
    elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.Bloom then
      self:RequestScenarioBloomIntensity(PostProcessingParam, NodeContentSpeedScale)
      self.PostProcessingSystem:SetPPSettingsBloomParams(PostProcessingParam.BloomParams)
    elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.BarreldiStortion then
      self.PostProcessingSystem:SetPPSettingsBarreldiStortionParams(PostProcessingParam.BarreldiParams)
    elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.DepthOfField then
      self.PostProcessingSystem:SetPPSettingsDepthOfFieldSqueezeFactor(PostProcessingParam.DepthOfFieldSqueezeFactor)
      self:RequestDOFPostEffectCurve(PostProcessingParam, NodeContentSpeedScale)
    else
      if ProfileNameID ~= UE.ESPPostProcessingProfileNameID.DepthOfField then
        if ProfileNameID == UE.ESPPostProcessingProfileNameID.SimpleOutLine and PostProcessingParam.SimpleOutLineParams then
          self.ScenarioPlayerManager:SetSimpleOutLineActor(ScenarioInstanceID, PostProcessingParam.SimpleOutLineParams.ActorID, true, 2)
        end
        local OldHandle = self.ScenarioIDNameID2Handle[ScenarioInstanceID][ProfileNameID]
        if nil ~= OldHandle then
          if ProfileNameID == UE.ESPPostProcessingProfileNameID.SimpleOutLine and PostProcessingParam.SimpleOutLineParams then
            self.ScenarioPlayerManager:SetSimpleOutLineActor(ScenarioInstanceID, PostProcessingParam.SimpleOutLineParams.ActorID, true, 2)
          end
          self.PostProcessingSystem:CancelPostProcessingEffect(OldHandle)
        end
        if ProfileNameID == UE.ESPPostProcessingProfileNameID.BlackFogEffect then
          local CameraManager = UE.UGameplayStatics.GetPlayerCameraManager(_SP.GetWorld(), 0)
          if nil ~= CameraManager then
            local Pos = CameraManager:GetCameraLocation()
            self.ScenarioPlayerManager:SetBlackFogEffect(Pos)
          end
        end
        local PostProcessHandle = self.PostProcessingSystem:RequestPostProcessingEffect(ProfileNameID, PostProcessingParam.PostProcessingOverrideParamsCollection.SPPostProcessParams)
        if PostProcessHandle and PostProcessHandle > 0 then
          self.ScenarioIDNameID2Handle[ScenarioInstanceID][ProfileNameID] = PostProcessHandle
        end
      else
      end
    end
  end)
end

function ScenarioPostProcessManager:StopAllScenarioPostProcessingEffect(ScenarioInstanceID)
  _SP.CameraSystem:DeactivatePostProcessOffset()
  self:CancelScenarioPostProcessingEffect(ScenarioInstanceID, nil)
  self:StopDOFPostEffectCurve()
  self:StopToonCameraVectorHorizontalAngleOffset()
  self:StopScenarioBloomIntensity()
  self:StopSceneFringeIntensity()
  self:StopSceneChromaticAberrationStartOffset()
end

function ScenarioPostProcessManager:CancelScenarioPostProcessingEffect(ScenarioInstanceID, PostProcessingProfileNameIDs)
  if not self.PostProcessingSystem then
    return
  end
  if not self.ScenarioIDNameID2Handle[ScenarioInstanceID] then
    return
  end
  if PostProcessingProfileNameIDs then
    PostProcessingProfileNameIDs:ForEach(function(Index, ProfileNameID)
      if ProfileNameID == UE.ESPPostProcessingProfileNameID.BGLighting then
        self.PostProcessingSystem:ResetPPSettingsBGLightingParams()
      elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.ColorGradingGlobal then
        self.PostProcessingSystem:ResetPPSettingsColorGradingGlobalParams()
      elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.ToonCameraLight then
        self.PostProcessingSystem:ResetPPSettingsToonCameraLightParams()
      elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.ToonLight then
        self.PostProcessingSystem:ResetPPSettingsToonLightParams()
      elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.Vignette then
        self.PostProcessingSystem:ResetPPSettingsVignetteParams()
      elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.Aberration then
        self.PostProcessingSystem:ResetPPSettingsAberrationParams()
      elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.Bloom then
        self.PostProcessingSystem:ResetPPSettingsBloomParams()
      elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.LensFlare then
        self.PostProcessingSystem:ResetPPSettingsLensFlareParams()
      elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.DepthOfField then
        self.PostProcessingSystem:ResetPPSettingsDepthOfFieldSqueezeFactor()
      elseif ProfileNameID == UE.ESPPostProcessingProfileNameID.BarreldiStortion then
        self.PostProcessingSystem:ResetPPSettingsBarreldiStortionParams()
      elseif ProfileNameID ~= UE.ESPPostProcessingProfileNameID.DepthOfField then
        local Handle = self.ScenarioIDNameID2Handle[ScenarioInstanceID][ProfileNameID]
        if nil ~= Handle then
          self.PostProcessingSystem:CancelPostProcessingEffect(Handle)
        end
      else
        self:StopDOFPostEffectCurve()
        self:StopToonCameraVectorHorizontalAngleOffset()
        self:StopScenarioBloomIntensity()
        self:StopSceneFringeIntensity()
        self:StopSceneChromaticAberrationStartOffset()
      end
    end)
  else
    for ProfileNameID, Handle in pairs(self.ScenarioIDNameID2Handle[ScenarioInstanceID]) do
      if ProfileNameID ~= UE.ESPPostProcessingProfileNameID.DepthOfField then
        self.PostProcessingSystem:CancelPostProcessingEffect(Handle)
      end
    end
    if ScenarioDOFRuntime.bRunning then
      self:StopDOFPostEffectCurve()
    end
    if ScenarioToonCameraVectorHorizontalAngleOffset.bRunning then
      self:StopToonCameraVectorHorizontalAngleOffset()
    end
    if ScenarioBloomIntensity.bRunning then
      self:StopScenarioBloomIntensity()
    end
    if SceneFringeIntensity.bRunning then
      self:StopSceneFringeIntensity()
    end
    if SceneChromaticAberrationStartOffset.bRunning then
      self:StopSceneChromaticAberrationStartOffset()
    end
    self.PostProcessingSystem:ResetPPSettingsBGLightingParams()
    self.PostProcessingSystem:ResetPPSettingsLensFlareParams()
    self.PostProcessingSystem:ResetPPSettingsColorGradingGlobalParams()
    self.PostProcessingSystem:ResetPPSettingsToonCameraLightParams()
    self.PostProcessingSystem:ResetPPSettingsToonLightParams()
    self.PostProcessingSystem:ResetPPSettingsVignetteParams()
    self.PostProcessingSystem:ResetPPSettingsAberrationParams()
    self.PostProcessingSystem:ResetPPSettingsBloomParams()
    self.PostProcessingSystem:ResetPPSettingsDepthOfFieldSqueezeFactor()
    self.PostProcessingSystem:ResetPPSettingsBarreldiStortionParams()
    self.ScenarioIDNameID2Handle[ScenarioInstanceID] = nil
  end
end

function ScenarioPostProcessManager:OnCoreTick(DeltaTime)
  if not self.PostProcessingSystem then
    return
  end
  if ScenarioDOFRuntime.bRunning then
    ScenarioDOFRuntime.RunningTime = ScenarioDOFRuntime.RunningTime + DeltaTime * ScenarioDOFRuntime.NodeContentSpeedScale
    local SensorWidth = 0.0
    local ApertureCurve = ScenarioDOFRuntime.DOFConfig.ApertureCurve
    if ApertureCurve then
      SensorWidth = ApertureCurve:GetFloatValue(ScenarioDOFRuntime.ApertureMaxTime)
      if ScenarioDOFRuntime.RunningTime < ScenarioDOFRuntime.ApertureMaxTime then
        SensorWidth = ApertureCurve:GetFloatValue(ScenarioDOFRuntime.RunningTime)
      end
    end
    local FocalDistance = 0.0
    local FocusDistanceCurve = ScenarioDOFRuntime.DOFConfig.FocusDistanceCurve
    if FocusDistanceCurve then
      FocalDistance = FocusDistanceCurve:GetFloatValue(ScenarioDOFRuntime.FocusDistanceMaxTime)
      if ScenarioDOFRuntime.RunningTime < ScenarioDOFRuntime.FocusDistanceMaxTime then
        FocalDistance = FocusDistanceCurve:GetFloatValue(ScenarioDOFRuntime.RunningTime)
      end
    end
    self.PostProcessingSystem:RequestDOFEffectForOtherSystem(true, SensorWidth, FocalDistance)
    if ScenarioDOFRuntime.RunningTime >= ScenarioDOFRuntime.ApertureMaxTime and ScenarioDOFRuntime.RunningTime >= ScenarioDOFRuntime.FocusDistanceMaxTime then
      ScenarioDOFRuntime.bRunning = false
    end
  end
  if ScenarioToonCameraVectorHorizontalAngleOffset.bRunning then
    ScenarioToonCameraVectorHorizontalAngleOffset.RunningTime = ScenarioToonCameraVectorHorizontalAngleOffset.RunningTime + DeltaTime
    local CurveData = 0.0
    local Curve = ScenarioToonCameraVectorHorizontalAngleOffset.Config.ToonCameraVectorOffsetCurve
    if Curve then
      CurveData = ScenarioToonCameraVectorHorizontalAngleOffset.Config:GetToonCameraAngleOffsetValue(ScenarioToonCameraVectorHorizontalAngleOffset.RunningTime)
    end
    self.PostProcessingSystem:RequestToonCameraAngleForOtherSystem(true, CurveData)
    if ScenarioToonCameraVectorHorizontalAngleOffset.RunningTime >= ScenarioToonCameraVectorHorizontalAngleOffset.MaxTime then
      ScenarioToonCameraVectorHorizontalAngleOffset.bRunning = false
    end
  end
  if ScenarioBloomIntensity.bRunning then
    ScenarioBloomIntensity.RunningTime = ScenarioBloomIntensity.RunningTime + DeltaTime
    local CurveData = 0.0
    local Curve = ScenarioBloomIntensity.Config.BloomCurve
    if Curve then
      CurveData = ScenarioBloomIntensity.Config:GetBloomCurveValue(ScenarioBloomIntensity.RunningTime)
    end
    self.PostProcessingSystem:RequestBloomIntensityForOtherSystem(true, CurveData)
    if ScenarioBloomIntensity.RunningTime >= ScenarioBloomIntensity.MaxTime then
      ScenarioBloomIntensity.bRunning = false
    end
  end
  if SceneFringeIntensity.bRunning then
    SceneFringeIntensity.RunningTime = SceneFringeIntensity.RunningTime + DeltaTime
    local CurveData = 0.0
    local Curve = SceneFringeIntensity.Config.SceneFringeIntensityCurve
    if Curve then
      CurveData = SceneFringeIntensity.Config:GetSceneFringeIntensityCurveValue(SceneFringeIntensity.RunningTime)
    end
    self.PostProcessingSystem:RequestSceneFringeIntensityForOtherSystem(true, CurveData)
    if SceneFringeIntensity.RunningTime >= SceneFringeIntensity.MaxTime then
      SceneFringeIntensity.bRunning = false
    end
  end
  if SceneChromaticAberrationStartOffset.bRunning then
    SceneChromaticAberrationStartOffset.RunningTime = SceneChromaticAberrationStartOffset.RunningTime + DeltaTime
    local CurveData = 0.0
    local Curve = SceneChromaticAberrationStartOffset.Config.ChromaticAberrationStartOffsetCurve
    if Curve then
      CurveData = SceneChromaticAberrationStartOffset.Config:GetChromaticAberrationStartOffsetCurveValue(SceneChromaticAberrationStartOffset.RunningTime)
    end
    self.PostProcessingSystem:RequestChromaticAberrationForOtherSystem(true, CurveData)
    if SceneChromaticAberrationStartOffset.RunningTime >= SceneChromaticAberrationStartOffset.MaxTime then
      SceneChromaticAberrationStartOffset.bRunning = false
    end
  end
end

function ScenarioPostProcessManager:RequestDOFPostEffectCurve(DOFConfig, NodeContentSpeedScale)
  if not self.PostProcessingSystem then
    return
  end
  if not DOFConfig.ApertureCurve or not DOFConfig.FocusDistanceCurve then
    return
  end
  ScenarioDOFRuntime.DOFConfig = DOFConfig
  ScenarioDOFRuntime.NodeContentSpeedScale = NodeContentSpeedScale or 1.0
  local MinTime = 0.0
  local ApertureCurve = DOFConfig.ApertureCurve
  if ApertureCurve then
    MinTime, ScenarioDOFRuntime.ApertureMaxTime = ApertureCurve:GetTimeRange()
  end
  local FocusDistanceCurve = DOFConfig.FocusDistanceCurve
  if FocusDistanceCurve then
    MinTime, ScenarioDOFRuntime.FocusDistanceMaxTime = FocusDistanceCurve:GetTimeRange()
  end
  ScenarioDOFRuntime.RunningTime = 0.0
  ScenarioDOFRuntime.bRunning = true
end

function ScenarioPostProcessManager:RequestScenarioToonCameraAngleOffset(PostProcessingParam, NodeContentSpeedScale)
  if not self.PostProcessingSystem then
    return
  end
  if not PostProcessingParam.ToonCameraVectorOffsetCurve then
    return
  end
  ScenarioToonCameraVectorHorizontalAngleOffset.Config = PostProcessingParam
  local MinTime = 0.0
  local MaxTime = 0.0
  local ApertureCurve = PostProcessingParam.ToonCameraVectorOffsetCurve
  if ApertureCurve then
    MinTime, ScenarioToonCameraVectorHorizontalAngleOffset.MaxTime = PostProcessingParam:GetToonCameraAngleOffset(MinTime, ScenarioToonCameraVectorHorizontalAngleOffset.MaxTime)
  end
  ScenarioToonCameraVectorHorizontalAngleOffset.RunningTime = 0.0
  ScenarioToonCameraVectorHorizontalAngleOffset.bRunning = true
end

function ScenarioPostProcessManager:RequestScenarioBloomIntensity(PostProcessingParam, NodeContentSpeedScale)
  if not self.PostProcessingSystem then
    return
  end
  if not PostProcessingParam.BloomCurve then
    return
  end
  ScenarioBloomIntensity.Config = PostProcessingParam
  local MinTime = 0.0
  local MaxTime = 0.0
  local ApertureCurve = PostProcessingParam.BloomCurve
  if ApertureCurve then
    MinTime, ScenarioBloomIntensity.MaxTime = PostProcessingParam:GetBloomCurve(MinTime, MaxTime)
  end
  ScenarioBloomIntensity.RunningTime = 0.0
  ScenarioBloomIntensity.bRunning = true
end

function ScenarioPostProcessManager:RequestSceneFringeIntensity(PostProcessingParam, NodeContentSpeedScale)
  if not self.PostProcessingSystem then
    return
  end
  if not PostProcessingParam.SceneFringeIntensityCurve then
    return
  end
  SceneFringeIntensity.Config = PostProcessingParam
  SceneFringeIntensity.NodeContentSpeedScale = NodeContentSpeedScale or 1.0
  local MinTime = 0.0
  local ApertureCurve = PostProcessingParam.SceneFringeIntensityCurve
  if ApertureCurve then
    MinTime, SceneFringeIntensity.MaxTime = PostProcessingParam:GetSceneFringeIntensityCurve(MinTime, SceneFringeIntensity.MaxTime)
  end
  SceneFringeIntensity.RunningTime = 0.0
  SceneFringeIntensity.bRunning = true
end

function ScenarioPostProcessManager:RequestSceneChromaticAberrationStartOffset(PostProcessingParam, NodeContentSpeedScale)
  if not self.PostProcessingSystem then
    return
  end
  if not PostProcessingParam.ChromaticAberrationStartOffsetCurve then
    return
  end
  SceneChromaticAberrationStartOffset.Config = PostProcessingParam
  SceneChromaticAberrationStartOffset.NodeContentSpeedScale = NodeContentSpeedScale or 1.0
  local MinTime = 0.0
  local ApertureCurve = PostProcessingParam.ChromaticAberrationStartOffsetCurve
  if ApertureCurve then
    MinTime, SceneChromaticAberrationStartOffset.MaxTime = PostProcessingParam:GetChromaticAberrationStartOffsetCurve(MinTime, SceneChromaticAberrationStartOffset.MaxTime)
  end
  SceneChromaticAberrationStartOffset.RunningTime = 0.0
  SceneChromaticAberrationStartOffset.bRunning = true
end

function ScenarioPostProcessManager:StopDOFPostEffectCurve()
  if not self.PostProcessingSystem then
    return
  end
  ScenarioDOFRuntime.bRunning = false
  self.PostProcessingSystem:RequestDOFEffectForOtherSystem(false, 0.0, 0.0)
end

function ScenarioPostProcessManager:StopToonCameraVectorHorizontalAngleOffset()
  if not self.PostProcessingSystem then
    return
  end
  ScenarioToonCameraVectorHorizontalAngleOffset.bRunning = false
  self.PostProcessingSystem:RequestToonCameraAngleForOtherSystem(false, 0.0)
end

function ScenarioPostProcessManager:StopScenarioBloomIntensity()
  if not self.PostProcessingSystem then
    return
  end
  ScenarioBloomIntensity.bRunning = false
  self.PostProcessingSystem:RequestBloomIntensityForOtherSystem(false, 0.0)
end

function ScenarioPostProcessManager:StopSceneFringeIntensity()
  if not self.PostProcessingSystem then
    return
  end
  SceneFringeIntensity.bRunning = false
  self.PostProcessingSystem:RequestSceneFringeIntensityForOtherSystem(false, 0.0)
end

function ScenarioPostProcessManager:StopSceneChromaticAberrationStartOffset()
  if not self.PostProcessingSystem then
    return
  end
  SceneChromaticAberrationStartOffset.bRunning = false
  self.PostProcessingSystem:RequestChromaticAberrationForOtherSystem(false, 0.0)
end

function ScenarioPostProcessManager:SetTargetPPVPriorityToCTypeScenario()
  if not self.PostProcessingSystem or not self.ScenarioPlayerManager then
    return
  end
  self.PostProcessingSystem:SetTargetPPVPriorityToCTypeScenario()
  self.PostProcessingSystem:SetCTypeScenarioPPSettingsToonLightDefaultParams()
end

function ScenarioPostProcessManager:SetTargetPPVPriorityToBase()
  if not self.PostProcessingSystem then
    return
  end
  self.PostProcessingSystem:SetTargetPPVPriorityToBase()
  self.PostProcessingSystem:ResetCTypeScenarioPPSettingsToonLightDefaultParams()
end

return ScenarioPostProcessManager
