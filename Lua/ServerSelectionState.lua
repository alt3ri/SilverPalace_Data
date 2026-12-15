local ServerSelectionState = {}
ServerSelectionState.__index = ServerSelectionState

local function Data()
  return _SP.VersionUpdateManager.ServerSelectionData
end

function ServerSelectionState.New()
  local self = setmetatable({}, ServerSelectionState)
  self.targetId = nil
  self.targetToken = nil
  self.playerChoiceId = nil
  self.playerChoiceToken = nil
  self.failure = nil
  self.failureToken = nil
  return self
end

function ServerSelectionState:SetTarget(worldId)
  self.targetId = worldId
  self.targetToken = _SP.GEnv.AuthRequired and Data():GetAccountToken() or nil
  self.failure = nil
  self.failureToken = nil
  self.playerChoiceId = nil
  self.playerChoiceToken = nil
end

function ServerSelectionState:SetPlayerChoice(worldId)
  self:ClearTarget()
  self.playerChoiceId = worldId
  self.playerChoiceToken = _SP.GEnv.AuthRequired and Data():GetAccountToken() or nil
end

function ServerSelectionState:SetFailure(failure)
  self.targetId = nil
  self.targetToken = nil
  self.failure = failure
  self.failureToken = _SP.GEnv.AuthRequired and Data():GetAccountToken() or nil
end

function ServerSelectionState:ClearTarget()
  self.targetId = nil
  self.targetToken = nil
  self.failure = nil
  self.failureToken = nil
end

function ServerSelectionState:ClearPlayerChoice()
  self.playerChoiceId = nil
  self.playerChoiceToken = nil
end

function ServerSelectionState:GetKeepId()
  return self.targetId or self.playerChoiceId
end

function ServerSelectionState:ClearIfAccountChanged()
  local data = Data()
  local changed = self.targetToken ~= nil and not data:IsAccountTokenCurrent(self.targetToken) or nil ~= self.playerChoiceToken and not data:IsAccountTokenCurrent(self.playerChoiceToken) or nil ~= self.failureToken and not data:IsAccountTokenCurrent(self.failureToken)
  if changed then
    self:ClearTarget()
    self:ClearPlayerChoice()
  end
  return changed
end

return ServerSelectionState
