local __functions = {}
local mt = {}

function mt.__index(t, k)
  return __functions[k]
end

function mt:__tostring()
  return self:ToString()
end

function mt:__len()
  return self:Length()
end

function __functions:OnConstruct()
  self._first = 1
  self._last = 0
  self._data = {}
end

function __functions:Enqueue(value)
  self._last = self._last + 1
  self._data[self._last] = value
end

function __functions:Dequeue()
  if self._first > self._last then
    return nil
  end
  local value = self._data[self._first]
  self._data[self._first] = nil
  self._first = self._first + 1
  return value
end

function __functions:Peek()
  if self._first > self._last then
    return nil
  end
  return self._data[self._first]
end

function __functions:Clear()
  self._data = {}
  self._first = 1
  self._last = 0
end

function __functions:Length()
  return self._last - self._first + 1
end

function __functions:IsEmpty()
  return 0 == self:Length()
end

function __functions:ForEach(func)
  if not func then
    return
  end
  for i = self._first, self._last do
    func(i - self._first + 1, self._data[i])
  end
end

function __functions:BatchDequeue(n)
  local items = {}
  n = n or 1
  for i = 1, n do
    local value = self:Dequeue()
    if nil == value then
      break
    end
    items[#items + 1] = value
  end
  return items
end

function __functions:ToString()
  return _SP.TableToString(self._data)
end

function mt:__pairs()
  local i = self._first - 1
  return function()
    i = i + 1
    if i <= self._last then
      return i - self._first + 1, self._data[i]
    end
  end
end

local maker = {}

function maker.New(init)
  local queue = {}
  setmetatable(queue, mt)
  queue:OnConstruct()
  if init then
    for _, v in ipairs(init) do
      queue:Enqueue(v)
    end
  end
  return queue
end

maker.new = maker.New
return maker
