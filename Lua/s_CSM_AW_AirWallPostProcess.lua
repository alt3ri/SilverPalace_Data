local s_CSM_AW_AirWallPostProcess = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AW_AirWallPostProcess:OnConstruct(WaitingList)
  _SP.Logger.Log("s_CSM_AW_AirWallPostProcess:OnConstruct")
  self.UseBlendTime = false
  self.CheckPPTime = 2
  self.BlendTime = 1.5
  self.CurrentEnterSoftWallTime = 0
  self.VignetteIndex = 0
  self.bIsEnterSoftWall = false
  self.PostProcessingSystem = nil
  self.bIsCheckPP = false
end

function s_CSM_AW_AirWallPostProcess:OnInitialize(WaitingList)
  _SP.Logger.Log("s_CSM_AW_AirWallPostProcess:OnInitialize")
  local PostProcessingSystem = _SP.ModuleManager:GetSubModule("PostProcessing")
  if nil ~= PostProcessingSystem then
    self.PostProcessingSystem = PostProcessingSystem
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_AW_AirWallPostProcess:OnUnInitialize()
  _SP.Logger.Log("s_CSM_AW_AirWallPostProcess:OnUnInitialize")
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.PostProcessingSystem then
    if self.UseBlendTime then
      self.PostProcessingSystem:RequestVignetteEffect(false, 0)
    elseif 1 ~= self.VignetteIndex then
      self.PostProcessingSystem:DeactivateCameraPostProcessOffset()
    end
  end
  self.CurrentEnterSoftWallTime = 0
  self.bIsEnterSoftWall = false
  self.bIsCheckPP = false
  self.UseBlendTime = false
end

function s_CSM_AW_AirWallPostProcess:OnCoreTick(DeltaTime)
  if self.bIsCheckPP then
    self:OnSoftWallTick(DeltaTime)
  end
end

function s_CSM_AW_AirWallPostProcess:OnSoftWallTick(DeltaTime)
  self.CurrentEnterSoftWallTime = self.CurrentEnterSoftWallTime + DeltaTime
  if self.CurrentEnterSoftWallTime >= self.CheckPPTime then
    self.bIsCheckPP = false
    self.CurrentEnterSoftWallTime = 0
    self:SetPPEffect()
  end
end

function s_CSM_AW_AirWallPostProcess:SetPPEffect()
  if self.PostProcessingSystem == nil then
    _SP.Logger.Log(string.format("s_CSM_AW_AirWallPostProcess:PostProcessingSystem is nil"))
    return
  end
  if not self.UseBlendTime then
    self:SetVignette(self.VignetteIndex)
    return
  end
  if self.bIsEnterSoftWall then
    self.PostProcessingSystem:RequestVignetteEffect(true, self.BlendTime)
  else
    self.PostProcessingSystem:RequestVignetteEffect(false, 0)
  end
end

function s_CSM_AW_AirWallPostProcess:SetVignette(VignetteIndex)
  if self.PostProcessingSystem == nil then
    _SP.Logger.Log(string.format("s_CSM_AW_AirWallPostProcess:PostProcessingSystem is nil"))
    return
  end
  if not self.UseBlendTime then
    self.PostProcessingSystem:ActiveCameraPostProcessOffset(VignetteIndex)
    return
  end
  if 2 == VignetteIndex then
    self.PostProcessingSystem:RequestVignetteEffect(true, self.BlendTime)
  elseif 1 == VignetteIndex then
    self.PostProcessingSystem:RequestVignetteEffect(false, 0)
  end
end

function s_CSM_AW_AirWallPostProcess:SetAirWallPostProcessByIndex(bEnter, VignetteIndex, CheckTime)
  _SP.Logger.Log("s_CSM_AW_AirWallPostProcess:SetAirWallPostProcessByIndex")
  self.UseBlendTime = false
  self.bIsEnterSoftWall = bEnter
  self.bIsCheckPP = bEnter
  self.VignetteIndex = VignetteIndex or 1
  self.CheckPPTime = CheckTime or 2
  self.CurrentEnterSoftWallTime = 0
  if not bEnter then
    self:SetVignette(self.VignetteIndex)
  end
end

function s_CSM_AW_AirWallPostProcess:SetAirWallPostProcessByBlendTime(bEnter, BlendTime, CheckTime)
  _SP.Logger.Log("s_CSM_AW_AirWallPostProcess:SetAirWallPostProcessByBlendTime")
  self.UseBlendTime = true
  self.bIsEnterSoftWall = bEnter
  self.bIsCheckPP = bEnter
  self.VignetteIndex = 1
  self.CheckPPTime = CheckTime or 2
  self.BlendTime = BlendTime or 0
  self.CurrentEnterSoftWallTime = 0
  if not bEnter then
    self:SetVignette(self.VignetteIndex)
  end
end

return s_CSM_AW_AirWallPostProcess
