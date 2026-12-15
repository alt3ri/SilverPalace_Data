local s_CSM_CS_InputIntent = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LEGACY_BAN_SPRINT_DISABLE_REASON = "LegacyBanSprint"

function s_CSM_CS_InputIntent:OnConstruct()
  self.SystemHandleMap = {}
end

function s_CSM_CS_InputIntent:OnInitialize()
  if self:GetPostureInputBehaviorSystem() == nil then
    _SP.Logger.LogWarn("s_CSM_CS_InputIntent:OnInitialize PostureInputBehaviorSystem is nil")
  end
  self:BindSystemFunctionSources()
end

function s_CSM_CS_InputIntent:OnUnInitialize()
  for _, Handle in pairs(self.SystemHandleMap) do
    if nil ~= Handle then
      Handle:UnRegisterOnSystemFunctionEnable()
      Handle:UnRegisterOnSystemFunctionDisable()
    end
  end
  self:SetGaitAllowed(UE.ESPMoveState.Walk, true)
  self:SetGaitAllowed(UE.ESPMoveState.Run, true)
  self:SetGaitAllowed(UE.ESPMoveState.Sprint, true)
  self.SystemHandleMap = {}
  self.PostureInputBehaviorSystem = nil
  self.bAutomaticWalkDisabled = nil
end

function s_CSM_CS_InputIntent:BindSystemFunctionSources()
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType
  self:BindSystemFunctionSource(SystemFunctionType.JustWalk, self, self.UpdateAllowedGaits, self.UpdateAllowedGaits)
  self:BindSystemFunctionSource(SystemFunctionType.JustRun, self, self.UpdateAllowedGaits, self.UpdateAllowedGaits)
  local SprintHandle = self:BindSystemFunctionSource(SystemFunctionType.Sprint, self, self.UpdateAllowedGaits, self.UpdateAllowedGaits)
  local BanSprintHandle = self:BindSystemFunctionSource(SystemFunctionType.BanSprint, self, self.OnBanSprintEnable, self.OnBanSprintDisable)
  if nil ~= SprintHandle and nil ~= BanSprintHandle and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType.BanSprint) then
    self:OnBanSprintEnable(nil)
  end
  self:UpdateAllowedGaits()
end

function s_CSM_CS_InputIntent:BindSystemFunctionSource(EnumType, LuaObject, OnEnableFunc, OnDisableFunc)
  if not EnumType then
    _SP.Logger.LogError("s_CSM_CS_InputIntent:BindSystemFunctionSource EnumType is nil")
    return nil
  end
  local Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(EnumType)
  self.SystemHandleMap[EnumType] = Handle
  if nil ~= Handle then
    Handle:RegisterOnSystemFunctionEnable(LuaObject, OnEnableFunc)
    Handle:RegisterOnSystemFunctionDisable(LuaObject, OnDisableFunc)
  end
  return Handle
end

function s_CSM_CS_InputIntent:GetPostureInputBehaviorSystem()
  if self.PostureInputBehaviorSystem == nil then
    self.PostureInputBehaviorSystem = _SP.GetSPGameSystem(UE.USPPostureInputBehaviorSystem.StaticClass())
  end
  return self.PostureInputBehaviorSystem
end

function s_CSM_CS_InputIntent:SetGaitAllowed(Gait, bAllowed)
  local System = self:GetPostureInputBehaviorSystem()
  if nil ~= System then
    System:SetGaitAllowed(Gait, true == bAllowed)
  end
end

function s_CSM_CS_InputIntent:SetAutomaticWalkDisabled(bDisabled)
  local bAutomationOrPerformance = false
  if not bAutomationOrPerformance then
    return false
  end
  self.bAutomaticWalkDisabled = true == bDisabled
  self:UpdateAllowedGaits()
  return true
end

function s_CSM_CS_InputIntent:UpdateAllowedGaits()
  local Controller = _SP.SystemFunctionController
  local SystemFunctionType = Controller.Config.SystemFunctionType
  local bJustRun = Controller:IsSystemFunctionEnable(SystemFunctionType.JustRun)
  self:SetGaitAllowed(UE.ESPMoveState.Walk, not bJustRun)
  self:SetGaitAllowed(UE.ESPMoveState.Run, self.bAutomaticWalkDisabled == true or not Controller:IsSystemFunctionEnable(SystemFunctionType.JustWalk))
  self:SetGaitAllowed(UE.ESPMoveState.Sprint, not bJustRun and Controller:IsSystemFunctionEnable(SystemFunctionType.Sprint))
end

function s_CSM_CS_InputIntent:OnBanSprintChanged(bEnabled, Params)
  local EnableParams = nil ~= Params and Params.EnableParams or nil
  local DisableParams = nil ~= Params and Params.DisableParams or nil
  local EnableReasonText = type(EnableParams) == "table" and _SP.TableToString(EnableParams, 1) or tostring(EnableParams)
  local DisableReasonText = type(DisableParams) == "table" and _SP.TableToString(DisableParams, 1) or tostring(DisableParams)
  _SP.Logger.LogWarn("[SystemFunctionController][Deprecated] BanSprint %s; EnableReason: %s; DisableReason: %s", bEnabled and "enabled" or "disabled", EnableReasonText, DisableReasonText)
  local SprintType = _SP.SystemFunctionController.Config.SystemFunctionType.Sprint
  if bEnabled then
    _SP.SystemFunctionController:SetSystemFunctionDisable(SprintType, LEGACY_BAN_SPRINT_DISABLE_REASON)
  else
    _SP.SystemFunctionController:StopSystemFunctionDisable(SprintType, LEGACY_BAN_SPRINT_DISABLE_REASON)
  end
end

function s_CSM_CS_InputIntent:OnBanSprintEnable(Params)
  self:OnBanSprintChanged(true, Params)
end

function s_CSM_CS_InputIntent:OnBanSprintDisable(Params)
  self:OnBanSprintChanged(false, Params)
end

return s_CSM_CS_InputIntent
