local AccessPathData = require("Module/CommonSubModule/SubModule_AccessPath/Data/AccessPathData")
local TempTablePool = require("Util/BusinessUtil/TempTablePool")
local s_CSM_AP_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AP_Data:OnConstruct(waitingList)
  self.TempTablePool = TempTablePool.New("AccessPath")
end

function s_CSM_AP_Data:OnInitialize(waitingList)
end

function s_CSM_AP_Data:OnActive()
end

function s_CSM_AP_Data:OnClear(waitingList)
end

function s_CSM_AP_Data:OnUnInitialize()
  self.TempTablePool:Clear(true)
end

function s_CSM_AP_Data:GetAccessPathConfig(id, try)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AccessPathTable, id)
  if nil == row and not try then
    _SP.Logger.LogCfgError("C_AccessPathTable", id, nil, "AccessPath config not found")
  end
  return row
end

function s_CSM_AP_Data:GetSystemJumpConfig(id, try)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SystemJumpTable, id)
  if nil == row and not try then
    _SP.Logger.LogCfgError("C_SystemJumpTable", id, nil, "System jump config not found")
  end
  return row
end

function s_CSM_AP_Data:GetUnlockConditionConfig(id, try)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockConditionTable, id)
  if nil == row and not try then
    _SP.Logger.LogCfgError("P_UnlockConditionTable", id, nil, "Unlock condition config not found")
  end
  return row
end

function s_CSM_AP_Data._Trans(trans_index)
  if type(trans_index) ~= "number" or trans_index <= 0 then
    return nil
  end
  local text = _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
  if nil == text then
    return string.format("Unknown trans index %d", trans_index)
  end
  return text
end

function s_CSM_AP_Data:_FormatText(text, params)
  if type(params) == "table" and #params > 0 then
    return _SP.LocalizeUtil.FormatText(text, table.unpack(params))
  end
  return text
end

function s_CSM_AP_Data:_ResolveTitle(param, try)
  local title = s_CSM_AP_Data._Trans(param.Title)
  if nil ~= title then
    title = self:_FormatText(title, param.TitleParams)
  end
  if nil == title and param.UnlockConditionID and param.UnlockConditionID > 0 then
    local global_event_module = self.ParentSubModule:GetOtherSubModule("GlobalEvent")
    if nil ~= global_event_module then
      local trans_id, params = global_event_module:GetUnlockConditionUnFinishDesc(param.UnlockConditionID, true)
      title = s_CSM_AP_Data._Trans(trans_id)
      if nil ~= title then
        title = self:_FormatText(title, params)
      end
    end
  end
  if nil == title and param.JumpID and param.JumpID > 0 then
    local jump_cfg = self:GetSystemJumpConfig(param.JumpID, true)
    title = jump_cfg and s_CSM_AP_Data._Trans(jump_cfg.Desc) or nil
  end
  if nil == title and not try then
    _SP.Logger.LogWarn("s_CSM_AP_Data:_ResolveTitle: failed to resolve title by param = %s", _SP.TableToString(param, 1))
  end
  return title
end

function s_CSM_AP_Data:_ResolveOuterTitle(param)
  if param.OuterTitle == nil then
    return nil
  end
  local outer_title = s_CSM_AP_Data._Trans(param.OuterTitle)
  return outer_title and self:_FormatText(outer_title, param.OuterTitleParams) or nil
end

function s_CSM_AP_Data:_BuildAccessPathData(param)
  local title = self:_ResolveTitle(param)
  if nil == title then
    return nil
  end
  local data = AccessPathData.New(self)
  data.Title = title
  data.OuterTitle = self:_ResolveOuterTitle(param) or title
  data.JumpID = param.JumpID or data.JumpID
  data.JumpLockedPerformance = param.JumpLockedPerformance or data.JumpLockedPerformance
  data.UnlockConditionID = param.UnlockConditionID or data.UnlockConditionID
  if nil ~= param.JumpCallback then
    rawset(data, "JumpParams", param.JumpParams)
    rawset(data, "JumpCallback", param.JumpCallback)
  end
  if nil ~= param.UnlockConditionCallback then
    rawset(data, "UnlockConditionParams", param.UnlockConditionParams)
    rawset(data, "UnlockConditionCallback", param.UnlockConditionCallback)
  end
  return data
end

function s_CSM_AP_Data:BuildAccessPathDataList(params, out_list)
  local result = out_list or {}
  local entries = self.TempTablePool:BorrowTempTable(true)
  for index, id_or_param in ipairs(params or {}) do
    local row
    local _type = type(id_or_param)
    if "number" == _type then
      row = self:GetAccessPathConfig(id_or_param, false)
    elseif "table" == _type then
      row = id_or_param
    end
    if nil ~= row then
      local data = self:_BuildAccessPathData(row)
      if data then
        local entry = self.TempTablePool:BorrowTempTable(true)
        entry.data = data
        entry.index = index
        entry.explicit = nil ~= row.Order
        entry.order = row.Order or index
        entry.unlock_order = data:HasUnlockCondition() and data:IsUnlockConditionReached() and 1 or 0
        entries[#entries + 1] = entry
      end
    end
  end
  table.sort(entries, function(left, right)
    if left.unlock_order ~= right.unlock_order then
      return left.unlock_order < right.unlock_order
    end
    if left.order ~= right.order then
      return left.order < right.order
    end
    if left.explicit ~= right.explicit then
      return left.explicit
    end
    return left.index < right.index
  end)
  for index, entry in ipairs(entries) do
    entry.data.Order = index
    result[#result + 1] = entry.data
    self.TempTablePool:ReturnTempTable(entry, true)
  end
  self.TempTablePool:ReturnTempTable(entries, true)
  return result
end

function s_CSM_AP_Data:GetAccessPathTitle(id, try)
  local row = self:GetAccessPathConfig(id, try)
  return row and self:_ResolveTitle(row, try) or nil
end

function s_CSM_AP_Data:GetAccessPathOuterTitle(id, try)
  local row = self:GetAccessPathConfig(id, try)
  return row and (self:_ResolveOuterTitle(row) or self:_ResolveTitle(row, try)) or nil
end

function s_CSM_AP_Data:GetAccessPathOuterTitleByParams(params)
  local global_event_module = self.ParentSubModule:GetOtherSubModule("GlobalEvent")
  local entries = self.TempTablePool:BorrowTempTable(true)
  for index, id_or_param in ipairs(params or {}) do
    local row
    local _type = type(id_or_param)
    if "number" == _type then
      row = self:GetAccessPathConfig(id_or_param, false)
    elseif "table" == _type then
      row = id_or_param
    end
    if row then
      local entry = self.TempTablePool:BorrowTempTable(true)
      entry.row = row
      entry.index = index
      entry.explicit = row.Order ~= nil
      entry.order = row.Order or index
      local is_unlocked = false
      if nil ~= row.UnlockConditionCallback then
        is_unlocked = row.UnlockConditionCallback(row.UnlockConditionParams)
      elseif nil ~= row.UnlockConditionID and row.UnlockConditionID > 0 then
        is_unlocked = nil ~= global_event_module and global_event_module:IsUnlockConditionReached(row.UnlockConditionID)
      end
      entry.unlock_order = is_unlocked and 1 or 0
      entries[#entries + 1] = entry
    end
  end
  table.sort(entries, function(left, right)
    if left.unlock_order ~= right.unlock_order then
      return left.unlock_order < right.unlock_order
    end
    if left.order ~= right.order then
      return left.order < right.order
    end
    if left.explicit ~= right.explicit then
      return left.explicit
    end
    return left.index < right.index
  end)
  local row = entries[1] and entries[1].row
  local title = row and self:_ResolveTitle(row)
  local result = title and (self:_ResolveOuterTitle(row) or title) or nil
  for _, entry in ipairs(entries) do
    self.TempTablePool:ReturnTempTable(entry, true)
  end
  self.TempTablePool:ReturnTempTable(entries, true)
  return result
end

function s_CSM_AP_Data:IsAccessPathValid(id)
  return self:GetAccessPathTitle(id, true) ~= nil
end

function s_CSM_AP_Data:CanAccessPathJump(id)
  local row = self:GetAccessPathConfig(id, true)
  return row and row.JumpID and row.JumpID > 0 and _SP.SystemFunctionController:CanExecuteSystemJump(row.JumpID)
end

function s_CSM_AP_Data:IsAccessPathJumpUnlocked(id)
  local row = self:GetAccessPathConfig(id, true)
  return row and row.JumpID and row.JumpID > 0 and _SP.SystemFunctionController:IsSystemJumpUnlock(row.JumpID)
end

function s_CSM_AP_Data:GetAccessPathJumpLockedPerformance(id)
  local row = self:GetAccessPathConfig(id, true)
  if not (row and row.JumpID) or row.JumpID <= 0 then
    return _SP.DataManager.DataEnumTypeConfig.AccessJumpLockedPerformance.None
  end
  return _SP.SystemFunctionController:IsSystemJumpUnlock(row.JumpID) and _SP.DataManager.DataEnumTypeConfig.AccessJumpLockedPerformance.None or row.JumpLockedPerformance or _SP.DataManager.DataEnumTypeConfig.AccessJumpLockedPerformance.None
end

function s_CSM_AP_Data:IsAccessPathUnlockConditionReached(id)
  local row = self:GetAccessPathConfig(id, true)
  if nil == row then
    return true
  end
  if nil == row.UnlockConditionID or row.UnlockConditionID <= 0 then
    return true
  end
  local global_event_module = self.ParentSubModule:GetOtherSubModule("GlobalEvent")
  if nil == global_event_module then
    _SP.Logger.LogWarn("s_CSM_AP_Data:IsUnlockConditionReached: GlobalEvent module not found")
    return false
  end
  return global_event_module:IsUnlockConditionReached(row.UnlockConditionID)
end

function s_CSM_AP_Data:ExecuteAccessPathJump(id)
  local row = self:GetAccessPathConfig(id, true)
  if nil == row or nil == row.JumpID or row.JumpID <= 0 then
    return nil
  end
  return _SP.SystemFunctionController:ExecuteSystemJump(row.JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

return s_CSM_AP_Data
