local s_CSM_TOD_WindField = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Source_AreaChecker = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker

function s_CSM_TOD_WindField:OnConstruct(WaitingList)
end

function s_CSM_TOD_WindField:OnInitialize(WaitingList)
  self.TODModule = self.ParentSubModule
  self.FunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WindFieldParam)
  if self.FunctionHandle then
    self.FunctionHandle:RegisterOnSystemFunctionEnable(self, self.OnWindFieldParamEnable)
    self.FunctionHandle:RegisterOnSystemFunctionDisable(self, self.OnWindFieldParamDisable)
  end
end

function s_CSM_TOD_WindField:OnActive()
end

function s_CSM_TOD_WindField:OnUnInitialize()
  if self.FunctionHandle then
    self.FunctionHandle:UnRegisterOnSystemFunctionEnable()
    self.FunctionHandle:UnRegisterOnSystemFunctionDisable()
    self.FunctionHandle = nil
  end
  self.TODModule = nil
  self.OriginalWindFieldIntensity = nil
end

function s_CSM_TOD_WindField:OnWindFieldParamEnable(Params)
  local EnableParams = Params and Params.EnableParams or nil
  local AreaParams = EnableParams and EnableParams[Source_AreaChecker] or nil
  local SystemParam = AreaParams and AreaParams.SystemParam or nil
  if nil == SystemParam then
    _SP.Logger.LogError("s_CSM_TOD_WindField:OnWindFieldParamEnable, EnableParams[Source_AreaChecker].SystemParam is missing")
    return
  end
  local Intensity = tonumber(SystemParam.Intensity)
  if not Intensity then
    _SP.Logger.LogError("s_CSM_TOD_WindField:OnWindFieldParamEnable, SystemParam.Intensity is valid, Intensity: %s", tostring(SystemParam.Intensity))
    return
  end
  if nil == self.OriginalWindFieldIntensity then
    local OriginalIntensity = self.TODModule:GetWindFieldIntensity()
    if nil == OriginalIntensity then
      _SP.Logger.LogWarn("s_CSM_TOD_WindField:OnWindFieldParamEnable, failed to cache current WindFieldIntensity")
      return
    end
    self.OriginalWindFieldIntensity = OriginalIntensity
  end
  local TransitionTime = tonumber(SystemParam.TransitionTime) or 0
  self.TODModule:SetWindFieldIntensity(Intensity, TransitionTime)
end

function s_CSM_TOD_WindField:OnWindFieldParamDisable(Params)
  if self.OriginalWindFieldIntensity == nil then
    return
  end
  local OriginalIntensity = self.OriginalWindFieldIntensity
  self.TODModule:SetWindFieldIntensity(OriginalIntensity, 0.0)
  self.OriginalWindFieldIntensity = nil
end

return s_CSM_TOD_WindField
