local Queue = {}
Queue.__index = Queue
local MAX_RECORDS = 200
local MAX_SENT_RECORDS = 100
local MAX_ERROR_LENGTH = 256
local VALID_STATUS = {
  pending = true,
  inflight = true,
  sent = true,
  failed = true
}
local RECORD_FIELDS = {
  run_id = true,
  endpoint = true,
  body = true,
  status = true,
  attempts = true,
  next_at = true,
  created_at = true,
  started_at = true,
  deadline_at = true,
  finished_at = true,
  last_error = true,
  last_status = true,
  verification = true
}

local function isFinite(value)
  return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function isNonEmptyString(value)
  return type(value) == "string" and "" ~= value
end

local function copyRecord(record)
  local copy = {}
  for key, value in pairs(record) do
    copy[key] = value
  end
  return copy
end

local function copyState(state)
  local copy = {
    schema_version = 1,
    records = {}
  }
  for index, record in ipairs(state.records) do
    copy.records[index] = copyRecord(record)
  end
  return copy
end

local function boundedError(message)
  return tostring(message or "unknown error"):gsub("[%c]", " "):sub(1, MAX_ERROR_LENGTH)
end

local function denseLength(array, label)
  assert(type(array) == "table", label .. " must be an array")
  local count = 0
  for key in pairs(array) do
    assert(isFinite(key) and key >= 1 and 0 == key % 1, label .. " has invalid keys")
    count = count + 1
  end
  for index = 1, count do
    assert(nil ~= array[index], label .. " must be dense")
  end
  return count
end

local function validateState(state, maxAttempts)
  assert(type(state) == "table" and 1 == state.schema_version, "unsupported outbox schema")
  local count = denseLength(state.records, "outbox records")
  assert(count <= MAX_RECORDS, "outbox exceeds record limit")
  local seen = {}
  for _, record in ipairs(state.records) do
    assert(type(record) == "table", "outbox record must be a table")
    for key in pairs(record) do
      assert(RECORD_FIELDS[key], "unknown outbox record field")
    end
    assert(isNonEmptyString(record.run_id), "invalid outbox run_id")
    assert(not seen[record.run_id], "duplicate outbox run_id")
    seen[record.run_id] = true
    assert(isNonEmptyString(record.endpoint), "invalid outbox endpoint")
    assert(isNonEmptyString(record.body), "invalid outbox body")
    assert(record.verification == nil or isNonEmptyString(record.verification), "invalid outbox verification")
    assert(VALID_STATUS[record.status], "invalid outbox status")
    assert(isFinite(record.attempts) and 0 == record.attempts % 1 and record.attempts >= 0 and maxAttempts >= record.attempts, "invalid outbox attempts")
    assert(isFinite(record.next_at) and record.next_at >= 0, "invalid outbox next_at")
    if record.status == "inflight" or record.status == "sent" then
      assert(record.attempts > 0, "sent/inflight outbox record has no attempt")
    end
    for _, key in ipairs({
      "created_at",
      "started_at",
      "deadline_at",
      "finished_at"
    }) do
      assert(nil == record[key] or isFinite(record[key]) and record[key] >= 0, "invalid outbox timestamp: " .. key)
    end
    if record.status == "inflight" then
      assert(nil ~= record.deadline_at, "inflight outbox record has no deadline")
    end
    assert(nil == record.last_error or type(record.last_error) == "string" and #record.last_error <= MAX_ERROR_LENGTH, "invalid outbox last_error")
    assert(nil == record.last_status or isFinite(record.last_status) and 0 == record.last_status % 1 and record.last_status >= 0 and record.last_status <= 599, "invalid outbox last_status")
  end
end

function Queue.ValidateState(savedState, maxAttempts)
  maxAttempts = maxAttempts or 4
  assert(isFinite(maxAttempts) and maxAttempts >= 1 and 0 == maxAttempts % 1, "invalid maximum attempts")
  validateState(savedState, maxAttempts)
  return true
end

local function findRecord(state, runID)
  for _, record in ipairs(state.records) do
    if record.run_id == runID then
      return record
    end
  end
end

local function trimSent(state, makeRoom)
  local sentCount = 0
  for _, record in ipairs(state.records) do
    if record.status == "sent" then
      sentCount = sentCount + 1
    end
  end
  local index = 1
  while index <= #state.records do
    local needsRoom = makeRoom and #state.records >= MAX_RECORDS
    if state.records[index].status == "sent" and (sentCount > MAX_SENT_RECORDS or needsRoom) then
      table.remove(state.records, index)
      sentCount = sentCount - 1
    else
      index = index + 1
    end
  end
end

function Queue:_Log(message)
  if self._deps.log then
    pcall(self._deps.log, boundedError(message))
  end
end

function Queue:_Now()
  local now = self._deps.now()
  assert(isFinite(now) and now >= 0, "queue clock must return a nonnegative epoch")
  return now
end

function Queue:_Commit(candidate)
  local ok, saved, reason = pcall(self._deps.save, copyState(candidate))
  if not ok or true ~= saved then
    self._storageError = boundedError("outbox persistence failed: " .. tostring(ok and reason or saved))
    self._active = nil
    self:_Log(self._storageError)
    return false, self._storageError
  end
  self._state = candidate
  return true
end

function Queue.New(deps, savedState)
  assert(type(deps) == "table" and type(deps.now) == "function" and "function" == type(deps.send) and "function" == type(deps.save), "invalid queue dependencies")
  assert(deps.validate == nil or "function" == type(deps.validate), "invalid queue validator")
  local self = setmetatable({
    _deps = deps,
    _timeout = deps.timeout_secs or 10,
    _maxAttempts = deps.max_attempts or 4,
    _retryDelays = deps.retry_delays or {
      2,
      5,
      15
    },
    _seen = {},
    _usedRequestIDs = {}
  }, Queue)
  assert(isFinite(self._timeout) and self._timeout > 0, "invalid queue timeout")
  assert(isFinite(self._maxAttempts) and self._maxAttempts >= 1 and 0 == self._maxAttempts % 1, "invalid maximum attempts")
  local delayCount = denseLength(self._retryDelays, "retry delays")
  assert(delayCount >= self._maxAttempts - 1, "insufficient retry delays")
  for _, delay in ipairs(self._retryDelays) do
    assert(isFinite(delay) and delay >= 0, "invalid retry delay")
  end
  if nil == savedState then
    savedState = {
      schema_version = 1,
      records = {}
    }
  end
  Queue.ValidateState(savedState, self._maxAttempts)
  self._state = copyState(savedState)
  local recovered = false
  for _, record in ipairs(self._state.records) do
    self._seen[record.run_id] = {
      endpoint = record.endpoint,
      body = record.body,
      verification = record.verification
    }
    if record.status == "inflight" then
      record.status = "pending"
      record.next_at = self:_Now()
      record.started_at = nil
      record.deadline_at = nil
      record.last_error = "recovered interrupted request"
      recovered = true
    end
  end
  if recovered then
    self:_Commit(self._state)
  end
  return self
end

function Queue:GetState()
  return copyState(self._state)
end

function Queue:GetRecord(runID)
  local record = findRecord(self._state, runID)
  return record and copyRecord(record) or nil
end

function Queue:GetRequestRunID(requestID)
  if not self._storageError and self._active and self._active.request_id == requestID then
    return self._active.run_id
  end
end

function Queue:Enqueue(runID, endpoint, body, verification)
  if not (isNonEmptyString(runID) and isNonEmptyString(endpoint)) or not isNonEmptyString(body) then
    return false, "run_id, endpoint and encoded body must be nonempty strings"
  end
  if nil ~= verification and not isNonEmptyString(verification) then
    return false, "encoded verification must be a nonempty string when provided"
  end
  local seen = self._seen[runID]
  if seen then
    if seen.endpoint == endpoint and seen.body == body and seen.verification == verification then
      return true
    end
    return false, "run_id conflicts with an existing endpoint, body or verification"
  end
  if self._storageError then
    return false, self._storageError
  end
  local candidate = copyState(self._state)
  trimSent(candidate, true)
  if #candidate.records >= MAX_RECORDS then
    return false, "outbox is full; unresolved records were preserved"
  end
  local now = self:_Now()
  candidate.records[#candidate.records + 1] = {
    run_id = runID,
    endpoint = endpoint,
    body = body,
    status = "pending",
    attempts = 0,
    created_at = now,
    next_at = now,
    verification = verification
  }
  local saved, reason = self:_Commit(candidate)
  if not saved then
    return false, reason
  end
  self._seen[runID] = {
    endpoint = endpoint,
    body = body,
    verification = verification
  }
  if self._deps.defer_send ~= true then
    self:Tick()
  end
  return true
end

function Queue:_FinishAttempt(runID, retryable, message, statusCode)
  local candidate = copyState(self._state)
  local record = findRecord(candidate, runID)
  if not record then
    return false
  end
  record.last_error = boundedError(message)
  record.last_status = statusCode
  record.started_at = nil
  record.deadline_at = nil
  if retryable and record.attempts < self._maxAttempts then
    record.status = "pending"
    record.next_at = self:_Now() + self._retryDelays[record.attempts]
  else
    record.status = "failed"
    record.finished_at = self:_Now()
    self:_Log("run report stopped: " .. record.run_id .. ": " .. record.last_error)
  end
  return self:_Commit(candidate)
end

function Queue:Tick()
  if self._storageError then
    return false, self._storageError
  end
  local now = self:_Now()
  if self._active then
    if now >= self._active.deadline_at then
      local runID = self._active.run_id
      self._active = nil
      return self:_FinishAttempt(runID, true, "request timed out", 0)
    end
    return false
  end
  for _, record in ipairs(self._state.records) do
    if record.status == "pending" and now >= record.next_at then
      if record.attempts >= self._maxAttempts then
        return self:_FinishAttempt(record.run_id, false, "maximum attempts reached after restart", nil)
      end
      if self._deps.validate then
        local ok, valid, validationError = pcall(self._deps.validate, copyRecord(record))
        if not ok or true ~= valid then
          local reason = ok and validationError or valid or "validation rejected"
          return self:_FinishAttempt(record.run_id, false, "Local file verification failed: " .. tostring(reason), nil)
        end
        now = self:_Now()
      end
      local candidate = copyState(self._state)
      local outgoing = findRecord(candidate, record.run_id)
      outgoing.status = "inflight"
      outgoing.attempts = outgoing.attempts + 1
      outgoing.started_at = now
      outgoing.deadline_at = now + self._timeout
      local saved, reason = self:_Commit(candidate)
      if not saved then
        return false, reason
      end
      local ok, requestID, sendError = pcall(self._deps.send, outgoing.endpoint, outgoing.body)
      local validID = isNonEmptyString(requestID) or isFinite(requestID) and requestID > 0 and 0 == requestID % 1
      if not (ok and validID) or self._usedRequestIDs[requestID] then
        local message = not ok and requestID or sendError or "transport returned invalid/reused request ID"
        return self:_FinishAttempt(outgoing.run_id, true, message, 0)
      end
      self._usedRequestIDs[requestID] = true
      self._active = {
        run_id = outgoing.run_id,
        request_id = requestID,
        deadline_at = outgoing.deadline_at
      }
      return true
    end
  end
  return false
end

function Queue:OnResponse(requestID, statusCode, _body)
  local runID = self:GetRequestRunID(requestID)
  if not runID then
    return false
  end
  if not isFinite(statusCode) or 0 ~= statusCode % 1 or statusCode < 0 or statusCode > 599 then
    statusCode = 0
  end
  self._active = nil
  if 201 == statusCode then
    local candidate = copyState(self._state)
    local record = findRecord(candidate, runID)
    record.status = "sent"
    record.finished_at = self:_Now()
    record.started_at = nil
    record.deadline_at = nil
    record.last_error = nil
    record.last_status = statusCode
    trimSent(candidate, false)
    return self:_Commit(candidate)
  end
  local retryable = 0 == statusCode or 408 == statusCode or 429 == statusCode or statusCode >= 500
  return self:_FinishAttempt(runID, retryable, "HTTP " .. tostring(statusCode), statusCode)
end

return Queue
