local Tuple = {}
Tuple.__index = Tuple

function Tuple.new()
  return setmetatable({
    _keys = {},
    _values = {},
    _indices = {}
  }, Tuple)
end

function Tuple:add(key, value)
  if self._indices[key] then
    return
  end
  local idx = #self._keys + 1
  self._keys[idx] = key
  self._indices[key] = idx
  self._values[key] = value
end

function Tuple:remove(key)
  local idx = self._indices[key]
  if not idx then
    return false
  end
  local lastKey = self._keys[#self._keys]
  self._keys[idx] = lastKey
  self._indices[lastKey] = idx
  self._keys[#self._keys] = nil
  self._indices[key] = nil
  self._values[key] = nil
  return true
end

function Tuple:update(key, newValue)
  if not self._indices[key] then
    return false
  end
  self._values[key] = newValue
  return true
end

function Tuple:get(key)
  return self._values[key]
end

function Tuple:count()
  return #self._keys
end

function Tuple:iterator()
  local i = 0
  local keys = self._keys
  local values = self._values
  return function()
    i = i + 1
    local k = keys[i]
    if k then
      return k, values[k]
    end
  end
end

function Tuple:__pairs()
  return self:iterator(), nil, nil
end

function Tuple:__len()
  return #self._keys
end

return Tuple
