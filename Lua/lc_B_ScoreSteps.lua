local lc_B_ScoreSteps = {}

function lc_B_ScoreSteps:OnConstruct()
  self.Steps = {}
  self.CurrentPhase = nil
end

function lc_B_ScoreSteps:SetCurrentPhase(phase)
  self.CurrentPhase = phase
end

function lc_B_ScoreSteps:Push(data)
  if data.Phase == nil then
    data.Phase = self.CurrentPhase
  end
  table.insert(self.Steps, data)
end

function lc_B_ScoreSteps:GetAll()
  return self.Steps
end

function lc_B_ScoreSteps:Count()
  return #self.Steps
end

return _SP.LuaClass(lc_B_ScoreSteps)
