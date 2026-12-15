local __functions = {}

local function IsInt(n)
  if type(n) ~= "number" then
    return false
  end
  return 0 == n % 1
end

local newtable = {
  __index = function(t, k)
    if IsInt(k) then
      return t.__array[k]
    end
    if nil ~= __functions[k] then
      return __functions[k]
    end
  end,
  __newindex = function(t, k, v)
    if t.__array[k] == nil then
      _SP.Logger.LogWarn("LuaArray __newindex error , target index : %s is nil , Array index out of range", tostring(math.floor(k)))
    end
    if nil == v then
      _SP.Logger.LogWarn("LuaArray __newindex error , target index : %s is nil , Can not remove element by using  `nil`", tostring(math.floor(k)))
    end
    if false == IsInt(k) then
      _SP.Logger.LogWarn("LuaArray __newindex error , target index : %s is not a int", tostring(k))
    end
    t.__array[k] = v
  end,
  __ipairs = function(t)
    return ipairs(t.__array)
  end,
  __len = function(t)
    return #t.__array
  end,
  __tostring = function(self)
    return _SP.TableToString(self.__array)
  end
}

function __functions:OnConstruct()
  self.__array = {}
end

function __functions:Add(value)
  local len = #self.__array + 1
  self.__array[len] = value
  return len
end

function __functions:RemoveAt(pos)
  table.remove(self.__array, pos)
end

function __functions:Remove(value)
  local p = -1
  for i = 1, #self.__array do
    if self.__array[i] == value then
      p = i
      break
    end
  end
  if p > 0 then
    self:RemoveAt(p)
  end
  return p
end

function __functions:Find(Item)
  local p = -1
  for i = 1, #self.__array do
    if self.__array[i] == Item then
      p = i
      break
    end
  end
  return p
end

function __functions:Contains(Item)
  return -1 ~= self:Find(Item)
end

function __functions:Length()
  return #self.__array
end

function __functions:Get(index)
  return self[index]
end

function __functions:Set(index, item)
  self[index] = item
end

function __functions:Clear()
  self.__array = {}
end

function __functions:Sort(CompareFunc)
  table.sort(self.__array, CompareFunc)
end

function __functions:ForEach(callback)
  if nil == callback then
    return
  end
  for i = 1, #self.__array do
    callback(i, self.__array[i])
  end
end

function __functions:Append(otherArray)
  for i = 1, #otherArray do
    table.insert(self.__array, otherArray[i])
  end
end

function __functions:ToString()
  return _SP.TableToString(self.__array, nil, nil)
end

function __functions:__tostring()
  return _SP.TableToString(self.__array, nil, nil)
end

local maker = {}

function maker.New()
  return setmetatable({
    __array = {}
  }, newtable)
end

function maker.new()
  return setmetatable({
    __array = {}
  }, newtable)
end

function maker.newFromTable(table)
  return setmetatable({__array = table}, newtable)
end

return maker
