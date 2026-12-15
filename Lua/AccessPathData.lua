local AccessPathData = {}
AccessPathData.__metatable = false
AccessPathData.__index = AccessPathData

function AccessPathData:__newindex(key, value)
  _SP.Logger.LogWarn("[AccessPathData] Can't add new member (key = %s) !", tostring(key))
end

function AccessPathData.New(system)
  return setmetatable({
    _system = system,
    Title = "",
    OuterTitle = "",
    Order = 0,
    JumpID = 0,
    JumpLockedPerformance = _SP.DataManager.DataEnumTypeConfig.AccessJumpLockedPerformance.None,
    UnlockConditionID = 0
  }, AccessPathData)
end

function AccessPathData:HasJump()
  return self.JumpCallback ~= nil or self.JumpID > 0
end

function AccessPathData:CanJump()
  if self.JumpCallback ~= nil then
    return true
  end
  if self.JumpID <= 0 then
    return false
  end
  return _SP.SystemFunctionController:CanExecuteSystemJump(self.JumpID)
end

function AccessPathData:IsJumpValid()
  if self.JumpCallback ~= nil then
    return true
  end
  return self.JumpID > 0 and _SP.SystemFunctionController:IsSystemJumpValid(self.JumpID)
end

function AccessPathData:IsJumpUnlocked()
  if self.JumpCallback ~= nil then
    return true
  end
  return self.JumpID > 0 and _SP.SystemFunctionController:IsSystemJumpUnlock(self.JumpID)
end

function AccessPathData:ExecuteJump(jump_extra_params)
  if self.JumpCallback ~= nil then
    return self.JumpCallback(self.JumpParams, self)
  end
  if self.JumpID > 0 then
    return _SP.SystemFunctionController:ExecuteSystemJump(self.JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, nil, jump_extra_params)
  end
  _SP.Logger.LogWarn("[AccessPathData] ExecuteJump called without valid jump")
  return nil
end

function AccessPathData:HasUnlockCondition()
  return self.UnlockConditionCallback ~= nil or self.UnlockConditionID > 0
end

function AccessPathData:IsUnlockConditionReached()
  if self.UnlockConditionCallback ~= nil then
    return self.UnlockConditionCallback(self.UnlockConditionParams, self)
  end
  if self.UnlockConditionID <= 0 then
    return false
  end
  local global_event_module = self._system:GetOtherSubModule("GlobalEvent")
  if nil == global_event_module then
    _SP.Logger.LogWarn("s_CSM_AP_Data:IsUnlockConditionReached: GlobalEvent module not found")
    return false
  end
  return global_event_module:IsUnlockConditionReached(self.UnlockConditionID)
end

return AccessPathData
