local s_CSM_H_Network = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local s_CSM_H_FakeData = require("Module/CommonSubModule/SubModule_Hunt/ModuleSystem/s_CSM_H_FakeData")

function s_CSM_H_Network:OnConstruct()
end

function s_CSM_H_Network:ReqHuntBookData(WaitingList)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    local hunterSys = self:GetSubModuleOtherSystem("MonsterHunter")
    local msg = s_CSM_H_FakeData.QueryHuntBook(hunterSys)
    if msg then
      local response = {
        id = _SP.MsgInfo.MsgType.SC_HUNT_BOOK_QUERY_RSP.cmd,
        msg = msg
      }
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_BOOK_QUERY_REQ, {}, false, true, response)
    else
      _SP.Logger.LogError("[Hunt Network] ReqHuntBookData - \230\156\172\229\156\176\230\149\176\230\141\174\232\142\183\229\143\150\229\164\177\232\180\165")
    end
    return nil
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_BOOK_QUERY_REQ, {}, false)
  if WaitingList then
    return WaitingList:RegisterWaitingList("s_CSM_H_Network_ReqHuntBookData")
  end
  return nil
end

function s_CSM_H_Network:ReqHuntBoardData(board_id)
  local req_data = {board_id = board_id}
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    local msg = s_CSM_H_FakeData.QueryBoard(board_id)
    if msg then
      local response = {
        id = _SP.MsgInfo.MsgType.SC_HUNT_BOARD_QUERY_RSP.cmd,
        msg = msg
      }
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_BOARD_QUERY_REQ, req_data, false, true, response)
    else
      _SP.Logger.LogError("[Hunt Network] ReqHuntBoardData - \230\156\172\229\156\176\230\149\176\230\141\174\232\142\183\229\143\150\229\164\177\232\180\165")
    end
    return nil
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_BOARD_QUERY_REQ, req_data, true)
end

function s_CSM_H_Network:ReqAcceptHunt(hunt_id, accept_type, board_id)
  local req_data = {
    hunt_id = hunt_id,
    accept_type = accept_type,
    board_id = board_id or 0
  }
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    local msg = s_CSM_H_FakeData.AcceptHunt(hunt_id, accept_type, board_id)
    if msg then
      local response = {
        id = _SP.MsgInfo.MsgType.SC_HUNT_ACCEPT_RSP.cmd,
        msg = msg
      }
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_ACCEPT_REQ, req_data, false, true, response)
    else
      _SP.Logger.LogError("[Hunt Network] ReqAcceptHunt - \230\156\172\229\156\176\230\149\176\230\141\174\232\142\183\229\143\150\229\164\177\232\180\165")
    end
    return nil
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_ACCEPT_REQ, req_data, true)
end

function s_CSM_H_Network:ReqActivateHunt(hunt_id)
  local req_data = {hunt_id = hunt_id}
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    local msg = s_CSM_H_FakeData.ActivateHunt(hunt_id)
    if msg then
      local response = {
        id = _SP.MsgInfo.MsgType.SC_HUNT_ACTIVATE_RSP.cmd,
        msg = msg
      }
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_ACTIVATE_REQ, req_data, false, true, response)
    else
      _SP.Logger.LogError("[Hunt Network] ReqActivateHunt - \230\156\172\229\156\176\230\149\176\230\141\174\232\142\183\229\143\150\229\164\177\232\180\165")
    end
    return nil
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_ACTIVATE_REQ, req_data, true)
end

function s_CSM_H_Network:ReqGiveUpHunt(hunt_id)
  local req_data = {hunt_id = hunt_id}
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    local msg = s_CSM_H_FakeData.GiveUpHunt(hunt_id)
    if msg then
      local response = {
        id = _SP.MsgInfo.MsgType.SC_HUNT_GIVEUP_RSP.cmd,
        msg = msg
      }
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_GIVEUP_REQ, req_data, false, true, response)
    else
      _SP.Logger.LogError("[Hunt Network] ReqGiveUpHunt - \230\156\172\229\156\176\230\149\176\230\141\174\232\142\183\229\143\150\229\164\177\232\180\165")
    end
    return nil
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_GIVEUP_REQ, req_data, true)
end

function s_CSM_H_Network:ReqSlotSpeedUp(board_id, column_index)
  local req_data = {board_id = board_id, column_index = column_index}
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    local msg = s_CSM_H_FakeData.SlotSpeedUp(board_id, column_index)
    if msg then
      local response = {
        id = _SP.MsgInfo.MsgType.SC_HUNT_BOARD_COLUMN_SPEEDUP_RSP.cmd,
        msg = msg
      }
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_BOARD_COLUMN_SPEEDUP_REQ, req_data, false, true, response)
    else
      _SP.Logger.LogError("[Hunt Network] ReqSlotSpeedUp - \230\156\172\229\156\176\230\149\176\230\141\174\232\142\183\229\143\150\229\164\177\232\180\165")
    end
    return nil
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_BOARD_COLUMN_SPEEDUP_REQ, req_data, true)
end

function s_CSM_H_Network:ReqUnlockNode(hunt_id, stage_id)
  local req_data = {hunt_id = hunt_id, stage_id = stage_id}
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    local hunterSys = self:GetSubModuleOtherSystem("MonsterHunter")
    local hunt_object = hunterSys:_GetHuntObject(hunt_id)
    local msg = s_CSM_H_FakeData.UnlocStage(hunt_id, stage_id, hunt_object)
    if msg then
      local response = {
        id = _SP.MsgInfo.MsgType.SC_HUNT_UNLOCK_STAGE_RSP.cmd,
        msg = msg
      }
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_UNLOCK_STAGE_REQ, req_data, false, true, response)
    else
      _SP.Logger.LogError("[Hunt Network] ReqUnlockNode - \230\156\172\229\156\176\230\149\176\230\141\174\232\142\183\229\143\150\229\164\177\232\180\165")
    end
    return nil
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HUNT_UNLOCK_STAGE_REQ, req_data, true)
end

return s_CSM_H_Network
