local Presentation = {}

local function CommandName(result, catalog)
  local commands = type(catalog) == "table" and catalog.CommandByKey or nil
  local command = type(commands) == "table" and commands[result.CommandKey] or nil
  local name = type(command) == "table" and command.DisplayName or nil
  if type(name) ~= "string" or "" == name or name == result.CommandKey then
    return nil
  end
  if name:find("[/\\]") or name:find("#tab=", 1, true) or name:find("#command=", 1, true) or name:find(".lua", 1, true) then
    return nil
  end
  name = name:gsub("%c", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
  if "" == name then
    return nil
  end
  local characters = {}
  for character in name:gmatch("[%z\001-\127\194-\244][\128-\191]*") do
    if 16 == #characters then
      return table.concat(characters) .. "\226\128\166"
    end
    characters[#characters + 1] = character
  end
  return table.concat(characters)
end

local function Meaning(result, source)
  local code = string.lower(tostring(result.Code or ""))
  local status = string.lower(tostring(result.Status or ""))
  if "cancelled" == code or "canceled" == code or "cancelled" == status or "canceled" == status then
    return "cancelled", "info", "\229\183\178\229\143\150\230\182\136", ""
  end
  if "permissiondenied" == code or "forbidden" == code or "unauthorized" == code then
    return "rejected", "warning", "\230\178\161\230\156\137\230\137\167\232\161\140\230\157\131\233\153\144", "\232\175\183\232\129\148\231\179\187\231\174\161\231\144\134\229\145\152\229\188\128\233\128\154\230\157\131\233\153\144\227\128\130"
  end
  if "invalidparameter" == code or "invalidparameters" == code or "invalidposition" == code then
    return "failed", "warning", "\229\143\130\230\149\176\230\156\137\232\175\175", "\232\175\183\230\163\128\230\159\165\229\143\130\230\149\176\232\174\190\231\189\174\229\144\142\229\134\141\230\137\167\232\161\140\227\128\130"
  end
  if "timeout" == code or "timeout" == status then
    return "failed", "warning", "\231\173\137\229\190\133\232\182\133\230\151\182", "\232\175\183\229\133\136\230\159\165\231\156\139\230\184\184\230\136\143\229\134\133\231\187\147\230\158\156\239\188\140\233\129\191\229\133\141\233\135\141\229\164\141\230\137\167\232\161\140\227\128\130"
  end
  if "expiredsession" == code or "stalegeneration" == code then
    return "cancelled", "warning", "\230\147\141\228\189\156\229\183\178\229\164\177\230\149\136", "\232\175\183\233\135\141\230\150\176\230\137\147\229\188\128\233\157\162\230\157\191\229\144\142\230\147\141\228\189\156\227\128\130"
  end
  if "emptypositions" == code then
    return "failed", "warning", "\232\191\152\230\178\161\230\156\137\229\143\175\231\148\168\228\189\141\231\189\174", "\232\175\183\229\133\136\232\174\190\231\189\174\229\185\182\228\191\157\229\173\152\228\184\128\228\184\170\228\189\141\231\189\174\227\128\130"
  end
  if "pending" == code or "pending" == status or "alreadyrunning" == code then
    return "pending", "info", "\230\137\167\232\161\140\228\184\173", "\229\189\147\229\137\141\232\175\183\230\177\130\228\187\141\229\156\168\229\164\132\231\144\134\228\184\173\239\188\140\232\175\183\229\139\191\233\135\141\229\164\141\231\130\185\229\135\187\227\128\130"
  end
  if result.Accepted == false or "failed" == status or "rejected" == status then
    if "unavailable" == code or "notfound" == code then
      return "failed", "warning", "\230\154\130\230\151\182\230\151\160\230\179\149\230\137\167\232\161\140", "\232\175\183\231\161\174\232\174\164\229\189\147\229\137\141\229\138\159\232\131\189\229\143\175\231\148\168\229\144\142\229\134\141\232\175\149\227\128\130"
    end
    if "rejected" == code or "rejected" == status then
      return "rejected", "warning", "\232\175\183\230\177\130\230\156\170\232\162\171\230\142\165\229\143\151", "\232\175\183\230\163\128\230\159\165\229\189\147\229\137\141\230\184\184\230\136\143\231\138\182\230\128\129\227\128\130"
    end
    if "savefailed" == code then
      return "failed", "error", "\228\191\157\229\173\152\229\164\177\232\180\165", "\232\175\183\233\135\141\230\150\176\228\191\157\229\173\152\229\189\147\229\137\141\232\174\190\231\189\174\227\128\130"
    end
    return "failed", "error", "\230\137\167\232\161\140\229\164\177\232\180\165", "\232\175\183\230\163\128\230\159\165\229\189\147\229\137\141\230\184\184\230\136\143\231\138\182\230\128\129\227\128\130"
  end
  if result.Accepted == true then
    if "presetselected" == code or "preset" == source and ("selected" == code or "saved" == code) then
      return "completed", "success", "\233\162\132\232\174\190\229\183\178\229\136\135\230\141\162", ""
    end
    if "coordinatecaptured" == code then
      return "completed", "success", "\228\189\141\231\189\174\229\183\178\233\135\135\233\155\134", "\229\143\175\230\163\128\230\159\165\229\157\144\230\160\135\229\185\182\228\191\157\229\173\152\228\189\141\231\189\174\227\128\130"
    end
    if "positionselected" == code then
      return "completed", "success", "\228\189\141\231\189\174\229\183\178\229\136\135\230\141\162", ""
    end
    if "awaitingcoordinate" == code then
      return "pending", "info", "\231\173\137\229\190\133\229\156\176\229\155\190\229\143\150\231\130\185", "\232\175\183\229\156\168\229\156\176\229\155\190\228\184\138\229\141\149\229\135\187\233\128\137\230\139\169\228\189\141\231\189\174\227\128\130"
    end
    if "saved" == code then
      local title = "save_parameters" == source and "\229\143\130\230\149\176\229\183\178\228\191\157\229\173\152" or "save_position" == source and "\228\189\141\231\189\174\229\183\178\228\191\157\229\173\152" or "trigger_changed" == source and "\232\167\166\229\143\145\232\174\190\231\189\174\229\183\178\228\191\157\229\173\152" or "\232\174\190\231\189\174\229\183\178\228\191\157\229\173\152"
      return "completed", "success", title, ""
    end
  end
  if "completed" == status or result.Accepted == true and true == result.Completed then
    return "completed", "success", "\230\137\167\232\161\140\229\174\140\230\136\144", ""
  end
  if "submitted" == status or result.Accepted == true then
    return "submitted", "info", "\232\175\183\230\177\130\229\183\178\230\143\144\228\186\164", "\232\175\183\229\156\168\230\184\184\230\136\143\229\134\133\231\161\174\232\174\164\230\137\167\232\161\140\231\187\147\230\158\156\227\128\130"
  end
  return "failed", "error", "\230\156\170\232\131\189\230\137\167\232\161\140", "\232\175\183\230\163\128\230\159\165\229\189\147\229\137\141\230\184\184\230\136\143\231\138\182\230\128\129\227\128\130"
end

function Presentation.BuildTriggerTooltip(command, state)
  local trigger = command and (command.Trigger or command.trigger)
  if type(trigger) ~= "table" then
    return ""
  end
  state = state or {}
  local text = tostring(trigger.DisplayName or "") .. "\n\230\157\161\228\187\182\231\148\177\230\156\170\230\187\161\232\182\179\229\143\152\228\184\186\230\187\161\232\182\179\230\151\182\230\137\167\232\161\140\228\184\128\230\172\161\227\128\130" .. "\n\230\156\172\230\172\161\229\183\178\232\167\166\229\143\145\239\188\154" .. tostring(state.TriggeredCount or 0) .. "\230\172\161\239\188\155\230\180\190\229\143\145\229\164\177\232\180\165\239\188\154" .. tostring(state.FailedCount or 0) .. "\230\172\161"
  if "table" == type(state.LastResult) then
    local _, _, title = Meaning(state.LastResult, "trigger")
    text = text .. "\n\230\156\128\232\191\145\231\187\147\230\158\156\239\188\154" .. title
  end
  return text .. "\n\229\143\150\230\182\136\229\144\142\233\135\141\230\150\176\229\139\190\233\128\137\228\188\154\233\135\141\231\189\174\232\174\161\230\149\176\227\128\130"
end

function Presentation.Build(result, catalog, source)
  source = source or result.Source
  local status, tone, title, description = Meaning(result, source)
  if result.PersistenceFailed == true then
    tone, description = "warning", "\229\143\130\230\149\176\230\156\170\232\131\189\228\191\157\229\173\152\239\188\140\232\175\183\233\135\141\230\150\176\228\191\157\229\173\152\229\143\130\230\149\176\227\128\130"
  end
  local name = CommandName(result, catalog)
  if nil ~= name and "" ~= name then
    title = name .. " \194\183 " .. title
  end
  local message = type(result.Message) == "string" and result.Message:find("%S") and result.Message or nil
  local text = title
  if nil ~= message then
    text = text .. "\n" .. message
  end
  if "" ~= description and description ~= message then
    text = text .. "\n" .. description
  end
  local triggerState = result.TriggerState
  if type(triggerState) == "table" then
    local summary = "\230\156\172\230\172\161\229\183\178\232\167\166\229\143\145\239\188\154" .. tostring(triggerState.TriggeredCount or 0) .. "\230\172\161"
    text = title .. (nil ~= message and "\n" .. message or "") .. "\n" .. summary
  end
  return {
    Status = status,
    Tone = tone,
    Title = title,
    Description = description,
    CommandName = name,
    Text = text
  }
end

return Presentation
