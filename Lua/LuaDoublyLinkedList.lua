local DoublyLinkedList = {}
DoublyLinkedList.__index = DoublyLinkedList

function DoublyLinkedList.new()
  return setmetatable({
    _values = {},
    _next = {},
    _prev = {},
    _head = nil,
    _tail = nil,
    _count = 0
  }, DoublyLinkedList)
end

function DoublyLinkedList:add(key, value)
  if self._values[key] ~= nil then
    return false
  end
  self._values[key] = value
  if nil == self._head then
    self._head = key
    self._tail = key
  else
    local oldTail = self._tail
    self._next[oldTail] = key
    self._prev[key] = oldTail
    self._tail = key
  end
  self._count = self._count + 1
  return true
end

function DoublyLinkedList:remove(key)
  if self._values[key] == nil then
    return false
  end
  local prevNode = self._prev[key]
  local nextNode = self._next[key]
  if prevNode then
    self._next[prevNode] = nextNode
  else
    self._head = nextNode
  end
  if nextNode then
    self._prev[nextNode] = prevNode
  else
    self._tail = prevNode
  end
  self._values[key] = nil
  self._next[key] = nil
  self._prev[key] = nil
  self._count = self._count - 1
  return true
end

function DoublyLinkedList:pop()
  local key = self._head
  if nil == key then
    return nil, nil
  end
  local value = self._values[key]
  self:remove(key)
  return key, value
end

function DoublyLinkedList:update(key, newValue)
  if self._values[key] == nil then
    return false
  end
  self._values[key] = newValue
  return true
end

function DoublyLinkedList:get(key)
  return self._values[key]
end

function DoublyLinkedList:count()
  return self._count
end

local function _linked_iter(t, currentKey)
  local nextKey
  if nil == currentKey then
    nextKey = t._head
  else
    nextKey = t._next[currentKey]
  end
  if nil ~= nextKey then
    return nextKey, t._values[nextKey]
  end
end

function DoublyLinkedList:__pairs()
  local nextKey = self._head
  
  local function iterator()
    local currentKey = nextKey
    if nil == currentKey then
      return nil
    end
    nextKey = self._next[currentKey]
    return currentKey, self._values[currentKey]
  end
  
  return iterator, nil, nil
end

function DoublyLinkedList:__len()
  return self._count
end

return DoublyLinkedList
