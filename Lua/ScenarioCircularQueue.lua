local ScenarioCircularQueue = _SP.LuaClass()

function ScenarioCircularQueue:OnConstruct(Capacity)
  self.Capacity = Capacity or 10
  self.Data = {}
  self.Front = 1
  self.Rear = 0
  self.Size = 0
end

function ScenarioCircularQueue:IsEmpty()
  return 0 == self.Size
end

function ScenarioCircularQueue:IsFull()
  return self.Size == self.Capacity
end

function ScenarioCircularQueue:GetSize()
  return self.Size
end

function ScenarioCircularQueue:GetCapacity()
  return self.Capacity
end

function ScenarioCircularQueue:_Resize(NewCapacity)
  local NewData = {}
  local Index = self.Front
  for i = 1, self.Size do
    NewData[i] = self.Data[Index]
    Index = Index % self.Capacity + 1
  end
  self.Data = NewData
  self.Capacity = NewCapacity
  self.Front = 1
  self.Rear = self.Size
end

function ScenarioCircularQueue:Enqueue(Item)
  if self:IsFull() then
    self:_Resize(self.Capacity << 1)
  end
  self.Rear = self.Rear % self.Capacity + 1
  self.Data[self.Rear] = Item
  self.Size = self.Size + 1
  return true
end

function ScenarioCircularQueue:Dequeue()
  if self:IsEmpty() then
    return nil
  end
  local Item = self.Data[self.Front]
  self.Data[self.Front] = nil
  self.Front = self.Front % self.Capacity + 1
  self.Size = self.Size - 1
  if self.Size > 0 and self.Size <= self.Capacity >> 2 and self.Capacity > 10 then
    self:_Resize(math.max(math.floor(self.Capacity >> 1), 10))
  end
  return Item
end

function ScenarioCircularQueue:Peek()
  if self:IsEmpty() then
    return nil
  end
  return self.Data[self.Front]
end

function ScenarioCircularQueue:Clear()
  self.Data = {}
  self.Front = 1
  self.Rear = 0
  self.Size = 0
end

function ScenarioCircularQueue:GetAllElements()
  local Elements = {}
  if self:IsEmpty() then
    return Elements
  end
  local Index = self.Front
  for i = 1, self.Size do
    table.insert(Elements, self.Data[Index])
    Index = Index % self.Capacity + 1
  end
  return Elements
end

return ScenarioCircularQueue
