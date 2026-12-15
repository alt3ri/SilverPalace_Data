local s_CSM_UIC_ActivityButton = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_ActivityButton:OnConstruct()
end

function s_CSM_UIC_ActivityButton:OnInitialize()
  self.ProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityButtonList,
    WidgetName = "UMG_ActivityButtonList"
  })
  self.ProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityButtonList_Left,
    WidgetName = "UMG_ActivityButtonList_Left"
  })
end

function s_CSM_UIC_ActivityButton:OnUnInitialize()
end

function s_CSM_UIC_ActivityButton:OnMainLevelSwitchStateChange()
end

function s_CSM_UIC_ActivityButton:OnEnterWorldState(fromState, toState)
end

function s_CSM_UIC_ActivityButton:OnLeaveWorldState(fromState, toState)
end

function s_CSM_UIC_ActivityButton:AddButtonInfoList(btnInfolist)
end

function s_CSM_UIC_ActivityButton:OnClickedButton(idx)
end

return s_CSM_UIC_ActivityButton
