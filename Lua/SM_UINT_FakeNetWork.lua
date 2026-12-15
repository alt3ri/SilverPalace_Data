local SM_UINT_FakeNetWork = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_UINT_FakeNetWork.SubModuleConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/SM_UINT_FakeNetWork/SMC_UINT_FakeNetWork"):New()
SM_UINT_FakeNetWork.SystemListConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/SM_UINT_FakeNetWork/SL_UINT_FakeNetWork"):New()

function SM_UINT_FakeNetWork:OnConstruct(MainModuleConfig)
end

function SM_UINT_FakeNetWork:OnInitialize(MainModuleConfig)
end

function SM_UINT_FakeNetWork:OnUnInitialize()
end

function SM_UINT_FakeNetWork:RegisterFakeNetHandler(cmd, lua_obj, callback)
  local network = _SP.NetWork
  if nil == network then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:RegisterFakeNetHandler: NetWork global system not found !")
    return
  end
  local method = network.RegisterFakeNetHandler
  if type(method) ~= "function" then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:RegisterFakeNetHandler: NetWork not support RegisterFakeNetHandler !")
    return
  end
  self:Call(network, method, cmd, lua_obj, callback)
end

function SM_UINT_FakeNetWork:UnRegisterFakeNetHandler(cmd)
  local network = _SP.NetWork
  if nil == network then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:RegisterFakeNetHandler: NetWork global system not found !")
    return
  end
  local method = network.UnRegisterFakeNetHandler
  if type(method) ~= "function" then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:UnRegisterFakeNetHandler: NetWork not support UnRegisterFakeNetHandler !")
    return
  end
  self:Call(network, method, cmd)
end

function SM_UINT_FakeNetWork:RegisterRuntimeCmdMapping(csCmd, scCmd)
  local network = _SP.NetWork
  if nil == network then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:RegisterRuntimeCmdMapping: NetWork global system not found !")
    return
  end
  local method = network.RegisterRuntimeCmdMapping
  if type(method) ~= "function" then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:RegisterRuntimeCmdMapping: NetWork not support RegisterRuntimeCmdMapping !")
    return
  end
  self:Call(network, method, csCmd, scCmd)
end

function SM_UINT_FakeNetWork:UnRegisterRuntimeCmdMapping(csCmd)
  local network = _SP.NetWork
  if nil == network then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:UnRegisterRuntimeCmdMapping: NetWork global system not found !")
    return
  end
  local method = network.UnRegisterRuntimeCmdMapping
  if type(method) ~= "function" then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:UnRegisterRuntimeCmdMapping: NetWork not support UnRegisterRuntimeCmdMapping !")
    return
  end
  self:Call(network, method, csCmd)
end

function SM_UINT_FakeNetWork:NotifyPak(MsgTypeInfo, body)
  local network = _SP.NetWork
  if nil == network then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:NotifyPak: NetWork global system not found !")
    return
  end
  local method = network.NotifyPak
  if type(method) ~= "function" then
    _SP.Logger.LogWarn("SM_UINT_FakeNetWork:NotifyPak: NetWork not support NotifyPak !")
    return
  end
  self:Call(network, method, MsgTypeInfo, body)
end

function SM_UINT_FakeNetWork:Call(lua_obj, callback, ...)
  if type(callback) ~= "function" then
    _SP.Logger.LogWarn("SM_UINT_PlayerDetailData:Call: Parameter callback is not function !")
    return
  end
  return callback(lua_obj, ...)
end

local err_msg = _SP.SPUtil.MakeConst({result = -1})

function SM_UINT_FakeNetWork:CallWithErrorCode(lua_obj, callback, err_code)
  self:Call(lua_obj, callback, nil ~= err_code and {result = err_code} or err_msg)
end

return SM_UINT_FakeNetWork
