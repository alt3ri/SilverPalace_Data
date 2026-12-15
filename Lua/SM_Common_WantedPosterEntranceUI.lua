local SM_Common_WantedPosterEntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_WantedPosterEntranceUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterEntranceUI/SMC_Common_WantedPosterEntranceUI"):New()
SM_Common_WantedPosterEntranceUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterEntranceUI/SL_Common_WantedPosterEntranceUI"):New()

function SM_Common_WantedPosterEntranceUI:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterEntranceUI)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.Handle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnload)
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.TimerEvent_CameraAnimation = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_CameraAnimation:Bind(self, self.OnCameraAnimEnd)
end

function SM_Common_WantedPosterEntranceUI:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionLoad()
    self.Handle:UnRegisterOnSystemFunctionUnLoad()
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
  if self.AnimCameraID then
    _SP.CameraSystem:DeactivateAnimCamera(self.AnimCameraID)
    self.AnimCameraID = nil
  end
end

function SM_Common_WantedPosterEntranceUI:OnCoreTick(DeltaTime)
  self.TimerEvent_CameraAnimation:TickEvent(DeltaTime)
end

function SM_Common_WantedPosterEntranceUI:OnCameraAnimEnd()
  self:OpenWidget("UMG_WPUI_Entrance_Main")
end

function SM_Common_WantedPosterEntranceUI:OnSystemFunctionLoad(Params, WaitingList)
  local UISystem = self:GetSubModuleSystem("WantedPosterEntranceUISystem")
  UISystem.hasSwitchShowInfo = false
  if Params.LoadParams.Normal and _SP.SPUtil.CountTableNum(Params.LoadParams.Normal) > 0 then
    local ParamTable = Params.LoadParams.Normal
    UISystem.WantedMode = ParamTable.WantedMode
    UISystem.WantedGroup = ParamTable.WantedGroup
  elseif Params.LoadParams.RollBack and _SP.SPUtil.CountTableNum(Params.LoadParams.RollBack) > 0 then
    local ParamTable = Params.LoadParams.RollBack
    UISystem.WantedMode = ParamTable.WantedMode
    UISystem.WantedGroup = ParamTable.WantedGroup
    UISystem.hasSwitchShowInfo = true
    UISystem.SwitchWantedPosterID = ParamTable.WantedPosterID
    UISystem.LogicLayer = 2
  else
    UISystem.WantedMode = _SP.DataManager.DataEnumTypeConfig.WantedModeType.BionicPilot
    UISystem.WantedGroup = 2
    _SP.Logger.Log("SM_Common_WantedPosterEntranceUI: OnSystemFunctionActive, Not Init WantedID")
  end
  UISystem:TryReqWPData(UISystem.WantedGroup, WaitingList)
  local TeamSystem = self:GetSubModuleSystem("WantedPosterEntranceTeamSystem")
  if nil ~= TeamSystem then
    TeamSystem:TryReqWantedTeam()
  end
end

function SM_Common_WantedPosterEntranceUI:OnSystemFunctionUnload(Params)
  _SP.Logger.Log("SM_Common_WantedPosterEntranceUI: OnSystemFunctionUnload")
end

function SM_Common_WantedPosterEntranceUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local UISystem = self:GetSubModuleSystem("WantedPosterEntranceUISystem")
  if Params.SwitcherParams then
    UISystem.SwitchWantedPosterID = nil
    UISystem.hasSwitchShowInfo = true
    UISystem.curAreaIndex = Params.SwitcherParams.AreaIndex
    UISystem.SelectedLevelIndex = Params.SwitcherParams.SelectedLevelIndex
    UISystem.LogicLayer = Params.SwitcherParams.LogicLayer
    UISystem.CurTeamTabType = Params.SwitcherParams.TeamTabType
  end
  UISystem:OnEnterDataReady()
  self:OpenWidget("UMG_WPUI_Entrance_Main")
  _SP.Logger.Log("SM_Common_WantedPosterEntranceUI: OnSystemFunctionActive")
end

function SM_Common_WantedPosterEntranceUI:OnSystemFunctionDeActive(Params)
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() then
    self.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterEntranceUI, {
      AreaIndex = self.SubSystems.WantedPosterEntranceUISystem.curAreaIndex,
      SelectedLevelIndex = self.SubSystems.WantedPosterEntranceUISystem.SelectedLevelIndex,
      LogicLayer = self.SubSystems.WantedPosterEntranceUISystem.LogicLayer,
      TeamTabType = self.SubSystems.WantedPosterEntranceUISystem.CurTeamTabType
    })
  end
  local UISystem = self:GetSubModuleSystem("WantedPosterEntranceUISystem")
  if UISystem.LogicLayer >= 3 then
    self:CloseWidget("UMG_WPUI_Entrance_RoleList")
  end
  if UISystem.LogicLayer >= 2 then
    self:CloseWidget("UMG_WPUI_Entrance_AreaInfo")
    self:CloseWidget("UMG_WPUI_Entrance_MultipleTeam")
  end
  if UISystem.LogicLayer >= 1 then
    self:CloseWidget("UMG_WPUI_Entrance_Panel")
  end
  self:CloseWidget("UMG_WPUI_Entrance_Main")
  if self.AnimCameraID then
    _SP.CameraSystem:DeactivateAnimCamera(self.AnimCameraID)
    self.AnimCameraID = nil
  end
  self.SubSystems.WantedPosterEntranceTeamSystem:ResetCharacterFilterAndSort()
  _SP.Logger.Log("SM_Common_WantedPosterEntranceUI: OnSystemFunctionDeActive")
end

function SM_Common_WantedPosterEntranceUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_WantedPosterEntranceUI:OnSystemFunctionConstruct(Params, WaitingList)
  if not self.CreditModule then
    self.CreditModule = self:GetOtherSubModule("WantedPosterCredit")
  end
  if self.CreditModule then
    self.CreditModule:RequestWantedCreditInfo(WaitingList)
  end
  if not self.RedDotUIModule then
    self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  end
  if self.RedDotUIModule and self.RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedCreditRefresh) then
    _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterCredit", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
  end
end

function SM_Common_WantedPosterEntranceUI:StartCameraIn(NpcInstanceID)
  local SM_BW_InteractingObject = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  local PlayLocation = SM_BW_InteractingObject:GetInteractingObjectTransform(NpcInstanceID)
  if nil == PlayLocation then
    self:OnCameraAnimEnd()
    return false
  end
  self.TimerEvent_CameraAnimation:Start(false, 1)
  local RelativeTransform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(80, 0, 120), _SP.BaseType.FRotator:new(0, 180, 0))
  self.AnimCameraID = _SP.CameraSystem:ActivateAnimCameraBySinglePoint(PlayLocation, 90, RelativeTransform, 0.5, 0.5)
end

function SM_Common_WantedPosterEntranceUI:NeedAutoTickSystem()
  return true
end

function SM_Common_WantedPosterEntranceUI:NeedAutoTickSubModule()
  return true
end

return SM_Common_WantedPosterEntranceUI
