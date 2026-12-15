local s_Common_PuzzlePostProcess = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DOFEffectRateTime = 0.05
local SceneBlackWaitOffsetTime = 0.1

function s_Common_PuzzlePostProcess:OnConstruct()
  _SP.Logger.Log(string.format("s_Common_PuzzlePostProcess:OnConstruct"))
  self.SceneBlackState = nil
  self.DOFEffectState = nil
  self.VignetteState = nil
  self.PuzzlePostProcessTable = nil
  self.CoreTickHandle = nil
  self.PostProcessCurve = nil
  self.CurrentPostProcessConfig = nil
  self.CurrentPostProcessConfigTemp = nil
  self.PostProcessingSystem = nil
  self.bRequestDOFEffect = false
  self.RequestDOFEffectTime = 0
  self.CurrentFocalDistance = 0
  self.FocalDistanceDelta = 0
  self.PostProcessHandle = nil
  self.bSceneBlackInit = true
  self.CurrentVignetteActive = nil
  self.InstanceUID = nil
end

function s_Common_PuzzlePostProcess:OnInitialize(WaitingList)
  self.PuzzlePostProcessTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PuzzlePostProcessTable)
  local PostProcessingSystem = self:GetOtherSubModule("PostProcessing")
  if nil ~= PostProcessingSystem then
    self.PostProcessingSystem = PostProcessingSystem
  end
end

function s_Common_PuzzlePostProcess:OnUnInitialize()
  _SP.Logger.Log(string.format("s_Common_PuzzlePostProcess:OnUnInitialize"))
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.PostProcessHandle then
    if nil ~= self.PostProcessingSystem then
      self.PostProcessingSystem:CancelPostProcessingEffect(self.PostProcessHandle)
    end
    self.PostProcessHandle = nil
  end
  if nil ~= self.PostProcessingSystem then
    self.PostProcessingSystem:RequestDOFEffectForOtherSystem(false, 0, 0)
  end
  if nil ~= self.CurrentVignetteActive then
    if nil ~= self.PostProcessingSystem then
      self.PostProcessingSystem:SetVignetteEffectWithParams(false)
    end
    self.CurrentVignetteActive = nil
  end
  self.SceneBlackState = nil
  self.DOFEffectState = nil
  self.VignetteState = nil
  self.PuzzlePostProcessTable = nil
  self.PostProcessCurve = nil
  self.CurrentPostProcessConfig = nil
  self.CurrentPostProcessConfigTemp = nil
  self.PostProcessingSystem = nil
  self.bRequestDOFEffect = false
  self.RequestDOFEffectTime = 0
  self.CurrentFocalDistance = 0
  self.FocalDistanceDelta = 0
  self.bSceneBlackInit = true
end

function s_Common_PuzzlePostProcess:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_Common_PuzzlePostProcess:OnTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  if self.bRequestDOFEffect == true then
    self:OnDepthOfFieldTick(DeltaTime)
  end
end

function s_Common_PuzzlePostProcess:OnDepthOfFieldTick(DeltaTime)
  self.RequestDOFEffectTime = self.RequestDOFEffectTime + DeltaTime
  if self.RequestDOFEffectTime < DOFEffectRateTime then
    return
  end
  self.RequestDOFEffectTime = 0
  self.CurrentFocalDistance = self.CurrentFocalDistance + self.FocalDistanceDelta
  if self.CurrentFocalDistance >= self.CurrentPostProcessConfigTemp.FocalDistance then
    self.bRequestDOFEffect = false
    self.CurrentFocalDistance = self.CurrentPostProcessConfigTemp.FocalDistance
  end
  if self.PostProcessingSystem ~= nil then
    self.PostProcessingSystem:RequestDOFEffectForOtherSystem(true, self.CurrentPostProcessConfigTemp.SensorWidth, self.CurrentFocalDistance)
  end
end

function s_Common_PuzzlePostProcess:StopPostProcess(InstanceUID)
  if self.InstanceUID == nil or self.InstanceUID ~= InstanceUID then
    return
  end
  self.InstanceUID = nil
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.PostProcessHandle then
    if nil ~= self.PostProcessingSystem then
      self.PostProcessingSystem:CancelPostProcessingEffect(self.PostProcessHandle)
    end
    self.PostProcessHandle = nil
  end
  if nil ~= self.PostProcessingSystem then
    self.PostProcessingSystem:RequestDOFEffectForOtherSystem(false, 0, 0)
  end
  if nil ~= self.CurrentVignetteActive then
    if nil ~= self.PostProcessingSystem then
      self.PostProcessingSystem:SetVignetteEffectWithParams(false)
    end
    self.CurrentVignetteActive = nil
  end
  self.SceneBlackState = nil
  self.DOFEffectState = nil
  self.VignetteState = nil
end

function s_Common_PuzzlePostProcess:SetPostProcess(InstanceUID, NewState, PostProcessID)
  if self.InstanceUID ~= nil and self.InstanceUID ~= InstanceUID then
    _SP.Logger.LogWarn("[Puzzle] post process owner conflict, OwnerUID=%s, RequestedUID=%s", tostring(self.InstanceUID), tostring(InstanceUID))
    return
  end
  if nil == PostProcessID then
    _SP.Logger.Log("s_Common_PuzzlePostProcess:SetPostProcess PostProcessID is nil")
    return
  end
  self.CurrentPostProcessConfig = self.PuzzlePostProcessTable[PostProcessID]
  if nil == self.CurrentPostProcessConfig then
    _SP.Logger.Log("s_Common_PuzzlePostProcess:SetPostProcess CurrentPostProcessConfig at %d is nil", PostProcessID)
    return
  end
  self.InstanceUID = InstanceUID
  if not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnTick)
  end
  if self.CurrentPostProcessConfig.Type == _SP.DataManager.DataEnumTypeConfig.EPuzzlePostProcessType.DepthOfField then
    self:SetDepthOfField(NewState)
  elseif self.CurrentPostProcessConfig.Type == _SP.DataManager.DataEnumTypeConfig.EPuzzlePostProcessType.SceneBlack then
    self:SetSceneBlack(NewState)
  elseif self.CurrentPostProcessConfig.Type == _SP.DataManager.DataEnumTypeConfig.EPuzzlePostProcessType.Vignette then
    self:SetVignette(NewState)
  end
end

function s_Common_PuzzlePostProcess:SetDepthOfField(NewState)
  if self.DOFEffectState == NewState then
    return
  end
  self.DOFEffectState = NewState
  if self.PostProcessingSystem == nil then
    _SP.Logger.Log(string.format("s_Common_PuzzlePostProcess PostProcessingSystem is nil"))
    return
  end
  if self.CurrentPostProcessConfig.Duration > 0 then
    self.bRequestDOFEffect = true
    self.CurrentPostProcessConfigTemp = self.CurrentPostProcessConfig
    local DOFEffectRate = self.CurrentPostProcessConfigTemp.Duration / DOFEffectRateTime
    self.FocalDistanceDelta = (self.CurrentPostProcessConfigTemp.FocalDistance - self.CurrentFocalDistance) / DOFEffectRate
  else
    self.CurrentFocalDistance = self.CurrentPostProcessConfig.FocalDistance
    self.PostProcessingSystem:RequestDOFEffectForOtherSystem(true, self.CurrentPostProcessConfig.SensorWidth, self.CurrentFocalDistance)
  end
end

function s_Common_PuzzlePostProcess:DeactivateDepthOfField()
  _SP.Logger.Log("s_Common_PuzzlePostProcess:DeactiveDepthOfFiled")
  self.bRequestDOFEffect = false
  self.RequestDOFEffectTime = 0
  self.DOFEffectState = nil
  self.CurrentPostProcessConfigTemp = nil
  self.CurrentFocalDistance = 0
  self.FocalDistanceDelta = 0
  if nil ~= self.PostProcessingSystem then
    self.PostProcessingSystem:RequestDOFEffectForOtherSystem(false, 0, 0)
  end
end

function s_Common_PuzzlePostProcess:SetSceneBlack(NewState)
  if self.SceneBlackState == NewState then
    return
  end
  self.SceneBlackState = NewState
  if self.PostProcessingSystem == nil then
    _SP.Logger.Log(string.format("s_Common_PuzzlePostProcess PostProcessingSystem is nil"))
    return
  end
  local NameID = _SP.DataManager.DataEnumTypeConfig.SPPostProcessingProfileNameID.SceneBlack
  local OverrideParamsCollection = UE.FSPPostProcessingOverrideParamsCollection()
  local Duration = 0
  local CurrentCurve
  if self.bSceneBlackInit == true then
    self.bSceneBlackInit = false
    Duration = self.CurrentPostProcessConfig.Duration
    CurrentCurve = self:GetPostProcessCurve()
    local WaitingPoint = UE.FPostProcessingWaitingPoint()
    WaitingPoint.bUseNormalizedTimeLine = false
    WaitingPoint.WaitTimePoint = Duration
    OverrideParamsCollection.WaitTriggerPoints:Add(WaitingPoint)
    Duration = Duration + SceneBlackWaitOffsetTime
  else
    Duration = -1
    CurrentCurve = self:GetPostProcessCurve(self.CurrentPostProcessConfig.Duration)
  end
  if nil == CurrentCurve then
    _SP.Logger.Log(string.format("s_Common_PuzzlePostProcess CurrentCurve is nil"))
    return
  end
  if nil ~= self.PostProcessHandle then
    if self.PostProcessingSystem ~= nil then
      self.PostProcessingSystem:CancelPostProcessingEffect(self.PostProcessHandle)
    end
    self.PostProcessHandle = nil
  end
  OverrideParamsCollection.PostCurve = CurrentCurve
  OverrideParamsCollection.OverrideDuration = Duration
  self.PostProcessHandle = self.PostProcessingSystem:RequestPostProcessingEffect(NameID, OverrideParamsCollection)
end

function s_Common_PuzzlePostProcess:GetPostProcessCurve(Time)
  local PuzzleSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPuzzleSystem.StaticClass())
  if nil == PuzzleSystem then
    _SP.Logger.Log(string.format("s_Common_PuzzlePostProcess USPPuzzleSystem is nil"))
    return nil
  end
  local CurrentCurve
  if nil == Time then
    CurrentCurve = PuzzleSystem:GetPostProcessCurve()
    self.PostProcessCurve = CurrentCurve
  else
    CurrentCurve = PuzzleSystem:CreateHorizontalCurve(Time)
  end
  return CurrentCurve
end

function s_Common_PuzzlePostProcess:SetVignette(NewState)
  if self.VignetteState == NewState then
    return
  end
  self.VignetteState = NewState
  if self.PostProcessingSystem == nil then
    _SP.Logger.Log(string.format("s_Common_PuzzlePostProcess PostProcessingSystem is nil"))
    return
  end
  if self.VignetteActive ~= self.CurrentPostProcessConfig.VignetteActive then
    self.VignetteActive = self.CurrentPostProcessConfig.VignetteActive
    self.PostProcessingSystem:SetVignetteEffectWithParams(self.VignetteActive, self.CurrentPostProcessConfig.VignetteFadeInTime, self.CurrentPostProcessConfig.VignetteIntensity, self.CurrentPostProcessConfig.VignetteOpacity, self.CurrentPostProcessConfig.VignetteSoftness)
  end
end

return s_Common_PuzzlePostProcess
