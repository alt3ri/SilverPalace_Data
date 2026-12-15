local s_CSM_RM_GEManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Source_AreaChecker = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker
local AreaCallType = UE.ESPGameEffectCallType.SPGECall_AreaControl

function s_CSM_RM_GEManager:OnConstruct()
  self.BlackFadeInTime = 0.2
  self.CurEnableParams = {}
  self.LoadEffectIDList = UE.TArray(0)
  self.UnLoadEffectIDList = UE.TArray(0)
  self.LoadingEffectID2Handle = {}
  self.EffectID2LoadHandle = {}
  self.EffectID2HandleID = {}
  self.EffectID2CallType = {}
  self.bOperated = false
  self.OperatedAccTime = 0
  self.OperatedWaitTime = 0.5
end

function s_CSM_RM_GEManager:OnInitialize()
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  self.RoleModule = _SP.ModuleManager.CurrentModule:GetSubModule("RoleManager")
  self.GameplayDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  if self.GameplayDispatcher then
    self.DispatcherHandle = self.GameplayDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.ApplyGE)
    self.DispatcherHandle:RegistSystemActivePrepare(self, self.OnSystemActivePrepare)
    self.DispatcherHandle:RegistSystemActiveStart(self, self.OnSystemActiveStart)
    self.DispatcherHandle:RegistSystemDeActivePrepare(self, self.OnSystemDeActivePrepare)
    self.DispatcherHandle:RegistSystemDeActiveStart(self, self.OnSystemDeActiveStart)
  end
  self.FunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ApplyGE)
  if self.FunctionHandle then
    self.FunctionHandle:RegisterOnSystemFunctionEnable(self, self.OnApplyGEEnable)
    self.FunctionHandle:RegisterOnSystemFunctionDisable(self, self.OnApplyGEDisable)
  end
end

function s_CSM_RM_GEManager:OnUnInitialize()
  if self.DispatcherHandle then
    self.GameplayDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.ApplyGE)
    self.DispatcherHandle = nil
  end
  if self.FunctionHandle then
    self.FunctionHandle:UnRegisterOnSystemFunctionEnable()
    self.FunctionHandle:UnRegisterOnSystemFunctionDisable()
    self.FunctionHandle = nil
  end
  for EffectID in pairs(self.EffectID2HandleID) do
    self.RoleManager:StopGameEffect(self.EffectID2HandleID[EffectID])
  end
  self.UnLoadEffectIDList:Clear()
  for EffectID in pairs(self.EffectID2LoadHandle) do
    self.UnLoadEffectIDList:Add(self.EffectID2LoadHandle[EffectID])
  end
  if self.UnLoadEffectIDList:Length() > 0 then
    self.RoleManager:UnloadGameEffects(self.UnLoadEffectIDList)
  end
  self.UnLoadEffectIDList:Clear()
end

function s_CSM_RM_GEManager:ApplyGEByDispatcher(EffectID, CallType)
  if not self.GameplayDispatcher then
    _SP.Logger.LogError("s_CSM_RM_GEManager:ApplyGEByDispatcher GameplayDispatcher is nil")
    return
  end
  self.GameplayDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ApplyGE, {
    bActive = true,
    EffectID = EffectID,
    CallType = CallType
  })
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_GEManager:ApplyGEByDispatcher, EffectID: %q", EffectID)
end

function s_CSM_RM_GEManager:StopGEByDispatcher(EffectID, CallType)
  if not self.GameplayDispatcher then
    _SP.Logger.LogError("s_CSM_RM_GEManager:StopGEByDispatcher GameplayDispatcher is nil")
    return
  end
  self.GameplayDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ApplyGE, {
    bActive = false,
    EffectID = EffectID,
    CallType = CallType
  })
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_GEManager:StopGEByDispatcher, EffectID: %q", EffectID)
end

function s_CSM_RM_GEManager:ApplyGE(EffectID, CallType)
  if self.EffectID2HandleID[EffectID] or self.EffectID2LoadHandle[EffectID] then
    local ExistCallType = self.EffectID2CallType[EffectID]
    _SP.Logger.LogWarn("s_CSM_RM_GEManager:ApplyGE EffectID already exist, ExistEffectID: %q, ExistCallType: %q, NewCallType: %q", EffectID, ExistCallType, CallType)
    return false
  end
  self.LoadEffectIDList:Clear()
  self.LoadEffectIDList:Add(EffectID)
  local HandleUEArray = self.RoleManager:PreloadGameEffects(self.LoadEffectIDList, CallType)
  self.LoadEffectIDList:Clear()
  if not HandleUEArray then
    _SP.Logger.LogError("s_CSM_RM_GEManager:ApplyGE PreloadGameEffects failed, EffectID: %q", EffectID)
    return false
  end
  local Handle = HandleUEArray:GetRef(1)
  if not Handle or -1 == Handle then
    _SP.Logger.LogError("s_CSM_RM_GEManager:ApplyGE invalid Handle, EffectID: %q", EffectID)
    return false
  end
  self.LoadingEffectID2Handle[EffectID] = Handle
  self.EffectID2LoadHandle[EffectID] = Handle
  self.EffectID2CallType[EffectID] = CallType
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_GEManager:ApplyGE PreloadGameEffects Handle: %q, EffectID: %q, CallType: %q", Handle, EffectID, CallType)
  return true
end

function s_CSM_RM_GEManager:StopGE(EffectID, CallType)
  if not EffectID then
    _SP.Logger.LogError("s_CSM_RM_GEManager:StopGE invalid EffectID")
    return
  end
  local PlayHandle = self.EffectID2HandleID[EffectID]
  if PlayHandle then
    self.RoleManager:StopGameEffect(PlayHandle)
  end
  local LoadHandle = self.EffectID2LoadHandle[EffectID]
  if LoadHandle then
    self.UnLoadEffectIDList:Clear()
    self.UnLoadEffectIDList:Add(LoadHandle)
    self.RoleManager:UnloadGameEffects(self.UnLoadEffectIDList)
    self.UnLoadEffectIDList:Clear()
  end
  self.EffectID2HandleID[EffectID] = nil
  self.EffectID2CallType[EffectID] = nil
  self.EffectID2LoadHandle[EffectID] = nil
  self.LoadingEffectID2Handle[EffectID] = nil
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_GEManager:StopGE StopGameEffect, EffectID: %q, CallType: %q, LoadHandle: %q, PlayHandle: %q", EffectID, CallType, LoadHandle, PlayHandle)
end

function s_CSM_RM_GEManager:OnSystemActivePrepare(Params, OutPrepareParams)
  if self.RoleModule then
    self.RoleModule:DisableAllInputAction(true)
  end
  OutPrepareParams.PlayFadeIn = true
  OutPrepareParams.FadeInDuration = self.BlackFadeInTime
end

function s_CSM_RM_GEManager:OnSystemActiveStart(Params)
  local Param = Params[1]
  if not (Param and Param.EffectID) or not Param.CallType then
    _SP.Logger.LogError("s_CSM_RM_GEManager:OnSystemActiveStart invalid params, Param: %s, EffectID: %s, CallType: %s", tostring(Param), tostring(Param and Param.EffectID), tostring(Param and Param.CallType))
    self.DispatcherHandle:OnSystemActiveFinished()
    self.DispatcherHandle:TryExit()
    return
  end
  local EffectID = Param.EffectID
  local CallType = Param.CallType
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:OnSystemActiveStart, EffectID: %s, bActive: %s, CallType: %s", tostring(EffectID), tostring(Param.bActive), tostring(CallType))
  if Param.bActive then
    if not self:ApplyGE(EffectID, CallType) then
      self.DispatcherHandle:OnSystemActiveFinished()
      self.DispatcherHandle:TryExit()
    end
  else
    self:StopGE(EffectID, CallType)
    self.DispatcherHandle:OnSystemActiveFinished()
    self.DispatcherHandle:TryExit()
  end
end

function s_CSM_RM_GEManager:OnSystemDeActivePrepare(Params, OutPrepareParams)
  if self.RoleModule then
    self.RoleModule:DisableAllInputAction(false)
  end
end

function s_CSM_RM_GEManager:OnSystemDeActiveStart(Params)
  self.DispatcherHandle:OnSystemDeActiveFinished()
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_GEManager:OnSystemDeActiveStart")
end

function s_CSM_RM_GEManager:FindHandleIDByEffectID(EffectID)
  for HandleID, EID in pairs(self.EffectID2HandleID) do
    if EID == EffectID then
      return HandleID
    end
  end
  return nil
end

function s_CSM_RM_GEManager:OnCoreTick(DeltaTime)
  if next(self.LoadingEffectID2Handle) then
    for EffectID, _ in pairs(self.LoadingEffectID2Handle) do
      if self.RoleManager:IsGameEffectPreloadComplete(EffectID) then
        self.LoadingEffectID2Handle[EffectID] = nil
        local CallType = self.EffectID2CallType[EffectID]
        local PlayHandle = self.RoleManager:PlayGameEffect(EffectID, CallType, false)
        self.bOperated = true
        self.EffectID2HandleID[EffectID] = PlayHandle
        _SP.Logger.LogWithGFrameNumber("s_CSM_RM_GEManager:OnCoreTick PlayGameEffect, PlayHandle: %q, EffectID: %q", PlayHandle, EffectID)
      end
    end
  end
  if self.bOperated then
    self.OperatedAccTime = self.OperatedAccTime + DeltaTime
    if self.OperatedAccTime >= self.OperatedWaitTime then
      _SP.Logger.LogWithGFrameNumber("s_CSM_RM_GEManager:OnCoreTick Operated Wait Completed")
      self.bOperated = false
      self.OperatedAccTime = 0
      if self.DispatcherHandle:IsProcessing() then
        self.DispatcherHandle:OnSystemActiveFinished()
        self.DispatcherHandle:TryExit()
      end
    end
  end
end

function s_CSM_RM_GEManager:GetParamFromController(Params)
  if not Params then
    _SP.Logger.LogError("s_CSM_RM_GEManager:GetParamFromController invalid Params")
    return
  end
  if not Params[Source_AreaChecker] then
    _SP.Logger.LogError("s_CSM_RM_GEManager:GetParamFromController no AreaChecker source in Params")
    return
  end
  local AreaCheckParam = Params[Source_AreaChecker]
  local SystemParam = AreaCheckParam.SystemParam
  if not SystemParam then
    _SP.Logger.LogError("s_CSM_RM_GEManager:GetParamFromController no SystemParam in AreaChecker source")
    return
  end
  local EffectID = tonumber(SystemParam.EffectID)
  if not EffectID or "" == EffectID then
    _SP.Logger.LogError("s_CSM_RM_GEManager:GetParamFromController invalid EffectID, InstanceID: %q", AreaCheckParam.InstanceID)
    return
  end
  EffectID = math.floor(EffectID)
  if self.CurEnableParams[1] then
    _SP.Logger.LogWarn("s_CSM_RM_GEManager:GetParamFromController CurEnableParams already has EffectID: %s, new EffectID: %s", tostring(self.CurEnableParams[1]), tostring(EffectID))
  end
  local bDirectly = SystemParam.bDirect ~= nil
  return EffectID, bDirectly
end

function s_CSM_RM_GEManager:OnApplyGEEnable(Params)
  local EffectID, bDirectly = self:GetParamFromController(Params.EnableParams)
  if not EffectID then
    return
  end
  if self.CurEnableParams[1] then
    local OldEffectID = self.CurEnableParams[1]
    self:StopGE(OldEffectID, AreaCallType)
    self.CurEnableParams[1], self.CurEnableParams[2] = nil, nil
  end
  self.CurEnableParams[1], self.CurEnableParams[2] = EffectID, bDirectly
  if bDirectly then
    self:ApplyGE(EffectID, AreaCallType)
  else
    self:ApplyGEByDispatcher(EffectID, AreaCallType)
  end
end

function s_CSM_RM_GEManager:OnApplyGEDisable(Params)
  local EffectID, bDirectly = self.CurEnableParams[1], self.CurEnableParams[2]
  if not EffectID then
    _SP.Logger.LogWarn("s_CSM_RM_ExtraPostureManager:OnActiveExtraPostureDisable No EffectID in CurEnableParams")
    return
  end
  if bDirectly then
    self:StopGE(EffectID, AreaCallType)
  else
    self:StopGEByDispatcher(EffectID, AreaCallType)
  end
  self.CurEnableParams[1], self.CurEnableParams[2] = nil, nil
end

return s_CSM_RM_GEManager
