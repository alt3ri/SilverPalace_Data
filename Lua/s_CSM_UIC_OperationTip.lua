local s_CSM_UIC_OperationTip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_OperationTip:OnConstruct(waitingList)
  self.DelegateIDBase = 1
  self.CurActiveDelegateID = nil
  self.ControllerMap = {}
  self.ActiveDelegateIDStack = {}
end

function s_CSM_UIC_OperationTip:OnInitialize(waitingList)
  self.OperationTip_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Common_Operation")
  self.OnSystemFunctionEnableChangedHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnableChanged)
  self.OnSystemFunctionUnlockStateChangedHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionUnlock(self, self.OnSystemFunctionUnlockStateChanged)
end

function s_CSM_UIC_OperationTip:OnUnInitialize()
  for DelegateID, Controller in pairs(self.ControllerMap) do
    Controller:OnDestruct()
  end
  self.ControllerMap = {}
  if self.OnSystemFunctionEnableChangedHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self.OnSystemFunctionEnableChangedHandle)
    self.OnSystemFunctionEnableChangedHandle = nil
  end
  if self.OnSystemFunctionUnlockStateChangedHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionUnlock(self.OnSystemFunctionUnlockStateChangedHandle)
    self.OnSystemFunctionUnlockStateChangedHandle = nil
  end
end

function s_CSM_UIC_OperationTip:OnActive()
end

function s_CSM_UIC_OperationTip:OnClear(waitingList)
end

function s_CSM_UIC_OperationTip:GetOperationTipController(Tag)
  local DelegateID = self.DelegateIDBase
  self.DelegateIDBase = self.DelegateIDBase + 1
  local Controller = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/Controller/OperationTip/lt_UIC_Controller_OperationTip").New(self, DelegateID, Tag)
  self.ControllerMap[DelegateID] = Controller
  return Controller
end

function s_CSM_UIC_OperationTip:SetOperationTypeByDelegateID(DelegateID, OperationType)
  if not DelegateID or self.CurActiveDelegateID ~= DelegateID then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  self.OperationTip_Lua:SetCurOperationType(OperationType)
end

function s_CSM_UIC_OperationTip:ActiveControllerByDelegateID(DelegateID)
  if self.CurActiveDelegateID == DelegateID or not DelegateID then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  _SP.Logger.Log("s_CSM_UIC_OperationTip:ActiveController Tag is", tostring(Controller.Tag))
  self:RemoveDelegateIDFromStack(DelegateID)
  table.insert(self.ActiveDelegateIDStack, 1, DelegateID)
  self.CurActiveDelegateID = DelegateID
  self:SetOperationTypeByDelegateID(DelegateID, Controller.OperationType)
end

function s_CSM_UIC_OperationTip:DeActivateControllerByDelegateID(DelegateID)
  self:RemoveDelegateIDFromStack(DelegateID)
  if self.CurActiveDelegateID == DelegateID then
    self.CurActiveDelegateID = nil
    self:ActiveControllerByDelegateID(self.ActiveDelegateIDStack[1])
  end
  if 0 == #self.ActiveDelegateIDStack then
    self.OperationTip_Lua:SetCurOperationType(nil)
  end
  local Controller = self.ControllerMap[DelegateID]
  if Controller then
    _SP.Logger.Log("s_CSM_UIC_OperationTip:DeActiveController Tag is", tostring(Controller.Tag))
  end
end

function s_CSM_UIC_OperationTip:RemoveDelegateIDFromStack(DelegateID)
  local RemoveIndex
  for index, TempDelegateID in pairs(self.ActiveDelegateIDStack) do
    if TempDelegateID == DelegateID then
      RemoveIndex = index
      break
    end
  end
  if RemoveIndex then
    table.remove(self.ActiveDelegateIDStack, RemoveIndex)
  end
end

function s_CSM_UIC_OperationTip:ReleaseControllerByDelegateID(DelegateID)
  local Controller = self.ControllerMap[DelegateID]
  if Controller then
    self:DeActivateControllerByDelegateID(DelegateID)
    Controller:OnDestruct()
    self.ControllerMap[DelegateID] = nil
  end
end

function s_CSM_UIC_OperationTip:UpdateOperationEntryList(OperationTypeList)
  if not OperationTypeList then
    return
  end
  if self.OperationTip_Lua then
    self.OperationTip_Lua:UpdateOperationEntryList(OperationTypeList)
  end
end

local CheckEnableSystemFunctionTypeMap = {
  [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint] = {30},
  [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BanSprint] = {30},
  [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.JustWalk] = {30}
}
local CheckUnlockSystemFunctionTypeMap = {
  [_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Sprint] = {30}
}

function s_CSM_UIC_OperationTip:OnSystemFunctionEnableChanged(SystemFunctionType, IsEnable, Params)
  local CheckEnableOperationEntryIDList = CheckEnableSystemFunctionTypeMap[SystemFunctionType]
  if CheckEnableOperationEntryIDList and #CheckEnableOperationEntryIDList > 0 then
    self:UpdateOperationEntryList(CheckEnableOperationEntryIDList)
  end
end

function s_CSM_UIC_OperationTip:OnSystemFunctionUnlockStateChanged(SystemFunctionType, IsUnlock, Params)
  local CheckUnlockOperationEntryIDList = CheckUnlockSystemFunctionTypeMap[SystemFunctionType]
  if CheckUnlockOperationEntryIDList and #CheckUnlockOperationEntryIDList > 0 then
    self:UpdateOperationEntryList(CheckUnlockOperationEntryIDList)
  end
end

return s_CSM_UIC_OperationTip
