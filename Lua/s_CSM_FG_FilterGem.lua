local s_CSM_FG_FilterGem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FG_FilterGem:OnConstruct(waitingList)
end

function s_CSM_FG_FilterGem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.GemFilterUI,
    AudioID = 0,
    WidgetName = "UMG_FilterGem_Popup_V2"
  })
  self.args = {}
end

function s_CSM_FG_FilterGem:OnInitializeNetworkData(waitingList)
end

function s_CSM_FG_FilterGem:OnActive()
end

function s_CSM_FG_FilterGem:OnClear(waitingList)
end

function s_CSM_FG_FilterGem:OnUnInitialize()
  self.args = {}
end

function s_CSM_FG_FilterGem:OnSystemFunctionActive(Params)
  self.args = Params.ActiveParams.GemFilterUI
  if not self.args then
    _SP.Logger.LogWarn("s_CSM_FG_FilterGem OnSystemFunctionActive : args is nil")
    return
  end
  self.ViewModel:OpenWidget("UMG_FilterGem_Popup_V2")
end

function s_CSM_FG_FilterGem:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_FilterGem_Popup_V2")
end

function s_CSM_FG_FilterGem:GetArgs()
  return self.args
end

function s_CSM_FG_FilterGem:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

return s_CSM_FG_FilterGem
