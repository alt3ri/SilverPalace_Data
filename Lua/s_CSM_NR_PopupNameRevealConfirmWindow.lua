local s_CSM_NR_PopupNameRevealConfirmWindow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_NR_PopupNameRevealConfirmWindow:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_NameReveal,
    AudioID = 0
  })
end

function s_CSM_NR_PopupNameRevealConfirmWindow:OnInitialize(waitingList)
end

function s_CSM_NR_PopupNameRevealConfirmWindow:OnInitializeNetworkData(waitingList)
end

function s_CSM_NR_PopupNameRevealConfirmWindow:OnActive()
end

function s_CSM_NR_PopupNameRevealConfirmWindow:OnClear(waitingList)
end

function s_CSM_NR_PopupNameRevealConfirmWindow:OnUnInitialize()
  self.HandleProxy = nil
end

function s_CSM_NR_PopupNameRevealConfirmWindow:OnSystemFunctionActive(Params, SystemFunctionType)
  local WidgetName = "UMG_NameReveal_Tips_Popup"
  local PopupWindow = self.ViewModel:GetWidgetLuaObject(WidgetName)
  self.PopupWindow = PopupWindow
  self.PopupWindow:SetWindowParams(Params.ActiveParams.CharacterNameReveal)
  self.ParentSubModule:OpenWidget(WidgetName)
end

function s_CSM_NR_PopupNameRevealConfirmWindow:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_NR_PopupNameRevealConfirmWindow:OnSystemFunctionDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_NameReveal_Tips_Popup")
end

return s_CSM_NR_PopupNameRevealConfirmWindow
