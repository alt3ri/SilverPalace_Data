local TempTablePool = {}
TempTablePool.__metatable = false
TempTablePool.__index = TempTablePool

function TempTablePool:__newindex(key, value)
  _SP.Logger.LogWarn("[%s] Can't add new member (key = %s, value = %s) !", self.Name, tostring(key), tostring(value))
end

function TempTablePool:__tostring()
  return string.format("%s(%s)", self.Name, tostring(#self))
end

function TempTablePool.New(name)
  local instance = setmetatable({
    Name = name or "TempTablePool"
  }, TempTablePool)
  return instance
end

function TempTablePool.ResetTable(temp_table)
  for k, _ in pairs(temp_table) do
    temp_table[k] = nil
  end
  return temp_table
end

function TempTablePool:BorrowTempTable(no_log)
  local temp_table
  if #self > 0 then
    temp_table = table.remove(self)
    if not no_log then
      _SP.Logger.LogWithGFrameNumber("[%s] BorrowTempTable: Dequeue %s, Remaining %s", self.Name, tostring(temp_table), tostring(#self))
    end
  else
    temp_table = {}
    if not no_log then
      _SP.Logger.LogWithGFrameNumber("[%s] BorrowTempTable: Create new %s", self.Name, tostring(temp_table))
    end
  end
  return temp_table
end

function TempTablePool:ReturnTempTable(temp_table, no_log)
  if type(temp_table) ~= "table" or temp_table == self then
    return
  end
  rawset(self, #self + 1, TempTablePool.ResetTable(temp_table))
  if not no_log then
    _SP.Logger.LogWithGFrameNumber("[%s] ReturnTempTable: Enqueue %s, Remaining %s", self.Name, tostring(temp_table), tostring(#self))
  end
end

function TempTablePool:RecursiveReturnTempTable(temp_table, no_log)
  if type(temp_table) ~= "table" or temp_table == self then
    return
  end
  for k, v in pairs(temp_table) do
    self:RecursiveReturnTempTable(k, no_log)
    self:RecursiveReturnTempTable(v, no_log)
  end
  self:ReturnTempTable(temp_table, no_log)
end

function TempTablePool:CreateTableSnapshot(source, no_log)
  return _SP.CopyTable(source, self:BorrowTempTable(no_log))
end

function TempTablePool:DestroyTableSnapshot(snapshot, no_log)
  self:ReturnTempTable(snapshot, no_log)
end

function TempTablePool:Clear(no_log)
  if not no_log then
    _SP.Logger.LogWithGFrameNumber("[%s] Clear: %s", self.Name, tostring(#self))
  end
  for i = #self, 1, -1 do
    if not no_log then
      _SP.Logger.LogWithGFrameNumber("[%s] Clear: %s", self.Name, tostring(self[i]))
    end
    rawset(self, i, nil)
  end
end

return TempTablePool
