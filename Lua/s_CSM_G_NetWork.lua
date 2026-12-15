local s_CSM_G_NetWork = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_CSM_G_NetWork:OnConstruct()
  self.NetDataWaitingHandle = nil
  self._PendingReports = {}
  self._NetEstablishedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
  self.SC_ROOKIE_GUIDE_INFOS_RES_HANDLE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ROOKIE_GUIDE_INFOS_RES.cmd, self, self.OnGetGuideInfo)
  self.SC_ROOKIE_GUIDE_INFO_CHANGE_NTF_HANDLE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ROOKIE_GUIDE_INFO_CHANGE_NTF.cmd, self, self.OnGuideInfoChangeNtf)
  self.SC_ROOKIE_GUIDE_INFO_CLEAR_NTF_HANDLE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ROOKIE_GUIDE_INFOS_CLEAR_NTF.cmd, self, self.OnGuideClearNtf)
  self.SC_ROOKIE_GUIDE_STEP_COMPLETE_RES_HANDLE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ROOKIE_GUIDE_STEP_COMPLETE_RES.cmd, self, self.OnGuideStepComplete)
  self.SC_ROOKIE_GUIDE_STEP_START_RES_HANDLE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ROOKIE_GUIDE_STEP_START_RES.cmd, self, self.OnGuideStepStart)
  self.SC_ROOKIE_GUIDE_EVENT_MODIFY_RES_HANDLE = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ROOKIE_GUIDE_EVENT_MODIFY_RES.cmd, self, self.OnGuideEventModify)
  self.ServerGuideInfoCache = false
end

function s_CSM_G_NetWork:OnInitializeNetworkData(waitingList)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return nil
  end
  self.NetDataWaitingHandle = self:ReqGraphicGuideData(waitingList)
end

function s_CSM_G_NetWork:EndWaitingHandle()
  if self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
    self.NetDataWaitingHandle = nil
  end
end

function s_CSM_G_NetWork:OnInitialize()
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    self:Test_OnGetGuideInfo({
      {
        guide_id = 10003,
        step_id = 11000301,
        is_step_start = true,
        is_guide_complete = true
      },
      {
        guide_id = 10002,
        step_id = 11000201,
        is_step_start = false,
        is_guide_complete = true
      }
    })
  elseif self.ServerGuideInfoCache then
    self:_ApplyCachedServerGuideData(self.ServerGuideInfoCache)
    self.ServerGuideInfoCache = false
  end
end

function s_CSM_G_NetWork:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._NetEstablishedHandle)
  self._NetEstablishedHandle = nil
  self._PendingReports = {}
  if self.SC_ROOKIE_GUIDE_INFOS_RES_HANDLE then
    _SP.NetWork:UnRegisterNetHandler(self.SC_ROOKIE_GUIDE_INFOS_RES_HANDLE)
    self.SC_ROOKIE_GUIDE_INFOS_RES_HANDLE = nil
  end
  if self.SC_ROOKIE_GUIDE_INFO_CHANGE_NTF_HANDLE then
    _SP.NetWork:UnRegisterNetHandler(self.SC_ROOKIE_GUIDE_INFO_CHANGE_NTF_HANDLE)
    self.SC_ROOKIE_GUIDE_INFO_CHANGE_NTF_HANDLE = nil
  end
  if self.SC_ROOKIE_GUIDE_INFO_CLEAR_NTF_HANDLE then
    _SP.NetWork:UnRegisterNetHandler(self.SC_ROOKIE_GUIDE_INFO_CLEAR_NTF_HANDLE)
    self.SC_ROOKIE_GUIDE_INFO_CLEAR_NTF_HANDLE = nil
  end
  if self.SC_ROOKIE_GUIDE_STEP_COMPLETE_RES_HANDLE then
    _SP.NetWork:UnRegisterNetHandler(self.SC_ROOKIE_GUIDE_STEP_COMPLETE_RES_HANDLE)
    self.SC_ROOKIE_GUIDE_STEP_COMPLETE_RES_HANDLE = nil
  end
  if self.SC_ROOKIE_GUIDE_STEP_START_RES_HANDLE then
    _SP.NetWork:UnRegisterNetHandler(self.SC_ROOKIE_GUIDE_STEP_START_RES_HANDLE)
    self.SC_ROOKIE_GUIDE_STEP_START_RES_HANDLE = nil
  end
  if self.SC_ROOKIE_GUIDE_EVENT_MODIFY_RES_HANDLE then
    _SP.NetWork:UnRegisterNetHandler(self.SC_ROOKIE_GUIDE_EVENT_MODIFY_RES_HANDLE)
    self.SC_ROOKIE_GUIDE_EVENT_MODIFY_RES_HANDLE = nil
  end
  self.ServerGuideInfoCache = false
end

function s_CSM_G_NetWork:_GetReportKey(msg_type, guide_id)
  if msg_type == _SP.MsgInfo.MsgType.CS_ROOKIE_GUIDE_EVENT_MODIFY_REQ then
    return "Event:" .. tostring(guide_id)
  end
  return guide_id
end

function s_CSM_G_NetWork:_GetSnapshotKey(indices)
  local copy = {}
  for i, index in ipairs(indices or {}) do
    copy[i] = index
  end
  table.sort(copy)
  return table.concat(copy, ",")
end

function s_CSM_G_NetWork:_QueueReport(msg_type, body)
  local key = self:_GetReportKey(msg_type, body.guide_id)
  local queue = self._PendingReports[key]
  if not queue then
    queue = {}
    self._PendingReports[key] = queue
  end
  queue[#queue + 1] = {MsgType = msg_type, Body = body}
  _SP.NetWork:SendPak(msg_type, body, false)
end

function s_CSM_G_NetWork:_OnEstablished()
  _SP.Logger.Log("[Guide][NetWork] s_CSM_G_NetWork:_OnEstablished")
  if self.NetDataWaitingHandle then
    self:ReqGraphicGuideData()
  end
  for _, queue in pairs(self._PendingReports) do
    for _, report in ipairs(queue) do
      _SP.NetWork:SendPak(report.MsgType, report.Body, false)
    end
  end
end

function s_CSM_G_NetWork:_AckReport(msg_type, info)
  if not info or not info.guide_id then
    return
  end
  local key = self:_GetReportKey(msg_type, info.guide_id)
  local queue = self._PendingReports[key]
  if not queue then
    return
  end
  for i = #queue, 1, -1 do
    local report = queue[i]
    if report.MsgType == msg_type and (report.Body.step_id or 0) == (info.step_id or 0) and (not report.Body.index_completed or self:_GetSnapshotKey(report.Body.index_completed) == self:_GetSnapshotKey(info.index_completed)) then
      table.remove(queue, i)
    end
  end
  if 0 == #queue then
    self._PendingReports[key] = nil
  end
end

function s_CSM_G_NetWork:ReqGraphicGuideData(WaitingList)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return nil
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ROOKIE_GUIDE_INFOS_REQ, {}, false)
  if WaitingList then
    return WaitingList:RegisterWaitingList("s_CSM_G_GUIDE_NetWork")
  end
  return nil
end

function s_CSM_G_NetWork:ReqGuideStepStart(GuideId, StepID)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return nil
  end
  if not StepID then
    _SP.Logger.LogError("[Guide][NetWork] s_CSM_G_NetWork:ReqGuideStepStart GuideId[%q] StepID is nil", GuideId)
    return nil
  end
  local MsgBody = {guide_id = GuideId, step_id = StepID}
  _SP.Logger.LogFormat("[Guide][NetWork] s_CSM_G_NetWork:ReqGuideStepStart GuideId[%q] StepID[%q]", GuideId, StepID)
  self:_QueueReport(_SP.MsgInfo.MsgType.CS_ROOKIE_GUIDE_STEP_START_REQ, MsgBody)
end

function s_CSM_G_NetWork:ReqGuideStepComplete(GuideId)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return nil
  end
  local MsgBody = {guide_id = GuideId}
  _SP.Logger.LogFormat("[Guide][NetWork] s_CSM_G_NetWork:ReqGuideStepComplete GuideId[%q]", GuideId)
  self:_QueueReport(_SP.MsgInfo.MsgType.CS_ROOKIE_GUIDE_STEP_COMPLETE_REQ, MsgBody)
end

function s_CSM_G_NetWork:ReqGuideEventModify(GuideId, index_completed)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return nil
  end
  if not GuideId then
    _SP.Logger.LogError("[Guide][NetWork] s_CSM_G_NetWork:ReqGuideEventModify GuideId is nil")
    return nil
  end
  local snapshot = {}
  for i, index in ipairs(index_completed or {}) do
    snapshot[i] = index
  end
  local MsgBody = {guide_id = GuideId, index_completed = snapshot}
  _SP.Logger.LogFormat("[Guide][NetWork] s_CSM_G_NetWork:ReqGuideEventModify GuideId[%q] index_completed[%s]", GuideId, table.concat(MsgBody.index_completed, ","))
  self:_QueueReport(_SP.MsgInfo.MsgType.CS_ROOKIE_GUIDE_EVENT_MODIFY_REQ, MsgBody)
end

function s_CSM_G_NetWork:ApplyEventCompleteInfos(event_complete_infos)
  if not event_complete_infos then
    return
  end
  local ConditionMgr = self:GetSubModuleOtherSystem("ConditionMgr")
  if not ConditionMgr then
    _SP.Logger.LogError("[Guide][NetWork] s_CSM_G_NetWork:ApplyEventCompleteInfos ConditionMgr not found")
    return
  end
  for _, info in pairs(event_complete_infos) do
    if info and info.guide_id then
      ConditionMgr:SetGuideEventComplete(info.guide_id, info.index_completed)
    end
  end
end

function s_CSM_G_NetWork:_ApplyCachedServerGuideData(msg)
  if not msg then
    return
  end
  self:ApplyEventCompleteInfos(msg.event_complete_infos)
  local Launcher = self:GetSubModuleOtherSystem("Launcher")
  if Launcher then
    Launcher:SyncNetData(msg)
  else
    _SP.Logger.LogError("[Guide][NetWork] s_CSM_G_NetWork:_ApplyCachedServerGuideData Launcher not found")
  end
end

function s_CSM_G_NetWork:OnGetGuideInfo(msg)
  _SP.Logger.Log("[Guide][NetWork] s_CSM_G_NetWork:OnGetGuideInfo")
  self:EndWaitingHandle()
  self.ServerGuideInfoCache = msg
end

function s_CSM_G_NetWork:OnGuideInfoChangeNtf(msg)
  _SP.Logger.Log("[Guide][NetWork] s_CSM_G_NetWork:OnGuideInfoChangeNtf")
  local _dispatcher = self:GetSubModuleOtherSystem("Dispatcher")
  if not _dispatcher then
    _SP.Logger.LogError("[Guide][NetWork] s_CSM_G_NetWork:OnGuideInfoChangeNtf _dispatcher is nil")
    return
  end
  local guide_info = msg.guide_info
  if guide_info and (guide_info.is_guide_complete or 0 == guide_info.step_id) then
    self._PendingReports[guide_info.guide_id] = nil
    self._PendingReports[self:_GetReportKey(_SP.MsgInfo.MsgType.CS_ROOKIE_GUIDE_EVENT_MODIFY_REQ, guide_info.guide_id)] = nil
  end
  if guide_info and guide_info.is_guide_complete then
    _dispatcher:StopGuide(guide_info.guide_id, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
  elseif guide_info and 0 == guide_info.step_id then
    self:GetSubModuleOtherSystem("Launcher"):RestartGuide(guide_info.guide_id)
  else
    _SP.Logger.LogWarn("[Guide][NetWork] s_CSM_G_NetWork:OnGuideInfoChangeNtf unknown guide_info state")
  end
end

function s_CSM_G_NetWork:OnGuideClearNtf(msg)
  self._PendingReports = {}
  local _dispatcher = self:GetSubModuleOtherSystem("Dispatcher")
  if not _dispatcher then
    _SP.Logger.LogError("[Guide][NetWork] s_CSM_G_NetWork:OnGuideInfoChangeNtf _dispatcher is nil")
    return
  end
  _dispatcher:StopAllGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.ServerClear)
  local Launcher = self:GetSubModuleOtherSystem("Launcher")
  if Launcher then
    Launcher:Clear()
    Launcher:LoadTableData()
    Launcher:LoadGuideEvents()
  end
end

function s_CSM_G_NetWork:OnGuideStepComplete(msg)
  if not msg or not msg.guide_info then
    _SP.Logger.LogWarn("[Guide][NetWork] Guide complete response missing guide_info: result=%s", tostring(msg and msg.result))
    return
  end
  self:_AckReport(_SP.MsgInfo.MsgType.CS_ROOKIE_GUIDE_STEP_COMPLETE_REQ, msg.guide_info)
  if 0 ~= msg.result then
    _SP.Logger.LogWarn("[Guide][NetWork] Guide complete report failed: result=%s guide_id=%s step_id=%s", tostring(msg.result), tostring(msg.guide_info.guide_id), tostring(msg.guide_info.step_id))
    return
  end
  _SP.Logger.LogFormat("[Guide][NetWork] s_CSM_G_NetWork:OnGuideStepComplete: guide_id=%d, step_id=%d, is_step_start=%s, is_guide_complete=%s", msg.guide_info.guide_id, msg.guide_info.step_id, tostring(msg.guide_info.is_step_start), tostring(msg.guide_info.is_guide_complete))
end

function s_CSM_G_NetWork:OnGuideStepStart(msg)
  _SP.Logger.Log("[Guide][NetWork] s_CSM_G_NetWork:OnGuideStepStart")
  if not msg or not msg.guide_info then
    _SP.Logger.LogWarn("[Guide][NetWork] Guide start response missing guide_info: result=%s", tostring(msg and msg.result))
    return
  end
  self:_AckReport(_SP.MsgInfo.MsgType.CS_ROOKIE_GUIDE_STEP_START_REQ, msg.guide_info)
  if 0 ~= msg.result then
    _SP.Logger.LogWarn("[Guide][NetWork] Guide start report failed: result=%s guide_id=%s step_id=%s", tostring(msg.result), tostring(msg.guide_info.guide_id), tostring(msg.guide_info.step_id))
  end
end

function s_CSM_G_NetWork:OnGuideEventModify(msg)
  local event_complete_info = msg and msg.event_complete_info
  local guide_id = event_complete_info and event_complete_info.guide_id
  local index_completed = event_complete_info and event_complete_info.index_completed or {}
  if not guide_id then
    _SP.Logger.LogError("[Guide][NetWork] s_CSM_G_NetWork:OnGuideEventModify missing event_complete_info")
    return
  end
  self:_AckReport(_SP.MsgInfo.MsgType.CS_ROOKIE_GUIDE_EVENT_MODIFY_REQ, event_complete_info)
  if not msg or 0 ~= msg.result then
    _SP.Logger.LogError("[Guide][NetWork] s_CSM_G_NetWork:OnGuideEventModify failed: result=%s guide_id=%s index_completed[%s]", msg and tostring(msg.result) or "nil", tostring(guide_id), table.concat(index_completed, ","))
    return
  end
  _SP.Logger.LogFormat("[Guide][NetWork] s_CSM_G_NetWork:OnGuideEventModify: guide_id=%d index_completed[%s] acked", guide_id, table.concat(index_completed, ","))
end

function s_CSM_G_NetWork:Test_OnGetGuideInfo(guide_infos, event_complete_infos)
  local msg = {
    result = 0,
    guide_infos = guide_infos or {},
    event_complete_infos = event_complete_infos or {}
  }
  self:OnGetGuideInfo(msg)
  self:_ApplyCachedServerGuideData(self.ServerGuideInfoCache)
end

function s_CSM_G_NetWork:Test_OnGuideCompleteNtf(guide_id, step_id, is_complete)
  local msg = {
    guide_info = {
      guide_id = guide_id or 0,
      step_id = step_id or 0,
      is_step_start = false,
      is_guide_complete = nil == is_complete and true or is_complete
    }
  }
  self:OnGuideInfoChangeNtf(msg)
end

function s_CSM_G_NetWork:Test_OnGuideStepComplete(result, guide_id, step_id, is_step_start, is_guide_complete)
  local msg = {
    result = result or 0,
    guide_info = {
      guide_id = guide_id or 0,
      step_id = step_id or 0,
      is_step_start = is_step_start or false,
      is_guide_complete = is_guide_complete or false
    }
  }
  self:OnGuideStepComplete(msg)
end

function s_CSM_G_NetWork:Test_OnGuideStepStart(result, guide_id, step_id, is_step_start, is_guide_complete)
  local msg = {
    result = result or 0,
    guide_info = {
      guide_id = guide_id or 0,
      step_id = step_id or 0,
      is_step_start = nil == is_step_start and true or is_step_start,
      is_guide_complete = is_guide_complete or false
    }
  }
  self:OnGuideStepStart(msg)
end

function s_CSM_G_NetWork:Test_CreateGuideInfo(guide_id, step_id, is_step_start, is_guide_complete)
  return {
    guide_id = guide_id or 0,
    step_id = step_id or 0,
    is_step_start = is_step_start or false,
    is_guide_complete = is_guide_complete or false
  }
end

function s_CSM_G_NetWork:Test_OnGuideEventModify(result, guide_id, index_completed)
  local msg = {
    result = result or 0,
    event_complete_info = {
      guide_id = guide_id or 0,
      index_completed = index_completed or {}
    }
  }
  self:OnGuideEventModify(msg)
end

return s_CSM_G_NetWork
