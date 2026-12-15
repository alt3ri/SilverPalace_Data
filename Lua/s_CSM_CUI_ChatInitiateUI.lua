local s_CSM_CUI_ChatInitiateUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WIDGET_NAME = "UMG_Chat_InitiateMain"

function s_CSM_CUI_ChatInitiateUI:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ChatInitiateUI,
    WidgetName = WIDGET_NAME
  })
end

function s_CSM_CUI_ChatInitiateUI:OnInitialize(waitingList)
end

function s_CSM_CUI_ChatInitiateUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_CUI_ChatInitiateUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self.ParentSubModule:OpenWidget(WIDGET_NAME)
end

function s_CSM_CUI_ChatInitiateUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.ParentSubModule:CloseWidget(WIDGET_NAME)
end

function s_CSM_CUI_ChatInitiateUI:OnActive()
end

function s_CSM_CUI_ChatInitiateUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_CUI_ChatInitiateUI:OnClear(waitingList)
end

function s_CSM_CUI_ChatInitiateUI:OnUnInitialize()
  self.HandleProxy = nil
end

return s_CSM_CUI_ChatInitiateUI
