local s_CSM_OIP_ObtainItemData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OIP_ObtainItemData:OnConstruct(waitingList)
  self.OnObtainItemsUIOpenDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnObtainItemsUIClosedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_OIP_ObtainItemData:OnInitialize(waitingList)
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    self.SystemFunctionControllerHandle = Controller:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ObtainItems)
    self.SystemFunctionControllerHandle:RegisterOnSystemFunctionActive(self, self.OnSystemObtainItemsActive)
    self.SystemFunctionControllerHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function s_CSM_OIP_ObtainItemData:OnUnInitialize()
  if self.SystemFunctionControllerHandle then
    self.SystemFunctionControllerHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionControllerHandle:UnRegisterOnSystemFunctionDeActive()
  end
  if self.OnObtainItemsUIOpenDelegate then
    self.OnObtainItemsUIOpenDelegate:RemoveAll()
    self.OnObtainItemsUIOpenDelegate = nil
  end
  if self.OnObtainItemsUIClosedDelegate then
    self.OnObtainItemsUIClosedDelegate:RemoveAll()
    self.OnObtainItemsUIClosedDelegate = nil
  end
end

function s_CSM_OIP_ObtainItemData:OnInitializeNetworkData(waitingList)
end

function s_CSM_OIP_ObtainItemData:OnSystemObtainItemsActive(Params)
  if not self.SwitcherHandle then
    self.SwitcherHandle = Params.SwitcherHandle
  end
  self:OnOpenObtainItemsUI(Params.ActiveParams.ObtainItemsUI)
end

function s_CSM_OIP_ObtainItemData:OnSystemFunctionDeActive(Params)
  local ViewModel = self.ParentSubModule:GetViewModel()
  ViewModel:CloseWidget("UMG_Common_ObtainItemsUI")
  if self.OnObtainItemsUIClosedDelegate then
    self.OnObtainItemsUIClosedDelegate:Broadcast()
  end
  self.SwitcherHandle = nil
  self.ParentSubModule:NotifyConsumeFinished()
end

function s_CSM_OIP_ObtainItemData:OnOpenObtainItemsUI(ItemListData)
  local ViewModel = self.ParentSubModule:GetViewModel()
  local Popup_ObtainItemsUI_Lua = ViewModel:GetWidgetLuaObject("UMG_Common_ObtainItemsUI")
  Popup_ObtainItemsUI_Lua:InitUniFallView(ItemListData)
  ViewModel:OpenWidget("UMG_Common_ObtainItemsUI")
  if self.OnObtainItemsUIOpenDelegate then
    self.OnObtainItemsUIOpenDelegate:Broadcast(ItemListData)
  end
end

function s_CSM_OIP_ObtainItemData:CloseObtainItemsUI()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
  end
end

function s_CSM_OIP_ObtainItemData:GetbPlayAnimation()
  if self.SwitcherHandle then
    return self.SwitcherHandle.Context.SwitchToReason ~= _SP.SystemFunctionController.Config.SwitchReason.GroupManagement
  end
end

function s_CSM_OIP_ObtainItemData:OnActive()
end

function s_CSM_OIP_ObtainItemData:OnClear(waitingList)
end

function s_CSM_OIP_ObtainItemData:RegisterOnObtainItemsUIOpenDelegate(LuaObject, Callback, ...)
  return self.OnObtainItemsUIOpenDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_OIP_ObtainItemData:UnRegisterOnObtainItemsUIOpenDelegate(BindID)
  self.OnObtainItemsUIOpenDelegate:UnRegister(BindID)
end

function s_CSM_OIP_ObtainItemData:RegisterOnObtainItemsUIClosedDelegate(LuaObject, Callback, ...)
  return self.OnObtainItemsUIClosedDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_OIP_ObtainItemData:UnRegisterOnObtainItemsUIClosedDelegate(BindID)
  self.OnObtainItemsUIClosedDelegate:UnRegister(BindID)
end

return s_CSM_OIP_ObtainItemData
