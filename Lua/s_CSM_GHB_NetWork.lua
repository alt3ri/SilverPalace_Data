local s_CSM_GHB_NetWork = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GHB_NetWork:ReqGraphicGuideData(WaitingList)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return nil
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_GUIDE_INFO, {}, false)
  if WaitingList then
    return WaitingList:RegisterWaitingList("s_CSM_GHB_NetWork")
  end
  return nil
end

function s_CSM_GHB_NetWork:ReqReadReward(guide_id_table)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return nil
  end
  local req = {guide_id = guide_id_table}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_READ_GUIDE, req, false)
end

return s_CSM_GHB_NetWork
