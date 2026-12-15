function _SP.GetWorld()
  if _SP.OwningGameInstance ~= nil then
    return _SP.OwningGameInstance:GetWorld()
  end
  return nil
end

function _SP.GetSPGameSystem(SystemStaticClass)
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(SystemStaticClass)
end

function _SP.DumpLuaState()
  local dump = require("Util/LuaTraverse/LuaStateTraverse")
  local SaveDir = UE.UBlueprintPathsLibrary:ProjectSavedDir()
end

function _SP.GetSize(t)
end

function _SP.TableToString(table, MaxDeep)
  if nil == table or type(table) ~= "table" then
    return "wrong table"
  end
  
  local function _TableToString(table, indent, tabScale, _MaxDeep, CurrentDeep)
    indent = indent or "\r\n"
    tabScale = tabScale or ""
    tabScale = tabScale .. " "
    _MaxDeep = _MaxDeep or 5
    CurrentDeep = CurrentDeep or 1
    for k, v in pairs(table) do
      if type(v) == "table" then
        if _MaxDeep < CurrentDeep then
          indent = indent .. tabScale .. tostring(k) .. " warning : _TableToString MaxDeep"
        else
          indent = indent .. tabScale .. tostring(k) .. ":\r\n"
          indent = _TableToString(v, indent, tabScale, _MaxDeep, CurrentDeep + 1)
        end
      else
        indent = indent .. tabScale .. tostring(k) .. ":" .. tostring(v) .. "\r\n"
      end
    end
    return indent
  end
  
  return _TableToString(table, nil, nil, MaxDeep, 1)
end

function _SP.CallGlobalTableFunction(GlobalTableName, FunctionName, ...)
  local TargetGlobalTable = _SP[GlobalTableName]
  if nil ~= TargetGlobalTable then
    local TargetFunction = _SP[GlobalTableName][FunctionName]
    if nil ~= TargetFunction then
      if type(TargetFunction) == "function" then
        return TargetFunction(TargetGlobalTable, ...)
      else
        _SP.Logger.LogWarn("_SP.CallGlobalTableFunction TargetFunction : %s in GlobalTableName : %s is not a function", tostring(FunctionName), tostring(GlobalTableName))
      end
    else
      _SP.Logger.LogWarn("_SP.CallGlobalTableFunction TargetFunction : %s in GlobalTableName : %s is nil", tostring(FunctionName), tostring(GlobalTableName))
    end
  else
    _SP.Logger.LogWarn("_SP.CallGlobalTableFunction GlobalTableName : %s in _SP is nil", tostring(GlobalTableName))
  end
  return nil
end

function _SP.LuaClass(clsBase, ...)
  local function luaIndex(t, k)
    local mt = getmetatable(t)
    
    local super = mt
    while super do
      local v = rawget(super, k)
      if v then
        rawset(t, k, v)
        return v
      end
      super = rawget(super, "Super")
    end
    local p = mt[k]
    if type(p) == "function" then
      rawset(t, k, p)
    end
    return p
  end
  
  local function luaNewIndex(t, k, v)
    rawset(t, k, v)
  end
  
  local new_class = {}
  new_class.__index = luaIndex
  new_class.__newindex = luaNewIndex
  new_class.Super = clsBase
  
  function new_class.New(...)
    local instance = setmetatable({}, new_class)
    if instance and instance.OnConstruct then
      instance:OnConstruct(...)
    end
    return instance
  end
  
  return new_class
end

function _SP.LuaClass_CustomConstruct(clsBase, ConstructFunctionName, ...)
  local function luaIndex(t, k)
    local mt = getmetatable(t)
    
    local super = mt
    while super do
      local v = rawget(super, k)
      if v then
        rawset(t, k, v)
        return v
      end
      super = rawget(super, "Super")
    end
    local p = mt[k]
    if type(p) == "function" then
      rawset(t, k, p)
    end
    return p
  end
  
  local function luaNewIndex(t, k, v)
    rawset(t, k, v)
  end
  
  local new_class = {}
  new_class.__index = luaIndex
  new_class.__newindex = luaNewIndex
  new_class.Super = clsBase
  
  function new_class.New(...)
    local instance = setmetatable({}, new_class)
    local params = {
      ...
    }
    if nil ~= ConstructFunctionName and nil ~= instance and nil ~= instance[ConstructFunctionName] then
      instance[ConstructFunctionName](instance, table.unpack(params))
    end
    return instance
  end
  
  return new_class
end

function _SP.MakeClass(ClassPath, ...)
  return _SP.LuaClass(require(ClassPath), ...)
end

function _SP.CopyTable(Source, Target)
  if type(Source) == "table" and type(Target) == "table" then
    for k, v in pairs(Source) do
      Target[k] = v
    end
  end
  return Target
end

function _SP.DeepCopyTable(Source, Target, MaxDeep)
  MaxDeep = MaxDeep or 20
  local Deep = 0
  local inner_table_map = {}
  
  local function copy(source, target, Deep)
    for k, v in pairs(source) do
      if type(v) == "table" then
        local inner = inner_table_map[v]
        if nil == inner then
          inner = {}
          inner_table_map[v] = inner
          if Deep >= MaxDeep then
            target[k] = v
          else
            target[k] = copy(v, inner, Deep + 1)
          end
        else
          target[k] = inner
        end
      else
        target[k] = v
      end
    end
    return target
  end
  
  if Source ~= Target and type(Source) == "table" and type(Target) == "table" then
    copy(Source, Target, Deep)
  end
  return Target
end

function _SP.RemoveValue(TargetTable, Value)
  local key
  for k, v in pairs(TargetTable) do
    if v == Value then
      key = k
    end
  end
  if nil ~= key then
    TargetTable[key] = nil
  end
end

function _SP.CountOfTableValue(Tbl)
  local count = 0
  if type(Tbl) == "table" then
    for k, v in pairs(Tbl) do
      count = count + 1
    end
  end
  return count
end

function _SP.FindValueKeyInTbl(tbl, value)
  if nil ~= tbl and nil ~= value then
    for k, v in pairs(tbl) do
      if value == v then
        return k
      end
    end
  end
  return nil
end

function _SP.Random(m, n)
  return math.random(m, n)
end

function _SP.NumberKeyTableIterator(TargetTable, callback)
  local KeyTable = {}
  for k, v in pairs(TargetTable) do
    table.insert(KeyTable, k)
  end
  table.sort(KeyTable, function(a, b)
    return a < b
  end)
  for i, v in ipairs(KeyTable) do
    callback(TargetTable[v], i, v)
  end
end

function _SP.get_stack_depth()
  if _SP.IsEditor then
    local level = 1
    while true do
      local info = debug.getinfo(level)
      if not info then
        break
      end
      level = level + 1
    end
    return level - 1
  end
  return 0
end

function _SP.dump_locals_of_stack_level(level)
  if not _SP.IsEditor then
    return ""
  end
  
  local function _safe_tostring(v)
    local ok, s = pcall(tostring, v)
    return ok and s or "<unprintable>"
  end
  
  local function _is_c_funcinfo(fi)
    return fi and (fi.what == "C" or fi.short_src == "[C]" or (fi.linedefined or -1) < 0)
  end
  
  local function _userdata_type(v)
    local ok, cls = pcall(function()
      if v and v.GetClass then
        local uclass = v:GetClass()
        return uclass and uclass:GetName() or nil
      end
      if UE and UE.UObject and UE.UObject.GetClass then
        local uclass = UE.UObject.GetClass(v)
        return uclass and uclass:GetName() or nil
      end
    end)
    if ok and cls then
      return "UObject:" .. cls
    end
    local mt = getmetatable(v)
    if type(mt) == "table" then
      local n = rawget(mt, "__name") or rawget(mt, "__typename")
      if n then
        return "userdata:" .. n
      end
      return "userdata:<table-mt>"
    elseif type(mt) == "userdata" then
      return "userdata:<userdata-mt>"
    end
    return "userdata"
  end
  
  local info = debug.getinfo(level, "nSl")
  local func_name = info and info.name or "<anonymous>"
  local source = info and info.short_src or "?"
  local line = info and info.currentline or -1
  local s = {}
  
  local function add(fmt, ...)
    s[#s + 1] = fmt and string.format(fmt, ...) or ""
  end
  
  add("---- Stack Level: %d | Function: %s | Source: %s:%d ----", level, func_name, source, line)
  local i = 1
  while true do
    local name, value = debug.getlocal(level, i)
    if not name then
      break
    end
    if type(value) == "function" then
      local finfo = debug.getinfo(value, "nS")
      if not _is_c_funcinfo(finfo) then
        local f_name = finfo.name or "<anonymous>"
        local f_source = finfo.short_src or "?"
        local f_line = finfo.linedefined or -1
        if f_line >= 0 then
          add([[

 Local[%d] name=%s ,type=%s ,value=function:%s (defined at %s:%d)]], i, name, type(value), f_name, f_source, f_line)
        end
      else
        local tag = finfo and finfo.name or ""
        add([[

 Local[%d] name=%s ,type=%s ,value=<c-function%s>]], i, name, type(value), #tag > 0 and ":" .. tag or "")
      end
    else
      local is_ctmp = "(C temporary)" == name or "(*temporary)" == name
      if is_ctmp and type(value) == "userdata" then
        add([[

 Local[%d] name=%s ,type=%s,value = <%s>]], i, name, type(value), _userdata_type(value))
      else
        add([[

 Local[%d] name=%s ,type=%s,value = %s]], i, name, type(value), _safe_tostring(value))
      end
    end
    i = i + 1
  end
  return table.concat(s)
end

function _SP.CheckGarbageCollection(Tag)
  local TagText = tostring(Tag or "Unknown")
  local CommonDefine = _SP.CommonDefine
  if nil == CommonDefine then
    _SP.Logger.LogError("_SP.CheckGarbageCollection Tag : [%s] CommonDefine is nil.", TagText)
    return false
  end
  local SafetyMargin = tonumber(CommonDefine.CheckGarbageCollection_SafetyMargin)
  local SafetyMargin_Less = tonumber(CommonDefine.CheckGarbageCollection_SafetyMargin_Less)
  if nil == SafetyMargin or nil == SafetyMargin_Less then
    _SP.Logger.LogError("_SP.CheckGarbageCollection Tag : [%s]  invalid safety margins. SafetyMargin=%s, SafetyMargin_Less=%s.", TagText, tostring(CommonDefine.CheckGarbageCollection_SafetyMargin), tostring(CommonDefine.CheckGarbageCollection_SafetyMargin_Less))
    return false
  end
  if SafetyMargin < 0 or SafetyMargin_Less < 0 or SafetyMargin < SafetyMargin_Less then
    _SP.Logger.LogError("_SP.CheckGarbageCollection Tag : [%s] safety margins must satisfy 0 <= SafetyMargin_Less <= SafetyMargin. SafetyMargin=%s, SafetyMargin_Less=%s.", TagText, tostring(SafetyMargin), tostring(SafetyMargin_Less))
    return false
  end
  local FunctionLibrary = UE and UE.USPGameLuaFunctionLibrary
  if nil == FunctionLibrary or nil == FunctionLibrary.CheckGarbageCollection then
    _SP.Logger.LogError("_SP.CheckGarbageCollection Tag : [%s] USPGameLuaFunctionLibrary is unavailable.", TagText)
    return false
  end
  _SP.Logger.LogWithGFrameNumber("_SP.CheckGarbageCollection Tag : [%s] checking UObject GC. SafetyMargin=%s, SafetyMargin_Less=%s.", TagText, tostring(SafetyMargin), tostring(SafetyMargin_Less))
  local Success, ErrorMessage = pcall(FunctionLibrary.CheckGarbageCollection, true, SafetyMargin, SafetyMargin_Less)
  if not Success then
    _SP.Logger.LogError("_SP.CheckGarbageCollection Tag : [%s] failed to call USPGameLuaFunctionLibrary.CheckGarbageCollection: %s", TagText, tostring(ErrorMessage))
  end
  return Success
end

function _SP.dump_locals_of_this_stack(FormLevel, ToLevel)
  if _SP.IsEditor then
    local s = ""
    local MaxStack = _SP.get_stack_depth()
    local readTargetStack = math.min(MaxStack, ToLevel)
    for i = FormLevel, readTargetStack do
      s = tostring(_SP.dump_locals_of_stack_level(FormLevel + (readTargetStack - i))) .. "\n" .. s
    end
    return s
  end
  return ""
end

function _SP.DisableMakeGlobal()
  local _GMetaTable = {
    __newindex = function(_, name, value)
      _SP.Logger.LogWarn("Someone wants to make a global variable , name : %s", tostring(name))
    end
  }
  setmetatable(_G, _GMetaTable)
end

function _SP.SetDefault(Value, Default)
  if nil ~= Value then
    return Value
  else
    return Default
  end
end

function _SP.FormatMultiRewardActivityTips(CountType, RemainCount, MaxCount)
  local OutStr = ""
  if not CountType then
    return OutStr
  end
  RemainCount = RemainCount or 0
  MaxCount = MaxCount or 0
  if CountType == _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityCountType.Activity then
    OutStr = _SP.MultiLanguageManager:GetLanguageTransData(1030000521)
  elseif CountType == _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityCountType.Week then
    OutStr = _SP.MultiLanguageManager:GetLanguageTransData(1030000522)
  elseif CountType == _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityCountType.Day then
    OutStr = _SP.MultiLanguageManager:GetLanguageTransData(1030000523)
  end
  local RemainCountStr = tostring(RemainCount)
  if RemainCount <= 0 then
    RemainCountStr = "<warn>" .. RemainCountStr .. "</>"
  end
  OutStr = OutStr .. RemainCountStr .. "/" .. tostring(MaxCount)
  return OutStr
end
