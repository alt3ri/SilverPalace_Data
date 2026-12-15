local s_CSM_TAS_TaskAcceptSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_CSM_TAS_TaskAcceptSystem:OnConstruct()
  self.TickManager = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/lt_Common_TS_TickManager"):New()
  self.NetHandler_TaskAcceptInfo = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_ACCEPT_INFO_RSP.cmd, self, self.Rsp_TaskAcceptInfo)
  self.NetHandler_TaskAcceptNTF = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_ACCEPT_INFO_NTF.cmd, self, self.Rsp_TaskAcceptInfo_NTF)
  self.NetHandler_AcceptCondUpdate = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_ACCEPT_COND_UPDATE_RSP.cmd, self, self.Rsp_AcceptCondUpdate)
  self.IsDisConnected = false
  self.MsgCache = {}
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
  self.TaskAcceptObject = {}
  self.TaskAcceptCondObject = {}
  self.AcceptCondNameMap = {}
  self.TaskAcceptPoolMgr = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/lt_Common_TS_PoolManager"):New()
  self.TaskAcceptPoolMgr:Register(self.SubModuleConfig.AcceptClassName, self.SubModuleConfig.AcceptClassPath, self.SubModuleConfig.Pool_Accept_Max)
  self.TaskAcceptData = {}
  local taskAcceptTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TaskAcceptTable)
  if nil ~= taskAcceptTable then
    for _, acceptInfo in pairs(taskAcceptTable) do
      if nil == self.TaskAcceptData[acceptInfo.TaskType] then
        self.TaskAcceptData[acceptInfo.TaskType] = {}
      end
      self.TaskAcceptData[acceptInfo.TaskType][acceptInfo.TaskID] = acceptInfo
    end
  else
    _SP.Logger.LogCfgError("P_TaskAcceptTable", nil, nil, "s_CSM_TAS_TaskAcceptSystem:OnConstruct TaskAcceptTable Error.")
  end
  self.TaskAcceptCondType = {}
  local tACT_Tbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TaskAcceptCondType)
  if nil ~= tACT_Tbl then
    for _, rowData in pairs(tACT_Tbl) do
      self.TaskAcceptCondType[rowData.ConditionType] = rowData
    end
  else
    _SP.Logger.LogCfgError("P_TaskAcceptCondType", nil, nil, "s_CSM_TAS_TaskAcceptSystem:OnConstruct TaskAcceptCondType Error.")
  end
  self:OnInitAcceptCondMap()
end

function s_CSM_TAS_TaskAcceptSystem:OnInitAcceptCondMap()
  local function formatCondName(path)
    local splitArray = _SP.SPUtil.split(path, "/")
    
    return splitArray[#splitArray]
  end
  
  self.AcceptCondNameMap = {}
  for condID, condPath in pairs(self.SubModuleConfig.AcceptConditionMap) do
    self.AcceptCondNameMap[condID] = formatCondName(condPath)
    self.TaskAcceptPoolMgr:Register(self.AcceptCondNameMap[condID], condPath, self.SubModuleConfig.Pool_Cond_Max)
  end
end

function s_CSM_TAS_TaskAcceptSystem:GetAcceptCondName(condType)
  return self.AcceptCondNameMap[condType] or nil
end

function s_CSM_TAS_TaskAcceptSystem:OnInitializeNetworkData(WaitingList)
  self:Req_TaskAcceptInfo()
end

function s_CSM_TAS_TaskAcceptSystem:OnInitialize()
end

function s_CSM_TAS_TaskAcceptSystem:OnUnInitialize()
  if self.NetHandler_TaskAcceptInfo ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_TaskAcceptInfo)
    self.NetHandler_TaskAcceptInfo = nil
  end
  if nil ~= self.NetHandler_TaskAcceptNTF then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_TaskAcceptNTF)
    self.NetHandler_TaskAcceptNTF = nil
  end
  if nil ~= self.NetHandler_AcceptCondUpdate then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_AcceptCondUpdate)
    self.NetHandler_AcceptCondUpdate = nil
  end
  if nil ~= self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if nil ~= self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self.TaskAcceptPoolMgr:ClearAllPool()
  self.TaskAcceptObject = {}
  self.TaskAcceptCondObject = {}
  self.AcceptCondNameMap = {}
end

function s_CSM_TAS_TaskAcceptSystem:OnCoreTick(DeltaTime)
  if self.TickManager ~= nil then
    self.TickManager:StartTicking()
    self.TickManager:OnTick(DeltaTime)
    self.TickManager:StopTicking()
  end
end

function s_CSM_TAS_TaskAcceptSystem:Req_TaskAcceptInfo()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_ACCEPT_INFO_REQ, {}, false, nil)
end

function s_CSM_TAS_TaskAcceptSystem:Rsp_TaskAcceptInfo(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_CSM_TAS_TaskAcceptSystem:Rsp_TaskAcceptInfo Error:%s", tostring(msg.result))
    return
  end
  local acceptInfoList = msg.task_accept_infos
  for _, info in pairs(acceptInfoList) do
    local TaskAcceptObjList = self.TaskAcceptObject[info.task_type]
    if nil == TaskAcceptObjList then
      self:MakeTaskAcceptObject(info.task_type, info.task_id, info.finished_cond_ids)
      TaskAcceptObjList = self.TaskAcceptObject[info.task_type]
    end
    if nil ~= TaskAcceptObjList and nil == TaskAcceptObjList[info.task_id] then
      self:MakeTaskAcceptObject(info.task_type, info.task_id, info.finished_cond_ids)
    end
  end
end

function s_CSM_TAS_TaskAcceptSystem:Rsp_TaskAcceptInfo_NTF(msg)
  if msg.type == ProtoCommMacroEnum.ETaskAcceptInfoNtfType.ETaskAcceptInfoNtfType_Unlock then
    for _, acceptInfo in ipairs(msg.task_accept_infos) do
      self:MakeTaskAcceptObject(acceptInfo.task_type, acceptInfo.task_id, acceptInfo.finished_cond_ids)
    end
  elseif msg.type == ProtoCommMacroEnum.ETaskAcceptInfoNtfType.ETaskAcceptInfoNtfType_CondUpdate then
    _SP.Logger.Log("s_CSM_TAS_TaskAcceptSystem:Rsp_TaskAcceptInfo_NTF: CondUpdate")
  elseif msg.type == ProtoCommMacroEnum.ETaskAcceptInfoNtfType.ETaskAcceptInfoNtfType_Remove then
    _SP.Logger.Log("s_CSM_TAS_TaskAcceptSystem:Rsp_TaskAcceptInfo_NTF: Remove")
    for _, removeInfo in pairs(msg.removed_task_infos) do
      self:DestroyAcceptObj(removeInfo.task_type, removeInfo.task_id)
    end
  elseif msg.type == ProtoCommMacroEnum.ETaskAcceptInfoNtfType.ETaskAcceptInfoNtfType_AcceptSuccess then
    _SP.Logger.Log("s_CSM_TAS_TaskAcceptSystem:Rsp_TaskAcceptInfo_NTF: AcceptSuccess")
    for _, acceptInfo in pairs(msg.removed_task_infos) do
      self:DestroyAcceptObj(acceptInfo.task_type, acceptInfo.task_id)
      self.ParentSubModule.Delegate_OnTaskAccept:Broadcast(acceptInfo.task_type, acceptInfo.task_id)
    end
  end
end

function s_CSM_TAS_TaskAcceptSystem:onDisConnected()
  _SP.Logger.LogWithGFrameNumber("s_CSM_TAS_TaskAcceptSystem:onDisConnected")
  self.IsDisConnected = true
end

function s_CSM_TAS_TaskAcceptSystem:onEstablished()
  _SP.Logger.LogWithGFrameNumber("s_CSM_TAS_TaskAcceptSystem:onEstablished")
  self.IsDisConnected = false
  for condID, _ in pairs(self.MsgCache) do
    self:Req_AcceptCondUpdate(condID)
  end
  self:Req_TaskAcceptInfo()
end

function s_CSM_TAS_TaskAcceptSystem:Req_AcceptCondUpdate(conditionID)
  if self:IsAcceptCondValid(conditionID) then
    self.MsgCache[conditionID] = true
    _SP.Logger.LogWithGFrameNumber("s_CSM_TAS_TaskAcceptSystem:Req_AcceptCondUpdate %s", tostring(conditionID))
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_ACCEPT_COND_UPDATE_REQ, {cond_id = conditionID}, false, nil)
  end
end

function s_CSM_TAS_TaskAcceptSystem:Rsp_AcceptCondUpdate(msg)
  if 0 ~= msg.result then
    self.MsgCache[msg.cond_id] = nil
    _SP.Logger.LogError("s_CSM_TAS_TaskAcceptSystem:Rsp_AcceptCondUpdate Fail %s", tostring(msg.result))
    return
  end
  self.MsgCache[msg.cond_id] = nil
  if nil == self.TaskAcceptCondObject[msg.cond_id] then
    _SP.Logger.LogError("s_CSM_TAS_TaskAcceptSystem:Rsp_AcceptCondUpdate Cond Error %s", tostring(msg.result))
    return
  else
    self:DestroyAcceptCondObj(msg.cond_id)
  end
end

function s_CSM_TAS_TaskAcceptSystem:MakeTaskAcceptObject(taskType, taskID, finishedCond)
  if self.TaskAcceptData[taskType] == nil or self.TaskAcceptData[taskType][taskID] == nil then
    _SP.Logger.LogError("s_CSM_TAS_TaskAcceptSystem:MakeTaskAcceptObject Fail [%s][%s]", taskType, taskID)
    return nil
  end
  if nil ~= self:GetAcceptObj(taskType, taskID) then
    _SP.Logger.Log("s_CSM_TAS_TaskAcceptSystem:MakeTaskAcceptObject: Object Already exist")
    return self.TaskAcceptObject[taskType][taskID]
  end
  local acceptDataTbl = self.TaskAcceptData[taskType][taskID]
  if nil == self.TaskAcceptObject[taskType] then
    self.TaskAcceptObject[taskType] = {}
  end
  self.TaskAcceptObject[taskType][taskID] = self.TaskAcceptPoolMgr:GetPoolObject(self.SubModuleConfig.AcceptClassName, self, acceptDataTbl, finishedCond)
  if self.ParentSubModule:GetBIsActive() == true then
    self.ParentSubModule.Delegate_OnTaskUnlock:Broadcast(taskType, taskID)
  end
  if nil == acceptDataTbl.AcceptConditionIDList then
    return self.TaskAcceptObject[taskType][taskID]
  end
  for _, condID in ipairs(acceptDataTbl.AcceptConditionIDList) do
    local condData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TaskAcceptCond, condID)
    if nil ~= condData and self:IsClientCond(condData.ConditionType) then
      local bNeedCreate = true
      for _, finishCondID in ipairs(finishedCond) do
        if condID == finishCondID then
          bNeedCreate = false
        end
      end
      if bNeedCreate then
        local condObj = self:GetAcceptCondObj(condID)
        if nil == condObj then
          condObj = self:MakeTaskAcceptCondObject(condID)
        end
        if nil ~= condObj then
          condObj:AppendListenTask(taskType, taskID)
        end
      end
    end
  end
  return self.TaskAcceptObject[taskType][taskID]
end

function s_CSM_TAS_TaskAcceptSystem:MakeTaskAcceptCondObject(conditionID)
  local condData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TaskAcceptCond, conditionID)
  if nil ~= condData and nil ~= self.SubModuleConfig.AcceptConditionMap[condData.ConditionType] and self:IsClientCond(condData.ConditionType) then
    self.TaskAcceptCondObject[condData.ID] = self.TaskAcceptPoolMgr:GetPoolObject(self:GetAcceptCondName(condData.ConditionType), self, condData)
    return self.TaskAcceptCondObject[condData.ID]
  end
  return nil
end

function s_CSM_TAS_TaskAcceptSystem:DestroyAcceptObj(taskType, taskID)
  if self.TaskAcceptObject[taskType] ~= nil then
    self.TaskAcceptPoolMgr:RecyclePoolObject(self.SubModuleConfig.AcceptClassName, self.TaskAcceptObject[taskType][taskID])
    self.TaskAcceptObject[taskType][taskID] = nil
  end
end

function s_CSM_TAS_TaskAcceptSystem:DestroyAcceptCondObj(conditionID)
  local condData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TaskAcceptCond, conditionID)
  if nil ~= condData and nil ~= condData.ConditionType and nil ~= self:GetAcceptCondName(condData.ConditionType) then
    self.TaskAcceptPoolMgr:RecyclePoolObject(self:GetAcceptCondName(condData.ConditionType), self.TaskAcceptCondObject[conditionID])
  end
  self.TaskAcceptCondObject[conditionID] = nil
end

function s_CSM_TAS_TaskAcceptSystem:GetAcceptObj(taskType, taskID)
  if nil == taskType or nil == taskID then
    return nil
  end
  if nil == self.TaskAcceptObject[taskType] then
    return nil
  end
  return self.TaskAcceptObject[taskType][taskID]
end

function s_CSM_TAS_TaskAcceptSystem:GetAllAcceptTaskID()
  local temp = {}
  for _, taskMap in pairs(self.TaskAcceptObject) do
    for taskID, _ in pairs(taskMap) do
      table.insert(temp, taskID)
    end
  end
  return temp
end

function s_CSM_TAS_TaskAcceptSystem:GetAcceptCondObj(conditionID)
  if self:IsAcceptCondValid(conditionID) then
    return self.TaskAcceptCondObject[conditionID]
  end
  return nil
end

function s_CSM_TAS_TaskAcceptSystem:IsAcceptCondValid(conditionID)
  local condData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TaskAcceptCond, conditionID)
  if nil ~= condData and nil ~= self.TaskAcceptCondObject[condData.ID] and self:IsClientCond(condData.ConditionType) then
    return true
  end
  return false
end

function s_CSM_TAS_TaskAcceptSystem:IsClientCond(condType)
  if self.TaskAcceptCondType ~= nil and self.TaskAcceptCondType[condType] ~= nil and 1 == self.TaskAcceptCondType[condType].ClientReport then
    return true
  end
  return false
end

return s_CSM_TAS_TaskAcceptSystem
