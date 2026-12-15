local __functions = {}
local mt = {}

function mt.__index(t, k)
  return __functions[k]
end

function mt:__tostring()
  return self:ToString()
end

local function createNode(key, value)
  return {
    key = key,
    value = value,
    prev = nil,
    next = nil
  }
end

function __functions:OnConstruct(capacity)
  self._capacity = capacity or 100
  self._size = 0
  self._cache = {}
  self._head = createNode(nil, nil)
  self._tail = createNode(nil, nil)
  self._head.next = self._tail
  self._tail.prev = self._head
end

function __functions:_moveToHead(node)
  self:_removeNode(node)
  self:_addToHead(node)
end

function __functions:_removeNode(node)
  node.prev.next = node.next
  node.next.prev = node.prev
end

function __functions:_addToHead(node)
  node.next = self._head.next
  node.prev = self._head
  self._head.next.prev = node
  self._head.next = node
end

function __functions:_popTail()
  local node = self._tail.prev
  self:_removeNode(node)
  return node
end

function __functions:Get(key)
  local node = self._cache[key]
  if node then
    self:_moveToHead(node)
    return node.value
  end
  return nil
end

function __functions:Set(key, value)
  local node = self._cache[key]
  local removedKey, removedValue
  if node then
    node.value = value
    self:_moveToHead(node)
  else
    node = createNode(key, value)
    self._cache[key] = node
    self:_addToHead(node)
    self._size = self._size + 1
    if self._size > self._capacity then
      local tailNode = self:_popTail()
      self._cache[tailNode.key] = nil
      self._size = self._size - 1
      removedKey = tailNode.key
      removedValue = tailNode.value
    end
  end
  return removedKey, removedValue
end

function __functions:Contains(key)
  return self._cache[key] ~= nil
end

function __functions:Remove(key)
  local node = self._cache[key]
  if node then
    self:_removeNode(node)
    self._cache[key] = nil
    self._size = self._size - 1
    return node.value
  end
  return nil
end

function __functions:RemoveLast()
  if self._size <= 0 then
    return nil
  end
  local tailNode = self:_popTail()
  self._cache[tailNode.key] = nil
  self._size = self._size - 1
  return tailNode.key, tailNode.value
end

function __functions:Clear()
  self._cache = {}
  self._size = 0
  self._head.next = self._tail
  self._tail.prev = self._head
end

function __functions:Count()
  return self._size
end

function __functions:GetCapacity()
  return self._capacity
end

function __functions:IsFull()
  return self._size >= self._capacity
end

function __functions:IsEmpty()
  return self._size <= 0
end

function __functions:SetCapacity(capacity)
  if capacity < 1 then
    _SP.Logger.LogWarn("LuaLRU:SetCapacity - Capacity must be greater than 0")
    return
  end
  self._capacity = capacity
  while capacity < self._size do
    local tailNode = self:_popTail()
    self._cache[tailNode.key] = nil
    self._size = self._size - 1
  end
end

function __functions:ForEach(func)
  if not func then
    return
  end
  local node = self._head.next
  while node ~= self._tail do
    func(node.key, node.value)
    node = node.next
  end
end

function __functions:ToString()
  local t = {}
  local node = self._head.next
  while node ~= self._tail do
    table.insert(t, string.format("%s = %s", tostring(node.key), tostring(node.value)))
    node = node.next
  end
  return string.format("LRU[%d/%d] {%s}", self._size, self._capacity, table.concat(t, ", "))
end

local maker = {}

function maker.New(capacity)
  local lru = {}
  setmetatable(lru, mt)
  lru:OnConstruct(capacity)
  return lru
end

maker.new = maker.New
return maker
