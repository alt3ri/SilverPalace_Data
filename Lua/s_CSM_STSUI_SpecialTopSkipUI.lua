local s_CSM_STSUI_SpecialTopSkipUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_STSUI_SpecialTopSkipUI:OnConstruct()
  self.OnSkipEventDelegate = _SP.DeclarationUtil.LuaDelegate()
  self._LogTag = "[SpecialTopSkipUI]"
  self.bSkipBtnVisible = true
  self.bLoggedViewModelFallback = false
  self.bSkipCallbackOverridden = false
end

function s_CSM_STSUI_SpecialTopSkipUI:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SpecialTopSkipUI,
    AudioID = 0,
    WidgetName = "UMG_SpecialTop_SkipUI"
  })
  if self.ViewModel == nil then
    _SP.Logger.LogWarn("%s OnInitialize: self.ViewModel is nil, will fallback to ParentSubModule:GetViewModel(). %s", self._LogTag, self:_GetSubModuleStateString())
  end
end

function s_CSM_STSUI_SpecialTopSkipUI:OnUnInitialize()
  self.OnSkipEventDelegate:UnBind()
  self:_ResetSkipState()
end

function s_CSM_STSUI_SpecialTopSkipUI:OnSystemFunctionActive(Param)
  if Param and Param.ActiveParams then
    local SkipParam = Param.ActiveParams.SpecialTopSkipUI
    if SkipParam and type(SkipParam.LuaObject) == "table" and type(SkipParam.CallBack) == "function" and not self.bSkipCallbackOverridden then
      self.OnSkipEventDelegate:Bind(SkipParam.LuaObject, SkipParam.CallBack)
    end
  end
  self.bSkipCallbackOverridden = false
  self.ParentSubModule:OpenWidget("UMG_SpecialTop_SkipUI")
  self:_ApplySkipBtnVisibility("OnActive")
end

function s_CSM_STSUI_SpecialTopSkipUI:OnSystemFunctionDeActive(Param)
  self.ParentSubModule:CloseWidget("UMG_SpecialTop_SkipUI")
  self.OnSkipEventDelegate:UnBind()
  self:_ResetSkipState()
end

function s_CSM_STSUI_SpecialTopSkipUI:OnSkipClicked()
  local ExecutingCallbackInfo = self.OnSkipEventDelegate.callbackinfo
  if nil == ExecutingCallbackInfo then
    _SP.Logger.LogWarn("%s OnSkipClicked: no callback bound, click ignored", self._LogTag)
    return
  end
  self.OnSkipEventDelegate:ExecuteIfBind()
  if self.OnSkipEventDelegate.callbackinfo == ExecutingCallbackInfo then
    self.OnSkipEventDelegate:UnBind()
  end
end

function s_CSM_STSUI_SpecialTopSkipUI:OverrideSkipCallback(LuaObject, CallBack)
  if type(LuaObject) == "table" and type(CallBack) == "function" then
    self.OnSkipEventDelegate:UnBind()
    self.OnSkipEventDelegate:Bind(LuaObject, CallBack)
    self.bSkipCallbackOverridden = true
  end
end

function s_CSM_STSUI_SpecialTopSkipUI:_ResetSkipState()
  self.bSkipBtnVisible = true
  self.bSkipCallbackOverridden = false
  self.bLoggedViewModelFallback = false
end

function s_CSM_STSUI_SpecialTopSkipUI:_GetSubModuleStateString()
  local SubModule = self.ParentSubModule
  if nil == SubModule then
    return "ParentSubModule=nil"
  end
  return string.format("SubModulePath:%s bInitializeOver:%s bCreatedViewModel:%s ViewModelID:%s", tostring(SubModule.SubModulePath), tostring(SubModule.bInitializeOver), tostring(SubModule.bCreatedViewModel), tostring(SubModule.ViewModelID))
end

function s_CSM_STSUI_SpecialTopSkipUI:_GetViewModel(Source)
  if self.ViewModel ~= nil then
    return self.ViewModel
  end
  local ViewModel = self.ParentSubModule and self.ParentSubModule:GetViewModel()
  if nil ~= ViewModel then
    self.ViewModel = ViewModel
    if not self.bLoggedViewModelFallback then
      self.bLoggedViewModelFallback = true
      _SP.Logger.LogWarn([[
%s %s: self.ViewModel is nil, fallback to ParentSubModule:GetViewModel(). %s
%s]], self._LogTag, Source, self:_GetSubModuleStateString(), debug.traceback("", 2))
    end
    return ViewModel
  end
  _SP.Logger.LogError([[
%s %s: ViewModel is nil, fallback also failed. %s
%s]], self._LogTag, Source, self:_GetSubModuleStateString(), debug.traceback("", 2))
  return nil
end

function s_CSM_STSUI_SpecialTopSkipUI:_ApplySkipBtnVisibility(Source)
  local ViewModel = self:_GetViewModel(Source)
  if nil == ViewModel then
    return
  end
  local Controller = ViewModel:GetWidgetLuaObject("UMG_SpecialTop_SkipUI")
  if nil == Controller then
    _SP.Logger.LogWarn("%s %s: controller is nil, keep intent bVisible=%s", self._LogTag, Source, tostring(self.bSkipBtnVisible))
    return
  end
  if self.bSkipBtnVisible then
    Controller:ShowSkipBtn()
  else
    Controller:HideSkipBtn()
  end
end

function s_CSM_STSUI_SpecialTopSkipUI:ShowSkipWidget()
  self.bSkipBtnVisible = true
  self:_ApplySkipBtnVisibility("ShowSkipWidget")
end

function s_CSM_STSUI_SpecialTopSkipUI:HideSkipWidget()
  self.bSkipBtnVisible = false
  self:_ApplySkipBtnVisibility("HideSkipWidget")
end

return s_CSM_STSUI_SpecialTopSkipUI
