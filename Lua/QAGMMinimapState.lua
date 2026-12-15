local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Source = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileSource")
local PositionSource = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMMinimapPosition")
local Copy, Result = Support.Copy, Support.Result
local Minimap = {}

local function CoordinateKey(position, fallbackZ)
  if type(position) ~= "table" then
    return nil
  end
  local x, y, z = tonumber(position.X), tonumber(position.Y), tonumber(position.Z)
  if nil == z then
    z = tonumber(fallbackZ)
  end
  if nil == x or nil == y or nil == z then
    return nil
  end
  return string.format("%.17g|%.17g|%.17g", x, y, z)
end

local function AddIdentityCandidate(index, position, fallbackZ)
  local key = CoordinateKey(position, fallbackZ)
  if nil == key or nil == position.Id then
    return
  end
  local bucket = index[key]
  if nil == bucket then
    bucket = {}
    index[key] = bucket
  end
  bucket[#bucket + 1] = position
end

local function TakeIdentityCandidate(index, key, used, cursors)
  local bucket = key and index[key]
  if nil == bucket then
    return nil
  end
  local cursor = cursors[key] or 1
  while nil ~= bucket[cursor] do
    local candidate = bucket[cursor]
    cursor = cursor + 1
    if nil ~= candidate.Id and not used[candidate.Id] then
      used[candidate.Id] = true
      cursors[key] = cursor
      return candidate
    end
  end
  cursors[key] = cursor
  return nil
end

local function CopyIdentityMetadata(target, source)
  if nil == source then
    return
  end
  target.Id = source.Id
  for _, field in ipairs({
    "DisplayName",
    "Pitch",
    "Yaw",
    "Roll",
    "MapId",
    "Order"
  }) do
    if nil == target[field] then
      target[field] = source[field]
    end
  end
end

local function ResolveLineIdentities(session, parsed)
  local previous = session.LineEntries or {}
  local originals = session.OriginalPositions or {}
  local fallbackZ = session.Command and session.Command.FixedZ
  local previousByCoordinate, originalByCoordinate = {}, {}
  for _, entry in ipairs(previous) do
    AddIdentityCandidate(previousByCoordinate, entry.Position or entry, fallbackZ)
  end
  for _, entry in ipairs(originals) do
    AddIdentityCandidate(originalByCoordinate, entry, fallbackZ)
  end
  local used, lineEntries = {}, {}
  local previousCursors, originalCursors = {}, {}
  session.PositionIds = {}
  for _, item in ipairs(parsed or {}) do
    local position = item.Position
    local line = item.Line
    local key = CoordinateKey(position, fallbackZ)
    local candidate = TakeIdentityCandidate(previousByCoordinate, key, used, previousCursors) or TakeIdentityCandidate(originalByCoordinate, key, used, originalCursors)
    if nil == candidate then
      local prior = previous[line]
      if prior and prior.Position then
        prior = prior.Position
      end
      if prior and nil ~= prior.Id and not used[prior.Id] then
        used[prior.Id] = true
        candidate = prior
      end
    end
    if nil == candidate then
      local prior = originals[line]
      if prior and nil ~= prior.Id and not used[prior.Id] then
        used[prior.Id] = true
        candidate = prior
      end
    end
    CopyIdentityMetadata(position, candidate)
    lineEntries[line] = {
      Id = position.Id,
      Position = Copy(position)
    }
    session.PositionIds[line] = position.Id
  end
  session.LineEntries = lineEntries
  return lineEntries
end

local function Resolve(owner, commandOrKey)
  local command = owner:_ResolveCommand(commandOrKey)
  if owner.Closed or nil == command or command.Minimap ~= true then
    return nil
  end
  return command
end

function Minimap.CreateActionService(owner)
  local service = {}
  
  function service:GetExecutionValues(commandKey)
    local command = Resolve(owner, commandKey)
    if nil == command then
      return nil, Result(false, "ExpiredSession", "\228\189\141\231\189\174\229\145\189\228\187\164\229\183\178\229\164\177\230\149\136")
    end
    return Minimap.ExecutionValues(owner, command)
  end
  
  function service:HasSelected(commandKey)
    local command = Resolve(owner, commandKey)
    return nil ~= command and nil ~= Minimap.GetSelected(owner, command)
  end
  
  function service:Select(commandKey, direction)
    local command = Resolve(owner, commandKey)
    if nil == command then
      return Result(false, "ExpiredSession", "\228\189\141\231\189\174\229\145\189\228\187\164\229\183\178\229\164\177\230\149\136")
    end
    return Minimap.Select(owner, command, direction)
  end
  
  function service:Save(commandKey)
    local command = Resolve(owner, commandKey)
    local session = owner.Session
    if nil == command or nil == session or session.CommandKey ~= command.Key then
      return Result(false, "ExpiredSession", "\232\175\183\229\133\136\231\188\150\232\190\145\228\189\141\231\189\174")
    end
    return Minimap.Save(owner, session.Id)
  end
  
  return service
end

function Minimap.GetPositions(owner, commandOrKey)
  local command = Resolve(owner, commandOrKey)
  local profiles = owner.ProfileSystem
  if nil == command or nil == profiles then
    return {}
  end
  return profiles:GetMinimapPositions(command)
end

function Minimap.GetSelected(owner, commandOrKey)
  local command = Resolve(owner, commandOrKey)
  local profiles = owner.ProfileSystem
  if nil == command or nil == profiles then
    return nil
  end
  local positions, selectedId
  if type(profiles.GetMinimapSelection) == "function" then
    positions, selectedId = profiles:GetMinimapSelection(command)
  else
    positions = profiles:GetMinimapPositions(command)
    selectedId = profiles:GetMinimapCursor(command)
  end
  for index, position in ipairs(positions) do
    if position.Id == selectedId then
      return position, index, #positions
    end
  end
  return positions[1], #positions > 0 and 1 or nil, #positions
end

function Minimap.Select(owner, commandOrKey, direction)
  local command = Resolve(owner, commandOrKey)
  if nil == command then
    return Result(false, "ExpiredSession", "\228\189\141\231\189\174\229\145\189\228\187\164\229\183\178\229\164\177\230\149\136")
  end
  if 1 ~= direction and -1 ~= direction then
    return Result(false, "InvalidParameter", "\228\189\141\231\189\174\229\136\135\230\141\162\230\150\185\229\144\145\230\151\160\230\149\136")
  end
  local positions = Minimap.GetPositions(owner, command)
  local selectedId = owner.ProfileSystem:GetMinimapCursor(command)
  local index
  for candidateIndex, candidate in ipairs(positions) do
    if candidate.Id == selectedId then
      index = candidateIndex
      break
    end
  end
  if nil == index and #positions > 0 then
    index = 1
  end
  if nil == index then
    return Result(false, "EmptyPositions", "\232\175\183\229\133\136\228\191\157\229\173\152\228\184\128\228\184\170\228\189\141\231\189\174")
  end
  index = (index - 1 + direction) % #positions + 1
  local position = positions[index]
  local result = owner.ProfileSystem:SetMinimapCursor(command, position.Id)
  if nil == result or result.Accepted ~= true then
    return result or Result(false, "SaveFailed", "\228\189\141\231\189\174\233\128\137\230\139\169\228\191\157\229\173\152\229\164\177\232\180\165")
  end
  local session = owner.Session
  if session and session.IsMinimap and session.CommandKey == command.Key then
    session.Cursor = index
    session.CursorId = position.Id
    Minimap.ValidateSession(session)
    session.EditorRevision = session.EditorRevision + 1
    owner:_Emit({
      Kind = "parameters",
      CommandKey = command.Key,
      Session = Copy(session)
    })
  end
  owner:_Emit({
    Kind = "command",
    CommandKey = command.Key
  })
  return {
    Accepted = true,
    Code = "PositionSelected",
    Completed = true,
    Message = position.DisplayName,
    Position = position,
    Cursor = index
  }
end

function Minimap.Begin(owner, command, createNew)
  local positions = Minimap.GetPositions(owner, command)
  local position
  if not createNew then
    local selectedId = owner.ProfileSystem:GetMinimapCursor(command)
    for _, candidate in ipairs(positions) do
      if candidate.Id == selectedId then
        position = candidate
        break
      end
    end
    if nil == position then
      position = positions[1]
    end
  end
  local draft = Copy(position or {})
  if nil == draft.Z and nil ~= command.FixedZ then
    draft.Z = command.FixedZ
  end
  draft.DisplayName = draft.DisplayName or "\230\150\176\228\189\141\231\189\174"
  owner.SessionSerial = owner.SessionSerial + 1
  local specs = {
    {
      Name = "DisplayName",
      DisplayName = "\228\189\141\231\189\174\229\144\141\231\167\176",
      Type = "String",
      Required = true
    },
    {
      Name = "CoordinatesText",
      DisplayName = "XYZ\229\157\144\230\160\135\239\188\136\230\175\143\232\161\140\228\184\128\228\184\170\239\188\137",
      Type = "String",
      Required = false,
      AllowEmpty = true,
      MultiLine = true
    }
  }
  owner.Session = {
    Id = tostring(owner.Generation) .. ":" .. tostring(owner.SessionSerial),
    Generation = owner.Generation,
    ProfileId = owner.ProfileSystem and owner.ProfileSystem:GetActiveProfileId() or nil,
    CommandKey = command.Key,
    Command = command,
    Specs = specs,
    IsMinimap = true,
    EditorRevision = 0,
    Draft = draft,
    Errors = {},
    CoordinatesText = PositionSource.FormatLines(positions, command.FixedZ),
    PositionIds = {},
    ReservedPositionIds = {},
    OriginalPositions = positions,
    LineEntries = {},
    LineErrors = {},
    Cursor = nil,
    CursorId = nil
  }
  for index, entry in ipairs(positions) do
    owner.Session.PositionIds[index] = entry.Id
    owner.Session.ReservedPositionIds[entry.Id] = true
    owner.Session.LineEntries[index] = {
      Id = entry.Id,
      Position = entry
    }
  end
  if position then
    for index, entry in ipairs(positions) do
      if entry.Id == position.Id then
        owner.Session.Cursor, owner.Session.CursorId = index, position.Id
        break
      end
    end
  end
  owner:_Emit({
    Kind = "parameters",
    CommandKey = command.Key,
    Session = Copy(owner.Session)
  })
  return {
    Accepted = true,
    Code = "ParameterSession",
    Session = Copy(owner.Session)
  }
end

function Minimap.ValidateSession(session, parsedOverride, lineErrorsOverride)
  local text = session.CoordinatesText
  local coordinateError
  if nil ~= text then
    local parsed, lineErrors
    if nil ~= parsedOverride then
      parsed, lineErrors = parsedOverride, lineErrorsOverride or {}
    else
      parsed, lineErrors = PositionSource.ParseLines(text)
    end
    session.LineErrors = lineErrors or {}
    if nil ~= next(session.LineErrors) then
      local firstLine
      for lineIndex in pairs(session.LineErrors) do
        local numericLine = tonumber(lineIndex)
        if nil ~= numericLine and (nil == firstLine or firstLine > numericLine) then
          firstLine = numericLine
        end
      end
      coordinateError = string.format("\231\172\172%d\232\161\140\239\188\154%s", firstLine or 1, tostring(session.LineErrors[firstLine or 1] or "\229\157\144\230\160\135\232\161\140\230\160\188\229\188\143\233\148\153\232\175\175"))
      parsed = {}
    else
      ResolveLineIdentities(session, parsed)
    end
    session.ParsedPositions = {}
    for ordinal, item in ipairs(parsed) do
      session.ParsedPositions[#session.ParsedPositions + 1] = item.Position
    end
    local selected
    if nil ~= session.CursorId then
      for index, item in ipairs(session.ParsedPositions) do
        if item.Id == session.CursorId then
          session.Cursor = index
          selected = item
          break
        end
      end
    end
    if nil == selected and nil ~= session.Cursor then
      selected = session.ParsedPositions[session.Cursor]
      if selected then
        session.CursorId = selected.Id
      end
    end
    if selected then
      for key, value in pairs(selected) do
        session.Draft[key] = value
      end
    end
  end
  local values = {}
  for _, spec in ipairs(session.Specs) do
    values[spec.Name] = session.Draft[spec.Name]
  end
  local normalized, errors = Source.NormalizeParameterValues({
    ParameterSpecs = session.Specs
  }, values)
  errors = errors or {}
  if "string" ~= type(values.DisplayName) or not values.DisplayName:match("%S") then
    errors.DisplayName = "\228\189\141\231\189\174\229\144\141\231\167\176\228\184\141\232\131\189\228\184\186\231\169\186"
  end
  if coordinateError then
    errors.CoordinatesText = coordinateError
  end
  session.Errors = errors
  if coordinateError then
    return nil, errors
  end
  if nil ~= next(errors) then
    return nil, errors
  end
  if session.CoordinatesText ~= nil and 0 == #session.CoordinatesText:gsub("%s", "") then
    return {
      DisplayName = values.DisplayName,
      Id = session.Draft.Id,
      Order = session.Draft.Order
    }
  end
  normalized.Id, normalized.Order = session.Draft.Id, session.Draft.Order
  if nil == normalized.Z and nil ~= session.Command.FixedZ then
    normalized.Z = session.Command.FixedZ
  end
  return normalized
end

function Minimap.Capture(owner, sessionId, coordinate)
  local session, failure = owner:_CheckSession(sessionId)
  if nil == session then
    return failure
  end
  if not session.IsMinimap then
    return Result(false, "InvalidPosition", "\229\189\147\229\137\141\228\184\141\230\152\175\228\189\141\231\189\174\231\188\150\232\190\145\228\188\154\232\175\157")
  end
  local ok, x, y = pcall(function()
    return tonumber(coordinate.X), tonumber(coordinate.Y)
  end)
  
  local function finite(value)
    return nil ~= value and value == value and value ~= math.huge and value ~= -math.huge
  end
  
  if not (ok and finite(x)) or not finite(y) then
    return Result(false, "InvalidPosition", "\229\156\176\229\155\190\230\156\170\232\191\148\229\155\158\230\156\137\230\149\136\228\184\150\231\149\140\229\157\144\230\160\135")
  end
  local z = tonumber(coordinate.Z)
  local usedFallback = not PositionSource.IsFinite(z)
  if usedFallback then
    z = tonumber(session.Command.FixedZ)
  end
  if not PositionSource.IsFinite(z) then
    return Result(false, "InvalidPosition", "\229\156\176\229\155\190\230\156\170\232\191\148\229\155\158\230\156\137\230\149\136Z\229\157\144\230\160\135")
  end
  local lines = session.CoordinatesText or ""
  if "" ~= lines then
    lines = lines .. "\n"
  end
  lines = lines .. string.format("%s %s %s", tostring(x), tostring(y), tostring(z))
  session.CoordinatesText = lines
  session.PositionIds = session.PositionIds or {}
  local parsed, lineErrors = PositionSource.ParseLines(lines)
  session.Cursor = #parsed
  session.CursorId = nil
  session.Draft.X, session.Draft.Y, session.Draft.Z = x, y, z
  session.EditorRevision = session.EditorRevision + 1
  Minimap.ValidateSession(session, parsed, lineErrors)
  local captured = session.ParsedPositions and session.ParsedPositions[#session.ParsedPositions]
  if captured then
    session.Cursor = #session.ParsedPositions
    session.CursorId = captured.Id
  end
  owner:_Emit({
    Kind = "parameters",
    CommandKey = session.CommandKey,
    Session = Copy(session)
  })
  return {
    Accepted = true,
    Code = "CoordinateCaptured",
    Session = Copy(session),
    Message = usedFallback and "\229\157\144\230\160\135\229\183\178\232\191\189\229\138\160\239\188\136\228\189\191\231\148\168\233\187\152\232\174\164Z\239\188\137\239\188\140\229\143\175\231\188\150\232\190\145\229\144\142\228\191\157\229\173\152" or "\229\157\144\230\160\135\229\183\178\232\191\189\229\138\160\239\188\140\229\143\175\231\188\150\232\190\145\229\144\142\228\191\157\229\173\152"
  }
end

function Minimap.Save(owner, sessionId)
  local session, failure = owner:_CheckSession(sessionId)
  if nil == session then
    return failure
  end
  if not session.IsMinimap then
    return Result(false, "InvalidPosition", "\229\189\147\229\137\141\228\184\141\230\152\175\228\189\141\231\189\174\231\188\150\232\190\145\228\188\154\232\175\157")
  end
  if session.Saving then
    return Result(false, "Pending", "\228\189\141\231\189\174\230\173\163\229\156\168\228\191\157\229\173\152")
  end
  local position, errors = Minimap.ValidateSession(session)
  if nil == position then
    owner:_Emit({
      Kind = "parameters",
      CommandKey = session.CommandKey,
      Session = Copy(session)
    })
    local message = errors and (errors.CoordinatesText or errors.DisplayName)
    if nil == message and errors then
      message = select(2, next(errors))
    end
    return owner:_Report({
      Accepted = false,
      Code = "InvalidPosition",
      Errors = errors,
      Message = message or "\228\189\141\231\189\174\229\143\130\230\149\176\230\151\160\230\149\136"
    }, "save_position")
  end
  if nil == owner.ProfileSystem then
    return Result(false, "Unavailable", "\228\189\141\231\189\174\228\191\157\229\173\152\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168")
  end
  session.Saving = true
  local saveList = session.ParsedPositions or {position}
  local cursorPosition = session.Cursor and saveList[session.Cursor] or saveList[1]
  local result
  if type(owner.ProfileSystem.SaveMinimapPositions) == "function" then
    result = owner.ProfileSystem:SaveMinimapPositions(saveList, session.CursorId or session.Cursor or cursorPosition and cursorPosition.Id, session.Command, session.ReservedPositionIds)
  else
    result = owner.ProfileSystem:SaveMinimapPosition(position, nil, session.Command)
  end
  session.Saving = nil
  if result and result.Accepted == true then
    owner.Session = nil
    owner:_Emit({
      Kind = "parameters",
      CommandKey = session.CommandKey
    })
    owner:_Emit({
      Kind = "command",
      CommandKey = session.CommandKey
    })
    result.Completed = true
  end
  return owner:_Report(result or Result(false, "SaveFailed", "\228\189\141\231\189\174\228\191\157\229\173\152\229\164\177\232\180\165"), "save_position")
end

function Minimap.ExecutionValues(owner, command)
  local position = Minimap.GetSelected(owner, command)
  if nil == position then
    return nil, Result(false, "EmptyPositions", "\232\175\183\229\133\136\228\191\157\229\173\152\228\184\128\228\184\170\228\189\141\231\189\174")
  end
  local values = {}
  for _, name in ipairs({
    "X",
    "Y",
    "Z",
    "Pitch",
    "Yaw",
    "Roll",
    "MapId"
  }) do
    if nil ~= position[name] then
      values[name] = position[name]
    end
  end
  if nil == values.Z and nil ~= command.FixedZ then
    values.Z = command.FixedZ
  end
  return values
end

function Minimap.ApplyItem(owner, command, item)
  local position, index, count = Minimap.GetSelected(owner, command)
  if position then
    item.Description = string.format("%s\239\188\136%d/%d\239\188\137  X=%s  Y=%s%s", position.DisplayName, index, count, tostring(position.X), tostring(position.Y), position.Z ~= nil and "  Z=" .. tostring(position.Z) or "")
  else
    item.Description = "\229\176\154\230\151\160\228\191\157\229\173\152\228\189\141\231\189\174 \231\130\185\229\135\187\231\188\150\232\190\145\228\189\141\231\189\174\229\189\149\229\133\165\229\157\144\230\160\135"
  end
  item.Enabled = nil ~= position
  return item
end

return Minimap
