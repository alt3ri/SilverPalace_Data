local s_CSM_FCM_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FCM_Data:OnConstruct(waitingList)
end

function s_CSM_FCM_Data:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.MotiveFilterUI,
    AudioID = 0,
    WidgetName = "UMG_FiterCharacterMotive_Popup"
  })
  self.InstID = nil
  self.LuaObject = nil
  self.IsBag = false
  self.Function = nil
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
end

function s_CSM_FCM_Data:OnInitializeNetworkData(waitingList)
end

function s_CSM_FCM_Data:OnActive()
end

function s_CSM_FCM_Data:OnClear(waitingList)
end

function s_CSM_FCM_Data:OnUnInitialize()
end

function s_CSM_FCM_Data:OnSystemFunctionActive(Params)
  local args = Params.ActiveParams.MotiveFilterUI
  local Inst = args.CurInstID
  if Inst then
    self:OnSetCurInstID(Inst)
  end
  local LuaObject = args.LuaObject
  if LuaObject then
    self:OnSetLuaObject(LuaObject)
  end
  local IsBag = args.IsBag
  if IsBag then
    self:OnSetIsBag(IsBag)
  end
  local Function = args.Function
  if Function then
    self:OnSetFunction(Function)
  end
  self.ViewModel:OpenWidget("UMG_FiterCharacterMotive_Popup")
end

function s_CSM_FCM_Data:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_FiterCharacterMotive_Popup")
end

function s_CSM_FCM_Data:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_FCM_Data:OnSetCurInstID(InstID)
  self.InstID = InstID
end

function s_CSM_FCM_Data:OnGetCurInstID()
  return self.InstID
end

function s_CSM_FCM_Data:OnSetLuaObject(LuaObject)
  self.LuaObject = LuaObject
end

function s_CSM_FCM_Data:OnGetLuaObject()
  return self.LuaObject
end

function s_CSM_FCM_Data:OnSetIsBag(IsBag)
  self.IsBag = IsBag
end

function s_CSM_FCM_Data:OnGetIsBag()
  return self.IsBag
end

function s_CSM_FCM_Data:OnSetFunction(Function)
  self.Function = Function
end

function s_CSM_FCM_Data:OnGetFunction()
  return self.Function
end

return s_CSM_FCM_Data
