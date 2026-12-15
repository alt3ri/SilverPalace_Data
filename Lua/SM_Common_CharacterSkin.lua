local SM_Common_CharacterSkin = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
local SubModuleBaseUIClass = SM_Common_CharacterSkin.Super
SM_Common_CharacterSkin.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterSkin/SMC_Common_CharacterSkin"):New()
SM_Common_CharacterSkin.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterSkin/SL_Common_CharacterSkin"):New()

function SM_Common_CharacterSkin:OnConstruct(MainModuleConfig)
  self._deactive_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._deactive_timer:Bind(self, self.OnDeactiveWaitEnd)
  self._is_deactive_waiting = false
end

function SM_Common_CharacterSkin:OnInitialize(MainModuleConfig)
  self.DataSystem = self:GetSubModuleSystem("Data")
  self.SequenceSystem = self:GetSubModuleSystem("Sequence")
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterSkin,
    WidgetName = "UMG_CharacterSkin_Main"
  })
end

function SM_Common_CharacterSkin:OnUnInitialize()
  if self._deactive_timer ~= nil then
    self._deactive_timer:Reset()
  end
  self._is_deactive_waiting = false
end

function SM_Common_CharacterSkin:NeedAutoTickSystem()
  return true
end

function SM_Common_CharacterSkin:NeedAutoTickSubModule()
  return true
end

function SM_Common_CharacterSkin:OnCoreTick(DeltaTime)
  if self._deactive_timer ~= nil then
    self._deactive_timer:TickEvent(DeltaTime)
  end
end

function SM_Common_CharacterSkin:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  if self.DataSystem == nil or nil == self.SequenceSystem then
    _SP.Logger.LogWarn("SM_Common_CharacterSkin:OnSystemFunctionLoad system is nil")
    return
  end
  if not self.DataSystem:ParseShowParams(Params) then
    return
  end
  self.SequenceSystem:PrepareShow(WaitingList, self.DataSystem:GetShowPawnID(), self.DataSystem:GetShowPawnSkinID())
end

function SM_Common_CharacterSkin:OnSystemFunctionUnLoad(Params, SystemFunctionType)
  _SP.Logger.LogWithGFrameNumber("SM_Common_CharacterSkin:OnSystemFunctionUnLoad")
  if self._deactive_timer ~= nil then
    self._deactive_timer:Reset()
  end
  self._is_deactive_waiting = false
  if nil ~= self.SequenceSystem then
    self.SequenceSystem:ReleaseShow()
  end
  if nil ~= self.DataSystem then
    self.DataSystem:ReleaseShow()
  end
end

function SM_Common_CharacterSkin:OnSystemFunctionDeActive(Params, SystemFunctionType)
  _SP.Logger.LogWithGFrameNumber("SM_Common_CharacterSkin:OnSystemFunctionDeActive")
  local WidgetName = self.HandleProxy ~= nil and nil ~= self.HandleProxy.FunctionHandleParam and self.HandleProxy.FunctionHandleParam.WidgetName or nil
  if nil == self.SequenceSystem or nil == WidgetName then
    _SP.Logger.LogWarn("SM_Common_CharacterSkin:OnSystemFunctionDeActive invalid SequenceSystem or WidgetName")
    if self.HandleProxy ~= nil then
      self.HandleProxy:OnSystemFunctionDeActiveFinish()
    end
    return
  end
  if self.SequenceSystem:BeginExit() then
    self._is_deactive_waiting = true
    if nil ~= self._deactive_timer then
      local FadeInWaitSeconds = _SP.ModuleManager.ModuleManagerConfig.BlackBoardFadeInTime * 1.5
      _SP.Logger.LogWithGFrameNumber("SM_Common_CharacterSkin:OnSystemFunctionDeActive wait black fade in for %s seconds", tostring(FadeInWaitSeconds))
      self._deactive_timer:Start(false, FadeInWaitSeconds)
    else
      _SP.Logger.LogError("SM_Common_CharacterSkin:OnSystemFunctionDeActive deactive timer is nil, skip black fade wait")
      self:OnDeactiveWaitEnd()
    end
  end
  local Controller = nil ~= self.ViewModel and self.ViewModel:GetWidgetLuaObject(WidgetName) or nil
  if nil ~= Controller and Controller.bIsShow then
    self:CloseWidget(WidgetName)
  else
    self.SequenceSystem:NotifyWidgetExitReady()
  end
end

function SM_Common_CharacterSkin:OnDeactiveWaitEnd()
  if not self._is_deactive_waiting then
    return
  end
  _SP.Logger.LogWithGFrameNumber("SM_Common_CharacterSkin:OnDeactiveWaitEnd")
  self._is_deactive_waiting = false
  if self._deactive_timer ~= nil then
    self._deactive_timer:Reset()
  end
  if nil ~= self.SequenceSystem then
    self.SequenceSystem:PrepareExit()
  end
  if nil ~= self.DataSystem then
    self.DataSystem:PrepareExit()
  end
end

function SM_Common_CharacterSkin:OnControllerFadeOutAnimationEnd(WidgetName, ControllerID, SystemFunctionType)
  local bSelfSystemFunction = self.HandleProxy ~= nil and nil ~= self.HandleProxy.FunctionHandleParam and self.HandleProxy.FunctionHandleParam.SystemFunctionType == SystemFunctionType
  if nil ~= self.SequenceSystem and bSelfSystemFunction and self.SequenceSystem:NotifyWidgetExitReady() then
    return
  end
  SubModuleBaseUIClass.OnControllerFadeOutAnimationEnd(self, WidgetName, ControllerID, SystemFunctionType)
end

function SM_Common_CharacterSkin:OnSystemFunctionActive(Params, SystemFunctionType)
  if self.DataSystem == nil or not self.DataSystem:IsShowParamsValid() then
    _SP.Logger.LogWarn("SM_Common_CharacterSkin:OnSystemFunctionActive invalid show params")
    self.HandleProxy:OnSystemFunctionActiveFinish()
    self:TryExitSystem()
    return
  end
  self.ViewModel:OpenWidget("UMG_CharacterSkin_Main")
end

function SM_Common_CharacterSkin:TryExitSystem()
  return self.HandleProxy:TryExitSystem()
end

function SM_Common_CharacterSkin:OpenCharacterViewPortrait(CharacterID, SkinIDList, SkinID)
  local luaWidget = self.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_ViewPortrait_New")
  luaWidget:PreparePortraitData(CharacterID, SkinIDList, SkinID)
  self.ViewModel:OpenWidget("UMG_CharacterIdentity_ViewPortrait_New")
end

return SM_Common_CharacterSkin
