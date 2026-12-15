local SpawnState = {
  Pending = 1,
  Completed = 2,
  Canceled = 3
}
local lt_HD_DecorationSpawnRequestHandle = {}
lt_HD_DecorationSpawnRequestHandle.__index = lt_HD_DecorationSpawnRequestHandle

function lt_HD_DecorationSpawnRequestHandle:New(Spawner, RequestID)
  return setmetatable({
    Spawner = Spawner,
    RequestID = RequestID,
    State = SpawnState.Pending
  }, lt_HD_DecorationSpawnRequestHandle)
end

function lt_HD_DecorationSpawnRequestHandle:Complete()
  if not self:IsPending() then
    return
  end
  self.State = SpawnState.Completed
  self.Spawner = nil
end

function lt_HD_DecorationSpawnRequestHandle:Cancel()
  if not self:IsPending() then
    return false
  end
  local Spawner = self.Spawner
  self.State = SpawnState.Canceled
  self.Spawner = nil
  return nil ~= Spawner and Spawner:CancelRequest(self.RequestID) or false
end

function lt_HD_DecorationSpawnRequestHandle:IsPending()
  return self.State == SpawnState.Pending
end

return lt_HD_DecorationSpawnRequestHandle
