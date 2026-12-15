local UILongPresser = {}

function UILongPresser:OnConstruct(SourceFileName, DefaultClickInterval)
  self.SourceFileName = tostring(SourceFileName)
  self.DefaultClickInterval = _SP.SetDefault(tonumber(DefaultClickInterval), 0.2)
  self.InputLogicKey2Enable = {}
  self.InputLogicKey2ClickInterval = {}
  self.InputLogicKey2PressedTime = {}
  self.InputLogicKey2CallbackInfo = {}
  self.MutexInputLogicKeyList = {}
  self.InputLogicKey2IsConfig = {}
  self.InputLogicKey2EnableTime = {}
  self.NextHandleID = 0
end

function UILongPresser:UnInit()
  self.SourceFileName = nil
  self.DefaultClickInterval = nil
  self.InputLogicKey2Enable = nil
  self.InputLogicKey2ClickInterval = nil
  self.InputLogicKey2PressedTime = nil
  self.InputLogicKey2CallbackInfo = nil
  self.MutexInputLogicKeyList = nil
  self.InputLogicKey2IsConfig = nil
  self.InputLogicKey2EnableTime = nil
  self.NextHandleID = 0
  if self.OnLongPresserCheckTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnLongPresserCheckTickHandle)
    self.OnLongPresserCheckTickHandle = nil
  end
end

function UILongPresser:ConfigLongPress(InputLogicKey, ClickInterval, LuaObject, Callback, ...)
  InputLogicKey = _SP.SetDefault(tonumber(InputLogicKey), -1)
  ClickInterval = _SP.SetDefault(tonumber(ClickInterval), self.DefaultClickInterval)
  if _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.InputLogicKey, InputLogicKey) == nil then
    _SP.Logger.LogWarn("[UILongPresser]EnableLongPress InputLogicKey:%s not found Please check _SP.DataManager.DataEnumTypeConfig.InputLogicKey\239\188\140 SourceFileName:%s", tostring(InputLogicKey), self.SourceFileName)
    return
  end
  if type(LuaObject) ~= "table" then
    _SP.Logger.LogWarn("UILongPresser:EnableLongPress LuaObject is not a table")
    return
  end
  if type(Callback) ~= "function" then
    _SP.Logger.LogWarn("UILongPresser:EnableLongPress Callback is not a function")
    return
  end
  local CallbackInfo = {
    LuaObject = LuaObject,
    Callback = Callback,
    Args = {
      ...
    }
  }
  self.InputLogicKey2ClickInterval[InputLogicKey] = ClickInterval
  self.InputLogicKey2PressedTime[InputLogicKey] = 0
  self.InputLogicKey2CallbackInfo[InputLogicKey] = CallbackInfo
  self.InputLogicKey2IsConfig[InputLogicKey] = true
end

function UILongPresser:EnableLongPress(InputLogicKey)
  _SP.Logger.LogWarn("[UILongPresser]EnableLongPress InputLogicKey:%s SourceFileName:%s", tostring(InputLogicKey), self.SourceFileName)
  InputLogicKey = _SP.SetDefault(tonumber(InputLogicKey), -1)
  if not self.InputLogicKey2IsConfig[InputLogicKey] then
    _SP.Logger.LogWarn("[UILongPresser]EnableLongPress InputLogicKey:%s not in self.InputLogicKey2IsConfig. Please use UILongPresser:ConfigLongPress(InputLogicKey) first\239\188\140SourceFileName:%s", tostring(InputLogicKey), self.SourceFileName)
    return
  end
  self:_TryChangeLongPressState(InputLogicKey, true)
end

function UILongPresser:DisableLongPress(InputLogicKey)
  _SP.Logger.LogWarn("[UILongPresser]DisableLongPress InputLogicKey:%s SourceFileName:%s", tostring(InputLogicKey), self.SourceFileName)
  InputLogicKey = _SP.SetDefault(tonumber(InputLogicKey), -1)
  if not self.InputLogicKey2IsConfig[InputLogicKey] then
    _SP.Logger.LogWarn("[UILongPresser]DisableLongPress InputLogicKey:%s not in self.InputLogicKey2IsConfig. Please use UILongPresser:ConfigLongPress(InputLogicKey) first\239\188\140SourceFileName:%s", tostring(InputLogicKey), self.SourceFileName)
    return
  end
  self:_TryChangeLongPressState(InputLogicKey, false)
end

function UILongPresser:AddMutexInputLogic(InputLogicKey1, InputLogicKey2)
  InputLogicKey1 = _SP.SetDefault(tonumber(InputLogicKey1), -1)
  InputLogicKey2 = _SP.SetDefault(tonumber(InputLogicKey2), -1)
  if InputLogicKey1 == InputLogicKey2 then
    _SP.Logger.LogWarn("[UILongPresser]AddMutexInputLogic InputLogicKey1:%s == InputLogicKey2:%s\239\188\140 SourceFileName:%s", tostring(InputLogicKey1), tostring(InputLogicKey2), self.SourceFileName)
    return -1
  end
  if _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.InputLogicKey, InputLogicKey1) == nil then
    _SP.Logger.LogWarn("[UILongPresser]AddMutexInputLogic InputLogicKey1:%s not found Please check _SP.DataManager.DataEnumTypeConfig.InputLogicKey\239\188\140 SourceFileName:%s", tostring(InputLogicKey1), self.SourceFileName)
    return -1
  end
  if _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.InputLogicKey, InputLogicKey2) == nil then
    _SP.Logger.LogWarn("[UILongPresser]AddMutexInputLogic InputLogicKey2:%s not found Please check _SP.DataManager.DataEnumTypeConfig.InputLogicKey\239\188\140 SourceFileName:%s", tostring(InputLogicKey2), self.SourceFileName)
    return -1
  end
  table.insert(self.MutexInputLogicKeyList, {InputLogicKey1, InputLogicKey2})
  local MutexInputLogicID = #self.MutexInputLogicKeyList
  return MutexInputLogicID
end

function UILongPresser:RemoveMutexInputLogic(MutexInputLogicID)
  MutexInputLogicID = _SP.SetDefault(tonumber(MutexInputLogicID), -1)
  if not self.MutexInputLogicKeyList[MutexInputLogicID] then
    _SP.Logger.LogWarn("[UILongPresser]RemoveMutexInputLogic MutexInputLogicID:%s not in self.MutexInputLogicKeyList\239\188\140 SourceFileName:%s", tostring(MutexInputLogicID), self.SourceFileName)
    return
  end
  table.remove(self.MutexInputLogicKeyList, MutexInputLogicID)
end

function UILongPresser:_TryChangeLongPressState(InputLogicKey, IsEnable)
  _SP.Logger.LogWarn("[UILongPresser]_TryChangeLongPressState InputLogicKey:%s SourceFileName:%s", tostring(InputLogicKey), self.SourceFileName)
  local CurrentIsEnable = self.InputLogicKey2Enable[InputLogicKey]
  if IsEnable then
    if true == CurrentIsEnable then
      _SP.Logger.LogWarn("[UILongPresser]_TryChangeLongPressState InputLogicKey:%s already enabled\239\188\140 SourceFileName:%s", _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.InputLogicKey, InputLogicKey), self.SourceFileName)
      return false
    end
    self.InputLogicKey2Enable[InputLogicKey] = true
    self.InputLogicKey2EnableTime[InputLogicKey] = self.NextHandleID + 1
    self.NextHandleID = self.NextHandleID + 1
    _SP.Logger.LogWarn("[UILongPresser]_TryChangeLongPressState InputLogicKey:%s SourceFileName:%s self.InputLogicKey2EnableTime[InputLogicKey]:%s", tostring(InputLogicKey), self.SourceFileName, self.InputLogicKey2EnableTime[InputLogicKey])
    self.InputLogicKey2PressedTime[InputLogicKey] = 0
    self:_ProcessLongPress()
    local LuaObject = self.InputLogicKey2CallbackInfo[InputLogicKey].LuaObject
    local Callback = self.InputLogicKey2CallbackInfo[InputLogicKey].Callback
    local Args = self.InputLogicKey2CallbackInfo[InputLogicKey].Args
    Callback(LuaObject, table.unpack(Args))
  else
    if nil == CurrentIsEnable then
      _SP.Logger.LogWarn("[UILongPresser]_TryChangeLongPressState InputLogicKey:%s not in self.InputLogicKey2Enable. Please use UILongPresser:EnableLongPress(InputLogicKey) first\239\188\140SourceFileName:%s", _SP.FindValueKeyInTbl(InputLogicKey), self.SourceFileName)
      return false
    end
    if false == CurrentIsEnable then
      _SP.Logger.LogWarn("[UILongPresser]_TryChangeLongPressState InputLogicKey:%s already disabled\239\188\140SourceFileName:%s", _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.InputLogicKey, InputLogicKey), self.SourceFileName)
      return false
    end
    self.InputLogicKey2Enable[InputLogicKey] = false
    self.InputLogicKey2PressedTime[InputLogicKey] = 0
    self:_ProcessLongPress()
  end
end

function UILongPresser:_ProcessLongPress()
  _SP.Logger.LogWarn("[UILongPresser]_ProcessLongPress SourceFileName:%s", self.SourceFileName)
  local HasAnyLongPress = false
  for InputLogicKey, Enable in pairs(self.InputLogicKey2Enable) do
    if Enable then
      HasAnyLongPress = true
      break
    end
  end
  if HasAnyLongPress then
    if not self.OnLongPresserCheckTickHandle then
      self.OnLongPresserCheckTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnLongPresserCheckTick)
    end
  elseif self.OnLongPresserCheckTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnLongPresserCheckTickHandle)
    self.OnLongPresserCheckTickHandle = nil
  end
end

function UILongPresser:_MutexInputLogicCheck(InputLogicKey)
  for i = 1, #self.MutexInputLogicKeyList do
    local MutexInputLogicKey
    if self.MutexInputLogicKeyList[i][1] == InputLogicKey then
      MutexInputLogicKey = self.MutexInputLogicKeyList[i][2]
    elseif self.MutexInputLogicKeyList[i][2] == InputLogicKey then
      MutexInputLogicKey = self.MutexInputLogicKeyList[i][1]
    end
    if MutexInputLogicKey and self.InputLogicKey2Enable[MutexInputLogicKey] and self.InputLogicKey2EnableTime[InputLogicKey] < self.InputLogicKey2EnableTime[MutexInputLogicKey] then
      return false
    end
  end
  return true
end

function UILongPresser:OnLongPresserCheckTick(DeltaTime)
  for InputLogicKey, Enable in pairs(self.InputLogicKey2Enable) do
    if Enable and self:_MutexInputLogicCheck(InputLogicKey) then
      self.InputLogicKey2PressedTime[InputLogicKey] = self.InputLogicKey2PressedTime[InputLogicKey] + DeltaTime
      if self.InputLogicKey2PressedTime[InputLogicKey] > self.InputLogicKey2ClickInterval[InputLogicKey] then
        self.InputLogicKey2PressedTime[InputLogicKey] = 0
        local LuaObject = self.InputLogicKey2CallbackInfo[InputLogicKey].LuaObject
        local Callback = self.InputLogicKey2CallbackInfo[InputLogicKey].Callback
        local Args = self.InputLogicKey2CallbackInfo[InputLogicKey].Args
        Callback(LuaObject, table.unpack(Args))
        _SP.Logger.LogWarn("[UILongPresser]OnLongPresserCheckTick InputLogicKey :%s SourceFileName:%s", _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.InputLogicKey, InputLogicKey), self.SourceFileName)
      end
    end
  end
end

return UILongPresser
