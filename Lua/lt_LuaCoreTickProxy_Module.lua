local lt_LuaCoreTickProxy_Module = _SP.MakeClass("Global/GlobalSystem/CoreTicker/lt_LuaCoreTickProxy_Base")
local BaseClass = lt_LuaCoreTickProxy_Module.Super

local function ClearTable(tbl)
  if nil == tbl then
    return
  end
  for k in pairs(tbl) do
    tbl[k] = nil
  end
end

local function GetSubModuleProfileTag(MainModule, SubModuleName)
  if nil == MainModule or nil == SubModuleName then
    return ""
  end
  return ""
end

function lt_LuaCoreTickProxy_Module:ResetTickData(bForce)
  if true ~= bForce and true == self.bIsInTickTurn then
    self.bPendingResetTickData = true
    self.TickPtr = self.TickItemCount + 1
    return
  end
  self:ResetTickData_Inner()
end

function lt_LuaCoreTickProxy_Module:ResetTickData_Inner()
  self.MainModule = nil
  self.bPendingResetTickData = false
  self.SubModuleNameToHandleID = self.SubModuleNameToHandleID or {}
  self.SubModuleNameToLuaObject = self.SubModuleNameToLuaObject or {}
  ClearTable(self.SubModuleNameToHandleID)
  ClearTable(self.SubModuleNameToLuaObject)
  BaseClass.Clear(self)
end

function lt_LuaCoreTickProxy_Module:ResetToMainModule(MainModule)
  if self.bIsInTickTurn == true then
    self.bPendingResetTickData = true
    self.PendingResetMainModule = MainModule
    self.TickPtr = self.TickItemCount + 1
    return
  end
  self:ResetToMainModule_Inner(MainModule)
end

function lt_LuaCoreTickProxy_Module:ResetToMainModule_Inner(MainModule)
  self:ResetTickData_Inner()
  self.MainModule = MainModule
  if nil == MainModule or nil == MainModule.SubModuleListConfig or nil == MainModule.SubModuleListConfig.value then
    return
  end
  for i = 1, #MainModule.SubModuleListConfig.value do
    local TargetSubModuleConfig = MainModule.SubModuleListConfig.value[i]
    local SubModuleName = TargetSubModuleConfig and TargetSubModuleConfig.SubModuleName
    if nil ~= SubModuleName and nil == self.SubModuleNameToHandleID[SubModuleName] then
      local HandleID = self:MakeNewHandleID()
      local TickInfo = {
        HandleID = HandleID,
        MainModule = MainModule,
        SubModuleName = SubModuleName,
        ProfileTag = GetSubModuleProfileTag(MainModule, SubModuleName)
      }
      self:AddTickInfo_Inner(HandleID, TickInfo)
      self.SubModuleNameToHandleID[SubModuleName] = HandleID
    end
  end
end

function lt_LuaCoreTickProxy_Module:FinishCurrentTurn()
  BaseClass.FinishCurrentTurn(self)
  if self.bPendingResetTickData ~= true then
    return
  end
  self.bPendingResetTickData = false
  if self.PendingResetMainModule ~= nil then
    local PendingResetMainModule = self.PendingResetMainModule
    self:ResetToMainModule_Inner(PendingResetMainModule)
    self.PendingResetMainModule = nil
  else
    self:ResetTickData_Inner()
  end
end

function lt_LuaCoreTickProxy_Module:DoTick(TimeStamp, TickInfo)
  local MainModule = TickInfo.MainModule or self.MainModule
  local SubModuleName = TickInfo.SubModuleName
  if nil == MainModule or nil == SubModuleName then
    return
  end
  local SubModule = MainModule:GetSubModule(SubModuleName)
  if nil == SubModule then
    return
  end
  local ProfileTag = TickInfo.ProfileTag or ""
  local TickDeltaTime = BaseClass.GetTickDeltaTime(self, TickInfo, TimeStamp)
  if "" ~= ProfileTag then
    UE.FLuaCpuProfilerTrace.OutputBeginDynamicEvent(ProfileTag)
    SubModule:OnCoreTick_SubModuleBase(TickDeltaTime)
    UE.FLuaCpuProfilerTrace.OutputEndEvent()
  else
    SubModule:OnCoreTick_SubModuleBase(TickDeltaTime)
  end
end

return lt_LuaCoreTickProxy_Module
