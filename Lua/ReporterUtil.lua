local ReporterUtil = {}
local MAX_PENDING_REPORT_COUNT = 20

function ReporterUtil:OnEstablish()
  local PendingList = self.PendingReportList
  if 0 == #PendingList then
    return
  end
  _SP.Logger.LogFormat("[ReporterUtil] ReporterUtil:OnEstablish resend %d pending report event(s)", #PendingList)
  for _, Pending in ipairs(PendingList) do
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROGRESS_EVENT_TRIGGER, {
      event = Pending.Event,
      args = Pending.Args
    }, false)
  end
end

function ReporterUtil:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.ProgressEventTriggerRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
  self.ProgressEventTriggerRspHandle = nil
  self.NetOnEstablishHandle = nil
  self.PendingReportList = {}
  _SP.Logger.Log("[ReporterUtil] ReporterUtil:OnUnInitialize")
end

function ReporterUtil:ReportEvent(GlobalEventSubType, Params)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local Temp = {}
  if nil ~= Params then
    _SP.CopyTable(Params, Temp)
  end
  local MsgBody = {event = GlobalEventSubType, args = Temp}
  _SP.Logger.LogFormat("[ReporterUtil] ReporterUtil:ReportEvent {GlobalEventSubType = %s, args = %s}", tostring(GlobalEventSubType), tostring(table.concat(Temp, ", ")))
  if not self.ProgressEventTriggerRspHandle then
    self.ProgressEventTriggerRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROGRESS_EVENT_TRIGGER.cmd, self, self.OnProgressEventTriggerRsp)
    local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
    self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
    self.PendingReportList = {}
  end
  self:_CachePendingReport(GlobalEventSubType, Temp)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROGRESS_EVENT_TRIGGER, MsgBody, false)
end

function ReporterUtil:_CachePendingReport(GlobalEventSubType, Args)
  self.PendingReportList = self.PendingReportList or {}
  local PendingList = self.PendingReportList
  PendingList[#PendingList + 1] = {Event = GlobalEventSubType, Args = Args}
  if #PendingList > MAX_PENDING_REPORT_COUNT then
    _SP.Logger.LogWarn("[ReporterUtil] pending report reaches limit %d, drop oldest event=%s", MAX_PENDING_REPORT_COUNT, tostring(PendingList[1].Event))
    table.remove(PendingList, 1)
  end
end

function ReporterUtil:OnProgressEventTriggerRsp(MsgInfo)
  if MsgInfo.result ~= nil and 0 ~= MsgInfo.result then
    _SP.Logger.LogWarn("[ReporterUtil] report event failed, event=%s result=%q", tostring(MsgInfo.event), _SP.NetWork:GetErrorMessage(MsgInfo.result))
  end
  local PendingList = self.PendingReportList
  if not PendingList or 0 == #PendingList then
    return
  end
  if 1 == #PendingList then
    if PendingList[1].Event == MsgInfo.event then
      table.remove(PendingList, 1)
    end
    return
  end
  for Index = 1, #PendingList do
    local Pending = PendingList[Index]
    if Pending.Event == MsgInfo.event and self:IsReportArgsEqual(MsgInfo.args, Pending.Args) then
      table.remove(PendingList, Index)
      return
    end
  end
end

function ReporterUtil:IsReportArgsEqual(RspArgs, PendingArgs)
  local RspCount = RspArgs and #RspArgs or 0
  local PendingCount = PendingArgs and #PendingArgs or 0
  if RspCount ~= PendingCount then
    return false
  end
  for Index = 1, RspCount do
    local RspArg = RspArgs[Index]
    local PendingArg = PendingArgs[Index]
    if RspArg ~= PendingArg and tostring(RspArg) ~= tostring(PendingArg) then
      return false
    end
  end
  return true
end

function ReporterUtil:GetReportRowByEventType(GlobalEventSubType)
  if not self.ClientJudgeList then
    self:_InitClientJudgeList()
  end
  local Ret = {}
  for _, v in pairs(self.ClientJudgeList) do
    if v.SubType == GlobalEventSubType then
      Ret[#Ret + 1] = v
    end
  end
  return Ret
end

function ReporterUtil:_InitClientJudgeList()
  self.ClientJudgeList = {}
  local GlobalEventTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GlobalEventTable)
  local ClientJudgeSubType = {}
  for _, v in pairs(GlobalEventTable or {}) do
    if v.ClientJudge == true then
      ClientJudgeSubType[v.SubType] = true
    end
  end
  local TableToCheck = {
    _SP.DataManager.DBConfig.TableType.P_GlobalEventFinish_Unlock,
    _SP.DataManager.DBConfig.TableType.P_AchievementTable,
    _SP.DataManager.DBConfig.TableType.P_NewbieTable,
    _SP.DataManager.DBConfig.TableType.P_NewbieStageTable,
    _SP.DataManager.DBConfig.TableType.P_DailyMissionTable,
    _SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable,
    _SP.DataManager.DBConfig.TableType.P_ActivityTaskTable,
    _SP.DataManager.DBConfig.TableType.P_TemplateMailTable,
    _SP.DataManager.DBConfig.TableType.P_CoffeeStage,
    _SP.DataManager.DBConfig.TableType.P_CoffeeIngre,
    _SP.DataManager.DBConfig.TableType.P_CoffeeAddIns
  }
  local MULTI_EVENT_FIELD_LIST = {
    {
      SubType = "SubType1",
      NeedCount = "NeedCount1",
      Args = "Args1"
    },
    {
      SubType = "SubType2",
      NeedCount = "NeedCount2",
      Args = "Args2"
    },
    {
      SubType = "SubType3",
      NeedCount = "NeedCount3",
      Args = "Args3"
    },
    {
      SubType = "SubType4",
      NeedCount = "NeedCount4",
      Args = "Args4"
    },
    {
      SubType = "SubType5",
      NeedCount = "NeedCount5",
      Args = "Args5"
    }
  }
  for _, v in pairs(TableToCheck) do
    local tbl = _SP.DataManager:GetTable(v)
    for _, v in pairs(tbl or {}) do
      if v.SubType and ClientJudgeSubType[v.SubType] then
        self.ClientJudgeList[#self.ClientJudgeList + 1] = v
      end
      for Index = 1, #MULTI_EVENT_FIELD_LIST do
        local Field = MULTI_EVENT_FIELD_LIST[Index]
        local SubType = v[Field.SubType]
        if ClientJudgeSubType[SubType] then
          local NormalizedRow = {}
          NormalizedRow.SubType = v[Field.SubType]
          NormalizedRow.NeedCount = v[Field.NeedCount]
          NormalizedRow.Args = v[Field.Args]
          self.ClientJudgeList[#self.ClientJudgeList + 1] = NormalizedRow
        else
          break
        end
      end
    end
  end
end

return ReporterUtil
