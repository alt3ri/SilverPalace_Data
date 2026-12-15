local WaitingListHandle = {}

function WaitingListHandle:OnInitialize(key, Callback, CallbackObject)
  self.HandleKey = key
  self.ToAch = true
  self.Callback = Callback
  self.CallbackObject = CallbackObject
  _SP.Logger.Log("WaitingListHandle:OnInitialize key : " .. tostring(self.HandleKey))
end

function WaitingListHandle:OnWaitingOver()
  _SP.Logger.Log("WaitingListHandle:OnWaitingOver key : " .. tostring(self.HandleKey))
  if not self.ToAch then
    _SP.Logger.LogWarn("WaitingListHandle:OnWaitingOver key :  " .. tostring(self.HandleKey) .. " It Get Twice")
    return
  end
  if self.Callback ~= nil and nil ~= self.CallbackObject and type(self.Callback) == "function" and type(self.CallbackObject) == "table" then
    self.Callback(self.CallbackObject, self.HandleKey)
  else
    _SP.Logger.LogWarn("WaitingListHandle:OnWaitingOver call back error")
  end
  self.ToAch = false
end

return _SP.LuaClass(WaitingListHandle)
