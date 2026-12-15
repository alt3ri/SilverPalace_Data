local Reporter = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local json = require("Util/Json/dkjson")
local Payload = require("Module/MainModule_DungeonTest/HighScore/RunReportPayload")
local Queue = require("Module/MainModule_DungeonTest/HighScore/RunReportQueue")
local Verifier = require("Module/MainModule_DungeonTest/HighScore/LocalFileVerifier")
local Defaults = require("Module/MainModule_DungeonTest/HighScore/ReportSettings")
local WorkerLauncher = require("Module/MainModule_DungeonTest/HighScore/ContextWorkerLauncher")
local ReplayJobs = require("Module/MainModule_DungeonTest/HighScore/ReplayAttachmentJobs")
local CONTEXT_PATH = "HighScore/context.json"
local OUTBOX_PATHS = {
  "HighScore/outbox.json",
  "HighScore/outbox.backup.json"
}
local PREPARATION_PATHS = {
  "HighScore/preparations.json",
  "HighScore/preparations.backup.json"
}
local REPLAY_PATHS = {
  "HighScore/attachments.v2.json",
  "HighScore/attachments.v2.backup.json"
}
local SETTINGS_PATH = "HighScore/settings.json"
local WORKER_SCRIPT = "Tool/HighScore/prepare-context.ps1"
local REQUEST_TIMEOUT = 10
local replay_session_owner

local function new_guid()
  local ok, id, reason = pcall(function()
    local value = UE.UKismetGuidLibrary.Conv_GuidToString(UE.UKismetGuidLibrary.NewGuid())
    if type(value) ~= "string" then
      return nil, "GUID conversion did not return a string"
    end
    value = value:gsub("%-", ""):lower()
    if 32 ~= #value or value:find("[^0-9a-f]") then
      return nil, "GUID conversion returned an invalid identifier"
    end
    return value
  end)
  if not ok or not id then
    reason = "cannot generate HighScore GUID: " .. tostring(ok and reason or id)
    pcall(function()
      _SP.Logger.LogError("[DungeonTestHighScore] %s", reason)
    end)
    return nil, reason
  end
  return id
end

local function recorder()
  local manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  return manager and manager:GetGameSystem(UE.USPBattleRecorder.StaticClass())
end

local function decode(content)
  assert(type(content) == "string" and "" ~= content, "empty JSON file")
  content = content:gsub("^\239\187\191", "")
  local value, position, error_message = json.decode(content, 1, json.null)
  assert(nil == error_message and type(value) == "table", error_message or "expected JSON object")
  assert(content:sub(position):match("^%s*$"), "unexpected data after JSON")
  return value
end

local function file_exists(path)
  local full_path = _SP.PathUtil.CombinePathByType(path, _SP.PathUtil.DirectoryType.Saved)
  return UE.UBlueprintPathsLibrary.FileExists(full_path)
end

function Reporter:_Log(message)
  _SP.Logger.LogWarn("[DungeonTestHighScore] %s", tostring(message))
end

function Reporter:OnInitialize()
  self._alive = true
  self._queue = nil
  self._generations = {
    report = 0,
    prepare = 0,
    replay = 0
  }
  self._attachments = nil
  self._attachment_error = nil
  self._preparations = nil
  self._jobs = {}
  self._disabled_error = nil
end

function Reporter:OnPostInitialize()
  local ok, error_message = pcall(function()
    if file_exists(OUTBOX_PATHS[1]) or file_exists(OUTBOX_PATHS[2]) or file_exists(PREPARATION_PATHS[1]) or file_exists(PREPARATION_PATHS[2]) or file_exists(REPLAY_PATHS[1]) or file_exists(REPLAY_PATHS[2]) then
      self:_EnsureReady()
    end
  end)
  if not ok then
    self:_Log(error_message)
  end
end

function Reporter:_ReadFile(path)
  return _SP.LoadManager:LoadFileToString(path, "DungeonTestHighScore", _SP.PathUtil.DirectoryType.Saved)
end

function Reporter:_RestoreState(kind)
  kind = kind or "report"
  local paths = "replay" == kind and REPLAY_PATHS or "prepare" == kind and PREPARATION_PATHS or OUTBOX_PATHS
  local best, found, errors = nil, false, {}
  for _, path in ipairs(paths) do
    if file_exists(path) then
      found = true
      local ok, record, validation_error = pcall(function()
        local candidate = decode(self:_ReadFile(path))
        assert(1 == candidate.schema_version and type(candidate.generation) == "number" and candidate.generation > 0 and candidate.generation < 9007199254740991 and candidate.generation == math.floor(candidate.generation), "invalid outbox generation")
        assert(type(candidate.queue) == "table", "missing queue state")
        if "replay" == kind then
          local valid, reason = ReplayJobs.ValidateState(candidate.queue)
          if not valid then
            return nil, reason
          end
        else
          Queue.ValidateState(candidate.queue, 4)
        end
        return candidate
      end)
      if ok and record then
        if nil == best or record.generation > best.generation then
          best = record
        end
      else
        errors[#errors + 1] = path .. ": " .. tostring(ok and validation_error or record)
      end
    end
  end
  if found and nil == best then
    local reason = "outbox cannot be read; preserve the files and repair them before retrying: " .. table.concat(errors, "; ")
    if "replay" == kind then
      return nil, reason
    end
    error(reason)
  end
  if #errors > 0 then
    self:_Log("Recovered the last complete outbox: " .. table.concat(errors, "; "))
  end
  self._generations[kind] = best and best.generation or 0
  return best and best.queue or nil
end

function Reporter:_SaveState(state, kind)
  kind = kind or "report"
  local paths = "replay" == kind and REPLAY_PATHS or "prepare" == kind and PREPARATION_PATHS or OUTBOX_PATHS
  local generation = self._generations[kind] + 1
  local body = json.encode({
    schema_version = 1,
    generation = generation,
    queue = state
  })
  local path = paths[(generation - 1) % 2 + 1]
  local saved = _SP.LoadManager:SaveStringToFile(path, body, _SP.PathUtil.DirectoryType.Saved, 4)
  if not saved or self:_ReadFile(path) ~= body then
    return false, "could not persist outbox " .. path
  end
  self._generations[kind] = generation
  return true
end

function Reporter:_GetSettings()
  local defaults = Defaults.Load()
  local overrides = file_exists(SETTINGS_PATH) and decode(self:_ReadFile(SETTINGS_PATH)) or {}
  assert(overrides.auto_generate == nil or type(overrides.auto_generate) == "boolean", "invalid auto_generate setting")
  local template_id = overrides.template_version_id
  if nil == template_id then
    template_id = defaults.template_version_id
  end
  local auto_generate = overrides.auto_generate
  if nil == auto_generate then
    auto_generate = defaults.auto_generate
  end
  return {
    auto_generate = auto_generate,
    base_url = overrides.base_url or defaults.base_url,
    files = overrides.files or defaults.files,
    template_version_id = Payload.OptionalTemplateVersionId(template_id)
  }
end

function Reporter:_CheckFullMD5(relative_path, md5)
  local path = _SP.PathUtil.CombinePathByType(relative_path, _SP.PathUtil.DirectoryType.Root)
  assert(UE.UBlueprintPathsLibrary.FileExists(path), "local file does not exist: " .. relative_path)
  local extension = UE.UVersionUpdateExt.Get()
  assert(nil ~= extension, "full-file MD5 service is unavailable")
  return extension:UE_IsValidFileMD5(path, md5)
end

function Reporter:_CaptureBaseline(paths)
  return Verifier.CaptureBaseline(paths, function(relative_path)
    local path = _SP.PathUtil.CombinePathByType(relative_path, _SP.PathUtil.DirectoryType.Root)
    assert(UE.UBlueprintPathsLibrary.FileExists(path), "local file does not exist: " .. relative_path)
    return UE.UVersionUpdateExt.Get():CalculateMD5(path)
  end)
end

function Reporter:_CheckBaseline(baseline)
  return Verifier.CheckBaseline(baseline, function(path, md5)
    return self:_CheckFullMD5(path, md5)
  end)
end

function Reporter:_PreparationDependencies()
  return {
    now = os.time,
    timeout_secs = 90,
    max_attempts = 4,
    retry_delays = {
      5,
      15,
      30
    },
    defer_send = true,
    log = function(message)
      self:_Log("Preparation: " .. message)
    end,
    save = function(state)
      return self:_SaveState(state, "prepare")
    end,
    validate = function(record)
      if self._queue:GetRecord(record.run_id) then
        return true
      end
      local pending = Payload.ReadPreparation(decode(record.body))
      assert(pending.run_id == record.run_id and pending.base_url == record.endpoint, "preparation binding mismatch")
      return self:_CheckBaseline(pending.baseline)
    end,
    send = function(endpoint, body)
      return self:_LaunchPreparation(endpoint, body)
    end
  }
end

function Reporter:_LaunchWorker(script_path, request_path, project_root)
  return WorkerLauncher.Launch(script_path, request_path, project_root)
end

function Reporter:_LaunchPreparation(endpoint, body)
  local pending = Payload.ReadPreparation(decode(body))
  assert(endpoint == pending.base_url, "preparation service binding mismatch")
  local id, guid_error = new_guid()
  if not id then
    return nil, guid_error
  end
  local job = {
    run_id = pending.run_id,
    body = body,
    result_path = "HighScore/prepare/" .. id .. ".result.json"
  }
  if self._queue:GetRecord(pending.run_id) then
    job.already_bound = true
    self._jobs[id] = job
    return id
  end
  local request_path = "HighScore/prepare/" .. id .. ".request.json"
  local request_data = {
    schema_version = 1,
    request_id = id,
    run_id = pending.run_id,
    base_url = pending.base_url,
    local_files = pending.baseline
  }
  if pending.template_version_id ~= nil then
    request_data.template_version_id = pending.template_version_id
  end
  local encoded, request = pcall(json.encode, request_data)
  if not encoded or type(request) ~= "string" or "" == request then
    return nil, "could not encode preparation request: " .. tostring(encoded and "invalid encoder result" or request)
  end
  local wrote, saved = pcall(function()
    return _SP.LoadManager:SaveStringToFile(request_path, request, _SP.PathUtil.DirectoryType.Saved, 4)
  end)
  if not wrote or true ~= saved then
    return nil, "could not persist preparation request: " .. tostring(wrote and "save returned false" or saved)
  end
  local read, content = pcall(self._ReadFile, self, request_path)
  if not read or content ~= request then
    return nil, "could not verify preparation request: " .. tostring(read and "readback mismatch" or content)
  end
  local script_path = _SP.PathUtil.CombinePathByType(WORKER_SCRIPT, _SP.PathUtil.DirectoryType.Root)
  local full_request_path = _SP.PathUtil.CombinePathByType(request_path, _SP.PathUtil.DirectoryType.Saved)
  local project_root = _SP.PathUtil.CombinePathByType("", _SP.PathUtil.DirectoryType.Root)
  local launched, error_message = self:_LaunchWorker(script_path, full_request_path, project_root)
  if not launched then
    return nil, error_message
  end
  self._jobs[id] = job
  return id
end

function Reporter:_PollPreparationJobs()
  for id, job in pairs(self._jobs) do
    if self._preparations:GetRequestRunID(id) ~= job.run_id then
      self._jobs[id] = nil
    elseif job.already_bound then
      self._preparations:OnResponse(id, 201, "")
      self._jobs[id] = nil
    elseif file_exists(job.result_path) then
      local ok, result = pcall(function()
        local result = decode(self:_ReadFile(job.result_path))
        assert(1 == result.schema_version and result.request_id == id and result.run_id == job.run_id, "worker result belongs to another request/run")
        assert(type(result.ok) == "boolean", "worker result is missing status")
        return result
      end)
      if not ok then
        self:_Log("Rejected worker result: " .. tostring(result))
        self._preparations:OnResponse(id, 400, "")
      elseif not result.ok then
        self:_Log("Automatic context failed for " .. job.run_id .. ": " .. tostring(result.error))
        self._preparations:OnResponse(id, result.retryable == true and 503 or 400, "")
      else
        local bound, reason = pcall(function()
          if self._queue:GetRecord(job.run_id) then
            return
          end
          local pending = Payload.ReadPreparation(decode(job.body))
          local run = Payload.BindPreparation(result.context, pending)
          self:_VerifyLocalFiles(run.payload.p4_files, run.local_files)
          local body = json.encode(run.payload)
          local verification = json.encode({
            schema_version = 1,
            local_files = run.local_files
          })
          local accepted, error_message = self._queue:Enqueue(job.run_id, run.endpoint, body, verification)
          assert(accepted, error_message or "could not persist final report")
          local cache_ok, cached = pcall(function()
            if not self:_GetSettings().auto_generate then
              return true
            end
            return _SP.LoadManager:SaveStringToFile(CONTEXT_PATH, json.encode(result.context), _SP.PathUtil.DirectoryType.Saved, 4)
          end)
          if not cache_ok or not cached then
            self:_Log("Report queued; shared context cache could not be written")
          end
        end)
        self._preparations:OnResponse(id, bound and 201 or 400, "")
        if not bound then
          self:_Log("Automatic report rejected: " .. tostring(reason))
        end
      end
      self._jobs[id] = nil
    end
  end
end

function Reporter:_QueueDependencies()
  return {
    now = os.time,
    timeout_secs = REQUEST_TIMEOUT + 2,
    max_attempts = 4,
    retry_delays = {
      2,
      5,
      15
    },
    log = function(message)
      self:_Log(message)
    end,
    save = function(state)
      return self:_SaveState(state)
    end,
    validate = function(record)
      return self:_VerifyQueuedRecord(record)
    end,
    send = function(endpoint, body)
      return UE.UHttpBridgeLuaAdapter.HttpBridge_Request_CPP(endpoint, "POST", {
        ["Content-Type"] = "application/json"
      }, body, REQUEST_TIMEOUT)
    end
  }
end

function Reporter:_VerifyLocalFiles(p4_files, local_files)
  return Verifier.Check(p4_files, local_files, function(relative_path, md5)
    return self:_CheckFullMD5(relative_path, md5)
  end)
end

function Reporter:_VerifyQueuedRecord(record)
  assert(type(record.verification) == "string" and record.verification ~= "", "legacy/unverified report refused; regenerate context and run a new battle")
  local verification = decode(record.verification)
  assert(1 == verification.schema_version, "unsupported local verification metadata")
  local body = decode(record.body)
  assert(body.run_id == record.run_id, "queued run ID does not match payload")
  return self:_VerifyLocalFiles(body.p4_files, verification.local_files)
end

function Reporter:_EnsureReady()
  if not self._alive then
    return false, "reporter has been released"
  end
  if self._disabled_error then
    return false, self._disabled_error
  end
  if self._queue then
    return true
  end
  local ok, error_message = pcall(function()
    local state = self:_RestoreState()
    self._queue = Queue.New(self:_QueueDependencies(), state)
    local preparation_state = self:_RestoreState("prepare")
    self._preparations = Queue.New(self:_PreparationDependencies(), preparation_state)
    self._http_event = _SP.ThirdPartyCppEventCenter:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnLuaHttpResponded, self, self._OnHttpResponse)
    assert(type(self._http_event) == "number" and self._http_event > 0, "HTTP event registration failed")
    self._tick_handle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self._OnTick)
    assert("number" == type(self._tick_handle) and self._tick_handle > 0, "reporter ticker registration failed")
  end)
  if not ok then
    self._disabled_error = tostring(error_message)
    self:_ReleaseHandles()
    self._queue = nil
    self._preparations = nil
    self:_Log(self._disabled_error)
    return false, self._disabled_error
  end
  self:_EnsureAttachments()
  return true
end

function Reporter:_EnsureAttachments()
  if self._attachments or self._attachment_error then
    return
  end
  local ok, attachments, reason = pcall(function()
    local state, restore_error = self:_RestoreState("replay")
    if restore_error then
      return nil, restore_error
    end
    return ReplayJobs.New({
      now = os.time,
      guid = new_guid,
      log = function(message)
        self:_Log("Replay: " .. message)
      end,
      save = function(state)
        return self:_SaveState(state, "replay")
      end,
      read = function(path)
        return file_exists(path) and decode(self:_ReadFile(path)) or nil
      end,
      launch = function(request)
        return self:_LaunchReplayUpload(request)
      end
    }, state)
  end)
  if not ok or not attachments then
    self._attachment_error = tostring(ok and reason or attachments)
    self:_Log("Replay attachments disabled: " .. self._attachment_error)
    return
  end
  self._attachments = attachments
end

function Reporter:_LaunchReplayUpload(request)
  local path = "HighScore/replay-upload/" .. request.request_id .. ".request.json"
  local encoded, body = pcall(json.encode, request)
  if not encoded or type(body) ~= "string" or "" == body then
    return false, "could not encode replay request: " .. tostring(encoded and "invalid encoder result" or body)
  end
  local wrote, saved = pcall(function()
    return _SP.LoadManager:SaveStringToFile(path, body, _SP.PathUtil.DirectoryType.Saved, 4)
  end)
  if not wrote or true ~= saved then
    return false, "could not persist replay request: " .. tostring(wrote and "save returned false" or saved)
  end
  local read, content = pcall(self._ReadFile, self, path)
  if not read or content ~= body then
    return false, "could not verify replay request: " .. tostring(read and "readback mismatch" or content)
  end
  return WorkerLauncher.LaunchReplay(_SP.PathUtil.CombinePathByType("Tool/HighScore/upload-replay.ps1", _SP.PathUtil.DirectoryType.Root), _SP.PathUtil.CombinePathByType(path, _SP.PathUtil.DirectoryType.Saved), _SP.PathUtil.CombinePathByType("", _SP.PathUtil.DirectoryType.Root))
end

function Reporter:_OnTick()
  if not self._alive or self._disabled_error or not self._queue then
    return
  end
  local ok, error_message = pcall(function()
    self._queue:Tick()
    self:_PollPreparationJobs()
    self._preparations:Tick()
  end)
  if not ok then
    self._disabled_error = tostring(error_message)
    self:_Log("Stopped reporting after queue error: " .. self._disabled_error)
  end
  if self._attachments and not self._attachment_error then
    local worked, saved, reason = pcall(self._attachments.Tick, self._attachments)
    if not worked or not saved then
      self._attachment_error = tostring(worked and reason or saved)
      self:_Log("Replay attachments stopped: " .. self._attachment_error)
    end
  end
end

function Reporter:_OnHttpResponse(response)
  if not (self._alive and not self._disabled_error and self._queue) or nil == response then
    return
  end
  local run_id = self._queue:GetRequestRunID(response.RequestId)
  if nil == run_id then
    return
  end
  local status_code = response.StatusCode or 0
  if 201 == status_code then
    local ok, record = pcall(decode, response.Body)
    if not ok or record.run_id ~= run_id or type(record.id) ~= "string" or 24 ~= #record.id or record.id:find("[^0-9a-fA-F]") then
      status_code = 0
    else
      if self._attachments then
        local bound, saved, reason = pcall(self._attachments.BindScore, self._attachments, run_id, record.id:lower())
        if not bound or not saved then
          self:_Log("Replay score association could not be persisted: " .. tostring(bound and reason or saved))
          status_code = 0
        end
      end
      _SP.Logger.Log("[DungeonTestHighScore] Uploaded run " .. run_id .. ", rank=" .. tostring(record.rank))
    end
  end
  local ok, error_message = pcall(self._queue.OnResponse, self._queue, response.RequestId, status_code, response.Body or "")
  if not ok then
    self._disabled_error = tostring(error_message)
    self:_Log("Stopped reporting after response error: " .. self._disabled_error)
  end
end

local function single_pie_world()
  assert(_SP.IsEditor == true and true ~= _SP.IsShipping, "REPLAY_EDITOR_REQUIRED")
  local library = UE.UEditorLevelLibrary
  assert(library and type(library.GetPIEWorlds) == "function", "REPLAY_PIE_CHECK_UNAVAILABLE")
  local worlds = library.GetPIEWorlds(true)
  assert(worlds and 1 == worlds:Length(), "REPLAY_REQUIRES_SINGLE_PIE_WORLD")
  local world = _SP.GetWorld()
  assert(nil ~= world and worlds:Get(1) == world, "REPLAY_PIE_WORLD_MISMATCH")
  return world
end

function Reporter:ArmReplayCapture(dungeon_id)
  local run_id, guid_error = new_guid()
  if not run_id then
    return nil, guid_error
  end
  local capture_token, token_error = new_guid()
  if not capture_token then
    return nil, token_error
  end
  local capture = {
    run_id = run_id,
    capture_token = capture_token,
    armed = false
  }
  local ok, reason = pcall(function()
    assert(nil == replay_session_owner, "REPLAY_SESSION_BUSY_WAIT_FOR_REAL_EXIT")
    local world = single_pie_world()
    assert(type(dungeon_id) == "number" and dungeon_id > 0 and dungeon_id <= 9007199254740991 and 0 == dungeon_id % 1, "REPLAY_DUNGEON_INVALID")
    capture.dungeon_id = string.format("%.0f", dungeon_id)
    capture.armed_at = os.time()
    assert(capture.armed_at > 0 and 0 == capture.armed_at % 1, "REPLAY_CLOCK_INVALID")
    local native = recorder()
    assert(native and type(native.SetReplaySessionDir) == "function", "REPLAY_SESSION_API_UNAVAILABLE")
    local console = UE.UKismetSystemLibrary
    assert("function" == type(console.GetConsoleVariableIntValue) and "function" == type(console.GetConsoleVariableFloatValue), "REPLAY_CVAR_API_UNAVAILABLE")
    local record_enabled = console.GetConsoleVariableIntValue("sp.Record.Enabled")
    assert(type(record_enabled) == "number" and 0 ~= record_enabled, "REPLAY_RECORD_DISABLED")
    local directory = "HighScore_" .. capture.run_id .. "_" .. capture.capture_token
    capture.source_directory = "Saved/SPBattleReplays/" .. directory
    local source = _SP.PathUtil.CombinePathByType(capture.source_directory, _SP.PathUtil.DirectoryType.Root)
    local marker = "HighScore/replays/" .. capture.run_id .. "/" .. capture.capture_token .. ".capture.json"
    local marker_full = _SP.PathUtil.CombinePathByType(marker, _SP.PathUtil.DirectoryType.Saved)
    assert(not UE.UBlueprintPathsLibrary.DirectoryExists(source) and not UE.UBlueprintPathsLibrary.FileExists(source) and not UE.UBlueprintPathsLibrary.DirectoryExists(marker_full) and not file_exists(marker), "REPLAY_CAPTURE_ALREADY_EXISTS")
    local body = json.encode({
      schema_version = 2,
      run_id = capture.run_id,
      capture_token = capture.capture_token,
      dungeon_id = capture.dungeon_id,
      armed_at = capture.armed_at,
      source_directory = capture.source_directory
    })
    assert(_SP.LoadManager:SaveStringToFile(marker, body, _SP.PathUtil.DirectoryType.Saved, 4) and self:_ReadFile(marker) == body, "REPLAY_CAPTURE_MARKER_SAVE_FAILED")
    replay_session_owner = {
      capture = capture,
      world = world,
      recorder = native,
      reporter = self
    }
    capture.session_owned = true
    native:SetReplaySessionDir(directory)
    console.ExecuteConsoleCommand(world, "sp.Replay.Enabled 1")
    console.ExecuteConsoleCommand(world, "sp.Replay.WriteOnEnd 1")
    console.ExecuteConsoleCommand(world, "sp.Replay.FlushInterval 0")
    assert(1 == console.GetConsoleVariableIntValue("sp.Replay.Enabled") and 1 == console.GetConsoleVariableIntValue("sp.Replay.WriteOnEnd") and 0 == console.GetConsoleVariableFloatValue("sp.Replay.FlushInterval"), "REPLAY_CVAR_CONFIGURATION_FAILED")
    capture.armed = true
  end)
  if not ok then
    capture.error = tostring(reason)
    self:_Log("Replay unavailable for this battle: " .. capture.error)
    return capture, capture.error
  end
  return capture
end

function Reporter:CancelReplayCapture(capture)
  if capture then
    capture.cancelled = true
    if replay_session_owner and replay_session_owner.capture.capture_token == capture.capture_token then
      replay_session_owner.capture.cancelled = true
    end
  end
end

function Reporter:HasReplaySession()
  return nil ~= replay_session_owner
end

function Reporter.PrepareReplaySessionExit(battlefield, expected_capture)
  local owner = replay_session_owner
  if not owner then
    return nil
  end
  if expected_capture ~= owner.capture then
    return nil, "REPLAY_SESSION_OWNER_MISMATCH"
  end
  if owner.exit_completion then
    return owner.exit_completion
  end
  local ok, completion = pcall(function()
    local console = UE.UKismetSystemLibrary
    if not (battlefield and type(console.IsValid) == "function" and console.IsValid(battlefield)) or single_pie_world() ~= owner.world then
      return nil
    end
    local manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    if not manager or manager:GetGameSystem(UE.USPBattleFieldSystem.StaticClass()) ~= battlefield then
      return nil
    end
    local field = battlefield:GetCurrentBattleField()
    if not field or not console.IsValid(field) then
      return nil
    end
    local dungeon_id = battlefield:GetCurrentBattleFieldID()
    if type(dungeon_id) ~= "number" or 0 ~= dungeon_id % 1 or string.format("%.0f", dungeon_id) ~= owner.capture.dungeon_id then
      return nil
    end
    local capture, token = owner.capture, owner.capture.capture_token
    return function()
      if capture.session_released == true then
        return true
      end
      if replay_session_owner ~= owner or owner.capture ~= capture or capture.capture_token ~= token then
        return false, "REPLAY_SESSION_OWNER_MISMATCH"
      end
      local completed, released, release_error = pcall(function()
        if not (single_pie_world() == owner.world and console.IsValid(battlefield)) or battlefield:GetCurrentBattleField() ~= nil then
          return false, "REPLAY_EXIT_NOT_CONFIRMED"
        end
        return owner.reporter:ReleaseReplaySession(capture)
      end)
      if not completed or true ~= released then
        capture.release_error = tostring(completed and release_error or released)
        return false, capture.release_error
      end
      return true
    end
  end)
  if not ok then
    owner.reporter:_Log("Replay exit could not be verified: " .. tostring(completion))
    return nil
  end
  owner.exit_completion = completion
  return completion
end

function Reporter:RetryReplaySessionRelease(capture)
  if capture and capture.session_released == true then
    return true
  end
  local owner = replay_session_owner
  if not owner then
    return nil == capture, "REPLAY_SESSION_OWNER_MISSING"
  end
  if capture and capture ~= owner.capture then
    return false, "REPLAY_SESSION_OWNER_MISMATCH"
  end
  if not owner.exit_completion then
    return false, "REPLAY_EXIT_NOT_PREPARED"
  end
  return owner.exit_completion()
end

function Reporter:ReleaseReplaySession(capture)
  if capture and capture.session_released == true then
    return true
  end
  local owner = replay_session_owner
  if not (owner and capture) or owner.capture ~= capture then
    return false, "REPLAY_SESSION_OWNER_MISMATCH"
  end
  local ok, reason = pcall(function()
    assert(single_pie_world() == owner.world, "REPLAY_SESSION_WORLD_CHANGED")
    local console = UE.UKismetSystemLibrary
    assert(1 == console.GetConsoleVariableIntValue("sp.Replay.Enabled") and 1 == console.GetConsoleVariableIntValue("sp.Replay.WriteOnEnd") and 0 == console.GetConsoleVariableFloatValue("sp.Replay.FlushInterval"), "REPLAY_SESSION_SETTINGS_CHANGED_EXTERNALLY")
    owner.recorder:SetReplaySessionDir("")
    console.ExecuteConsoleCommand(owner.world, "sp.Replay.Enabled 1")
    console.ExecuteConsoleCommand(owner.world, "sp.Replay.WriteOnEnd 1")
    console.ExecuteConsoleCommand(owner.world, "sp.Replay.FlushInterval 15")
  end)
  if ok then
    owner.capture.session_released = true
    owner.capture.release_error = nil
    replay_session_owner = nil
    return true
  end
  owner.capture.cancelled = true
  owner.capture.release_error = tostring(reason)
  self:_Log("Replay session retained; retry after a confirmed battle exit: " .. owner.capture.release_error)
  return false, owner.capture.release_error
end

function Reporter:BeginRun(dungeon_id, roster, capture)
  local ok, run, reason = pcall(function()
    local settings = self:_GetSettings()
    local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TmpDungeonsSummaryTable, dungeon_id)
    assert(nil ~= row, "dungeon configuration is missing")
    local run_id, guid_error
    if capture then
      run_id = capture.run_id
    else
      run_id, guid_error = new_guid()
    end
    if type(run_id) ~= "string" or 32 ~= #run_id or run_id:find("[^0-9a-f]") then
      return nil, guid_error or "invalid captured run id"
    end
    if settings.auto_generate then
      return Payload.BeginAutomatic(settings.base_url, run_id, dungeon_id, row.DisplayName, roster, self:_CaptureBaseline(settings.files), settings.template_version_id)
    end
    assert(file_exists(CONTEXT_PATH), "prepare Saved/HighScore/context.json before starting the manual test session")
    local context = decode(self:_ReadFile(CONTEXT_PATH))
    local snapshot = Payload.Begin(context, run_id, dungeon_id, row.DisplayName, roster)
    self:_VerifyLocalFiles(snapshot.payload.p4_files, snapshot.local_files)
    return snapshot
  end)
  if not ok or nil == run then
    return nil, tostring(ok and reason or run)
  end
  if capture and capture.armed then
    run._replay_capture = {
      run_id = capture.run_id,
      capture_token = capture.capture_token,
      armed = true,
      dungeon_id = capture.dungeon_id,
      armed_at = capture.armed_at,
      source_directory = capture.source_directory
    }
    run._replay_session = capture
  end
  local ready, error_message = self:_EnsureReady()
  if not ready then
    return nil, error_message
  end
  return run
end

function Reporter:CompleteRun(run, duration_seconds)
  local ready, error_message = self:_EnsureReady()
  if not ready then
    return false, error_message
  end
  if run._replay_capture and not run._attachment_attempted then
    run._attachment_attempted = true
    run._victory_at = os.time()
    local captured, saved, reason = pcall(function()
      assert(not run._replay_session or run._replay_session.cancelled ~= true, "REPLAY_CAPTURE_CANCELLED")
      assert(self._attachments ~= nil, self._attachment_error or "replay journal unavailable")
      local base_url = run.automatic and run.base_url or run.endpoint:gsub("/api/runs$", "")
      return self._attachments:AddVictory(run._replay_capture, base_url, run._victory_at)
    end)
    if not captured or not saved then
      self:_Log("Replay victory job not saved: " .. tostring(captured and reason or saved))
    end
  end
  local ok, result, reason = pcall(function()
    if run.automatic then
      if run._preparation_body == nil then
        run._preparation_body = json.encode(Payload.PrepareVictory(run, duration_seconds))
      end
      local pending = Payload.ReadPreparation(decode(run._preparation_body))
      self:_CheckBaseline(pending.baseline)
      return self._preparations:Enqueue(pending.run_id, pending.base_url, run._preparation_body)
    end
    if nil == run._completed_body then
      run._completed_body = json.encode(Payload.Complete(run, duration_seconds))
      run._verification = json.encode({
        schema_version = 1,
        local_files = run.local_files
      })
    end
    self:_VerifyQueuedRecord({
      run_id = run.payload.run_id,
      body = run._completed_body,
      verification = run._verification
    })
    return self._queue:Enqueue(run.payload.run_id, run.endpoint, run._completed_body, run._verification)
  end)
  if not ok then
    return false, tostring(result)
  end
  return result, reason
end

function Reporter:_ReleaseHandles()
  if self._tick_handle and self._tick_handle > 0 then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self._tick_handle)
  end
  if self._http_event and self._http_event > 0 then
    _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(self._http_event)
  end
  self._tick_handle = nil
  self._http_event = nil
end

function Reporter:OnUnInitialize()
  self._alive = false
  self:_ReleaseHandles()
  self._queue = nil
  self._preparations = nil
  self._jobs = {}
  self._attachments = nil
end

return Reporter
