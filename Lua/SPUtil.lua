local SPUtil = {IsManualExit = false}

function SPUtil.print_r(root)
  _SP.Logger.Log(SPUtil.print_r_dump(root))
end

function SPUtil.print_a(root, ...)
  _SP.Logger.Log(...)
  SPUtil.print_r(root)
end

function SPUtil.print_r_dump(root)
  local cache = {
    [root] = "."
  }
  local result = {}
  local idx = 0
  local INDENT = "    "
  
  local function _dump(t, indent, name)
    if nil == t then
      idx = idx + 1
      result[idx] = indent
      idx = idx + 1
      result[idx] = "nil"
    elseif type(t) == "table" then
      local next_indent = indent .. INDENT
      idx = idx + 1
      result[idx] = "{"
      for k, v in pairs(t) do
        local key = tostring(k)
        if cache[v] then
          idx = idx + 1
          result[idx] = "\n"
          idx = idx + 1
          result[idx] = next_indent
          idx = idx + 1
          result[idx] = "+"
          idx = idx + 1
          result[idx] = key
          idx = idx + 1
          result[idx] = "=>{"
          idx = idx + 1
          result[idx] = cache[v]
          idx = idx + 1
          result[idx] = "}"
        else
          local new_key = name .. "." .. key
          if type(v) == "table" then
            cache[v] = new_key
          end
          idx = idx + 1
          result[idx] = "\n"
          idx = idx + 1
          result[idx] = next_indent
          idx = idx + 1
          result[idx] = "+"
          idx = idx + 1
          result[idx] = key
          _dump(v, next_indent, new_key)
        end
      end
      idx = idx + 1
      result[idx] = "\n"
      idx = idx + 1
      result[idx] = indent
      idx = idx + 1
      result[idx] = "}"
    else
      idx = idx + 1
      result[idx] = ":"
      idx = idx + 1
      result[idx] = tostring(t)
    end
  end
  
  _dump(root, "", "")
  return table.concat(result, "")
end

function SPUtil.map2array(map)
  local array = {}
  for _, v in pairs(map) do
    array[#array + 1] = v
  end
  return array
end

function SPUtil.clone(object, isWithMeta)
  local lookup_table = {}
  
  local function _copy(object)
    if type(object) ~= "table" then
      return object
    elseif lookup_table[object] then
      return lookup_table[object]
    end
    local new_table = {}
    lookup_table[object] = new_table
    for key, value in pairs(object) do
      new_table[_copy(key)] = _copy(value)
    end
    if isWithMeta then
      return setmetatable(new_table, getmetatable(object))
    else
      return new_table
    end
  end
  
  return _copy(object)
end

function SPUtil.GetSubTable(t, key)
  local st = t[key]
  if not st then
    st = {}
    t[key] = st
  end
  return st
end

function SPUtil.TableSize(t)
  local count = 0
  for k, v in pairs(t) do
    count = count + 1
  end
  return count
end

function SPUtil.TableIsEmpty(t)
  return next(t) == nil
end

function SPUtil.TableIsSame(t1, t2)
  if not t1 or not t2 then
    return false
  end
  if SPUtil.TableSize(t1) ~= SPUtil.TableSize(t2) then
    return false
  end
  for k, v in pairs(t1) do
    local isSame
    local v2 = rawget(t2, k)
    if type(v) == "table" then
      isSame = SPUtil.TableIsSame(v, v2)
    else
      isSame = nil ~= v2 and v == v2
    end
    if not isSame then
      return false
    end
  end
  return true
end

function SPUtil.TableForceSet(t, path, value)
  if type(t) ~= "table" then
    return t
  end
  local v = t
  for i = 1, #path do
    local key = path[i]
    if i < #path then
      if nil == v[key] or type(v[key]) ~= "table" then
        v[key] = {}
      end
    else
      v[key] = value
    end
    v = v[key]
  end
  return t
end

function SPUtil.TableQuery(t, path)
  local v = t
  for i = 1, #path do
    if type(v) ~= "table" then
      return nil
    end
    v = v[path[i]]
  end
  return v
end

function SPUtil.TableReverse(tbl)
  for i = 1, math.floor(#tbl / 2) do
    local tmp = tbl[i]
    tbl[i] = tbl[#tbl - i + 1]
    tbl[#tbl - i + 1] = tmp
  end
end

function SPUtil.TableContains(t, checkValue, prediction)
  local bValidPrediction = type(prediction) == "function"
  for _, v in pairs(t) do
    if bValidPrediction then
      if prediction(v, checkValue) then
        return true
      end
    elseif v == checkValue then
      return true
    end
  end
  return false
end

function SPUtil.SortByField(tbl, field, ascending)
  table.sort(tbl, function(a, b)
    if ascending then
      return a[field] < b[field]
    else
      return a[field] > b[field]
    end
  end)
end

function SPUtil.IsNullOrEmpty(str)
  if nil == str then
    return true
  end
  if 0 == string.len(str) then
    return true
  end
  return false
end

function SPUtil.BeginProfile(profileTag)
  profileTag = tostring(profileTag)
  UE.FLuaCpuProfilerTrace.OutputBeginDynamicEvent(profileTag)
end

function SPUtil.EndProfile()
  UE.FLuaCpuProfilerTrace.OutputEndEvent()
end

function SPUtil.split(szFullString, szSeparator, plain)
  if nil == szFullString or nil == szSeparator then
    return nil
  end
  local result = {}
  if nil == plain then
    plain = false
  end
  local nFindStartIndex = 1
  local nSplitIndex = 1
  local sep_len = #szSeparator
  local str_len = #szFullString
  while true do
    local pos = string.find(szFullString, szSeparator, nFindStartIndex, plain)
    if not pos then
      result[nSplitIndex] = string.sub(szFullString, nFindStartIndex, str_len)
      break
    end
    result[nSplitIndex] = string.sub(szFullString, nFindStartIndex, pos - 1)
    nFindStartIndex = pos + sep_len
    nSplitIndex = nSplitIndex + 1
  end
  return result
end

function SPUtil.CountTableNum(t)
  local count = 0
  t = t or {}
  for k, v in pairs(t) do
    if nil ~= v then
      count = count + 1
    end
  end
  return count
end

function SPUtil.MakeConst(t)
  local const_tb = setmetatable({
    __const_cast = function()
      return t
    end
  }, {
    __index = t,
    __newindex = function(...)
      print("Invalid operation! Can't set value to const table!")
    end,
    __pairs = function(_)
      return function(_, ik)
        return next(t, ik)
      end
    end,
    __len = function(_)
      return #t
    end,
    __metatable = false
  })
  return const_tb
end

local function MakeDeepConstInner(protected_tb, cache)
  local const_tb = cache[protected_tb]
  if const_tb then
    return const_tb
  end
  const_tb = setmetatable({
    __const_cast = function()
      return protected_tb
    end
  }, {
    __index = function(_, k)
      local v = protected_tb[k]
      if type(v) == "table" then
        return MakeDeepConstInner(v, cache)
      end
      return v
    end,
    __newindex = function(...)
      _SP.Logger.LogWarn("Invalid operation! Can't set value to const table!")
    end,
    __pairs = function(_)
      return function(_, ik)
        local nk, nv = next(protected_tb, ik)
        if type(nv) == "table" then
          return nk, MakeDeepConstInner(nv, cache)
        end
        return nk, nv
      end
    end,
    __len = function(_)
      return #protected_tb
    end,
    __metatable = false
  })
  cache[protected_tb] = const_tb
  return const_tb
end

function SPUtil.MakeDeepConst(protected_tb)
  return MakeDeepConstInner(protected_tb, {})
end

function SPUtil.GetLogInfo(Line)
  return UE.USPFunctionLibrary.GetLogContents(Line)
end

function SPUtil.ShowMouseCursor(bShow, Instigator)
  _SP.Logger.Log("ShowMouseCursor:bShow:" .. tostring(bShow) .. " Instigator:" .. tostring(Instigator))
  UE.USPGameLuaFunctionLibrary.ShowMouseCursorWithInstigator(bShow, Instigator, _SP.GetWorld())
end

function SPUtil.GetUtf8CharLength(byte)
  if byte > 239 then
    return 4
  elseif byte > 223 then
    return 3
  elseif byte > 127 then
    return 2
  else
    return 1
  end
end

function SPUtil.GetUtf8StringLength(str)
  if SPUtil.IsNullOrEmpty(str) then
    return 0
  end
  local length = 0
  local index = 1
  while index <= #str do
    index = index + SPUtil.GetUtf8CharLength(string.byte(str, index))
    length = length + 1
  end
  return length
end

function SPUtil.GetUtf8CodePoint(utf8_char)
  if #utf8_char < 1 then
    return 0
  end
  local first_byte = string.byte(utf8_char, 1)
  local utf8_char_length = SPUtil.GetUtf8CharLength(first_byte)
  if 1 == utf8_char_length then
    return first_byte
  elseif 2 == utf8_char_length then
    return (first_byte % 32 << 6) + string.byte(utf8_char, 2) % 64
  elseif 3 == utf8_char_length then
    return (first_byte % 16 << 12) + (string.byte(utf8_char, 2) % 64 << 6) + string.byte(utf8_char, 3) % 64
  else
    return (first_byte % 8 << 18) + (string.byte(utf8_char, 2) % 64 << 12) + (string.byte(utf8_char, 3) % 64 << 6) + string.byte(utf8_char, 4) % 64
  end
end

function SPUtil.ResetTable(InTable)
  for k, _ in pairs(InTable) do
    InTable[k] = nil
  end
end

function SPUtil.MergeTable(TargetTable, SourceTable)
  for k, v in pairs(SourceTable) do
    TargetTable[k] = v
  end
end

function SPUtil.ExitGame()
  SPUtil.IsManualExit = true
  UE.USPFunctionLibrary.ExitGame()
end

return SPUtil
