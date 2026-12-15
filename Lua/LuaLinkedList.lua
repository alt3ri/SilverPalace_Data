local __functions = {}

local function new_node(value)
  return {value = value, next = nil}
end

local mt = {}

function mt.__index(t, k)
  return __functions[k]
end

function mt:__tostring()
  return self:ToString()
end

function mt:__len()
  return self.Length
end

function __functions:OnConstruct()
  self.Head = nil
  self.Tail = nil
  self.Length = 0
end

function __functions:Add(value)
  local node = new_node(value)
  if not self.Head then
    self.Head = node
    self.Tail = node
  else
    self.Tail.next = node
    self.Tail = node
  end
  self.Length = self.Length + 1
  return node
end

function __functions:Insert(index, value)
  if index < 1 or index > self.Length + 1 then
    _SP.Logger.LogWarn("Insert index out of range: " .. tostring(index))
  end
  local node = new_node(value)
  if 1 == index then
    node.next = self.Head
    self.Head = node
    if 0 == self.Length then
      self.Tail = node
    end
  else
    local prev = self.Head
    for i = 1, index - 2 do
      prev = prev.next
    end
    node.next = prev.next
    prev.next = node
    if node.next == nil then
      self.Tail = node
    end
  end
  self.Length = self.Length + 1
end

function __functions:Remove(value)
  local prev
  local curr = self.Head
  local idx = 1
  while curr do
    if curr.value == value then
      if prev then
        prev.next = curr.next
      else
        self.Head = curr.next
      end
      if curr == self.Tail then
        self.Tail = prev
      end
      self.Length = self.Length - 1
      return idx
    end
    prev = curr
    curr = curr.next
    idx = idx + 1
  end
  return -1
end

function __functions:RemoveAt(index)
  if index < 1 or index > self.Length then
    _SP.Logger.LogWarn("RemoveAt index out of range: " .. tostring(index))
  end
  local prev
  local curr = self.Head
  for i = 1, index - 1 do
    prev = curr
    curr = curr.next
  end
  if prev then
    prev.next = curr.next
  else
    self.Head = curr.next
  end
  if curr == self.Tail then
    self.Tail = prev
  end
  self.Length = self.Length - 1
end

function __functions:Find(value)
  local curr = self.Head
  local idx = 1
  while curr do
    if curr.value == value then
      return idx
    end
    curr = curr.next
    idx = idx + 1
  end
  return -1
end

function __functions:Contains(value)
  return -1 ~= self:Find(value)
end

function __functions:Clear()
  self.Head = nil
  self.Tail = nil
  self.Length = 0
end

function __functions:Get(index)
  if index < 1 or index > self.Length then
    _SP.Logger.LogWarn("Get index out of range: " .. tostring(index))
    return nil
  end
  local curr = self.Head
  for i = 1, index - 1 do
    curr = curr.next
  end
  return curr.value
end

function __functions:Set(index, value)
  if index < 1 or index > self.Length then
    _SP.Logger.LogWarn("Set index out of range: " .. tostring(index))
    return
  end
  local curr = self.Head
  for i = 1, index - 1 do
    curr = curr.next
  end
  curr.value = value
end

function __functions:ForEach(func)
  if not func then
    return
  end
  local curr = self.Head
  local idx = 1
  while curr do
    func(idx, curr.value)
    curr = curr.next
    idx = idx + 1
  end
end

function __functions:ToString()
  local t = {}
  local curr = self.Head
  while curr do
    table.insert(t, tostring(curr.value))
    curr = curr.next
  end
  return "{" .. table.concat(t, ", ") .. "}"
end

local maker = {}

function maker.New()
  local list = {Length = 0}
  setmetatable(list, mt)
  list:OnConstruct()
  return list
end

maker.new = maker.New
return maker
