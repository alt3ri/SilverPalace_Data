local CheckerAgent = {}

function CheckerAgent:OnConstruct(...)
  self.CheckTbl = {}
  self.CheckTbl_PendingRemove = {}
  self.CheckTbl_PendingAdd = {}
  self.NextRetID = 1
  self.Delegate_CheckFunc = _SP.DeclarationUtil.LuaDelegate()
end

function CheckerAgent:Clear()
  self.CheckTbl = {}
  self.CheckTbl_PendingRemove = {}
  self.CheckTbl_PendingAdd = {}
  self.Delegate_CheckFunc:UnBind()
end

function CheckerAgent:AddCheckerObject(...)
  self.NextRetID = self.NextRetID + 1
  self.CheckTbl_PendingAdd[self.NextRetID] = {
    ...
  }
  return self.NextRetID
end

function CheckerAgent:RemoveCheckerObject(CheckerID)
  self.CheckTbl_PendingRemove[CheckerID] = true
end

function CheckerAgent:RegisterCheckerFunc(LuaObject, CallBackFunc, ...)
  self.Delegate_CheckFunc:Bind(LuaObject, CallBackFunc, ...)
end

function CheckerAgent:UnRegisterCheckerFunc()
  self.Delegate_CheckFunc:UnBind()
end

function CheckerAgent:DoAgentCheck()
  if not self.Delegate_CheckFunc:IsBinded() then
    return
  end
  if next(self.CheckTbl_PendingAdd) then
    for CheckID, Args in pairs(self.CheckTbl_PendingAdd) do
      self.CheckTbl[CheckID] = Args
      self.CheckTbl_PendingAdd[CheckID] = nil
    end
  end
  if next(self.CheckTbl_PendingRemove) then
    for CheckID, _ in pairs(self.CheckTbl_PendingRemove) do
      self.CheckTbl[CheckID] = nil
      self.CheckTbl_PendingRemove[CheckID] = nil
    end
  end
  for CheckID, Args in pairs(self.CheckTbl) do
    self.Delegate_CheckFunc:Execute(CheckID, table.unpack(Args))
  end
end

return _SP.LuaClass(CheckerAgent)
