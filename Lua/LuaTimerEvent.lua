local LuaTimerEvent = {}
LuaTimerEvent.Timer = 0
LuaTimerEvent.Time = 0
LuaTimerEvent.bStarted = false
LuaTimerEvent.bPause = false

function LuaTimerEvent:Bind(luaobject, callback, ...)
  self.callbackinfo = {
    luaobject = luaobject,
    callback = callback,
    args = table.pack(...)
  }
end

function LuaTimerEvent:UnBind()
  self.callbackinfo = {}
end

function LuaTimerEvent:Start(bLoop, time)
  self.bStarted = true
  self.bLoop = bLoop
  self.bPause = false
  self.Time = time
end

function LuaTimerEvent:Pause()
  self.bPause = true
end

function LuaTimerEvent:IsStart()
  return self.bStarted
end

function LuaTimerEvent:Continue()
  self.bPause = false
end

function LuaTimerEvent:Reset()
  self.Timer = 0
  self.Time = 0
  self.bStarted = false
  self.bPause = false
end

function LuaTimerEvent:TickEvent(DeltaTime)
  if self.bStarted == true and self.bPause == false then
    self.Timer = self.Timer + DeltaTime
    if self.Timer > self.Time then
      self:Execute()
      if true == self.bLoop then
        self.Timer = self.Timer - self.Time
      else
        self:Reset()
      end
      return true
    end
  end
  return false
end

function LuaTimerEvent:Execute(...)
  if self.callbackinfo == nil then
    _SP.Logger.LogWarn("LuaDelegate:Execute this delegate have not binded")
    return
  end
  local callback = self.callbackinfo.callback
  local luaobject = self.callbackinfo.luaobject
  local callargs = table.pack(...)
  local args = self.callbackinfo.args
  if nil ~= args then
    local CallArgCount = callargs.n or #callargs
    local BoundArgCount = args.n or #args
    for i = 1, BoundArgCount do
      callargs[CallArgCount + i] = args[i]
    end
    callargs.n = CallArgCount + BoundArgCount
  end
  if nil == callback or nil == luaobject then
    return
  end
  callback(luaobject, table.unpack(callargs, 1, callargs.n or #callargs))
end

function LuaTimerEvent:GetElapsed()
  return self.Timer
end

function LuaTimerEvent:GetTimerPercent()
  if self.Time > 0 then
    local timer = self.Timer
    if timer > 0 then
      return timer / self.Time
    else
      return 0
    end
  end
  return 0
end

function LuaTimerEvent:GetRemainingTime()
  return self.Time - self.Timer
end

return _SP.LuaClass(LuaTimerEvent)
