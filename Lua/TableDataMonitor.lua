local TableDataMonitor = {}
local TableDataMonitor_Inner = {}

function TableDataMonitor_Inner:OnConstruct()
  self.ValueMonitorTbl = {}
  self.bDirty = false
  self.Delegate_OnValueChange = _SP.DeclarationUtil.LuaDelegate()
end

function TableDataMonitor_Inner:OnConstruct_WidgetLuaBinding(WidgetName)
  self:OnConstruct()
  self.WidgetName = WidgetName or ""
  self.Delegate_OnValueAssign = _SP.DeclarationUtil.LuaDelegate()
end

function TableDataMonitor_Inner:_OnValueChange(key, OldValue, NewValue)
  self.bDirty = true
  self.ValueMonitorTbl = self.ValueMonitorTbl or {}
  self.ValueMonitorTbl[key] = {OldValue = OldValue, NewValue = NewValue}
end

function TableDataMonitor_Inner:_ApplyValueChange()
  if self.bDirty == true then
    for k, v in pairs(self.ValueMonitorTbl) do
      self:_ExecuteValueChange(k, v.OldValue, v.NewValue)
    end
    self.ValueMonitorTbl = {}
    self.bDirty = false
  end
end

function TableDataMonitor_Inner:_ExecuteValueChange(key, OldValue, NewValue)
  self.Delegate_OnValueChange:Execute(self.WidgetName, key, OldValue, NewValue)
end

local function CreateObservableTable(SourceDataTable, ConstructFunctionName, ...)
  local t = SourceDataTable
  local InnerClass = _SP.LuaClass_CustomConstruct(TableDataMonitor_Inner, ConstructFunctionName)
  local inner = InnerClass.New(...)
  local proxy = {__inner = inner}
  
  local function Assign(key, value, source)
    local oldValue = t[key]
    t[key] = value
    if inner.Delegate_OnValueAssign then
      inner.Delegate_OnValueAssign:ExecuteIfBind(inner.WidgetName, key, oldValue, value, source)
    end
    if oldValue ~= value then
      inner:_OnValueChange(key, oldValue, value)
      inner:_ApplyValueChange()
    end
  end
  
  if inner.Delegate_OnValueAssign then
    function proxy.AssignWithSource(_, key, value, source)
      Assign(key, value, source)
    end
  end
  local mt = {
    __index = function(_, key)
      local v = inner[key]
      if nil ~= v then
        return v
      end
      return SourceDataTable[key]
    end,
    __newindex = function(_, key, value)
      Assign(key, value, nil)
    end
  }
  setmetatable(proxy, mt)
  return proxy
end

local function NewIndex(t, k, v)
  _SP.Logger.LogWarn()
end

function TableDataMonitor:OnConstruct(SourceTable)
  local __TableDataMonitor = CreateObservableTable(SourceTable, "OnConstruct")
  return __TableDataMonitor
end

function TableDataMonitor:CustomConstruct_WidgetLuaBinding(WidgetName, SourceTable)
  local __TableDataMonitor = CreateObservableTable(SourceTable or {}, "OnConstruct_WidgetLuaBinding", WidgetName)
  return __TableDataMonitor
end

return TableDataMonitor
