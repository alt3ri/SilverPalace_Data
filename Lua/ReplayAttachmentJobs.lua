local Jobs = {}
Jobs.__index = Jobs
local MAX_JOBS, MAX_BYTES, MAX_ATTEMPTS = 200, 1073741824, 4
local FIELDS = {
  run_id = true,
  capture_token = true,
  base_url = true,
  record_id = true,
  status = true,
  attempts = true,
  created_at = true,
  next_at = true,
  request_id = true,
  deadline_at = true,
  error = true,
  sha256 = true,
  bytes = true,
  dungeon_id = true,
  armed_at = true,
  victory_at = true
}
local STATUS = {
  waiting = true,
  inflight = true,
  sent = true,
  failed = true
}

local function hex(value, size)
  return type(value) == "string" and #value == size and not value:find("[^0-9a-f]")
end

local function natural(value)
  return type(value) == "number" and value >= 0 and value < 9007199254740991 and 0 == value % 1
end

local function copy(value)
  local result = {}
  for key, item in pairs(value) do
    result[key] = type(item) == "table" and copy(item) or item
  end
  return result
end

local function safeError(value)
  return tostring(value or "REPLAY_FAILED"):gsub("[%c]", " "):sub(1, 256)
end

local function url(value)
  return type(value) == "string" and #value <= 2048 and value:match("^https?://[^/]+") and not value:find("[%s?#@\\%z\001-\031\127]") and value:sub(-1) ~= "/"
end

function Jobs.ValidateState(state)
  if type(state) ~= "table" or 2 ~= state.schema_version or "table" ~= type(state.records) then
    return false, "unsupported replay journal; schema 1 captures cannot be reused"
  end
  local count, seen = 0, {}
  for index in pairs(state.records) do
    if not (natural(index) and index >= 1) or not (index <= #state.records) then
      return false, "invalid replay records array"
    end
    count = count + 1
  end
  if count ~= #state.records or count > MAX_JOBS then
    return false, "invalid replay job count"
  end
  for _, record in ipairs(state.records) do
    if type(record) ~= "table" then
      return false, "invalid replay record"
    end
    for key in pairs(record) do
      if not FIELDS[key] then
        return false, "unknown replay field"
      end
    end
    if not hex(record.run_id, 32) or not hex(record.capture_token, 32) then
      return false, "invalid replay identity"
    end
    if not (type(record.dungeon_id) == "string" and record.dungeon_id:match("^[1-9]%d*$") and #record.dungeon_id <= 16) or not (tonumber(record.dungeon_id) <= 9007199254740991) then
      return false, "invalid replay dungeon"
    end
    if not (natural(record.armed_at) and record.armed_at > 0 and natural(record.victory_at)) or not (record.victory_at >= record.armed_at) then
      return false, "invalid replay capture timestamps"
    end
    if seen[record.run_id] then
      return false, "duplicate replay run"
    end
    seen[record.run_id] = true
    if not url(record.base_url) then
      return false, "invalid replay service"
    end
    if record.record_id ~= nil and not hex(record.record_id, 24) then
      return false, "invalid score id"
    end
    if not (STATUS[record.status] and natural(record.attempts)) or not (record.attempts <= MAX_ATTEMPTS) then
      return false, "invalid replay status"
    end
    if not natural(record.created_at) or not natural(record.next_at) then
      return false, "invalid replay clock"
    end
    if nil ~= record.error and ("string" ~= type(record.error) or not (#record.error <= 256)) then
      return false, "invalid replay error"
    end
    if nil ~= record.request_id and not hex(record.request_id, 32) then
      return false, "invalid replay request"
    end
    if nil ~= record.deadline_at and not natural(record.deadline_at) then
      return false, "invalid replay deadline"
    end
    if record.status == "inflight" and (not (record.request_id and record.record_id and record.deadline_at) or not (record.attempts > 0)) then
      return false, "incomplete inflight replay"
    end
    if record.status == "sent" and (not (record.record_id and hex(record.sha256, 64) and natural(record.bytes) and record.bytes > 0 and record.bytes <= MAX_BYTES) or not (record.attempts > 0)) then
      return false, "invalid completed replay"
    end
  end
  return true
end

function Jobs.New(deps, state)
  if nil == state then
    state = {
      schema_version = 2,
      records = {}
    }
  end
  local valid, reason = Jobs.ValidateState(state)
  if not valid then
    return nil, reason
  end
  return setmetatable({
    _deps = deps,
    _state = copy(state)
  }, Jobs)
end

function Jobs:GetState()
  return copy(self._state)
end

function Jobs:_Find(run_id)
  for _, record in ipairs(self._state.records) do
    if record.run_id == run_id then
      return record
    end
  end
end

function Jobs:_Commit(state)
  if self._error then
    return false, self._error
  end
  local valid, validation_error = Jobs.ValidateState(state)
  if not valid then
    return false, validation_error
  end
  local ok, saved, reason = pcall(self._deps.save, copy(state))
  if not ok or true ~= saved then
    self._error = safeError(ok and reason or saved)
    return false, self._error
  end
  self._state = state
  return true
end

function Jobs:_Update(run_id, callback)
  local state = copy(self._state)
  for _, record in ipairs(state.records) do
    if record.run_id == run_id then
      callback(record)
      return self:_Commit(state)
    end
  end
  return false, "REPLAY_JOB_MISSING"
end

function Jobs:AddVictory(capture, base_url, victory_at)
  if not (type(capture) == "table" and capture.armed == true and true ~= capture.cancelled and hex(capture.run_id, 32)) or not hex(capture.capture_token, 32) then
    return false, "capture is not armed"
  end
  local old = self:_Find(capture.run_id)
  if old then
    return old.capture_token == capture.capture_token and old.base_url == base_url and old.dungeon_id == capture.dungeon_id and old.armed_at == capture.armed_at and old.victory_at == victory_at, "REPLAY_JOB_CONFLICT"
  end
  local state = copy(self._state)
  if #state.records >= MAX_JOBS then
    for i, record in ipairs(state.records) do
      if record.status == "sent" then
        table.remove(state.records, i)
        break
      end
    end
  end
  if #state.records >= MAX_JOBS then
    return false, "REPLAY_JOURNAL_FULL"
  end
  local now = self._deps.now()
  state.records[#state.records + 1] = {
    run_id = capture.run_id,
    capture_token = capture.capture_token,
    base_url = base_url,
    dungeon_id = capture.dungeon_id,
    armed_at = capture.armed_at,
    victory_at = victory_at,
    status = "waiting",
    attempts = 0,
    created_at = now,
    next_at = now
  }
  return self:_Commit(state)
end

function Jobs:BindScore(run_id, record_id)
  local record = self:_Find(run_id)
  if not record then
    return true
  end
  if not hex(record_id, 24) then
    return false, "invalid score acknowledgement"
  end
  if record.record_id then
    return record.record_id == record_id, "REPLAY_SCORE_CONFLICT"
  end
  return self:_Update(run_id, function(candidate)
    candidate.record_id = record_id
  end)
end

function Jobs:_Failure(run_id, reason, retryable)
  if self._deps.log then
    pcall(self._deps.log, run_id .. ": " .. safeError(reason))
  end
  return self:_Update(run_id, function(record)
    record.status = retryable and record.attempts < MAX_ATTEMPTS and "waiting" or "failed"
    record.error = safeError(reason)
    record.request_id, record.deadline_at = nil, nil
    record.next_at = self._deps.now() + ({
      5,
      15,
      45,
      90
    })[math.max(1, record.attempts)]
  end)
end

function Jobs:_Poll(record)
  local result = self._deps.read("HighScore/replay-upload/" .. record.request_id .. ".result.json")
  if result then
    if type(result) ~= "table" or 2 ~= result.schema_version or result.request_id ~= record.request_id or result.run_id ~= record.run_id or result.capture_token ~= record.capture_token or result.record_id ~= record.record_id or type(result.ok) ~= "boolean" then
      return self:_Failure(record.run_id, "REPLAY_RESULT_BINDING", false)
    end
    if not result.ok then
      return self:_Failure(record.run_id, result.error, result.retryable == true)
    end
    if not (hex(result.sha256, 64) and natural(result.bytes) and result.bytes > 0) or not (result.bytes <= MAX_BYTES) then
      return self:_Failure(record.run_id, "REPLAY_RESULT_INVALID", false)
    end
    return self:_Update(record.run_id, function(candidate)
      candidate.status, candidate.sha256, candidate.bytes = "sent", result.sha256, result.bytes
      candidate.request_id, candidate.deadline_at, candidate.error = nil, nil, nil
    end)
  elseif self._deps.now() >= record.deadline_at then
    return self:_Failure(record.run_id, "REPLAY_WORKER_TIMEOUT", true)
  end
  return true
end

function Jobs:_Start(record)
  local id, guid_error = self._deps.guid()
  if not hex(id, 32) then
    return self:_Failure(record.run_id, guid_error or "invalid replay worker GUID", false)
  end
  local request = {
    schema_version = 2,
    request_id = id,
    run_id = record.run_id,
    capture_token = record.capture_token,
    record_id = record.record_id,
    base_url = record.base_url,
    dungeon_id = record.dungeon_id,
    armed_at = record.armed_at,
    victory_at = record.victory_at
  }
  local committed, reason = self:_Update(record.run_id, function(candidate)
    candidate.status, candidate.request_id = "inflight", id
    candidate.attempts = candidate.attempts + 1
    candidate.deadline_at = self._deps.now() + 1800
  end)
  if not committed then
    return false, reason
  end
  local started, error_message = self._deps.launch(request)
  if not started then
    return self:_Failure(record.run_id, error_message or "REPLAY_WORKER_LAUNCH", true)
  end
  return true
end

function Jobs:Tick()
  if self._error then
    return false, self._error
  end
  for _, record in ipairs(self._state.records) do
    if record.status == "inflight" then
      local ok, result, reason = pcall(self._Poll, self, copy(record))
      if not ok then
        return self:_Failure(record.run_id, result, false)
      end
      return result, reason
    end
  end
  for _, record in ipairs(self._state.records) do
    if record.status == "waiting" and record.record_id and self._deps.now() >= record.next_at then
      local ok, result, reason = pcall(self._Start, self, copy(record))
      if not ok then
        return self:_Failure(record.run_id, result, false)
      end
      if not result or "inflight" == (self:_Find(record.run_id) or {}).status then
        return result, reason
      end
    end
  end
  return true
end

return Jobs
