local ScenarioPriorityQueue = _SP.LuaClass()

function ScenarioPriorityQueue:OnConstruct(comparator)
  self._Heap = {}
  self._Indices = {}
  self._Comparator = comparator or function()
    return false
  end
end

local function _Parent(Index)
  return Index >> 1
end

local function _Left(Index)
  return 2 * Index
end

local function _Right(Index)
  return 2 * Index + 1
end

function ScenarioPriorityQueue:_Swap(i, j)
  local Heap = self._Heap
  local Indices = self._Indices
  Heap[i], Heap[j] = Heap[j], Heap[i]
  Indices[Heap[i]] = i
  Indices[Heap[j]] = j
end

function ScenarioPriorityQueue:_HeapifyUp(Index)
  local p = _Parent(Index)
  if Index > 1 and self._Comparator(self._Heap[Index], self._Heap[p]) then
    self:_Swap(Index, p)
    self:_HeapifyUp(p)
    return true
  end
  return false
end

function ScenarioPriorityQueue:_HeapifyDown(index)
  local Heap = self._Heap
  local Size = #Heap
  local L = _Left(index)
  local R = _Right(index)
  local Smallest = index
  if Size >= L and self._Comparator(Heap[L], Heap[Smallest]) then
    Smallest = L
  end
  if Size >= R and self._Comparator(Heap[R], Heap[Smallest]) then
    Smallest = R
  end
  if Smallest ~= index then
    self:_Swap(index, Smallest)
    self:_HeapifyDown(Smallest)
    return true
  end
  return false
end

function ScenarioPriorityQueue:Push(data)
  if self._Indices[data] ~= nil then
    self:Update(data)
    return
  end
  table.insert(self._Heap, data)
  local Index = #self._Heap
  self._Indices[data] = Index
  self:_HeapifyUp(Index)
end

function ScenarioPriorityQueue:Pop()
  if 0 == #self._Heap then
    return nil
  end
  local Data = self._Heap[1]
  if 1 == #self._Heap then
    self._Heap = {}
    self._Indices[Data] = nil
  else
    self._Heap[1] = table.remove(self._Heap)
    self._Indices[self._Heap[1]] = 1
    self._Indices[Data] = nil
    self:_HeapifyDown(1)
  end
  return Data
end

function ScenarioPriorityQueue:Peek()
  if #self._Heap > 0 then
    return self._Heap[1]
  end
  return nil
end

function ScenarioPriorityQueue:Update(data)
  local Index = self._Indices[data]
  if not Index then
    return
  end
  if not self:_HeapifyUp(Index) then
    self:_HeapifyDown(Index)
  end
end

function ScenarioPriorityQueue:Contains(data)
  return self._Indices[data] ~= nil
end

function ScenarioPriorityQueue:Size()
  return #self._Heap
end

function ScenarioPriorityQueue:IsEmpty()
  return 0 == #self._Heap
end

function ScenarioPriorityQueue:Clear()
  self._Heap = {}
  self._Indices = {}
end

function ScenarioPriorityQueue:Remove(data)
  local Index = self._Indices[data]
  if not Index then
    return
  end
  local Heap = self._Heap
  local Indices = self._Indices
  if Index == #Heap then
    table.remove(Heap)
    Indices[data] = nil
  else
    Heap[Index] = table.remove(Heap)
    Indices[Heap[Index]] = Index
    Indices[data] = nil
    if not self:_HeapifyUp(Index) then
      self:_HeapifyDown(Index)
    end
  end
end

function ScenarioPriorityQueue:ReHeap()
  local Heap = self._Heap
  local Size = #Heap
  if Size <= 1 then
    return
  end
  for i = _Parent(Size), 1, -1 do
    self:_HeapifyDown(i)
  end
end

return ScenarioPriorityQueue
