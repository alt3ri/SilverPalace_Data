local WaitingList = {}

function WaitingList:OnConstruct(LogMark)
  _SP.Logger.LogWithGFrameNumber("WaitingList:OnConstruct LogMark : %s ", tostring(LogMark))
  self.bToCheckCountDown = false
  self.Delegate_OnWaitingListOverCallBack = _SP.DeclarationUtil.LuaDelegate()
  self.LogMark = LogMark
  self.WaitingItemList = {}
  self.RegisteredCount = 0
end

function WaitingList:OnInitialize()
  self.bToCheckCountDown = false
  self.Delegate_OnWaitingListOverCallBack = _SP.DeclarationUtil.LuaDelegate()
  self.WaitingItemList = {}
  self.RegisteredCount = 0
end

function WaitingList:RegisterWaitingList(key)
  _SP.Logger.LogWithGFrameNumber("WaitingList:RegisterWaitingList LogMark : %s key : %s ", tostring(self.LogMark), tostring(key))
  if self.WaitingItemList[key] ~= nil then
    _SP.Logger.LogWarn("WaitingList:RegisterWaitingList LogMark : %s key : %s have register twice", tostring(self.LogMark), tostring(key))
    return nil
  end
  local NewHandle = require("Global/Common/WaitingListHandle"):New()
  NewHandle:OnInitialize(key, self.OnWaitingCountDown, self)
  self.WaitingItemList[key] = NewHandle
  self.RegisteredCount = (self.RegisteredCount or 0) + 1
  return NewHandle
end

function WaitingList:BindCallBack(luaobject, callback, ...)
  self.Delegate_OnWaitingListOverCallBack:Bind(luaobject, callback, ...)
end

function WaitingList:UnBindCallBack()
  self.Delegate_OnWaitingListOverCallBack:UnBind()
end

function WaitingList:StartCheck()
  self.bToCheckCountDown = true
end

function WaitingList:StopCheck()
  self.bToCheckCountDown = false
end

function WaitingList:OnWaitingCountDown(key)
  _SP.Logger.LogWithGFrameNumber("WaitingList:OnWaitingCountDown LogMark : %s key : %s ", tostring(self.LogMark), tostring(key))
  self.WaitingItemList[key] = nil
end

function WaitingList:CheckWaitingListIsEmpty()
  return next(self.WaitingItemList) == nil
end

function WaitingList:CheckAndExecuteWaitingList()
  if self:CheckWaitingListIsEmpty() and self.bToCheckCountDown == true then
    _SP.Logger.LogWithGFrameNumber("WaitingList:CheckAndExecuteWaitingList LogMark : %s success", tostring(self.LogMark))
    self:StopCheck()
    self.Delegate_OnWaitingListOverCallBack:ExecuteIfBind()
  end
end

function WaitingList:CheckIsHaveKey(Key)
  return self.WaitingItemList[Key] ~= nil
end

function WaitingList:EmptyWaitingList()
  self.WaitingItemList = {}
  self.RegisteredCount = 0
end

function WaitingList:GetRegisteredCount()
  return self.RegisteredCount or 0
end

function WaitingList:ToString()
  local str = ""
  for k, v in pairs(self.WaitingItemList) do
    str = str .. k .. "\n"
  end
  return str
end

return _SP.LuaClass(WaitingList)
