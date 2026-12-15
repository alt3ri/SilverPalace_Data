local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Copy = Support.CopyTable
local Source = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileSource")
local DraftState = require("Module/CommonSubModule/SubModule_QAGM/ModuleSystem/Profile/QAGMProfileDraftState")
local AddDiagnostic = Source.AddDiagnostic
local DEFAULT_COMMAND_BUTTONS = {}
local CommandState = {}

local function NormalizeButtonList(owner, command, configured)
  if type(configured) ~= "table" then
    AddDiagnostic(owner, "Profile\230\140\137\233\146\174\229\163\176\230\152\142\228\184\141\230\152\175table\239\188\140\229\183\178\228\189\191\231\148\168\231\169\186\230\167\189\228\189\141 Command=" .. tostring(command and command.ProfileKey))
    return {}
  end
  local projected = {}
  local allocator = owner:GetStableIdAllocator()
  local gmKey = tostring(command and (command.ProfileKey or command.Key or command.Id) or "unknown")
  local gmId = owner:GetCommandGmId(command)
  local actionPaths = {}
  if nil == gmId then
    AddDiagnostic(owner, "StableIdAllocator\228\184\141\229\143\175\231\148\168\239\188\140\229\183\178\233\154\144\232\151\143Profile\230\140\137\233\146\174 Command=" .. tostring(command and command.ProfileKey))
    return {}
  end
  for i = 1, 3 do
    local button = configured[i]
    local callback = type(button) == "table" and (button.Callback or button.OnExecute) or nil
    local action = type(button) == "table" and button.Action or nil
    local visibility
    if type(button) == "table" then
      visibility = button.Visible
    end
    if nil == visibility and type(button) == "table" then
      visibility = button.visible
    end
    if type(button) == "table" and type(button.Text) == "string" and button.Text ~= "" and (type(callback) == "function" or type(action) == "string" and "" ~= action) and (nil == visibility or type(visibility) == "boolean" or type(visibility) == "function") then
      if nil ~= button.ActionId or nil ~= button.actionId then
        AddDiagnostic(owner, "Profile\230\140\137\233\146\174\228\184\141\229\190\151\230\143\144\228\190\155ActionId\239\188\140\229\183\178\233\154\144\232\151\143\230\167\189\228\189\141=" .. tostring(i) .. " Command=" .. tostring(command and command.ProfileKey))
      else
        local actionPath = button.ActionPath or button.actionPath or button.Path or button.path or (action or "callback") .. "/" .. button.Text
        actionPath = tostring(actionPath or "")
        if "" == actionPath or actionPaths[actionPath] then
          AddDiagnostic(owner, "Profile\230\140\137\233\146\174\233\128\187\232\190\145ActionPath\230\151\160\230\149\136\230\136\150\233\135\141\229\164\141\239\188\140\229\183\178\233\154\144\232\151\143\230\167\189\228\189\141=" .. tostring(i) .. " Command=" .. tostring(command and command.ProfileKey))
        else
          actionPaths[actionPath] = true
          local item = {
            Text = button.Text,
            Action = action or "callback",
            Callback = callback,
            Visible = visibility,
            Enabled = button.Enabled,
            Async = button.Async,
            TimeoutSeconds = button.TimeoutSeconds,
            LegacyDebounceSeconds = button.LegacyDebounceSeconds,
            DeclaredSlot = button.DeclaredSlot or i,
            ActionPath = actionPath,
            ParameterSpecs = Copy(button.ParameterSpecs),
            GmId = gmId
          }
          if nil == allocator or "function" ~= type(allocator.Allocate) then
            AddDiagnostic(owner, "StableIdAllocator\228\184\141\229\143\175\231\148\168\239\188\140\229\183\178\233\154\144\232\151\143\229\138\168\228\189\156\230\167\189\228\189\141=" .. tostring(i) .. " Command=" .. tostring(command.ProfileKey))
            item = nil
          else
            item.ActionId = allocator:Allocate("qagm", "action/" .. gmKey .. "/" .. item.ActionPath)
          end
          if nil ~= item and nil ~= button.Parameters then
            if "table" == type(button.Parameters) then
              item.Parameters = Copy(button.Parameters)
            else
              AddDiagnostic(owner, "execute\230\140\137\233\146\174\228\184\180\230\151\182\229\143\130\230\149\176\228\184\141\230\152\175table\239\188\140\229\183\178\233\154\144\232\151\143\230\167\189\228\189\141=" .. tostring(i) .. " Command=" .. tostring(command.ProfileKey))
              item = nil
            end
          end
          if nil ~= item then
            projected[#projected + 1] = item
          end
        end
      end
    elseif nil ~= button then
      AddDiagnostic(owner, "Profile\230\140\137\233\146\174\230\151\160\230\149\136\239\188\140\229\183\178\233\154\144\232\151\143\230\167\189\228\189\141=" .. tostring(i) .. " Command=" .. tostring(command and command.ProfileKey))
    end
  end
  if #configured > 3 then
    AddDiagnostic(owner, "Profile\230\140\137\233\146\174\232\182\133\232\191\135\228\184\137\228\184\170\230\167\189\228\189\141\239\188\140\232\182\133\229\135\186\233\131\168\229\136\134\229\183\178\229\191\189\231\149\165 Command=" .. tostring(command and command.ProfileKey))
  end
  return projected
end

function CommandState.GetCommandGmId(owner, command)
  if type(command) ~= "table" then
    return nil
  end
  local logicalKey = command.ProfileKey or command.Key or command.Id
  if nil == logicalKey or tostring(logicalKey) == "" then
    AddDiagnostic(owner, "\229\145\189\228\187\164\231\188\186\229\176\145\231\168\179\229\174\154\233\128\187\232\190\145\233\148\174\239\188\140\230\151\160\230\179\149\229\136\134\233\133\141gmId")
    return nil
  end
  local allocator = owner:GetStableIdAllocator()
  if nil ~= allocator and type(allocator.Allocate) == "function" then
    local id = tonumber(allocator:Allocate("qagm", "gm/" .. tostring(logicalKey)))
    if nil ~= id and id > 0 and 0 == id % 1 then
      return id
    end
    AddDiagnostic(owner, "StableIdAllocator\232\191\148\229\155\158\230\151\160\230\149\136gmId Command=" .. tostring(logicalKey))
    return nil
  end
  AddDiagnostic(owner, "StableIdAllocator\228\184\141\229\143\175\231\148\168\239\188\140\230\139\146\231\187\157\228\189\191\231\148\168\229\145\189\228\187\164\232\135\170\229\184\166gmId")
  return nil
end

function CommandState.GetActionOrder(owner, command)
  local declared = NormalizeButtonList(owner, command, command and command.Buttons or DEFAULT_COMMAND_BUTTONS)
  local gmId = owner:GetCommandGmId(command)
  local draft = owner:GetActiveDraft()
  local overlay = draft and draft.ActionOrderByGm and (draft.ActionOrderByGm[tostring(gmId)] or draft.ActionOrderByGm[gmId]) or nil
  if type(overlay) ~= "table" then
    return declared
  end
  local overlayIds = "table" == type(overlay.actionIds) and overlay.actionIds or overlay
  local byId = {}
  for i = 1, #declared do
    byId[tonumber(declared[i].ActionId)] = declared[i]
  end
  local ordered, seen = {}, {}
  for i = 1, #overlayIds do
    local action = byId[tonumber(overlayIds[i])]
    if nil ~= action and not seen[action.ActionId] then
      ordered[#ordered + 1] = action
      seen[action.ActionId] = true
    else
      AddDiagnostic(owner, "\229\138\168\228\189\156\233\161\186\229\186\143\229\140\133\229\144\171\230\156\170\231\159\165\230\136\150\233\135\141\229\164\141actionId\239\188\140\229\183\178\228\191\174\229\164\141")
    end
  end
  for i = 1, #declared do
    local action = declared[i]
    if not seen[action.ActionId] then
      ordered[#ordered + 1] = action
    end
  end
  return ordered
end

function CommandState.SetActionOrder(owner, command, actionIds, save)
  local draft = owner:GetActiveDraft()
  if nil == draft or type(command) ~= "table" or type(actionIds) ~= "table" then
    return Support.Result(false, "InvalidOrder", "\229\138\168\228\189\156\233\161\186\229\186\143\229\143\130\230\149\176\230\151\160\230\149\136")
  end
  local writable = DraftState.EnsureWritableDraft(draft)
  if nil ~= writable then
    return writable
  end
  local gmId = owner:GetCommandGmId(command)
  if nil == tonumber(gmId) or tonumber(gmId) <= 0 then
    return Support.Result(false, "InvalidGmId", "\229\145\189\228\187\164\231\188\186\229\176\145\230\156\137\230\149\136gmId")
  end
  draft.ActionOrderByGm = draft.ActionOrderByGm or {}
  local declared = NormalizeButtonList(owner, command, command.Buttons or DEFAULT_COMMAND_BUTTONS)
  local validIds, seen = {}, {}
  for i = 1, #actionIds do
    local id = tonumber(actionIds[i])
    for j = 1, #declared do
      if nil ~= id and declared[j].ActionId == id and not seen[id] then
        validIds[#validIds + 1] = id
        seen[id] = true
      end
    end
  end
  for i = 1, #declared do
    if not seen[declared[i].ActionId] then
      validIds[#validIds + 1] = declared[i].ActionId
    end
  end
  local key = tostring(gmId)
  local previous = draft.ActionOrderByGm[key]
  local previousRevision = owner.DraftRevision or 0
  draft.ActionOrderByGm[key] = {actionIds = validIds}
  owner.DraftRevision = (owner.DraftRevision or 0) + 1
  if false ~= save then
    local result = owner:SaveDraft(owner.ActiveProfileId)
    if true ~= result.Accepted then
      if nil == previous then
        draft.ActionOrderByGm[key] = nil
      else
        draft.ActionOrderByGm[key] = Copy(previous)
      end
      owner.DraftRevision = previousRevision
      result.SessionApplied = false
      result.ActionOrder = nil
      result.DraftRevision = previousRevision
      return result
    end
  end
  return {
    Accepted = true,
    Code = "OrderUpdated",
    Message = "\229\138\168\228\189\156\233\161\186\229\186\143\229\183\178\230\155\180\230\150\176",
    ActionOrder = Copy(validIds),
    DraftRevision = owner.DraftRevision
  }
end

function CommandState.MoveAction(owner, command, actionId, direction, save)
  if "up" ~= direction and "down" ~= direction then
    return Support.Result(false, "InvalidDirection", "\229\138\168\228\189\156\230\150\185\229\144\145\229\191\133\233\161\187\230\152\175up\230\136\150down")
  end
  local gmId = owner:GetCommandGmId(command)
  if tonumber(gmId) == nil or tonumber(gmId) <= 0 then
    return Support.Result(false, "InvalidGmId", "\229\145\189\228\187\164\231\188\186\229\176\145\230\156\137\230\149\136gmId")
  end
  local actions = owner:GetActionOrder(command)
  local index
  for i = 1, #actions do
    if tonumber(actions[i].ActionId) == tonumber(actionId) then
      index = i
      break
    end
  end
  local target = index and index + ("up" == direction and -1 or 1) or nil
  if nil == index or target < 1 or target > #actions then
    return Support.Result(false, "Boundary", "\229\138\168\228\189\156\229\183\178\229\156\168\232\190\185\231\149\140")
  end
  actions[index], actions[target] = actions[target], actions[index]
  local ids = {}
  for i = 1, #actions do
    ids[i] = actions[i].ActionId
  end
  return owner:SetActionOrder(command, ids, save)
end

function CommandState.ResetActionOrder(owner, command, save)
  local declared = NormalizeButtonList(owner, command, command and command.Buttons or DEFAULT_COMMAND_BUTTONS)
  local draft = owner:GetActiveDraft()
  if nil == draft then
    return Support.Result(false, "Unavailable", "\230\178\161\230\156\137\229\143\175\231\148\168Profile")
  end
  local writable = DraftState.EnsureWritableDraft(draft)
  if nil ~= writable then
    return writable
  end
  local gmId = owner:GetCommandGmId(command)
  if nil == tonumber(gmId) or tonumber(gmId) <= 0 then
    return Support.Result(false, "InvalidGmId", "\229\145\189\228\187\164\231\188\186\229\176\145\230\156\137\230\149\136gmId")
  end
  local key = tostring(gmId)
  draft.ActionOrderByGm = draft.ActionOrderByGm or {}
  local previous = draft.ActionOrderByGm[key]
  local previousRevision = owner.DraftRevision or 0
  draft.ActionOrderByGm[key] = nil
  owner.DraftRevision = (owner.DraftRevision or 0) + 1
  if false ~= save then
    local result = owner:SaveDraft(owner.ActiveProfileId)
    if result.Accepted ~= true then
      if nil ~= previous then
        draft.ActionOrderByGm[key] = Copy(previous)
      end
      owner.DraftRevision = previousRevision
      result.SessionApplied = false
      result.ActionOrder = nil
      result.DraftRevision = previousRevision
      return result
    end
  end
  local ids = {}
  for i = 1, #declared do
    ids[i] = declared[i].ActionId
  end
  return {
    Accepted = true,
    Code = "OrderReset",
    Message = "\229\138\168\228\189\156\233\161\186\229\186\143\229\183\178\230\129\162\229\164\141\233\187\152\232\174\164",
    ActionOrder = ids,
    DraftRevision = owner.DraftRevision
  }
end

function CommandState.MakeContinuousKey(owner, profileId, gmId)
  local numericId = tonumber(gmId)
  if type(profileId) ~= "string" or "" == profileId or nil == numericId or numericId <= 0 or 0 ~= numericId % 1 then
    return nil
  end
  return profileId .. "::" .. tostring(numericId)
end

function CommandState.GetContinuousDraft(owner, profileId)
  local targetProfileId = profileId or owner.ActiveProfileId
  if nil == targetProfileId or nil == owner.ProfileById or nil == owner.ProfileById[targetProfileId] or nil == owner.Drafts then
    return nil, nil
  end
  local draft = owner.Drafts[targetProfileId] or owner:LoadDraft(targetProfileId)
  return draft, targetProfileId
end

local function MakeTriggerKey(owner, profileId, commandKey)
  if type(profileId) ~= "string" or "" == profileId or type(commandKey) ~= "string" or "" == commandKey then
    return nil
  end
  return profileId .. "::" .. commandKey
end

function CommandState.GetTriggerChecked(owner, commandKey, declarationDefault, profileId)
  local targetProfileId = profileId or owner.ActiveProfileId
  local draft = targetProfileId and owner.Drafts and owner.Drafts[targetProfileId] or nil
  if nil == draft and nil ~= targetProfileId then
    draft = owner:LoadDraft(targetProfileId)
  end
  local key = MakeTriggerKey(owner, targetProfileId, commandKey)
  local checkedByCommand = nil ~= draft and type(draft.TriggerCheckedByCommand) == "table" and draft.TriggerCheckedByCommand or nil
  if nil ~= checkedByCommand and nil ~= key then
    local stored = checkedByCommand[key]
    if type(stored) == "boolean" then
      return stored
    end
  end
  return true == declarationDefault
end

function CommandState.SetTriggerChecked(owner, commandKey, checked, save, profileId)
  local targetProfileId = profileId or owner.ActiveProfileId
  local draft = targetProfileId and owner.Drafts and owner.Drafts[targetProfileId] or nil
  if nil == draft and nil ~= targetProfileId then
    draft = owner:LoadDraft(targetProfileId)
  end
  local key = MakeTriggerKey(owner, targetProfileId, commandKey)
  if nil == draft or nil == key then
    return Support.Result(false, "InvalidCommand", "\232\167\166\229\143\145\229\145\189\228\187\164\230\136\150Profile\230\151\160\230\149\136")
  end
  local writable = DraftState.EnsureWritableDraft(draft)
  if nil ~= writable then
    return writable
  end
  draft.TriggerCheckedByCommand = draft.TriggerCheckedByCommand or {}
  local previous = draft.TriggerCheckedByCommand[key]
  if previous == (true == checked) then
    return Support.Result(true, "Unchanged", "\232\167\166\229\143\145\232\174\190\231\189\174\230\156\170\229\143\152\229\140\150")
  end
  draft.TriggerCheckedByCommand[key] = true == checked
  owner.DraftRevision = (owner.DraftRevision or 0) + 1
  if false ~= save then
    local result = owner:SaveDraft(targetProfileId)
    if nil == result or true ~= result.Accepted then
      draft.TriggerCheckedByCommand[key] = previous
      owner.DraftRevision = owner.DraftRevision - 1
      return result
    end
    return result
  end
  return Support.Result(true, "Updated", "GM\232\167\166\229\143\145\231\138\182\230\128\129\229\183\178\230\155\180\230\150\176")
end

function CommandState.GetContinuousChecked(owner, gmId, declarationDefault, profileId)
  local draft, targetProfileId = owner:GetContinuousDraft(profileId)
  local key = owner:MakeContinuousKey(targetProfileId, gmId)
  local stored
  local checkedByGm = nil ~= draft and type(draft.ContinuousCheckedByGm) == "table" and draft.ContinuousCheckedByGm or nil
  if nil ~= checkedByGm and nil ~= key then
    stored = checkedByGm[key]
  end
  if nil == stored and nil ~= checkedByGm and nil ~= tonumber(gmId) then
    stored = checkedByGm[tostring(tonumber(gmId))]
  end
  if type(stored) == "boolean" then
    return stored
  end
  return true == declarationDefault
end

function CommandState.HasContinuousCheckedOverride(owner, gmId, profileId)
  local draft, targetProfileId = owner:GetContinuousDraft(profileId)
  local key = owner:MakeContinuousKey(targetProfileId, gmId)
  if nil == draft or nil == key then
    return false
  end
  local checkedByGm = type(draft.ContinuousCheckedByGm) == "table" and draft.ContinuousCheckedByGm or nil
  return nil ~= checkedByGm and type(checkedByGm[key]) == "boolean" or nil ~= tonumber(gmId) and nil ~= checkedByGm and "boolean" == type(checkedByGm[tostring(tonumber(gmId))])
end

function CommandState.SetContinuousChecked(owner, gmId, checked, save, profileId)
  local draft, targetProfileId = owner:GetContinuousDraft(profileId)
  local key = owner:MakeContinuousKey(targetProfileId, gmId)
  if nil == draft or nil == key then
    return Support.Result(false, "InvalidGmId", "\230\178\161\230\156\137\229\143\175\231\148\168Profile\230\136\150gmId")
  end
  local writable = DraftState.EnsureWritableDraft(draft)
  if nil ~= writable then
    return writable
  end
  draft.ContinuousCheckedByGm = draft.ContinuousCheckedByGm or {}
  local legacyKey = tostring(tonumber(gmId))
  local previous = draft.ContinuousCheckedByGm[key]
  local previousLegacy = draft.ContinuousCheckedByGm[legacyKey]
  local previousRevision = owner.DraftRevision or 0
  draft.ContinuousCheckedByGm[key] = true == checked
  draft.ContinuousCheckedByGm[legacyKey] = nil
  owner.DraftRevision = (owner.DraftRevision or 0) + 1
  if false ~= save then
    local result = owner:SaveDraft(targetProfileId)
    if nil == result or true ~= result.Accepted then
      draft.ContinuousCheckedByGm[key] = previous
      draft.ContinuousCheckedByGm[legacyKey] = previousLegacy
      owner.DraftRevision = previousRevision
      if nil ~= result then
        result.SessionApplied = false
        result.DraftRevision = previousRevision
      end
      return result
    end
    return result
  end
  return Support.Result(true, "Updated", "GM\230\140\129\231\187\173\231\138\182\230\128\129\229\183\178\230\155\180\230\150\176")
end

local function LightweightButtonList(configured)
  local projected = {}
  if type(configured) ~= "table" then
    return projected
  end
  for i = 1, 3 do
    local button = configured[i]
    if type(button) == "table" and type(button.Text) == "string" and button.Text ~= "" then
      local action = button.Action
      local actionPath = button.ActionPath or button.actionPath or button.Path or button.path or (action or "callback") .. "/" .. button.Text
      actionPath = tostring(actionPath or "")
      if "" ~= actionPath then
        local visible = button.Visible
        if nil == visible then
          visible = button.visible
        end
        projected[#projected + 1] = {
          Text = button.Text,
          Action = action or "callback",
          ActionPath = actionPath,
          Visible = type(visible) == "function" and true or visible,
          Enabled = "function" == type(button.Enabled) and true or button.Enabled,
          DeclaredSlot = button.DeclaredSlot or i
        }
      end
    end
  end
  return projected
end

function CommandState.GetCommandButtons(owner, command, options)
  if nil == command then
    return {}
  end
  local buttons = command.Buttons
  if nil == buttons then
    buttons = DEFAULT_COMMAND_BUTTONS
  end
  local profile = owner:GetActiveProfile()
  local stableKey = command.ProfileKey
  local stableCommands = type(stableKey) == "string" and owner.CommandByProfileKey and owner.CommandByProfileKey[stableKey] or nil
  local configured = profile and profile.Buttons and (profile.Buttons[command.Key] or nil ~= stableCommands and 1 == #stableCommands and profile.Buttons[stableKey]) or nil
  if nil == configured and nil ~= profile and type(profile.Commands) == "table" then
    local commandConfig = profile.Commands[command.Key] or nil ~= stableKey and profile.Commands[stableKey]
    if type(commandConfig) == "table" then
      configured = commandConfig.Buttons or commandConfig.buttons
    end
  end
  if nil == configured then
    configured = buttons
  end
  if type(options) == "table" and options.Lightweight == true then
    return LightweightButtonList(configured)
  end
  return owner:GetActionOrder({
    Key = command.Key,
    Id = command.Id,
    ProfileKey = command.ProfileKey,
    Buttons = configured
  })
end

return CommandState
