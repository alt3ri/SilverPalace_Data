local s_CSM_SUI_SkipUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SUI_SkipUI:OnConstruct()
  self.OnSkipEventDelegate = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_SUI_SkipUI:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SkipUI,
    AudioID = 0,
    WidgetName = "UMG_Scenario_Skip"
  })
end

function s_CSM_SUI_SkipUI:OnUnInitialize()
end

function s_CSM_SUI_SkipUI:OnSystemFunctionActive(Param)
  if Param then
    local SkipParam = Param.ActiveParams.Skip
    if SkipParam and SkipParam.LuaObject and SkipParam.CallBack then
      self.OnSkipEventDelegate:Bind(SkipParam.LuaObject, SkipParam.CallBack)
    end
  end
  self.ParentSubModule:OpenWidget("UMG_Scenario_Skip")
end

function s_CSM_SUI_SkipUI:OnSystemFunctionDeActive(Param)
  self.ParentSubModule:CloseWidget("UMG_Scenario_Skip")
end

function s_CSM_SUI_SkipUI:UserSkip()
  self.OnSkipEventDelegate:ExecuteIfBind()
end

return s_CSM_SUI_SkipUI
