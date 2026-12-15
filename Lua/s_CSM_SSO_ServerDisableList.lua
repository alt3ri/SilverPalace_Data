local s_CSM_SSO_ServerDisableList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SystemDisableSource = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource

function s_CSM_SSO_ServerDisableList:OnConstruct()
  self._AppliedSystemIDSet = {}
  self._ServerDisableReason = SystemDisableSource.ServerDisable
  self._ServerDisableListWaitingHandle = nil
end

function s_CSM_SSO_ServerDisableList:OnInitialize()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_SSO_ServerDisableList:OnInitializeNetworkData(WaitingList)
  if not self.NetDisableFunctionListEventID then
    self.NetDisableFunctionListEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DISABLE_FUNCTION_LIST.cmd, self, self.OnRecvDisableFunctionList)
  end
  if not self.NetDisableFunctionListUpdateEventID then
    self.NetDisableFunctionListUpdateEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DISABLE_FUNCTION_LIST_UPDATE_NTF.cmd, self, self.OnRecvDisableFunctionListUpdate)
  end
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if WaitingList and not self._ServerDisableListWaitingHandle then
    self._ServerDisableListWaitingHandle = WaitingList:RegisterWaitingList("RequestServerDisableFunctionList")
  elseif not WaitingList then
    _SP.Logger.LogWarn("s_CSM_SSO_ServerDisableList:OnInitializeNetworkData WaitingList is invalid")
  end
  self:RequestServerDisableFunctionList()
end

function s_CSM_SSO_ServerDisableList:OnEstablish()
  self:RequestServerDisableFunctionList()
end

function s_CSM_SSO_ServerDisableList:RequestServerDisableFunctionList()
  if not _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWithGFrameNumber("[s_CSM_SSO_ServerDisableList][RequestServerDisableFunctionList] Skip request in offline mode")
    return
  end
  local RequestParams = {}
  _SP.Logger.LogWithGFrameNumber("[s_CSM_SSO_ServerDisableList][RequestServerDisableFunctionList] Send CS_DISABLE_FUNCTION_LIST")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DISABLE_FUNCTION_LIST, RequestParams, false)
end

function s_CSM_SSO_ServerDisableList:OnRecvDisableFunctionList(msg)
  if self._ServerDisableListWaitingHandle then
    self._ServerDisableListWaitingHandle:OnWaitingOver()
    self._ServerDisableListWaitingHandle = nil
  end
  if type(msg) ~= "table" then
    _SP.Logger.LogError("[s_CSM_SSO_ServerDisableList][OnRecvDisableFunctionList] invalid message type=%s", type(msg))
    return
  end
  if type(msg.result) ~= "number" then
    _SP.Logger.LogError("[s_CSM_SSO_ServerDisableList][OnRecvDisableFunctionList] invalid result type=%s", type(msg.result))
    return
  end
  if 0 ~= msg.result then
    _SP.Logger.LogError("[s_CSM_SSO_ServerDisableList][OnRecvDisableFunctionList] request failed, result=%s", tostring(msg.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(msg.result)
    end
    return
  end
  if "table" ~= type(msg.system_id_list) then
    _SP.Logger.LogError("[s_CSM_SSO_ServerDisableList][OnRecvDisableFunctionList] invalid system_id_list type=%s", type(msg.system_id_list))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[s_CSM_SSO_ServerDisableList][OnRecvDisableFunctionList] Recv SC_DISABLE_FUNCTION_LIST: result=%s, system_id_list=%s", tostring(msg.result), _SP.TableToString(msg.system_id_list, 1))
  self:ApplyServerDisableList(msg.system_id_list)
end

function s_CSM_SSO_ServerDisableList:OnRecvDisableFunctionListUpdate(msg)
  if type(msg) ~= "table" then
    _SP.Logger.LogError("[s_CSM_SSO_ServerDisableList][OnRecvDisableFunctionListUpdate] invalid message type=%s", type(msg))
    return
  end
  if "table" ~= type(msg.system_id_list) then
    _SP.Logger.LogError("[s_CSM_SSO_ServerDisableList][OnRecvDisableFunctionListUpdate] invalid system_id_list type=%s", type(msg.system_id_list))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[s_CSM_SSO_ServerDisableList][OnRecvDisableFunctionListUpdate] Recv SC_DISABLE_FUNCTION_LIST_UPDATE_NTF: system_id_list=%s", _SP.TableToString(msg.system_id_list, 1))
  self:ApplyServerDisableList(msg.system_id_list)
end

function s_CSM_SSO_ServerDisableList:_IsSystemIDValid(SystemID, SystemFunctionController)
  return type(SystemID) == "number" and 0 == SystemID % 1 and SystemFunctionController:IsSystemFunctionTypeValid(SystemID)
end

function s_CSM_SSO_ServerDisableList:ApplyServerDisableList(SystemIDList)
  if type(SystemIDList) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_SSO_ServerDisableList:ApplyServerDisableList: system ID list is invalid")
    return false
  end
  local SystemFunctionController = _SP.SystemFunctionController
  if nil == SystemFunctionController or type(SystemFunctionController.IsSystemFunctionTypeValid) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_SSO_ServerDisableList:ApplyServerDisableList: SystemFunctionController is unavailable")
    return false
  end
  local NewSystemIDSet = {}
  for _, SystemID in pairs(SystemIDList) do
    if self:_IsSystemIDValid(SystemID, SystemFunctionController) then
      NewSystemIDSet[SystemID] = true
    else
      _SP.Logger.LogWarn("s_CSM_SSO_ServerDisableList:ApplyServerDisableList: ignore invalid system ID = %s", tostring(SystemID))
    end
  end
  local ChangedSystemIDSet = {}
  for SystemID in pairs(self._AppliedSystemIDSet) do
    if not NewSystemIDSet[SystemID] then
      SystemFunctionController:StopSystemFunctionDisable(SystemID, self._ServerDisableReason)
      ChangedSystemIDSet[SystemID] = true
    end
  end
  for SystemID in pairs(NewSystemIDSet) do
    if not self._AppliedSystemIDSet[SystemID] then
      SystemFunctionController:SetSystemFunctionDisable(SystemID, self._ServerDisableReason)
      ChangedSystemIDSet[SystemID] = true
    end
  end
  self._AppliedSystemIDSet = NewSystemIDSet
  for SystemID in pairs(ChangedSystemIDSet) do
    SystemFunctionController:CheckAndApplyEnableStateChanged(SystemID)
  end
  return true
end

function s_CSM_SSO_ServerDisableList:SetServerDisableSystems(SystemIDList, bDisable)
  if type(SystemIDList) ~= "table" or 0 == #SystemIDList then
    _SP.Logger.LogWarn("s_CSM_SSO_ServerDisableList:SetServerDisableSystems: system ID list is invalid")
    return false
  end
  local SystemFunctionController = _SP.SystemFunctionController
  if nil == SystemFunctionController or type(SystemFunctionController.IsSystemFunctionTypeValid) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_SSO_ServerDisableList:SetServerDisableSystems: SystemFunctionController is unavailable")
    return false
  end
  if type(bDisable) ~= "boolean" then
    _SP.Logger.LogWarn("s_CSM_SSO_ServerDisableList:SetServerDisableSystems: bDisable is invalid")
    return false
  end
  local RequestedSystemIDSet = {}
  for _, SystemID in ipairs(SystemIDList) do
    if not self:_IsSystemIDValid(SystemID, SystemFunctionController) then
      _SP.Logger.LogWarn("s_CSM_SSO_ServerDisableList:SetServerDisableSystems: invalid system ID = %s", tostring(SystemID))
      return false
    end
    RequestedSystemIDSet[SystemID] = true
  end
  local TargetSystemIDSet = {}
  for CurrentSystemID in pairs(self._AppliedSystemIDSet) do
    TargetSystemIDSet[CurrentSystemID] = true
  end
  for SystemID in pairs(RequestedSystemIDSet) do
    TargetSystemIDSet[SystemID] = bDisable or nil
  end
  local TargetSystemIDList = {}
  for SystemID in pairs(TargetSystemIDSet) do
    TargetSystemIDList[#TargetSystemIDList + 1] = SystemID
  end
  return self:ApplyServerDisableList(TargetSystemIDList)
end

function s_CSM_SSO_ServerDisableList:SetServerDisableSystem(SystemID, bDisable)
  return self:SetServerDisableSystems({SystemID}, bDisable)
end

function s_CSM_SSO_ServerDisableList:OnUnInitialize()
  if self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
  if self.NetDisableFunctionListEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisableFunctionListEventID)
    self.NetDisableFunctionListEventID = nil
  end
  if self.NetDisableFunctionListUpdateEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisableFunctionListUpdateEventID)
    self.NetDisableFunctionListUpdateEventID = nil
  end
  if self._ServerDisableListWaitingHandle then
    self._ServerDisableListWaitingHandle:OnWaitingOver()
    self._ServerDisableListWaitingHandle = nil
  end
  self:ApplyServerDisableList({})
end

return s_CSM_SSO_ServerDisableList
