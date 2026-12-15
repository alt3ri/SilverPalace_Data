local LuaDelegateEntry = UnLua.Class()

function LuaDelegateEntry:OnInitialize()
  self.profileName = "g_LuaDelegateEntry"
  self.EventIDTable = {}
  _SP.DelegateEntry = self
end

local function CreateRegisterFunction(CppFunctionName)
  return function(self, Delegate, LuaObject, Callback, ...)
    if nil == Delegate then
      _SP.Logger.LogError("LuaDelegate: Delegate is nil")
      return
    end
    if type(LuaObject) ~= "table" then
      _SP.Logger.LogError("LuaDelegate: LuaObject is invalid")
      return
    end
    if type(Callback) ~= "function" then
      _SP.Logger.LogError("LuaDelegate: Callback is invalid")
      return
    end
    local DelegateId = self[CppFunctionName](self.Object, Delegate)
    local CallInfo = ""
    local Event = {
      Callback = Callback,
      LuaObject = LuaObject,
      Args = {
        ...
      },
      DelegateId = DelegateId
    }
    self.EventIDTable[DelegateId] = Event
    return DelegateId
  end
end

LuaDelegateEntry.RegisterCPPDelegate_EntryInitialized = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_EntryInitialized_CPP")
LuaDelegateEntry.RegisterCPPDelegate = CreateRegisterFunction("SPLuaRegisterDelegate_Void_CPP")
LuaDelegateEntry.RegisterMulticastCPPDelegate = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_Void_CPP")
LuaDelegateEntry.RegisterCPPDelegate_IntParam = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_Int_CPP")

function LuaDelegateEntry:RegisterCPPDelegate_BoolParam(Delegate, LuaObject, Callback, ...)
  if nil == Delegate or type(LuaObject) ~= "table" or type(Callback) ~= "function" then
    _SP.Logger.LogError("LuaDelegate: Bool delegate requires a delegate, Lua object and callback")
    return nil
  end
  local RegisterFunction = self.SPLuaRegisterMulticastDelegate_Bool_CPP
  if type(RegisterFunction) ~= "function" then
    _SP.Logger.LogError("LuaDelegate: Bool C++ bridge is unavailable")
    return nil
  end
  local bSucceeded, DelegateId = pcall(RegisterFunction, self.Object, Delegate)
  if not bSucceeded or type(DelegateId) ~= "number" or DelegateId <= 0 then
    _SP.Logger.LogError("LuaDelegate: Bool delegate registration failed: %s", tostring(DelegateId))
    return nil
  end
  local CallInfo = ""
  self.EventIDTable[DelegateId] = {
    Callback = Callback,
    LuaObject = LuaObject,
    Args = table.pack(...),
    DelegateId = DelegateId
  }
  return DelegateId
end

LuaDelegateEntry.RegisterCPPDelegate_TouchEvent = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_TouchEvent_CPP")
LuaDelegateEntry.RegisterCPPDelegate_MouseWheel = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_MouseWheel_CPP")
LuaDelegateEntry.RegisterCPPDelegate_DragEvent = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_DragEvent_CPP")
LuaDelegateEntry.RegisterCPPDelegate_Vector2D = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_Vector2D_CPP")
LuaDelegateEntry.RegisterCPPDelegate_FixedSectorEventData = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_FixedSectorEventData_CPP")
LuaDelegateEntry.RegisterCPPDelegate_ContainerRefresh = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_ContainerRefresh_CPP")
LuaDelegateEntry.RegisterCPPDelegate_HealthWidgetData = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_HealthWidgetData_CPP")
LuaDelegateEntry.RegisterCPPDelegate_String = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_String_CPP")

local function RegisterWidgetPreparationDelegate(self, CppFunctionName, Delegate, LuaObject, Callback, ...)
  if nil == Delegate or type(LuaObject) ~= "table" or type(Callback) ~= "function" then
    _SP.Logger.LogError("Widget preparation delegate requires a delegate, Lua object and callback")
    return nil
  end
  local DelegateId = self[CppFunctionName](self.Object, Delegate)
  if nil == DelegateId or DelegateId <= 0 then
    _SP.Logger.LogError("Widget preparation delegate registration failed: %s", CppFunctionName)
    return nil
  end
  self.EventIDTable[DelegateId] = {
    Callback = Callback,
    LuaObject = LuaObject,
    Args = table.pack(...),
    DelegateId = DelegateId
  }
  return DelegateId
end

function LuaDelegateEntry:RegisterCPPDelegate_WidgetClassReady(Delegate, LuaObject, Callback, ...)
  return RegisterWidgetPreparationDelegate(self, "SPLuaRegisterMulticastDelegate_WidgetClassReady_CPP", Delegate, LuaObject, Callback, ...)
end

function LuaDelegateEntry:RegisterCPPDelegate_WidgetClassFailed(Delegate, LuaObject, Callback, ...)
  return RegisterWidgetPreparationDelegate(self, "SPLuaRegisterMulticastDelegate_WidgetClassFailed_CPP", Delegate, LuaObject, Callback, ...)
end

local function ExecuteWidgetPreparationDelegate(self, DelegateId, RequestId, Value)
  local Event = self.EventIDTable[DelegateId]
  if not Event then
    return
  end
  local FullArgs = table.pack(RequestId, Value)
  local Args = Event.Args
  for Index = 1, Args.n do
    FullArgs.n = FullArgs.n + 1
    FullArgs[FullArgs.n] = Args[Index]
  end
  Event.Callback(Event.LuaObject, DelegateId, table.unpack(FullArgs, 1, FullArgs.n))
end

function LuaDelegateEntry:OnScriptExecute_WidgetClassReady(DelegateId, RequestId, WidgetClass)
  ExecuteWidgetPreparationDelegate(self, DelegateId, RequestId, WidgetClass)
end

function LuaDelegateEntry:OnScriptExecute_WidgetClassFailed(DelegateId, RequestId, Reason)
  ExecuteWidgetPreparationDelegate(self, DelegateId, RequestId, Reason)
end

LuaDelegateEntry.RegisterCPPDelegate_DragSurface = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_DragSurface_CPP")
LuaDelegateEntry.RegisterCPPDelegate_Color = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_Color_CPP")
LuaDelegateEntry.RegisterCPPDelegate_FireWorksGridCell = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_FireWorksGridCell_CPP")
LuaDelegateEntry.RegisterCPPDelegate_FireWorksDragRequest = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_FireWorksDragRequest_CPP")
LuaDelegateEntry.RegisterCPPDelegate_FireWorksBool = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_FireWorksBool_CPP")
LuaDelegateEntry.RegisterCPPDelegate_FireWorksScalarPosition = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_FireWorksScalarPosition_CPP")
LuaDelegateEntry.RegisterCPPDelegate_DragRegionReceive = CreateRegisterFunction("SPLuaRegisterMulticastDelegate_DragRegionReceive_CPP")

function LuaDelegateEntry:RegisterContainerRefresh(Container, LuaObject, Callback, ...)
  return self:RegisterCPPDelegate_ContainerRefresh(Container, LuaObject, Callback, ...)
end

function LuaDelegateEntry:RegisterEntryInitializedDelegate(Delegate, LuaObject, Callback, ...)
  return self:RegisterCPPDelegate_EntryInitialized(Delegate, LuaObject, Callback, ...)
end

function LuaDelegateEntry:UnRegisterCppDelegate(DelegateId)
  if self.EventIDTable == nil or self.EventIDTable[DelegateId] == nil then
    _SP.Logger.LogWarn("LuaDelegate: DelegateId is invalid" .. tostring(DelegateId))
    return
  end
  self.EventIDTable[DelegateId] = nil
  self.SPLuaUnregisterDelegate_CPP(self.Object, DelegateId)
end

function LuaDelegateEntry:UnRegisterCppMulticastDelegate(DelegateId)
  if self.EventIDTable == nil or self.EventIDTable[DelegateId] == nil then
    _SP.Logger.LogWarn("LuaDelegate: DelegateId is invalid" .. tostring(DelegateId))
    return
  end
  self.EventIDTable[DelegateId] = nil
  self.SPLuaUnregisterMulticastDelegate_CPP(self.Object, DelegateId)
end

local function CreateOnExecuteFunction()
  return function(self, DelegateId, ...)
    if not self.EventIDTable[DelegateId] then
      _SP.Logger.LogWarn("DelegateId: %s is nil", tostring(DelegateId))
      return
    end
    local Event = self.EventIDTable[DelegateId]
    local Callback = Event.Callback
    local LuaObject = Event.LuaObject
    local Args = Event.Args
    local FullArgs = {
      ...
    }
    for i, v in ipairs(Args) do
      FullArgs[#FullArgs + 1] = v
    end
    Callback(LuaObject, DelegateId, table.unpack(FullArgs))
  end
end

LuaDelegateEntry.OnScriptExecute_Void = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_Int = CreateOnExecuteFunction()

function LuaDelegateEntry:OnScriptExecute_Bool(DelegateId, bValue)
  local Event = self.EventIDTable[DelegateId]
  if not Event then
    return
  end
  Event.Callback(Event.LuaObject, DelegateId, bValue, table.unpack(Event.Args, 1, Event.Args.n))
end

LuaDelegateEntry.OnScriptExecute_ContainerRefresh = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_MouseWheel = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_EntryInitialized = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_TouchEvent = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_Vector2D = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_FixedSectorEventData = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_DragEvent = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_HealthWidgetData = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_OnSelectionChanged = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_String = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_DragSurface = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_Color = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_FireWorksGridCell = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_FireWorksDragRequest = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_FireWorksBool = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_FireWorksScalarPosition = CreateOnExecuteFunction()
LuaDelegateEntry.OnScriptExecute_DragRegionReceive = CreateOnExecuteFunction()

local function BeginLoadCallback(EventIDTable, DelegateId, ErrorCode)
  if not EventIDTable[DelegateId] then
    return nil, nil
  end
  local Event = EventIDTable[DelegateId]
  local FullArgs = {}
  for i, v in ipairs(Event.Args) do
    FullArgs[#FullArgs + 1] = v
  end
  FullArgs[#FullArgs + 1] = ErrorCode
  return Event, FullArgs
end

local function EndLoadCallback(EventIDTable, DelegateId, Handle, ErrorCode)
  EventIDTable[DelegateId] = nil
  if _SP.LoadManager and _SP.LoadManager.UnregisterLuaLoadHandleByDelegateID then
    _SP.LoadManager:UnregisterLuaLoadHandleByDelegateID(DelegateId, Handle)
  end
  if nil ~= ErrorCode and 0 ~= ErrorCode then
    _SP.Logger.LogWarn("Async load failed, Handle: %s, ErrorCode: %s", tostring(Handle), tostring(ErrorCode))
  end
end

function LuaDelegateEntry:OnScriptExecute_AsyncLoadFile(DelegateId, Handle, ErrorCode)
  local Event, FullArgs = BeginLoadCallback(self.EventIDTable, DelegateId, ErrorCode)
  if not Event then
    return
  end
  EndLoadCallback(self.EventIDTable, DelegateId, Handle, ErrorCode)
  Event.Callback(Event.LuaObject, Handle, table.unpack(FullArgs))
end

function LuaDelegateEntry:OnScriptExecute_AsyncLoadAsset(DelegateId, Handle, LoadedAsset, ErrorCode)
  local Event, FullArgs = BeginLoadCallback(self.EventIDTable, DelegateId, ErrorCode)
  if not Event then
    return
  end
  if nil == LoadedAsset and (nil == ErrorCode or 0 == ErrorCode) then
    _SP.Logger.LogError([[
LoadedAsset is nil, Path: %s 
 CallInfo : %s]], tostring(Event.Path), tostring(Event.CallInfo))
  end
  EndLoadCallback(self.EventIDTable, DelegateId, Handle, ErrorCode)
  Event.Callback(Event.LuaObject, Handle, LoadedAsset, table.unpack(FullArgs))
end

function LuaDelegateEntry:OnScriptExecute_AsyncLoadAssets(DelegateId, Handle, LoadedAssets, ErrorCode)
  local Event, FullArgs = BeginLoadCallback(self.EventIDTable, DelegateId, ErrorCode)
  if not Event then
    return
  end
  local Assets = (nil == ErrorCode or 0 == ErrorCode) and LoadedAssets:ToTable() or {}
  EndLoadCallback(self.EventIDTable, DelegateId, Handle, ErrorCode)
  Event.Callback(Event.LuaObject, Handle, Assets, table.unpack(FullArgs))
end

return LuaDelegateEntry
