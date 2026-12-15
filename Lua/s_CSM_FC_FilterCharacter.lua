local s_CSM_FC_FilterCharacter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FC_FilterCharacter:OnConstruct(waitingList)
end

function s_CSM_FC_FilterCharacter:OnInitialize(waitingList)
  self.EntryType = nil
  self.LuaObject = nil
  self.Function = nil
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterFilterUI,
    AudioID = 0,
    WidgetName = "UMG_FilterCharacter_Popup_V2"
  })
end

function s_CSM_FC_FilterCharacter:OnInitializeNetworkData(waitingList)
end

function s_CSM_FC_FilterCharacter:OnActive()
end

function s_CSM_FC_FilterCharacter:OnClear(waitingList)
end

function s_CSM_FC_FilterCharacter:OnUnInitialize()
end

function s_CSM_FC_FilterCharacter:OnSystemFunctionActive(Params)
  local args = Params.ActiveParams.CharacterFilterUI
  if not args then
    _SP.Logger.LogWarn("s_CSM_FC_FilterCharacter OnSystemFunctionActive : args is nil")
    return
  end
  local EntryType = args.EntryType
  if EntryType then
    self:OnSetEntryType(EntryType)
  end
  local LuaObject = args.LuaObject
  if LuaObject then
    self:OnSetLuaObject(LuaObject)
  end
  local Function = args.Function
  if Function then
    self:OnSetFunction(Function)
  end
  self.ViewModel:OpenWidget("UMG_FilterCharacter_Popup_V2")
end

function s_CSM_FC_FilterCharacter:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_FilterCharacter_Popup_V2")
end

function s_CSM_FC_FilterCharacter:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_FC_FilterCharacter:OnSetEntryType(EntryType)
  self.EntryType = EntryType
end

function s_CSM_FC_FilterCharacter:OnGetEntryType()
  return self.EntryType
end

function s_CSM_FC_FilterCharacter:OnSetLuaObject(LuaObject)
  self.LuaObject = LuaObject
end

function s_CSM_FC_FilterCharacter:OnGetLuaObject()
  return self.LuaObject
end

function s_CSM_FC_FilterCharacter:OnSetFunction(Function)
  self.Function = Function
end

function s_CSM_FC_FilterCharacter:OnGetFunction()
  return self.Function
end

return s_CSM_FC_FilterCharacter
