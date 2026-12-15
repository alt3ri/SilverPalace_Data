local s_CSM_RD_RedDotNetData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_CSM_RD_RedDotNetData:OnConstruct()
  self.WaitInitRedDotInfoHandle = nil
  self.RedDotUpdateNotifyEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_NTF_REDPOINT_UPDATE_NOTIFY.cmd, self, self._OnRedDotUpdateNotify)
  self.RedDotMarkReadEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_REDPOINT_MARKREAD.cmd, self, self._OnMarkRedDotPointRead)
  self.RedDotPointListEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_REDPOINT_LIST.cmd, self, self._OnGetRedDotPointList)
  self.IsDisConnected = false
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
  self.RegisteredRedDotIgnoreCallbackMap = {}
  self.ServerEnumToClientEnumMap = {}
  self.ClientEnumToServerEnumMap = {}
  self.SystemFunctionUnlockDisableReason = "SystemFunctionLock"
  self.SystemFunctionEnableDisableReason = "SystemFunctionDisable"
  self.RedDotDisableReasonBySystemFunctionType = {}
  self.SystemFunctionTypeToUnlockFeatureRedDotDynamicId = {}
end

function s_CSM_RD_RedDotNetData:OnInitialize()
end

function s_CSM_RD_RedDotNetData:OnUnInitialize()
  if self.RedDotUpdateNotifyEventID then
    _SP.NetWork:UnRegisterNetHandler(self.RedDotUpdateNotifyEventID)
    self.RedDotUpdateNotifyEventID = nil
  end
  if self.RedDotMarkReadEventID then
    _SP.NetWork:UnRegisterNetHandler(self.RedDotMarkReadEventID)
    self.RedDotMarkReadEventID = nil
  end
  if self.RedDotPointListEventID then
    _SP.NetWork:UnRegisterNetHandler(self.RedDotPointListEventID)
    self.RedDotPointListEventID = nil
  end
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self:_CompleteInitWaiting()
  if self.SystemFunctionUnlockRegisterID then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionUnlock(self.SystemFunctionUnlockRegisterID)
    self.SystemFunctionUnlockRegisterID = nil
  end
  if self.SystemFunctionEnableRegisterID then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self.SystemFunctionEnableRegisterID)
    self.SystemFunctionEnableRegisterID = nil
  end
end

function s_CSM_RD_RedDotNetData:_CompleteInitWaiting()
  if self.WaitInitRedDotInfoHandle ~= nil then
    self.WaitInitRedDotInfoHandle:OnWaitingOver()
    self.WaitInitRedDotInfoHandle = nil
  end
end

function s_CSM_RD_RedDotNetData:_OnSystemFunctionUnlock(SystemFunctionType, Unlock)
  self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType] = self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType] or {}
  self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType][self.SystemFunctionUnlockDisableReason] = not Unlock or nil
  local RedDotClientConfigTypeList = _SP.UIManager.UIRedDotManager:GetNodeEnumsControlledBySystemFunctionType(SystemFunctionType)
  for _, RedDotClientConfigType in pairs(RedDotClientConfigTypeList) do
    if Unlock then
      if not next(self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType]) then
        _SP.UIManager.UIRedDotManager:RestoreDisabledRedDot(RedDotClientConfigType)
      end
    else
      _SP.UIManager.UIRedDotManager:DisableRedDot(RedDotClientConfigType)
    end
  end
end

function s_CSM_RD_RedDotNetData:_CheckSystemFunctionUnlockAndEnableState()
  for SystemFunctionType, RedDotClientConfigTypeList in pairs(_SP.UIManager.UIRedDotManager:GetAllNodeEnumsInSystemFunctionType()) do
    for _, RedDotClientConfigType in pairs(RedDotClientConfigTypeList) do
      local SystemFunctionLock = not _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType)
      local SystemFunctionDisable = not _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType)
      if SystemFunctionLock or SystemFunctionDisable then
        self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType] = self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType] or {}
        self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType][self.SystemFunctionUnlockDisableReason] = SystemFunctionLock or nil
        self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType][self.SystemFunctionEnableDisableReason] = SystemFunctionDisable or nil
        _SP.UIManager.UIRedDotManager:DisableRedDot(RedDotClientConfigType)
      end
    end
  end
end

function s_CSM_RD_RedDotNetData:_OnSystemFunctionEnable(SystemFunctionType, bEnabled)
  self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType] = self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType] or {}
  self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType][self.SystemFunctionEnableDisableReason] = not bEnabled or nil
  local RedDotClientConfigTypeList = _SP.UIManager.UIRedDotManager:GetNodeEnumsControlledBySystemFunctionType(SystemFunctionType)
  for _, RedDotClientConfigType in pairs(RedDotClientConfigTypeList) do
    if bEnabled then
      if not next(self.RedDotDisableReasonBySystemFunctionType[SystemFunctionType]) then
        _SP.UIManager.UIRedDotManager:RestoreDisabledRedDot(RedDotClientConfigType)
      end
    else
      _SP.UIManager.UIRedDotManager:DisableRedDot(RedDotClientConfigType)
    end
  end
end

function s_CSM_RD_RedDotNetData:OnInitializeNetworkData(WaitingList)
  if not self.SystemFunctionUnlockRegisterID then
    self.SystemFunctionUnlockRegisterID = _SP.SystemFunctionController:RegisterOnSystemFunctionUnlock(self, self._OnSystemFunctionUnlock)
  end
  if not self.SystemFunctionEnableRegisterID then
    self.SystemFunctionEnableRegisterID = _SP.SystemFunctionController:RegisterOnSystemFunctionEnable(self, self._OnSystemFunctionEnable)
  end
  _SP.UIManager.UIRedDotManager:InitRedDotFromTableConfig()
  self:_CheckSystemFunctionUnlockAndEnableState()
  if _SP.NetWork:IsNetMode() then
    self.WaitInitRedDotInfoHandle = WaitingList:RegisterWaitingList("WaitInitRedPointListMsg")
    self:_InitServerEnumTableConfig()
    self:_RequestRedPointList()
  end
end

function s_CSM_RD_RedDotNetData:_InitServerEnumTableConfig()
  for _, ConfigInfo in pairs(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_RedDotServerEnumMap)) do
    self.ServerEnumToClientEnumMap[ConfigInfo.ServerEnum] = ConfigInfo.ClientEnum
    self.ClientEnumToServerEnumMap[ConfigInfo.ClientEnum] = ConfigInfo.ServerEnum
  end
end

function s_CSM_RD_RedDotNetData:_RequestRedPointList()
  _SP.Logger.Log("s_CSM_RD_RedDotNetData: _RequestRedPointList")
  local reqBody = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_REDPOINT_LIST, reqBody, false)
end

function s_CSM_RD_RedDotNetData:RegisterRedDotNetUpdateIgnoreCallback(RedDotConfigId, LuaObject, Callback)
  if not LuaObject then
    return
  end
  if not Callback then
    return
  end
  self.RegisteredRedDotIgnoreCallbackMap[RedDotConfigId] = {LuaObject = LuaObject, Callback = Callback}
end

function s_CSM_RD_RedDotNetData:UnregisterRedDotNetUpdateIgnoreCallback(RedDotConfigId)
  self.RegisteredRedDotIgnoreCallbackMap[RedDotConfigId] = nil
end

function s_CSM_RD_RedDotNetData:RequestRedPointMarkRead(RedDotConfigIdList, RedDotDynamicDataList)
  local ServerRedDotEnumList = {}
  for _, RedDotConfigId in pairs(RedDotConfigIdList) do
    local RedDotServerEnum = self.ClientEnumToServerEnumMap[RedDotConfigId]
    if RedDotServerEnum then
      ServerRedDotEnumList[#ServerRedDotEnumList + 1] = RedDotServerEnum
    else
      _SP.Logger.LogWarn("s_CSM_RD_RedDotNetData:RequestRedPointMarkRead can not find RedDotServerEnum by RedDotConfigId: " .. tostring(RedDotConfigId))
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RedDotNetData: RequestRedPointMarkRead")
  local ServerRedDotEnumDataList = {}
  for Index = 1, #RedDotDynamicDataList do
    local DynamicRedPointData = RedDotDynamicDataList[Index]
    local RedDotServerEnum = self.ClientEnumToServerEnumMap[DynamicRedPointData.red_point_id]
    if RedDotServerEnum then
      ServerRedDotEnumDataList[#ServerRedDotEnumDataList + 1] = {
        red_point_id = RedDotServerEnum,
        bussiness_ids = DynamicRedPointData.bussiness_ids
      }
    else
      _SP.Logger.LogWarn("s_CSM_RD_RedDotNetData:RequestRedPointMarkRead can not find RedDotServerEnum by RedDotConfigId: " .. tostring(DynamicRedPointData.red_point_id))
    end
  end
  local reqBody = {mark_static_read_list = ServerRedDotEnumList, mark_dynamic_read_list = ServerRedDotEnumDataList}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_REDPOINT_MARKREAD, reqBody, false)
end

function s_CSM_RD_RedDotNetData:_OnRedDotUpdateNotify(msg)
  if msg.notify_type == ProtoCommMacroEnum.EnmRedPointChangeNotifyType.ENM_RP_CNT_ADD then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RedDotNetData: _OnRedDotUpdateNotify ENM_RP_CNT_ADD")
    self:_UpdateRedDotDataByServer(msg.updated_static_red_point_list, msg.updated_dynamic_red_point_list, true)
  elseif msg.notify_type == ProtoCommMacroEnum.EnmRedPointChangeNotifyType.ENM_RP_CNT_REMOVE then
    _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RedDotNetData: _OnRedDotUpdateNotify ENM_RP_CNT_REMOVE")
    self:_UpdateRedDotDataByServer(msg.updated_static_red_point_list, msg.updated_dynamic_red_point_list, false)
  end
end

function s_CSM_RD_RedDotNetData:_OnGetRedDotPointList(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogWarn("s_CSM_RD_RedDotNetData:_OnGetRedDotPointList failed, result: %s", tostring(msg.result))
    self:_CompleteInitWaiting()
    return
  end
  _SP.Logger.Log("s_CSM_RD_RedDotNetData: _OnGetRedDotPointList")
  self:_UpdateRedDotDataByServer(msg.static_red_point_list, msg.dynamic_red_point_list, true)
  self:_CompleteInitWaiting()
end

function s_CSM_RD_RedDotNetData:_OnMarkRedDotPointRead(msg)
  if 0 ~= msg.result then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_RD_RedDotNetData: _OnMarkRedDotPointRead")
  self:_UpdateMarkReadSuccessDebugInfo(msg.updated_static_read_list, msg.updated_dynamic_read_list)
end

function s_CSM_RD_RedDotNetData:_UpdateRedDotDataByServer(MsgUpdatedIdList, MsgUpdatedDynamicInfoList, bActive, bMarkRead)
  for _, RedDotServerEnum in pairs(MsgUpdatedIdList) do
    local RedDotConfigId = self.ServerEnumToClientEnumMap[RedDotServerEnum]
    if RedDotConfigId then
      _SP.UIManager.UIRedDotManager:SetRedDotActive(RedDotConfigId, nil, bActive, "s_CSM_RD_RedDotNetData:_UpdateRedDotDataByServer")
      _SP.UIManager.UIRedDotManager:UpdateServerDataDebugInfo(RedDotConfigId, nil, bActive, bMarkRead)
    else
      _SP.Logger.LogWarn("s_CSM_RD_RedDotNetData:_UpdateRedDotDataByServer can not find RedDotConfigId by RedDotServerEnum: " .. tostring(RedDotServerEnum))
    end
  end
  for _, DynamicRedPointData in pairs(MsgUpdatedDynamicInfoList) do
    if DynamicRedPointData.red_point_id == _SP.DataManager.DataEnumTypeConfig.RedDotConfigType.UnlockFeature then
      for _, UnlockFeatureTableId in pairs(DynamicRedPointData.bussiness_ids) do
        local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, UnlockFeatureTableId)
        if FeatureInfo then
          local SystemFunctionType = FeatureInfo.ClientSystemType
          self.SystemFunctionTypeToUnlockFeatureRedDotDynamicId[SystemFunctionType] = UnlockFeatureTableId
          _SP.UIManager.UIRedDotManager:UpdateUnlockFeatureRedDot(SystemFunctionType, bActive)
        end
      end
    end
    local RedDotConfigId = self.ServerEnumToClientEnumMap[DynamicRedPointData.red_point_id]
    if RedDotConfigId then
      local bNeedCheckIgnore = self.RegisteredRedDotIgnoreCallbackMap[RedDotConfigId] ~= nil
      for _, DynamicId in pairs(DynamicRedPointData.bussiness_ids) do
        if bNeedCheckIgnore then
          local bIgnore = self.RegisteredRedDotIgnoreCallbackMap[RedDotConfigId].Callback(self.RegisteredRedDotIgnoreCallbackMap[RedDotConfigId].LuaObject, DynamicId, bActive)
          if not bIgnore then
            _SP.UIManager.UIRedDotManager:UpdateDynamicRedDotFromServerData(RedDotConfigId, DynamicId, bActive)
          end
        else
          _SP.UIManager.UIRedDotManager:UpdateDynamicRedDotFromServerData(RedDotConfigId, DynamicId, bActive)
        end
        _SP.UIManager.UIRedDotManager:UpdateServerDataDebugInfo(RedDotConfigId, DynamicId, bActive, bMarkRead)
      end
    else
      _SP.Logger.LogWarn("s_CSM_RD_RedDotNetData:_UpdateRedDotDataByServer can not find RedDotConfigId by RedDotServerEnum: " .. tostring(DynamicRedPointData.red_point_id))
    end
  end
end

function s_CSM_RD_RedDotNetData:GetUnlockFeatureRedDotDynamicId(SystemFunctionType)
  return self.SystemFunctionTypeToUnlockFeatureRedDotDynamicId[SystemFunctionType]
end

function s_CSM_RD_RedDotNetData:_UpdateMarkReadSuccessDebugInfo(MsgUpdatedIdList, MsgUpdatedDynamicInfoList)
end

function s_CSM_RD_RedDotNetData:_OnDisConnected()
  self.IsDisConnected = true
  self:_CompleteInitWaiting()
end

function s_CSM_RD_RedDotNetData:_OnEstablished()
  if self.IsDisConnected then
    _SP.Logger.Log("s_CSM_RD_RedDotNetData: _OnEstablished")
    self.IsDisConnected = false
    for _, RedDotClientConfigId in pairs(self.ServerEnumToClientEnumMap) do
      _SP.UIManager.UIRedDotManager:ClearServerRedDot(RedDotClientConfigId)
    end
    self:_RequestRedPointList()
  end
end

return s_CSM_RD_RedDotNetData
