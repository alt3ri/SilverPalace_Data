local lt_LuaCoreTickProxy_Base = {}
local TickHandleID = 0

local function ClearTable(tbl)
  if nil == tbl then
    return
  end
  for k in pairs(tbl) do
    tbl[k] = nil
  end
end

function lt_LuaCoreTickProxy_Base:OnConstruct(TimeBudget, MaxFrameCount, ProfilerMode, LogName, bResetHandleID)
  if true == bResetHandleID then
    TickHandleID = 0
  end
  self.TimeBudget = TimeBudget
  self.MaxFrameCount = MaxFrameCount
  self.PendingTimeBudget = nil
  self.PendingMaxFrameCount = nil
  self.ProfilerMode = ProfilerMode or "Core"
  self.LogName = LogName or "LuaCoreTicker"
  self.CurrentTimeStamp = nil
  self.TickItemCount = 0
  self.TickInfoTbl = {}
  self.TickInfoByHandle = {}
  self.TickInfoIndexByHandle = {}
  self.PendingRegister = {}
  self.PendingUnregister = {}
  self.PendingUnRegisterKeys = {}
  self.bIsInTickTurn = false
  self.TickPtr = 0
  self.CurTickFrame = 0
end

function lt_LuaCoreTickProxy_Base:MakeNewHandleID()
  TickHandleID = TickHandleID + 1
  return TickHandleID
end

function lt_LuaCoreTickProxy_Base:SetBudgetInfo(NewTimeBudget, NewMaxFrameCount)
  if self.bIsInTickTurn == true then
    self.PendingTimeBudget = NewTimeBudget
    self.PendingMaxFrameCount = NewMaxFrameCount
    return
  end
  self.TimeBudget = NewTimeBudget
  self.MaxFrameCount = NewMaxFrameCount
end

function lt_LuaCoreTickProxy_Base:ApplyPendingBudgetInfo()
  if self.PendingTimeBudget == nil or nil == self.PendingMaxFrameCount then
    return
  end
  self.TimeBudget = self.PendingTimeBudget
  self.MaxFrameCount = self.PendingMaxFrameCount
  self.PendingTimeBudget = nil
  self.PendingMaxFrameCount = nil
end

function lt_LuaCoreTickProxy_Base:UpdateCurrentTimeStamp(TimeStamp)
  local NewTimeStamp = tonumber(TimeStamp)
  if nil == NewTimeStamp then
    return self.CurrentTimeStamp
  end
  self.CurrentTimeStamp = NewTimeStamp
  return NewTimeStamp
end

function lt_LuaCoreTickProxy_Base:GetTickDeltaTime(TickInfo, TimeStamp)
  if nil == TickInfo then
    return 0
  end
  local CurrentTimeStamp = TimeStamp or self.CurrentTimeStamp
  if nil == CurrentTimeStamp then
    return 0
  end
  local LastTickTime = TickInfo.LastTickTime
  TickInfo.LastTickTime = CurrentTimeStamp
  if nil == LastTickTime then
    return 0
  end
  local DeltaTime = CurrentTimeStamp - LastTickTime
  if DeltaTime < 0 then
    return 0
  end
  return DeltaTime
end

function lt_LuaCoreTickProxy_Base:GetTickInfo(HandleID)
  if nil == HandleID then
    return nil
  end
  return self.TickInfoByHandle[HandleID] or self.PendingRegister[HandleID]
end

function lt_LuaCoreTickProxy_Base:AddTickInfo(TableRef, Callback, ProfileTag, CallerFileName)
  if self.TickInfoTbl == nil or nil == TableRef then
    _SP.Logger.LogError(self.LogName .. ":AddTickInfo TickInfoTbl is not valid")
    return
  end
  local RetID = self:MakeNewHandleID()
  if type(Callback) ~= "function" then
    _SP.Logger.LogError(self.LogName .. ":AddTickInfo Callback is not valid")
    return
  end
  local TickInfo = {
    HandleID = RetID,
    TableRef = TableRef,
    Callback = Callback,
    ProfileTag = ProfileTag or ""
  }
  if self.bIsInTickTurn == true then
    self.PendingRegister[RetID] = TickInfo
  else
    self:AddTickInfo_Inner(RetID, TickInfo)
  end
  return RetID
end

function lt_LuaCoreTickProxy_Base:AddTickInfo_Inner(HandleID, TickInfo)
  if nil == HandleID or nil == TickInfo then
    return false
  end
  if nil ~= self.TickInfoByHandle[HandleID] then
    _SP.Logger.LogWarn(self.LogName .. ":AddTickInfo_Inner HandleID : " .. tostring(HandleID) .. " is already registered")
    return false
  end
  TickInfo.HandleID = HandleID
  if nil == TickInfo.LastTickTime then
    TickInfo.LastTickTime = self.CurrentTimeStamp
  end
  local NewIndex = #self.TickInfoTbl + 1
  self.TickInfoTbl[NewIndex] = TickInfo
  self.TickInfoByHandle[HandleID] = TickInfo
  self.TickInfoIndexByHandle[HandleID] = NewIndex
  self.TickItemCount = self.TickItemCount + 1
  return true
end

function lt_LuaCoreTickProxy_Base:RemoveTickInfo(HandleID, CallerFileName)
  if self.TickInfoTbl == nil then
    _SP.Logger.LogError(self.LogName .. ":RemoveTickInfo TickInfoTbl is not valid")
    return false
  end
  local Entry = self:GetTickInfo(HandleID)
  if nil == HandleID or nil == Entry then
    _SP.Logger.LogWarn(self.LogName .. ":RemoveTickInfo TickInfoTbl ID : " .. tostring(HandleID) .. " is not valid")
    return false
  end
  if self.bIsInTickTurn == true then
    self.PendingUnregister[HandleID] = true
    return true
  end
  self.PendingRegister[HandleID] = nil
  self.PendingUnregister[HandleID] = nil
  return self:RemoveTickInfo_Inner(HandleID)
end

function lt_LuaCoreTickProxy_Base:RemoveTickInfo_Inner(HandleID)
  if nil == HandleID then
    return false
  end
  if nil ~= self.PendingRegister[HandleID] then
    self.PendingRegister[HandleID] = nil
    return true
  end
  local TickIndex = self.TickInfoIndexByHandle[HandleID]
  if nil == TickIndex then
    return false
  end
  table.remove(self.TickInfoTbl, TickIndex)
  self.TickInfoByHandle[HandleID] = nil
  self.TickInfoIndexByHandle[HandleID] = nil
  self.TickItemCount = math.max(self.TickItemCount - 1, 0)
  for i = TickIndex, #self.TickInfoTbl do
    local TickInfo = self.TickInfoTbl[i]
    if nil ~= TickInfo and nil ~= TickInfo.HandleID then
      self.TickInfoIndexByHandle[TickInfo.HandleID] = i
    end
  end
  return true
end

function lt_LuaCoreTickProxy_Base:FlushPendingChange()
  if next(self.PendingUnregister) ~= nil then
    if nil ~= next(self.PendingUnRegisterKeys) then
      _SP.Logger.LogError(self.LogName .. ":FlushPendingChange PendingUnRegisterKeys is not empty")
      ClearTable(self.PendingUnRegisterKeys)
    end
    local n = 0
    for k in pairs(self.PendingUnregister) do
      n = n + 1
      self.PendingUnRegisterKeys[n] = k
    end
    for i = 1, n do
      local k = self.PendingUnRegisterKeys[i]
      self:RemoveTickInfo_Inner(k)
      self.PendingRegister[k] = nil
      self.PendingUnregister[k] = nil
      self.PendingUnRegisterKeys[i] = nil
    end
  end
  for k, v in pairs(self.PendingRegister) do
    if not self.PendingUnregister[k] then
      self:AddTickInfo_Inner(k, v)
    end
    self.PendingRegister[k] = nil
  end
end

function lt_LuaCoreTickProxy_Base:OnCoreTick(TimeStamp)
  local CurrentTimeStamp = self:UpdateCurrentTimeStamp(TimeStamp)
  if self.TickInfoTbl == nil then
    _SP.Logger.LogError(self.LogName .. ":OnCoreTick TickInfoTbl is not valid")
  else
    if self.bIsInTickTurn == false then
      self:FlushPendingChange()
      self:ApplyPendingBudgetInfo()
      if self.TickItemCount > 0 then
        self:PrepareNextTurn()
      end
    end
    if self.bIsInTickTurn == true then
      local StartSec = _SP.socket.uptime_gettime()
      local CostTime = 0
      self.CurTickFrame = self.CurTickFrame + 1
      local bFullPass = self.CurTickFrame >= self.MaxFrameCount
      while self.TickPtr <= self.TickItemCount and (bFullPass or CostTime < self.TimeBudget) do
        local TickInfo = self.TickInfoTbl[self.TickPtr]
        self.TickPtr = self.TickPtr + 1
        if nil ~= TickInfo and not self.PendingUnregister[TickInfo.HandleID] then
          self:DoTick(CurrentTimeStamp, TickInfo)
        end
        if false == bFullPass then
          local CurSec = _SP.socket.uptime_gettime()
          CostTime = (CurSec - StartSec) * 1000
        end
      end
    end
    if self.bIsInTickTurn == true and self.TickPtr > self.TickItemCount then
      self:FinishCurrentTurn()
    end
  end
end

function lt_LuaCoreTickProxy_Base:DoTick(TimeStamp, TickInfo)
  local TableRef = TickInfo.TableRef
  local Callback = TickInfo.Callback
  if nil == TableRef or nil == Callback then
    return
  end
  local ProfileTag = TickInfo.ProfileTag or ""
  local TickDeltaTime = self:GetTickDeltaTime(TickInfo, TimeStamp)
  if self.ProfilerMode == "Fast" then
    Callback(TableRef, TickDeltaTime)
  else
    local bHasProfileEvent = false
    if "" ~= ProfileTag then
      UE.FLuaCpuProfilerTrace.OutputBeginDynamicEvent(ProfileTag)
      bHasProfileEvent = true
    end
    Callback(TableRef, TickDeltaTime)
    if bHasProfileEvent then
      UE.FLuaCpuProfilerTrace.OutputEndEvent()
    end
  end
end

function lt_LuaCoreTickProxy_Base:PrepareNextTurn()
  self.bIsInTickTurn = true
  self:ResetTickInfo()
end

function lt_LuaCoreTickProxy_Base:FinishCurrentTurn()
  self.bIsInTickTurn = false
  self.TickPtr = 0
  self.CurTickFrame = 0
  self:FlushPendingChange()
  self:ApplyPendingBudgetInfo()
end

function lt_LuaCoreTickProxy_Base:ResetTickInfo()
  self.TickPtr = 1
end

function lt_LuaCoreTickProxy_Base:Clear()
  self.bIsInTickTurn = false
  self.TickPtr = 0
  self.CurTickFrame = 0
  self.TickItemCount = 0
  self.PendingTimeBudget = nil
  self.PendingMaxFrameCount = nil
  ClearTable(self.TickInfoTbl)
  ClearTable(self.TickInfoByHandle)
  ClearTable(self.TickInfoIndexByHandle)
  ClearTable(self.PendingRegister)
  ClearTable(self.PendingUnregister)
  ClearTable(self.PendingUnRegisterKeys)
end

return lt_LuaCoreTickProxy_Base
