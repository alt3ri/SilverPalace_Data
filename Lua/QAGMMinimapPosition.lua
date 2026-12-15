local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Copy = Support.Copy
local Read = Support.Read
local Json = require("Util/Json/dkjson")
local Positions = {}
local EffectiveCache = setmetatable({}, {__mode = "k"})

local function IsFinite(value)
  return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function Number(value)
  if type(value) ~= "number" and type(value) ~= "string" then
    return nil
  end
  local result = tonumber(value)
  if nil == result or result ~= result or result == math.huge or result == -math.huge then
    return nil
  end
  return result
end

local function ValidId(id)
  return type(id) == "string" and "" ~= id and id:match("^[%w%._%-]+$") ~= nil
end

function Positions.Normalize(raw, index)
  if type(raw) ~= "table" then
    return nil, "\228\189\141\231\189\174\229\191\133\233\161\187\230\152\175\229\175\185\232\177\161"
  end
  local x, y = Number(Read(raw, "X", "x")), Number(Read(raw, "Y", "y"))
  if nil == x or nil == y then
    return nil, "X/Y\229\191\133\233\161\187\230\152\175\230\156\137\230\149\136\230\149\176\229\173\151"
  end
  local id = Read(raw, "Id", "id")
  if nil ~= id and not ValidId(id) then
    return nil, "Id\229\191\133\233\161\187\230\152\175\233\157\158\231\169\186\229\174\137\229\133\168\229\173\151\231\172\166\228\184\178"
  end
  local name = Read(raw, "DisplayName", "displayName") or Read(raw, "Name", "name")
  if nil ~= name and (type(name) ~= "string" or "" == name) then
    return nil, "\228\189\141\231\189\174\229\144\141\231\167\176\228\184\141\232\131\189\228\184\186\231\169\186"
  end
  local position = {
    Id = id,
    DisplayName = name or id,
    X = x,
    Y = y
  }
  for _, field in ipairs({
    "Z",
    "Pitch",
    "Yaw",
    "Roll",
    "MapId",
    "Order"
  }) do
    local value = Read(raw, field, field:sub(1, 1):lower() .. field:sub(2))
    if "MapId" == field and nil == value then
      value = Read(raw, "MapID", "mapID")
    end
    if nil ~= value then
      local normalized = Number(value)
      if nil == normalized or ("MapId" == field or "Order" == field) and 0 ~= normalized % 1 then
        return nil, field .. "\229\191\133\233\161\187\230\152\175\230\156\137\230\149\136" .. (("MapId" == field or "Order" == field) and "\230\149\180\230\149\176" or "\230\149\176\229\173\151")
      end
      position[field] = normalized
    end
  end
  position.Order = position.Order or index
  return position, nil
end

function Positions.FormatLine(position)
  if type(position) ~= "table" then
    return ""
  end
  return string.format("%s %s %s", tostring(position.X), tostring(position.Y), tostring(position.Z))
end

function Positions.FormatLines(list, fallbackZ)
  local lines = {}
  for _, position in ipairs(type(list) == "table" and list or {}) do
    local copy = Copy(position)
    if not IsFinite(copy.Z) and IsFinite(fallbackZ) then
      copy.Z = fallbackZ
    end
    lines[#lines + 1] = Positions.FormatLine(copy)
  end
  return table.concat(lines, "\n")
end

local function ParseLine(line)
  local text = tostring(line or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if "" == text then
    return nil, "\229\157\144\230\160\135\232\161\140\228\184\141\232\131\189\228\184\186\231\169\186"
  end
  text = text:gsub(",", " ")
  local tokens = {}
  for token in text:gmatch("[^%s]+") do
    tokens[#tokens + 1] = token
  end
  if 3 ~= #tokens then
    return nil, "\229\191\133\233\161\187\229\161\171\229\134\153X\227\128\129Y\227\128\129Z\228\184\137\228\184\170\230\149\176\229\173\151"
  end
  local values = {}
  for index, token in ipairs(tokens) do
    local decimal = token:match("^[+-]?%d+%.?%d*$") or token:match("^[+-]?%.%d+$") or token:match("^[+-]?%d+%.?%d*[eE][+-]?%d+$") or token:match("^[+-]?%.%d+[eE][+-]?%d+$")
    if not decimal then
      return nil, string.format("\231\172\172%d\229\136\151\228\184\141\230\152\175\230\156\137\233\153\144\229\141\129\232\191\155\229\136\182\230\149\176\229\173\151", index)
    end
    local value = tonumber(token)
    if not IsFinite(value) then
      return nil, string.format("\231\172\172%d\229\136\151\228\184\141\230\152\175\230\156\137\233\153\144\229\141\129\232\191\155\229\136\182\230\149\176\229\173\151", index)
    end
    values[index] = value
  end
  return {
    X = values[1],
    Y = values[2],
    Z = values[3]
  }
end

function Positions.ParseLines(text, previousIds, reservedIds)
  text = tostring(text or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
  local lines, errors, result = {}, {}, {}
  if "" == text then
    return result, errors, lines
  end
  local ids = type(previousIds) == "table" and previousIds or {}
  local reserved = type(reservedIds) == "table" and reservedIds or {}
  local lineIndex = 1
  local cursor = 1
  while cursor <= #text + 1 do
    local newline = text:find("\n", cursor, true)
    local line
    if newline then
      line = text:sub(cursor, newline - 1)
      cursor = newline + 1
    else
      line = text:sub(cursor)
      cursor = #text + 1
    end
    lines[#lines + 1] = line
    local position, failure = ParseLine(line)
    if nil == position then
      errors[lineIndex] = failure
    else
      position.Id = ids[lineIndex]
      result[#result + 1] = {Position = position, Line = lineIndex}
    end
    lineIndex = lineIndex + 1
    if nil == newline then
      break
    end
  end
  return result, errors, lines
end

Positions.IsFinite = IsFinite

function Positions.NormalizeList(raw, diagnostics, context)
  local result, seen = {}, {}
  
  local function report(index, message)
    if diagnostics then
      local text = tostring(context or "MinimapPositions") .. "[" .. tostring(index) .. "]: " .. message
      for _, existing in ipairs(diagnostics) do
        if existing == text then
          return
        end
      end
      diagnostics[#diagnostics + 1] = text
    end
  end
  
  if nil == raw then
    return result
  end
  if type(raw) ~= "table" or raw == Json.null or (getmetatable(raw) or {}).__jsontype == "object" then
    report("", "\228\189\141\231\189\174\229\136\151\232\161\168\229\191\133\233\161\187\230\152\175\230\156\137\229\186\143\230\149\176\231\187\132")
    return result
  end
  local keys = {}
  for key in pairs(raw) do
    if type(key) ~= "number" or key < 1 or 0 ~= key % 1 then
      report(key, "\228\189\141\231\189\174\231\180\162\229\188\149\229\191\133\233\161\187\230\152\175\230\173\163\230\149\180\230\149\176")
    else
      keys[#keys + 1] = key
    end
  end
  table.sort(keys)
  local ordered = {}
  for _, index in ipairs(keys) do
    local position, errorMessage = Positions.Normalize(raw[index], index)
    if nil == position then
      report(index, errorMessage)
    elseif nil == position.Id then
      report(index, "\229\183\178\228\191\157\229\173\152\228\189\141\231\189\174\229\191\133\233\161\187\230\143\144\228\190\155Id")
    elseif seen[position.Id] then
      report(index, "\228\189\141\231\189\174Id\233\135\141\229\164\141: " .. position.Id)
    else
      seen[position.Id] = true
      ordered[#ordered + 1] = {Position = position, Index = index}
    end
  end
  table.sort(ordered, function(left, right)
    if left.Position.Order == right.Position.Order then
      return left.Index < right.Index
    end
    return left.Position.Order < right.Position.Order
  end)
  for _, entry in ipairs(ordered) do
    result[#result + 1] = entry.Position
  end
  return result
end

local function Keys(owner, command)
  command = type(command) == "string" and owner and type(owner.FindCommand) == "function" and owner:FindCommand(command) or command
  if type(command) == "table" then
    return command.Key or command.ProfileKey
  end
  return command
end

function Positions.ReadProfile(profile, diagnostics, command)
  if type(profile) ~= "table" then
    return {}
  end
  local key = Keys(nil, command)
  if nil == key or "" == key then
    return {}
  end
  local commands = profile.Commands or profile.commands or {}
  local config = commands[key]
  local raw = type(config) == "table" and (config.Positions or config.positions or config.MinimapPositions) or nil
  if nil == raw and type(command) == "table" and command.Minimap then
    raw = profile.MinimapPositions or profile.minimapPositions
  end
  return Positions.NormalizeList(raw, diagnostics, tostring(profile.FilePath or profile.Id) .. " Commands[" .. key .. "].Positions")
end

function Positions.GetEffective(owner, command)
  local draft = owner:GetActiveDraft()
  local key = Keys(owner, command)
  if nil == key or "" == key then
    return {}
  end
  local revision = type(owner.GetDraftRevision) == "function" and owner:GetDraftRevision() or nil
  local profileId = owner.ActiveProfileId
  local cache = EffectiveCache[owner]
  if nil == cache then
    cache = {}
    EffectiveCache[owner] = cache
  end
  local cached = cache[key]
  if nil ~= cached and cached.Revision == revision and cached.ProfileId == profileId then
    return Copy(cached.Value)
  end
  local byCommand = draft and draft.MinimapPositionsByCommand
  local raw = type(byCommand) == "table" and byCommand[key] or nil
  if nil == raw and draft and type(command) == "table" and command.Minimap then
    raw = draft.MinimapPositions
  end
  local value
  if nil ~= raw then
    value = Positions.NormalizeList(raw, owner.Diagnostics, "ProfileDraft.Commands[" .. key .. "].Positions")
  else
    value = Positions.ReadProfile(owner:GetActiveProfile(), owner.Diagnostics, command)
  end
  cache[key] = {
    Revision = revision,
    ProfileId = profileId,
    Value = value
  }
  return Copy(value)
end

local function Persist(owner, draft, candidate)
  local revision = owner.DraftRevision or 0
  local result = owner:SaveDraft(owner.ActiveProfileId, candidate)
  if not result or result.Accepted ~= true then
    owner.Drafts[owner.ActiveProfileId] = draft
    owner.DraftRevision = revision
    result = result or Support.Result(false, "SaveFailed", "\228\189\141\231\189\174\232\141\137\231\168\191\228\191\157\229\173\152\229\164\177\232\180\165")
    result.SessionApplied = false
    return result
  end
  owner.DraftRevision = revision + 1
  return result
end

function Positions.SaveList(owner, rawList, cursorId, command, reservedIds)
  local draft = owner:GetActiveDraft()
  if nil == draft then
    return Support.Result(false, "Unavailable", "\230\178\161\230\156\137\229\143\175\231\148\168Profile")
  end
  local key = Keys(owner, command)
  if nil == key or "" == key then
    return Support.Result(false, "InvalidCommand", "\229\176\143\229\156\176\229\155\190\229\145\189\228\187\164\231\188\186\229\176\145\232\191\144\232\161\140\230\151\182Key")
  end
  local list = Positions.GetEffective(owner, command)
  if type(rawList) ~= "table" then
    return Support.Result(false, "InvalidPosition", "\228\189\141\231\189\174\229\136\151\232\161\168\229\191\133\233\161\187\230\152\175\230\149\176\231\187\132")
  end
  local used, existing, reserved = {}, {}, reservedIds or {}
  for _, entry in ipairs(list) do
    existing[entry.Id] = entry
  end
  local submittedIds = {}
  for _, raw in ipairs(rawList) do
    local rawId = type(raw) == "table" and Read(raw, "Id", "id") or nil
    if nil ~= rawId then
      submittedIds[rawId] = true
    end
  end
  local normalized = {}
  for index, raw in ipairs(rawList) do
    local position, failure = Positions.Normalize(raw, index)
    if not position then
      return Support.Result(false, "InvalidPosition", string.format("\231\172\172%d\232\161\140\239\188\154%s", index, failure))
    end
    local prior = list[index]
    if nil == position.Id and prior and prior.Id and not used[prior.Id] and not reserved[prior.Id] and not submittedIds[prior.Id] then
      position.Id = prior.Id
    end
    local known = nil ~= position.Id and existing[position.Id] or nil
    local isAvailable = nil ~= position.Id and not used[position.Id] and (nil ~= known or not reserved[position.Id])
    if not isAvailable then
      local counter = 1
      repeat
        position.Id = "position-" .. counter
        counter = counter + 1
      until not used[position.Id] and not reserved[position.Id]
    end
    used[position.Id] = true
    position.DisplayName = position.DisplayName or position.Id
    position.Order = position.Order or known and known.Order or prior and prior.Order or index
    normalized[#normalized + 1] = position
  end
  list = Positions.NormalizeList(normalized)
  if type(cursorId) == "number" then
    cursorId = list[cursorId] and list[cursorId].Id or nil
  end
  local candidate = Copy(draft)
  candidate.MinimapPositionsByCommand = candidate.MinimapPositionsByCommand or {}
  candidate.MinimapPositionsByCommand[key] = list
  candidate.MinimapCursorByCommand = candidate.MinimapCursorByCommand or {}
  local cursorKey = cursorId
  if type(cursorId) == "number" then
    cursorKey = list[cursorId] and list[cursorId].Id or nil
  end
  candidate.MinimapCursorByCommand[key] = cursorKey or list[1] and list[1].Id
  local result = Persist(owner, draft, candidate)
  if result.Accepted then
    result.Positions, result.PositionId = Copy(list), candidate.MinimapCursorByCommand[key]
    for i, entry in ipairs(list) do
      if entry.Id == result.PositionId then
        result.Cursor = i
        result.Position = Copy(entry)
        break
      end
    end
  end
  return result
end

function Positions.Save(owner, raw, index, command)
  local list = Positions.GetEffective(owner, command)
  if nil ~= index and (type(index) ~= "number" or 0 ~= index % 1 or index < 1 or index > #list + 1) then
    return Support.Result(false, "InvalidPosition", "\228\189\141\231\189\174\231\180\162\229\188\149\232\182\133\229\135\186\232\140\131\229\155\180")
  end
  local copy = Copy(list)
  local target = index
  if nil == target and type(raw) == "table" and nil ~= raw.Id then
    for ordinal, position in ipairs(copy) do
      if position.Id == raw.Id then
        target = ordinal
        break
      end
    end
  end
  target = target or #copy + 1
  copy[target] = raw
  return Positions.SaveList(owner, copy, target, command)
end

function Positions.GetCursor(owner, command)
  local draft, key = owner:GetActiveDraft(), Keys(owner, command)
  if nil == key or "" == key then
    return nil
  end
  local id = draft and draft.MinimapCursorByCommand and draft.MinimapCursorByCommand[key]
  local list = Positions.GetEffective(owner, command)
  for _, position in ipairs(list) do
    if position.Id == id then
      return id
    end
  end
  return list[1] and list[1].Id or nil
end

function Positions.GetSelection(owner, command)
  local draft, key = owner:GetActiveDraft(), Keys(owner, command)
  local list = Positions.GetEffective(owner, command)
  local selectedId
  if nil ~= key and "" ~= key and draft and draft.MinimapCursorByCommand then
    selectedId = draft.MinimapCursorByCommand[key]
  end
  if nil ~= selectedId then
    for _, position in ipairs(list) do
      if position.Id == selectedId then
        return list, selectedId
      end
    end
  end
  return list, list[1] and list[1].Id or nil
end

function Positions.SetCursor(owner, command, id)
  local draft = owner:GetActiveDraft()
  if nil == draft then
    return Support.Result(false, "Unavailable", "\230\178\161\230\156\137\229\143\175\231\148\168Profile")
  end
  local key = Keys(owner, command)
  if nil == key or "" == key then
    return Support.Result(false, "InvalidCommand", "\229\176\143\229\156\176\229\155\190\229\145\189\228\187\164\231\188\186\229\176\145\232\191\144\232\161\140\230\151\182Key")
  end
  local found
  for _, position in ipairs(Positions.GetEffective(owner, command)) do
    if position.Id == id then
      found = true
      break
    end
  end
  if not found then
    return Support.Result(false, "InvalidPosition", "\230\184\184\230\160\135\228\189\141\231\189\174\228\184\141\229\173\152\229\156\168")
  end
  local candidate = Copy(draft)
  candidate.MinimapCursorByCommand = candidate.MinimapCursorByCommand or {}
  candidate.MinimapCursorByCommand[key] = id
  local result = Persist(owner, draft, candidate)
  if result.Accepted then
    result.PositionId = id
  end
  return result
end

return Positions
