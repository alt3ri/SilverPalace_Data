local CreateRolePhaseData = {}
CreateRolePhaseData.__metatable = false
CreateRolePhaseData.__index = CreateRolePhaseData

function CreateRolePhaseData:__newindex(key, value)
  _SP.Logger.LogWarn("[CreateRolePhaseData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function CreateRolePhaseData:__tostring()
  return self:ToString()
end

function CreateRolePhaseData.New(name, phase_cfg)
  local instance = _SP.SPUtil.MakeDeepConst(setmetatable({
    Name = name,
    Phase = phase_cfg.Phase,
    NextPhases = phase_cfg.NextPhases,
    PuzzleEvent = phase_cfg.PuzzleEvent,
    WidgetName = phase_cfg.WidgetName,
    WidgetTiming = phase_cfg.WidgetTiming,
    AudioID = phase_cfg.AudioID
  }, CreateRolePhaseData))
  return instance
end

function CreateRolePhaseData:IsNextPhase(phase)
  if self.NextPhases == nil then
    return false
  end
  for _, next_phase in ipairs(self.NextPhases) do
    if next_phase == phase then
      return true
    end
  end
  return false
end

function CreateRolePhaseData:IsEndPhase()
  return self.NextPhases == nil or #self.NextPhases < 1
end

function CreateRolePhaseData:ToString()
  return self.Name
end

return CreateRolePhaseData
