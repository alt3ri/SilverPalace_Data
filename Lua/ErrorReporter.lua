function _SP.OnErrorExecute(...)
  local calltbl = {
    ...
  }
  local CallStack = ""
  UE.ULogVerbosityExt.Get():SaveLogInfo(calltbl[1] .. "\n" .. CallStack, 0)
end
