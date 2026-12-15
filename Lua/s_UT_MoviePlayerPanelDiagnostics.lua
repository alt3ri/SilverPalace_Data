local System = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function System:OnConstruct()
  self.Context = nil
  self.Elapsed = 0
end

function System:Attach(Context)
  self.Context = Context
  self.Elapsed = 0
end

function System:Detach(Context)
  if nil == Context or self.Context == Context then
    self.Context = nil
    self.Elapsed = 0
  end
end

function System:OnCoreTick(DeltaTime)
  if not self.Context or not self.Context.IsPanelShown then
    return
  end
  self.Elapsed = self.Elapsed + math.max(DeltaTime or 0, 0)
  if self.Elapsed >= 0.2 then
    local Elapsed = self.Elapsed
    self.Elapsed = 0
    self.Context:SampleDiagnostics(Elapsed)
  end
end

function System:OnUnInitialize()
  self:Detach()
end

return System
