local Payload = {}
local json = require("Util/Json/dkjson")
local Verifier = require("Module/MainModule_DungeonTest/HighScore/LocalFileVerifier")
local MAX_INTEGER = 9007199254740991

local function text(value, limit, label)
  assert(type(value) == "string", label .. " must be a string")
  value = value:match("^%s*(.-)%s*$")
  assert("" ~= value and not value:find("[%z\001-\031\127]"), label .. " is empty or contains control characters")
  local count = 0
  for _, code in utf8.codes(value) do
    count = count + (code > 65535 and 2 or 1)
  end
  assert(limit >= count, label .. " is too long")
  return value
end

local function integer(value, label)
  assert(type(value) == "number" and value > 0 and value <= MAX_INTEGER and value == math.floor(value), label .. " must be a positive safe integer")
  return value
end

local function array(value, limit, label)
  assert(type(value) == "table" and #value > 0 and limit >= #value, label .. " has invalid size")
  local count = 0
  for key in pairs(value) do
    assert(type(key) == "number" and key >= 1 and key <= #value and key == math.floor(key), label .. " must be an array")
    count = count + 1
  end
  assert(count == #value, label .. " must be dense")
  return value
end

function Payload.NormalizeBaseUrl(value)
  local url = text(value, 2048, "base_url"):gsub("/+$", "")
  assert(url:match("^https?://[^/]+") and not url:find("[%s?#@\\]"), "base_url must be an HTTP(S) URL without credentials, query or fragment")
  return url
end

function Payload.OptionalTemplateVersionId(value)
  if nil == value then
    return nil
  end
  local id = text(value, 64, "template_version_id")
  assert(64 == #id and not id:find("[^0-9a-f]"), "invalid template_version_id")
  return id
end

function Payload.CopyFiles(value)
  local result, seen = {}, {}
  for _, file in ipairs(array(value, 200, "p4_files")) do
    assert(type(file) == "table", "invalid p4 file")
    local path = text(file.path, 1024, "P4 path")
    assert(path:match("^//[^/]+/[^/].*") and not path:find("[#@*\\]") and not path:find("...", 1, true) and not path:sub(3):find("//", 1, true) and path:sub(-1) ~= "/", "invalid depot file path")
    for segment in path:gmatch("[^/]+") do
      assert("." ~= segment and ".." ~= segment, "invalid depot path segment")
    end
    assert(not seen[path], "duplicate depot file path")
    seen[path] = true
    result[#result + 1] = {
      path = path,
      revision = integer(file.revision, "revision")
    }
  end
  table.sort(result, function(a, b)
    return a.path < b.path
  end)
  return result
end

function Payload.CopyRoster(value)
  local result = {}
  for _, member in ipairs(array(value, 4, "roster")) do
    assert(type(member) == "table", "invalid roster member")
    local snapshot = {
      character_id = text(member.character_id, 128, "character_id"),
      character_name = text(member.character_name, 120, "character_name"),
      level = integer(member.level, "level")
    }
    if member.constellation_level ~= nil then
      local value = member.constellation_level
      assert(type(value) == "number" and value >= 0 and value <= MAX_INTEGER and value == math.floor(value), "constellation_level must be a nonnegative safe integer")
      snapshot.constellation_level = value
    end
    if nil ~= member.weapon_refinement_level then
      local value = member.weapon_refinement_level
      snapshot.weapon_refinement_level = value == json.null and json.null or integer(value, "weapon_refinement_level")
    end
    result[#result + 1] = snapshot
  end
  return result
end

function Payload.Begin(context, run_id, dungeon_id, dungeon_name, roster)
  assert(type(context) == "table" and 2 == context.schema_version and context.enabled == true, "reporting context is missing, disabled or outdated; regenerate schema 2 with prepare-context.ps1 before starting the test session")
  local version_id = text(context.version_id, 64, "version_id")
  assert(64 == #version_id and not version_id:find("[^0-9a-f]"), "invalid version manifest hash")
  local player_id = text(context.player_id, 128, "player_id")
  assert(player_id:match("^p4:.+"), "reporting identity must be a prepared P4 account")
  integer(dungeon_id, "dungeon_id")
  local p4_files = Payload.CopyFiles(context.p4_files)
  local run = {
    endpoint = Payload.NormalizeBaseUrl(context.base_url) .. "/api/runs",
    version_id = version_id,
    local_files = Verifier.Capture(p4_files, context.local_files),
    payload = {
      run_id = text(run_id, 128, "run_id"),
      player_id = player_id,
      player_name = text(context.player_name, 120, "player_name"),
      dungeon_id = tostring(dungeon_id),
      dungeon_name = text(dungeon_name, 120, "dungeon_name"),
      roster = Payload.CopyRoster(roster),
      p4_files = p4_files
    }
  }
  local template_id = Payload.OptionalTemplateVersionId(context.template_version_id)
  if nil ~= template_id then
    run.payload.template_version_id = template_id
  end
  return run
end

function Payload.Complete(run, seconds)
  assert(type(run) == "table" and "table" == type(run.payload), "missing run snapshot")
  assert(type(seconds) == "number" and seconds > 0 and seconds <= MAX_INTEGER / 1000, "invalid fight duration")
  local source = run.payload
  local body = {
    run_id = text(source.run_id, 128, "run_id"),
    player_id = text(source.player_id, 128, "player_id"),
    player_name = text(source.player_name, 120, "player_name"),
    dungeon_id = text(source.dungeon_id, 128, "dungeon_id"),
    dungeon_name = text(source.dungeon_name, 120, "dungeon_name"),
    duration_ms = integer(math.floor(seconds * 1000 + 0.5), "duration_ms"),
    roster = Payload.CopyRoster(source.roster),
    p4_files = Payload.CopyFiles(source.p4_files)
  }
  local template_id = Payload.OptionalTemplateVersionId(source.template_version_id)
  if nil ~= template_id then
    body.template_version_id = template_id
  end
  return body
end

function Payload.BeginAutomatic(base_url, run_id, dungeon_id, dungeon_name, roster, baseline, template_version_id)
  integer(dungeon_id, "dungeon_id")
  local run = {
    automatic = true,
    run_id = text(run_id, 128, "run_id"),
    base_url = Payload.NormalizeBaseUrl(base_url),
    dungeon_id = dungeon_id,
    dungeon_name = text(dungeon_name, 120, "dungeon_name"),
    roster = Payload.CopyRoster(roster),
    baseline = Verifier.CopyBaseline(baseline)
  }
  local template_id = Payload.OptionalTemplateVersionId(template_version_id)
  if nil ~= template_id then
    run.template_version_id = template_id
  end
  return run
end

function Payload.ReadPreparation(value)
  assert(type(value) == "table" and 1 == value.schema_version, "invalid preparation record")
  local run = Payload.BeginAutomatic(value.base_url, value.run_id, value.dungeon_id, value.dungeon_name, value.roster, value.baseline, value.template_version_id)
  run.automatic = nil
  run.schema_version = 1
  run.duration_ms = integer(value.duration_ms, "duration_ms")
  return run
end

function Payload.PrepareVictory(run, seconds)
  assert(type(run) == "table" and run.automatic == true, "missing automatic run")
  assert(type(seconds) == "number" and seconds > 0 and seconds <= MAX_INTEGER / 1000, "invalid fight duration")
  local pending = {
    schema_version = 1,
    run_id = run.run_id,
    base_url = run.base_url,
    dungeon_id = run.dungeon_id,
    dungeon_name = run.dungeon_name,
    roster = run.roster,
    baseline = run.baseline,
    duration_ms = math.floor(seconds * 1000 + 0.5)
  }
  if run.template_version_id ~= nil then
    pending.template_version_id = run.template_version_id
  end
  return Payload.ReadPreparation(pending)
end

function Payload.BindPreparation(context, pending)
  pending = Payload.ReadPreparation(pending)
  assert(Payload.NormalizeBaseUrl(context.base_url) == pending.base_url, "prepared service differs from this run")
  assert(Payload.OptionalTemplateVersionId(context.template_version_id) == pending.template_version_id, "prepared template differs from this run")
  local run = Payload.Begin(context, pending.run_id, pending.dungeon_id, pending.dungeon_name, pending.roster)
  Verifier.MatchBaseline(pending.baseline, run.local_files)
  run.payload.duration_ms = pending.duration_ms
  return run
end

return Payload
