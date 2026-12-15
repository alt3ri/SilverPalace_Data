local lt_H_D_HuntTarget_OnBoard = {}
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function lt_H_D_HuntTarget_OnBoard:OnConstruct(HuntBoard)
  _SP.Logger.LogFormat("[HuntTarget_OnBoard] OnConstruct - board_id: %s", HuntBoard.board_id or 0)
  self._board_id = HuntBoard.board_id or 0
  self._speed_up_count = HuntBoard.speed_up_count or 0
  self:_LoadRefreshCostConfig()
  self._columns = {}
  if HuntBoard.columns then
    _SP.Logger.LogFormat("[HuntTarget_OnBoard] OnConstruct - \229\136\157\229\167\139\229\140\150\230\160\143\228\189\141\230\149\176\233\135\143: %s", #HuntBoard.columns)
    for i, column in ipairs(HuntBoard.columns) do
      self._columns[column.column_index] = {
        column_index = column.column_index,
        hunt_id = column.hunt_id or 0,
        status = column.status or 0,
        refresh_time = column.refresh_time or 0
      }
      _SP.Logger.LogFormat("[HuntTarget_OnBoard]   \230\160\143\228\189\141[%s]: column_index=%s, hunt_id=%s, status=%s, refresh_time=%s", i, column.column_index, column.hunt_id or 0, column.status or 0, column.refresh_time or 0)
    end
  end
  _SP.Logger.LogFormat("[HuntTarget_OnBoard] OnConstruct - \229\174\140\230\136\144\229\136\157\229\167\139\229\140\150")
end

function lt_H_D_HuntTarget_OnBoard:_LoadRefreshCostConfig()
  local HuntRefreshCostConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntRefreshCostConfigTable)
  if not HuntRefreshCostConfig then
    _SP.Logger.LogCfgError("P_HuntRefreshCostConfigTable", nil, nil, "[HuntTarget_OnBoard] _LoadRefreshCostConfig failed - unable to load HuntRefreshCostConfigTable")
    self.MaxRefreshTimes = 5
    return
  end
  local max_refresh_times = 0
  for _, cost_cfg in pairs(HuntRefreshCostConfig) do
    max_refresh_times = math.max(max_refresh_times, cost_cfg.ID)
  end
  self.MaxRefreshTimes = max_refresh_times or 5
end

function lt_H_D_HuntTarget_OnBoard:GetBoardID()
  return self._board_id
end

function lt_H_D_HuntTarget_OnBoard:GetSlot(column_index)
  return self._columns[column_index]
end

function lt_H_D_HuntTarget_OnBoard:GetAllSlots()
  return self._columns
end

function lt_H_D_HuntTarget_OnBoard:GetSlotList()
  local list = {}
  for _, column in pairs(self._columns) do
    table.insert(list, column)
  end
  table.sort(list, function(a, b)
    return a.column_index < b.column_index
  end)
  return list
end

function lt_H_D_HuntTarget_OnBoard:GetSpeedUpCount()
  return self._speed_up_count
end

function lt_H_D_HuntTarget_OnBoard:UpdateSlot(slot)
  if slot then
    local old_slot = self._columns[slot.column_index]
    _SP.Logger.LogFormat("[HuntTarget_OnBoard] UpdateSlot - board_id: %s, column_index: %s", self._board_id, slot.column_index)
    _SP.Logger.LogFormat("[HuntTarget_OnBoard]   \230\150\176\230\149\176\230\141\174: hunt_id=%s, status=%s, refresh_time=%s", slot.hunt_id or 0, slot.status or 0, slot.refresh_time or 0)
    if old_slot then
      _SP.Logger.LogFormat("[HuntTarget_OnBoard]   \230\151\167\230\149\176\230\141\174: hunt_id=%s, status=%s, refresh_time=%s", old_slot.hunt_id, old_slot.status, old_slot.refresh_time)
    else
      _SP.Logger.LogFormat("[HuntTarget_OnBoard]   \230\151\167\230\149\176\230\141\174: \230\151\160 (\230\150\176\229\162\158\230\160\143\228\189\141)")
    end
    self._columns[slot.column_index] = {
      column_index = slot.column_index,
      hunt_id = slot.hunt_id or 0,
      status = slot.status or 0,
      refresh_time = slot.refresh_time or 0
    }
  end
end

function lt_H_D_HuntTarget_OnBoard:OnHuntSlotSpeedUp()
  self._speed_up_count = math.min(self._speed_up_count + 1, self.MaxRefreshTimes or 5)
end

function lt_H_D_HuntTarget_OnBoard:RemoveSlot(column_index)
  _SP.Logger.LogFormat("[HuntTarget_OnBoard] RemoveSlot - board_id: %s, column_index: %s", self._board_id, column_index)
  if self._columns[column_index] then
    _SP.Logger.LogFormat("[HuntTarget_OnBoard]   \231\167\187\233\153\164\230\160\143\228\189\141: hunt_id=%s, status=%s", self._columns[column_index].hunt_id, self._columns[column_index].status)
  end
  self._columns[column_index] = nil
end

function lt_H_D_HuntTarget_OnBoard:IsSlotAvailable(slot_index)
  local slot = self._columns[slot_index]
  return slot and slot.status == ProtoCommMacroEnum.EnmHuntBoardColumnStatus.ENM_HUNT_BOARD_COLUMN_AVAILABLE
end

function lt_H_D_HuntTarget_OnBoard:IsSlotWaitingRefresh(slot_index)
  local slot = self._columns[slot_index]
  return slot and slot.status == ProtoCommMacroEnum.EnmHuntBoardColumnStatus.ENM_HUNT_BOARD_COLUMN_WAIT_REFRESH
end

function lt_H_D_HuntTarget_OnBoard:IsSlotEmpty(slot_index)
  local slot = self._columns[slot_index]
  return slot and slot.status == ProtoCommMacroEnum.EnmHuntBoardColumnStatus.ENM_HUNT_BOARD_COLUMN_EMPTY
end

function lt_H_D_HuntTarget_OnBoard:GetSlotHuntID(slot_index)
  local slot = self._columns[slot_index]
  return slot and slot.hunt_id or 0
end

function lt_H_D_HuntTarget_OnBoard:GetSlotRefreshTime(slot_index)
  local slot = self._columns[slot_index]
  return slot and slot.refresh_time or 0
end

function lt_H_D_HuntTarget_OnBoard:GetSlotRemainingTime(slot_index, current_time)
  local slot = self._columns[slot_index]
  if not slot or 0 == slot.refresh_time then
    return 0
  end
  local remaining = slot.refresh_time - (current_time or os.time())
  return remaining > 0 and remaining or 0
end

function lt_H_D_HuntTarget_OnBoard:GetAvailableSlotCount()
  local count = 0
  for _, slot in pairs(self._columns) do
    if slot.status == ProtoCommMacroEnum.EnmHuntBoardColumnStatus.ENM_HUNT_BOARD_COLUMN_AVAILABLE then
      count = count + 1
    end
  end
  return count
end

function lt_H_D_HuntTarget_OnBoard:GetSlotCount()
  local count = 0
  for _ in pairs(self._columns) do
    count = count + 1
  end
  return count
end

function lt_H_D_HuntTarget_OnBoard:Clear()
  _SP.Logger.LogFormat("[HuntTarget_OnBoard] Clear - \230\184\133\231\169\186\229\145\138\231\164\186\230\157\191\230\149\176\230\141\174, board_id: %s", self._board_id)
  self._board_id = 0
  self._speed_up_count = 0
  self._columns = {}
end

return _SP.LuaClass(lt_H_D_HuntTarget_OnBoard)
