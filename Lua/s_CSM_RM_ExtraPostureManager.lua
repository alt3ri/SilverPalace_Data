local s_CSM_RM_ExtraPostureManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Source_AreaChecker = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker
local WaitTime = 0.1

function s_CSM_RM_ExtraPostureManager:OnConstruct()
  self.bOperated = false
  self.OperatedAccTime = 0
  self.OperatedWaitTime = 0.5
  self.LoadingAccTime = 0
  self.LoadingMaxTime = 10
  self.BlackFadeInTime = 0.2
  self.WaitUnLoadPSMMap = {}
  self.WaitUnLoadTime = 5
  self.CurEnableParams = nil
end

function s_CSM_RM_ExtraPostureManager:OnInitialize()
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  self.FunctionalNPC = self:GetOtherSubModule("FunctionalNPCModule")
  self.RoleModule = _SP.ModuleManager.CurrentModule:GetSubModule("RoleManager")
  self.GameplayDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  if self.GameplayDispatcher then
    self.DispatcherHandle = self.GameplayDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.ActiveExtraPosture)
    self.DispatcherHandle:RegistSystemActivePrepare(self, self.OnSystemActivePrepare)
    self.DispatcherHandle:RegistSystemActiveStart(self, self.OnSystemActiveStart)
    self.DispatcherHandle:RegistSystemDeActivePrepare(self, self.OnSystemDeActivePrepare)
    self.DispatcherHandle:RegistSystemDeActiveStart(self, self.OnSystemDeActiveStart)
  end
  self.FunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ActiveExtraPosture)
  if self.FunctionHandle then
    self.FunctionHandle:RegisterOnSystemFunctionEnable(self, self.OnActiveExtraPostureEnable)
    self.FunctionHandle:RegisterOnSystemFunctionDisable(self, self.OnActiveExtraPostureDisable)
  end
  self.PSMDispatchMap = {
    Tour_FlashLight = {
      self.EnterLanternState,
      self.ExitLanternState
    },
    SM_CoupleWalk = {
      self.EnterCoupleWalk,
      self.ExitCoupleWalk
    }
  }
end

function s_CSM_RM_ExtraPostureManager:OnUnInitialize()
  if self.DispatcherHandle then
    self.GameplayDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.ActiveExtraPosture)
    self.DispatcherHandle = nil
  end
  if self.FunctionHandle then
    self.FunctionHandle:UnRegisterOnSystemFunctionEnable()
    self.FunctionHandle:UnRegisterOnSystemFunctionDisable()
    self.FunctionHandle = nil
  end
  for PSMName, _ in pairs(self.WaitUnLoadPSMMap) do
    self.WaitUnLoadPSMMap[PSMName] = nil
    self.RoleManager:RequestExtraPSMUnLoad(PSMName)
  end
end

function s_CSM_RM_ExtraPostureManager:ActiveExtraPostureByDispatcher(Params)
  if not self.GameplayDispatcher then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:ActiveExtraPostureByDispatcher GameplayDispatcher is nil")
    return
  end
  if not self:SetCurrentEnableParams(Params) then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:ActiveExtraPostureByDispatcher invalid Params")
    return
  end
  self.GameplayDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ActiveExtraPosture, {bActive = true, Params = Params})
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:ActiveExtraPostureByDispatcher, PSM_Name: %s", tostring(Params.PSM_Name))
end

function s_CSM_RM_ExtraPostureManager:DeActiveExtraPostureByDispatcher(PSM_Name)
  if not PSM_Name or "" == PSM_Name then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:DeActiveExtraPostureByDispatcher invalid PSM_Name")
    return
  end
  if not self.GameplayDispatcher then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:DeActiveExtraPostureByDispatcher GameplayDispatcher is nil")
    return
  end
  if not self.CurEnableParams or self.CurEnableParams.PSM_Name ~= PSM_Name then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:DeActiveExtraPostureByDispatcher PSM is not current, CurrentPSM: %s, RequestPSM: %s", tostring(self.CurEnableParams and self.CurEnableParams.PSM_Name), tostring(PSM_Name))
    return
  end
  self.GameplayDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.ActiveExtraPosture, {
    bActive = false,
    Params = self.CurEnableParams
  })
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:DeActiveExtraPostureByDispatcher, PSM_Name: %s", tostring(PSM_Name))
end

function s_CSM_RM_ExtraPostureManager:ActiveExtraPosture(Params)
  if not self:SetCurrentEnableParams(Params) then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:ActiveExtraPosture invalid Params")
    return
  end
  local PSM_Name = Params.PSM_Name
  self:RequestExtraPostureLoad(PSM_Name)
  self:SetDisableInput(true)
end

function s_CSM_RM_ExtraPostureManager:RequestExtraPostureLoad(PSM_Name)
  self.RoleManager:RequestExtraPSMLoad(PSM_Name)
  self.CurEnableParams.bWaitingPSMLoad = true
  self.LoadingAccTime = 0
  if self.WaitUnLoadPSMMap[PSM_Name] then
    self.WaitUnLoadPSMMap[PSM_Name] = nil
    _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:RequestExtraPostureLoad, PSM_Name: %s, Cancel UnLoad", tostring(PSM_Name))
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:RequestExtraPostureLoad, PSM_Name: %s", tostring(PSM_Name))
end

function s_CSM_RM_ExtraPostureManager:DeActiveExtraPosture(PSM_Name)
  if not self.CurEnableParams or self.CurEnableParams.PSM_Name ~= PSM_Name then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:DeActiveExtraPosture PSM is not current, CurrentPSM: %s, RequestPSM: %s", tostring(self.CurEnableParams.PSM_Name), tostring(PSM_Name))
    return
  end
  self:DispatchDeActivePSM(PSM_Name, self.CurEnableParams)
  self.WaitUnLoadPSMMap[PSM_Name] = 0
  self.LoadingAccTime = 0
  self.CurEnableParams = nil
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:DeActiveExtraPosture, PSM_Name: %s", tostring(PSM_Name))
end

function s_CSM_RM_ExtraPostureManager:SetCurrentEnableParams(Params)
  if not (Params and Params.PSM_Name) or Params.PSM_Name == "" then
    return false
  end
  if self.CurEnableParams and self.CurEnableParams.PSM_Name then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:SetCurrentEnableParams, Replace PSM, OldPSM: %s, NewPSM: %s", tostring(self.CurEnableParams.PSM_Name), tostring(Params.PSM_Name))
    self:DeActiveExtraPosture(self.CurEnableParams.PSM_Name)
  end
  self.CurEnableParams = Params
  return true
end

function s_CSM_RM_ExtraPostureManager:OnSystemActivePrepare(Params, OutPrepareParams)
  OutPrepareParams.PlayFadeIn = true
  OutPrepareParams.FadeInDuration = self.BlackFadeInTime
  self:SetDisableInput(true)
end

function s_CSM_RM_ExtraPostureManager:OnSystemActiveStart(Params)
  local Param = Params and Params[1]
  local ExtraPosParam = Param and Param.Params
  if not ExtraPosParam or not ExtraPosParam.PSM_Name then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:OnSystemActiveStart no Params or PSM_Name")
    self.DispatcherHandle:OnSystemActiveFinished()
    self.DispatcherHandle:TryExit()
    return
  end
  local PSM_Name = ExtraPosParam.PSM_Name
  if Param.bActive then
    self.CurEnableParams = ExtraPosParam
    self:RequestExtraPostureLoad(PSM_Name)
  else
    self.CurEnableParams = ExtraPosParam
    self.bOperated = true
    self:DeActiveExtraPosture(PSM_Name)
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:OnSystemActiveStart, PSM_Name: %s, bActive: %s", tostring(PSM_Name), tostring(Param.bActive))
end

function s_CSM_RM_ExtraPostureManager:OnSystemDeActivePrepare(Params, OutPrepareParams)
  self:SetDisableInput(false)
end

function s_CSM_RM_ExtraPostureManager:OnSystemDeActiveStart(Params)
  self.DispatcherHandle:OnSystemDeActiveFinished()
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:OnSystemDeActiveStart")
end

function s_CSM_RM_ExtraPostureManager:OnCoreTick(DeltaTime)
  if self.CurEnableParams and self.CurEnableParams.bWaitingPSMLoad then
    local PSMName = self.CurEnableParams.PSM_Name
    local bLoadedCompleted = self.RoleManager:WasExtraPSMLoadCompleted(PSMName)
    self.LoadingAccTime = self.LoadingAccTime + DeltaTime
    if self.LoadingAccTime > WaitTime and self.LoadingAccTime < self.LoadingMaxTime and bLoadedCompleted then
      _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:OnCoreTick Load Completed, PSM_Name: %s", tostring(PSMName))
      self.CurEnableParams.bWaitingPSMLoad = false
      self.LoadingAccTime = 0
      self.bOperated = true
      self:DispatchActivePSM(PSMName, self.CurEnableParams)
    elseif self.LoadingAccTime > self.LoadingMaxTime then
      _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:OnCoreTick Load Timeout, PSM_Name: %s", tostring(PSMName))
      self.CurEnableParams.bWaitingPSMLoad = false
      self:SetDisableInput(false)
      self.LoadingAccTime = 0
      if self.DispatcherHandle:IsProcessing() then
        self.DispatcherHandle:OnSystemActiveFinished()
        self.DispatcherHandle:TryExit()
      end
    end
  end
  if self.bOperated then
    self.OperatedAccTime = self.OperatedAccTime + DeltaTime
    if self.OperatedAccTime > self.OperatedWaitTime then
      _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:OnCoreTick Operated Wait Completed")
      self.bOperated = false
      self.OperatedAccTime = 0
      self:SetDisableInput(false)
      if self.DispatcherHandle:IsProcessing() then
        self.DispatcherHandle:OnSystemActiveFinished()
        self.DispatcherHandle:TryExit()
      end
    end
  end
  for PSMName, AccTime in pairs(self.WaitUnLoadPSMMap) do
    AccTime = AccTime + DeltaTime
    if AccTime > self.WaitUnLoadTime then
      _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:OnCoreTick Wait UnLoad Completed, PSM_Name: %s", tostring(PSMName))
      self.WaitUnLoadPSMMap[PSMName] = nil
      self.RoleManager:RequestExtraPSMUnLoad(PSMName)
    else
      self.WaitUnLoadPSMMap[PSMName] = AccTime
    end
  end
end

function s_CSM_RM_ExtraPostureManager:SetDisableInput(bDisable)
  if self.RoleModule then
    self.RoleModule:DisableAllInputAction(bDisable)
    _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:SetDisableInput, bDisable: %s", tostring(bDisable))
  end
end

function s_CSM_RM_ExtraPostureManager:GetParamFromController(Params)
  if not Params then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:GetParamFromController invalid Params")
    return
  end
  if not Params[Source_AreaChecker] then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:GetParamFromController no AreaChecker source in Params")
    return
  end
  local AreaCheckParamMap = Params[Source_AreaChecker]
  local SystemParamMap = AreaCheckParamMap.SystemParam
  if not SystemParamMap then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:GetParamFromController no SystemParam in AreaChecker source")
    return
  end
  local PSMName = SystemParamMap.PSMName
  if not PSMName or "" == PSMName then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:GetParamFromController invalid PSMName, InstanceID: %q", AreaCheckParamMap.InstanceID)
    return
  end
  if self.CurEnableParams and self.CurEnableParams.PSM_Name then
    _SP.Logger.LogWarn("s_CSM_RM_ExtraPostureManager:GetParamFromController CurEnableParams already has PSMName: %s, new PSMName: %s", tostring(self.CurEnableParams and self.CurEnableParams.PSM_Name), tostring(PSMName))
  end
  local bDirectly = SystemParamMap.bDirect ~= nil
  return {
    PSM_Name = PSMName,
    bDirectly = bDirectly,
    NPCID = SystemParamMap.NPCID
  }
end

function s_CSM_RM_ExtraPostureManager:OnActiveExtraPostureEnable(Params)
  local ExtraPostureParamsMap = self:GetParamFromController(Params.EnableParams)
  if not ExtraPostureParamsMap then
    return
  end
  if ExtraPostureParamsMap.bDirectly then
    self:ActiveExtraPosture(ExtraPostureParamsMap)
  else
    self:ActiveExtraPostureByDispatcher(ExtraPostureParamsMap)
  end
end

function s_CSM_RM_ExtraPostureManager:OnActiveExtraPostureDisable(Params)
  if not self.CurEnableParams then
    _SP.Logger.LogWarn("s_CSM_RM_ExtraPostureManager:OnActiveExtraPostureDisable No PSMName in CurEnableParams")
    return
  end
  self:DeActiveExtraPostureByParam(self.CurEnableParams)
end

function s_CSM_RM_ExtraPostureManager:DeActiveExtraPostureByParam(Params)
  if Params.bDirectly then
    self:DeActiveExtraPosture(Params.PSM_Name, Params)
  else
    self:DeActiveExtraPostureByDispatcher(Params.PSM_Name)
  end
end

function s_CSM_RM_ExtraPostureManager:DispatchActivePSM(PSMName, Params)
  local Object, Func = self:GetDispatchActivePSMFunction(PSMName)
  if not Func then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:DispatchActivePSM no Func for PSMName: %s", tostring(PSMName))
    return
  end
  Func(Object, PSMName, Params)
end

function s_CSM_RM_ExtraPostureManager:DispatchDeActivePSM(PSMName, Params)
  local Object, Func = self:GetDispatchDeActivePSMFunction(PSMName)
  if not Func then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:DispatchDeActivePSM no Func for PSMName: %s", tostring(PSMName))
    return
  end
  Func(Object, PSMName, Params)
end

function s_CSM_RM_ExtraPostureManager:GetDispatchActivePSMFunction(PSMName)
  local FuncTable = self.PSMDispatchMap[PSMName]
  if not FuncTable then
    return self, self.Common_ActiveExtraPosture
  end
  return self, FuncTable[1]
end

function s_CSM_RM_ExtraPostureManager:GetDispatchDeActivePSMFunction(PSMName)
  local FuncTable = self.PSMDispatchMap[PSMName]
  if not FuncTable then
    return self, self.Common_DeActiveExtraPosture
  end
  return self, FuncTable[2]
end

function s_CSM_RM_ExtraPostureManager:Common_ActiveExtraPosture(PSMName, Params)
  self.RoleManager:ActivateExtraPSM(PSMName)
end

function s_CSM_RM_ExtraPostureManager:Common_DeActiveExtraPosture(PSMName, Params)
  self.RoleManager:DeactivateExtraPSM(PSMName)
end

function s_CSM_RM_ExtraPostureManager:EnterLanternState(PSMName, Params)
  local LanternAbility = _SP.ModuleManager:GetSubModule("LanternAbility")
  if nil == LanternAbility then
    _SP.Logger.LogWarn("s_CSM_RM_ExtraPostureManager:EnterLanternState LanternAbility not found; Tour_FlashLight must be driven by LanternAbility, PSMName: %s", tostring(PSMName))
    return
  end
  local bOk, Reason = LanternAbility:TryEnterLantern()
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:EnterLanternState, PSM_Name: %s, ok: %s, reason: %s", tostring(PSMName), tostring(bOk), tostring(Reason))
end

function s_CSM_RM_ExtraPostureManager:ExitLanternState(PSMName, Params)
  local LanternAbility = _SP.ModuleManager:GetSubModule("LanternAbility")
  if nil ~= LanternAbility then
    LanternAbility:TryExitLantern(false)
  else
    _SP.Logger.LogWarn("s_CSM_RM_ExtraPostureManager:ExitLanternState LanternAbility not found, PSMName: %s", tostring(PSMName))
  end
  self:Common_DeActiveExtraPosture(PSMName)
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:ExitLanternState, PSM_Name: %s", tostring(PSMName))
end

function s_CSM_RM_ExtraPostureManager:EnterCoupleWalk(PSMName, Params)
  local NPCID = Params and tonumber(Params.NPCID)
  if not NPCID or not self.FunctionalNPC then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:EnterCoupleWalk invalid params or dependency, PSMName: %s, NPCID: %s, FuncNPCModule: %s", tostring(PSMName), tostring(Params and Params.NPCID), tostring(self.FunctionalNPC))
    return
  end
  local NPCActorID = self.FunctionalNPC:GetPlotInstanceIDByNPCInstanceID(NPCID)
  if not NPCActorID then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:EnterCoupleWalk cannot get PlotInstanceID, PSMName: %s, NPCID: %s", tostring(PSMName), tostring(NPCID))
    return
  end
  self.RoleManager:TryRequestCoupleWalk(NPCActorID)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if SPPlotActorManager then
    SPPlotActorManager:EnableScenarioDitherMode(NPCActorID, true)
  else
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:EnterCoupleWalk cannot get SPPlotActorManager, PSMName: %s, NPCID: %s, NPCActorID: %s", tostring(PSMName), tostring(NPCID), tostring(NPCActorID))
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:EnterCoupleWalk, PSMName: %s, NPCID: %s, NPCActorID: %s", tostring(PSMName), tostring(NPCID), tostring(NPCActorID))
end

function s_CSM_RM_ExtraPostureManager:ExitCoupleWalk(PSMName, Params)
  if not self.RoleManager then
    _SP.Logger.LogError("s_CSM_RM_ExtraPostureManager:ExitCoupleWalk RoleManager is nil, PSMName: %s", tostring(PSMName))
    return
  end
  self.RoleManager:TryExitCoupleWalk()
  _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:ExitCoupleWalk, PSMName: %s, NPCID: %s", tostring(PSMName), tostring(Params and Params.NPCID))
  local NPCID = Params and tonumber(Params.NPCID)
  if not NPCID or not self.FunctionalNPC then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:ExitCoupleWalk invalid params or dependency, PSMName: %s, NPCID: %s, FuncNPCModule: %s", tostring(PSMName), tostring(Params and Params.NPCID), tostring(self.FunctionalNPC))
    return
  end
  local NPCActorID = self.FunctionalNPC:GetPlotInstanceIDByNPCInstanceID(NPCID)
  if not NPCActorID then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:ExitCoupleWalk cannot get PlotInstanceID, PSMName: %s, NPCID: %s", tostring(PSMName), tostring(NPCID))
    return
  end
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if SPPlotActorManager then
    SPPlotActorManager:EnableScenarioDitherMode(NPCActorID, false)
  else
    _SP.Logger.LogWithGFrameNumber("s_CSM_RM_ExtraPostureManager:ExitCoupleWalk cannot get SPPlotActorManager, PSMName: %s, NPCID: %s, NPCActorID: %s", tostring(PSMName), tostring(NPCID), tostring(NPCActorID))
  end
end

return s_CSM_RM_ExtraPostureManager
