local s_CB_BFC_BalatroFlowControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CB_BFC_BalatroFlowControl:OnConstruct(waitingList)
  self.Handle_BalatroQuery = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_QUERY_RSP.cmd, self, self.OnRecv_BalatroQuery)
end

function s_CB_BFC_BalatroFlowControl:OnInitialize(waitingList)
  self.PlayerId = 1
end

function s_CB_BFC_BalatroFlowControl:OnInitializeNetworkData(waitingList)
  if _SP.NetWork:IsNetMode() then
    self.ReqBalatroQueryWaitingHandle = waitingList:RegisterWaitingList("Req_BalatroQuery")
  end
  self:Req_BalatroQuery()
end

function s_CB_BFC_BalatroFlowControl:FinishBalatroQueryWaiting()
  if self.ReqBalatroQueryWaitingHandle ~= nil then
    self.ReqBalatroQueryWaitingHandle:OnWaitingOver()
    self.ReqBalatroQueryWaitingHandle = nil
  end
end

function s_CB_BFC_BalatroFlowControl:OnActive()
end

function s_CB_BFC_BalatroFlowControl:OnClear(waitingList)
end

function s_CB_BFC_BalatroFlowControl:OnUnInitialize()
  if self.Handle_BalatroQuery then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroQuery)
    self.Handle_BalatroQuery = nil
  end
end

function s_CB_BFC_BalatroFlowControl:Req_BalatroQuery()
  local Driver = self:GetLogicDriver()
  if Driver then
    if _SP.NetWork and not _SP.NetWork:IsNetMode() then
      if _SP.ModuleManager.CurrentModule.SubModules.Guide then
        _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher:GM_StopTriggerGuide()
      end
      Driver:Req_BalatroStart(201)
    end
    Driver:Req_BalatroQuery()
  else
    self:FinishBalatroQueryWaiting()
  end
end

function s_CB_BFC_BalatroFlowControl:GetLogicDriver()
  local BalatroModule = self:GetOtherSubModule("Balatro")
  if not BalatroModule then
    return nil
  end
  return BalatroModule:GetLogicDriver()
end

function s_CB_BFC_BalatroFlowControl:OnRecv_BalatroQuery(msg)
  self:FinishBalatroQueryWaiting()
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CB_BFC_BalatroFlowControl:OnRecv_BalatroQuery", msg.result)
    return
  end
  _SP.Logger.Log("s_CB_BFC_BalatroFlowControl:OnRecv_BalatroQuery")
  if msg.run_info then
    local run_info = msg.run_info
    self.PlayerId = math.floor(run_info.level_id / 100)
  end
end

return s_CB_BFC_BalatroFlowControl
