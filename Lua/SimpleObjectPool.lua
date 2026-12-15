local SimpleObjectPool = {}
SimpleObjectPool.__index = SimpleObjectPool

function SimpleObjectPool:new(Template, MaxNum)
  local PoolObj = {
    Template = Template,
    Pool = {},
    Num = 0,
    MaxNum = MaxNum or 50
  }
  setmetatable(PoolObj, self)
  return PoolObj
end

function SimpleObjectPool:Prepare(Count)
  for i = 1, Count do
    local NewObj = self:CreateNewObject()
    self.Pool[NewObj] = true
    self.Num = self.Num + 1
  end
end

function SimpleObjectPool:PopObject()
  local Obj = next(self.Pool)
  if Obj then
    self:ResetObject(Obj)
    self.Pool[Obj] = nil
    self.Num = self.Num - 1
    return Obj
  end
  return self:CreateNewObject()
end

function SimpleObjectPool:PushObject(Object)
  if not Object then
    _SP.Logger.LogWarn("SimpleObjectPool:PushObject Object is nil")
    return
  end
  if self.Num >= self.MaxNum then
    return
  end
  if self.Pool[Object] then
    _SP.Logger.LogWarn("SimpleObjectPool:PushObject Object is already in the pool")
    return
  end
  _SP.SPUtil.ResetTable(Object)
  self.Pool[Object] = true
  self.Num = self.Num + 1
end

function SimpleObjectPool:CreateNewObject()
  local NewObj = {}
  self:ResetObject(NewObj)
  return NewObj
end

function SimpleObjectPool:ResetObject(Object)
  _SP.SPUtil.ResetTable(Object)
  if self.Template then
    for k, v in pairs(self.Template) do
      Object[k] = v
    end
  end
end

return SimpleObjectPool
