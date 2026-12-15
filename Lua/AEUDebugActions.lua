local Adapter = {Version = 2}
local Worlds = setmetatable({}, {__mode = "k"})

local function array()
  return {_aeuArray = true}
end

local function reject(code, message)
  return {
    status = "rejected",
    code = code,
    message = message
  }
end

local function logRejection(result)
  local message = "AEU: [" .. tostring(result.code) .. "] " .. tostring(result.message)
  local logger = _SP and _SP.Logger
  if logger and type(logger.LogError) == "function" then
    local ok = pcall(logger.LogError, "%s", message)
    if ok then
      return
    end
  end
  if UnLua and "function" == type(UnLua.LogError) then
    pcall(UnLua.LogError, message)
  end
end

local function objectLike(value)
  return type(value) == "table" or type(value) == "userdata"
end

local function module(name)
  return _SP and _SP.ModuleManager and _SP.ModuleManager:GetSubModule(name)
end

local function system(owner, name)
  return owner and owner:GetSubModuleSystem(name)
end

local function native(class)
  if not class then
    return nil
  end
  if _SP.GetSPGameSystem then
    return _SP.GetSPGameSystem(class)
  end
  local manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  return manager and manager:GetGameSystem(class.StaticClass())
end

local function number(value, min, max, integer)
  local n = tonumber(value)
  if not n or n ~= n or n == math.huge or n == -math.huge or min and min > n or max and max < n or integer and 0 ~= n % 1 then
    return nil
  end
  return n
end

local function needNumber(value, name, min, max, integer)
  local n = number(value, min, max, integer)
  if not n then
    return nil, reject("invalidArguments", "AEU: invalid " .. name)
  end
  return n
end

local function boolean(value)
  if true == value or "true" == value then
    return true
  end
  if false == value or "false" == value then
    return false
  end
  return nil, reject("invalidArguments", "AEU: enabled must be true or false")
end

local function list(value)
  if type(value) == "table" then
    return value
  end
  if value and value.ToTable then
    return value:ToTable()
  end
  return {}
end

local function context()
  local role, detail = module("RoleManager"), module("PlayerDetailDataModule")
  local inst = role and role:GetCurrentCharacterInstID()
  if not (inst and tonumber(inst)) or tonumber(inst) <= 0 then
    return role, detail, nil, nil
  end
  local id = detail and inst and detail:GetCharacterIDByInstID(inst)
  if not number(id, 1, 2147483647, true) then
    return role, detail, nil, nil
  end
  return role, detail, inst, id
end

local function state(world)
  local value = Worlds[world]
  if not value then
    value = {
      world = world,
      enabled = true,
      value = 0.2,
      active = false,
      pressed = false
    }
    Worlds[world] = value
  end
  return value
end

local function validObject(world)
  return nil ~= world and UE.UKismetSystemLibrary and UE.UKismetSystemLibrary.IsValid and UE.UKismetSystemLibrary.IsValid(world) == true
end

local function currentWorld(world)
  return validObject(world) and _SP and _SP.GetWorld and _SP.GetWorld() == world
end

local function setTime(lease, value)
  if not validObject(lease.world) then
    return nil, reject("worldUnavailable", "Slomo World is no longer valid")
  end
  if not UE.UGameplayStatics or not UE.UGameplayStatics.SetGlobalTimeDilation then
    return nil, reject("dependencyUnavailable", "Global time dilation is unavailable")
  end
  local ok, err = pcall(UE.UGameplayStatics.SetGlobalTimeDilation, lease.world, value)
  if not ok then
    return nil, reject("luaError", tostring(err))
  end
  return true
end

local function release(lease, restoreTime)
  local input, press, released, pressed = lease.input, lease.pressHandle, lease.releaseHandle, lease.pressed
  lease.input, lease.pressHandle, lease.releaseHandle = nil, nil, nil
  lease.pressed, lease.active = false, false
  local failure
  for _, handle in ipairs({
    press or 0,
    released or 0
  }) do
    if 0 ~= handle then
      if input and input.UnBindLogicKeyEvent then
        local ok, err = pcall(input.UnBindLogicKeyEvent, input, handle)
        if not ok and not failure then
          failure = reject("luaError", tostring(err))
        end
      else
        failure = failure or reject("dependencyUnavailable", "Original InputSystem is unavailable during cleanup")
      end
    end
  end
  if false ~= restoreTime and pressed and validObject(lease.world) then
    local restored, err = setTime(lease, 1)
    if true ~= restored then
      lease.pressed = true
      failure = failure or err
    end
  end
  return nil == failure, failure
end

local function setView(world, active)
  local lease = state(world)
  if not active then
    local _, err = release(lease)
    return err or {active = false}
  end
  if not _SP.IsEditor then
    return reject("editorOnly", "Slomo input requires Editor")
  end
  if lease.active then
    return {active = true}
  end
  local input = module("InputSystem")
  if not (input and input.BindLogicKeyClickEvent) or not input.UnBindLogicKeyEvent then
    return reject("dependencyUnavailable", "InputSystem is unavailable")
  end
  local enums = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  if not (enums and enums.InputState and enums.InputLogicKey) or not UE.ESPInputTriggerType then
    return reject("dependencyUnavailable", "Slomo input enums are unavailable")
  end
  
  function lease:OnPressed()
    if not currentWorld(self.world) then
      release(self, false)
      return
    end
    if self.active and self.enabled then
      local applied, err = setTime(self, self.value)
      if applied then
        self.pressed = true
      else
        pcall(logRejection, err)
      end
    end
  end
  
  function lease:OnReleased()
    if not currentWorld(self.world) then
      release(self, false)
      return
    end
    if self.pressed then
      local restored, err = setTime(self, 1)
      if restored then
        self.pressed = false
      else
        pcall(logRejection, err)
      end
    end
  end
  
  lease.input = input
  local ok, handle = pcall(input.BindLogicKeyClickEvent, input, enums.InputState.Fighting, enums.InputLogicKey.LK_Key_CapsLK, UE.ESPInputTriggerType.Pressed, lease, lease.OnPressed)
  if not ok or not number(handle, 1, nil, true) then
    release(lease)
    return reject("dependencyUnavailable", "Slomo press binding failed")
  end
  lease.pressHandle = handle
  ok, handle = pcall(input.BindLogicKeyClickEvent, input, enums.InputState.Fighting, enums.InputLogicKey.LK_Key_CapsLK, UE.ESPInputTriggerType.Released, lease, lease.OnReleased)
  if not ok or not number(handle, 1, nil, true) then
    release(lease)
    return reject("dependencyUnavailable", "Slomo release binding failed")
  end
  lease.releaseHandle = handle
  lease.active = true
  return {active = true}
end

local function requireConfig(path)
  local ok, cfg = pcall(require, path)
  if not ok or type(cfg) ~= "table" then
    return nil, reject("dependencyUnavailable", "Configuration is unavailable: " .. path)
  end
  return cfg
end

local function trainingConfig()
  local training = module("AITrainingSubModule")
  if training and type(training.SubModuleConfig) == "table" then
    return training.SubModuleConfig
  end
  return requireConfig("Module/MainModule_MonsterTraining/SM_MT_AITraining/SMC_MT_AITraining")
end

local function config(cfg, err)
  if not cfg and not err then
    cfg, err = trainingConfig()
  end
  if not cfg then
    return nil, err
  end
  local path = cfg.NPCDebugSystemConfigPath
  if type(path) ~= "string" or "" == path or not UE.LoadObject then
    return nil, reject("dependencyUnavailable", "NPC debug binding configuration path is unavailable")
  end
  local ok, asset = pcall(UE.LoadObject, path)
  if not (ok and objectLike(asset)) or not validObject(asset) then
    return nil, reject("dependencyUnavailable", "NPC debug binding configuration could not be loaded")
  end
  return asset
end

local function playerAttributeConfig(pgm)
  local attributes = pgm and pgm.GetGMEditableAttributeConfig and pgm:GetGMEditableAttributeConfig()
  if type(attributes) == "table" then
    return attributes
  end
  local cfg, err = requireConfig("Module/CommonSubModule/SubModule_PlayerGM/SMC_Common_PlayerGM")
  if not cfg then
    return nil, err
  end
  if "table" ~= type(cfg.GMEditableAttributeConfig) then
    return nil, reject("dependencyUnavailable", "Player attribute configuration is unavailable")
  end
  return cfg.GMEditableAttributeConfig
end

local function playerSkills()
  local result, seen = array(), {}
  if not UE.USPSkillManageSystem or not UE.USPSkillManageSystem.GetCurrentCharacterSkillIDList then
    return result, false, seen
  end
  local ids = list(UE.USPSkillManageSystem.GetCurrentCharacterSkillIDList(_SP.GetWorld()))
  local total = 0
  for _, key in ipairs(ids) do
    local id = number(key, 0, 2147483647, true)
    if id and not seen[id] then
      seen[id] = true
      total = total + 1
      if #result < 512 then
        local label = UE.USPSkillManageSystem.GetSkillDescription(_SP.GetWorld(), id) or ""
        result[#result + 1] = {
          id = id,
          label = string.sub(tostring(label), 1, 200) .. " | " .. id
        }
      end
    end
  end
  table.sort(result, function(a, b)
    return a.id < b.id
  end)
  result._aeuTotal = total
  return result, total > 0, seen
end

local function refreshPlayerBindings(world, inst, id, cfg)
  local lease = state(world)
  local bindings = cfg and cfg.DebugKeyBindings
  if not objectLike(bindings) then
    return nil
  end
  if not (bindings and inst) or not id then
    return bindings
  end
  if lease.bindingInstance == inst and lease.bindingCharacter == id and lease.bindingConfig == cfg then
    return bindings
  end
  local _, valid, allowed = playerSkills()
  if not valid then
    return bindings
  end
  local changed = false
  for _, field in ipairs({
    "JSkillID",
    "KSkillID",
    "LSkillID"
  }) do
    local skill = tonumber(bindings[field]) or -1
    if skill >= 0 and not allowed[skill] then
      bindings[field] = -1
      changed = true
    end
  end
  if changed then
    cfg.DebugKeyBindings = bindings
  end
  lease.bindingInstance, lease.bindingCharacter, lease.bindingConfig = inst, id, cfg
  return bindings
end

local Scopes = {
  ["npc.spawnArchetype"] = {"global"},
  ["npc.spawnInstance"] = {"global"},
  ["npc.spawnTeam"] = {"global"},
  ["npc.setAttackCharacter"] = {"global"},
  ["npc.openAITree"] = {"selected"},
  ["npc.showDamageInfo"] = {"global"},
  ["npc.showAttributeInfo"] = {"global"},
  ["npc.lockStunValue"] = {"all"},
  ["npc.disableStun"] = {"all"},
  ["npc.invincible"] = {"all"},
  ["player.setLevel"] = {"player"},
  ["player.setConstellation"] = {"player"},
  ["player.constellationEffect"] = {"player"},
  ["player.bindSkill"] = {"player"},
  ["player.hit"] = {"player"},
  ["player.slowMotion"] = {"global"},
  ["player.attributeMax"] = {"team"},
  ["player.changeAttribute"] = {"team"},
  ["player.infiniteReactorEnergy"] = {"team"},
  ["player.infiniteStamina"] = {"team"},
  ["player.infiniteWeaponEnergy"] = {"team"},
  ["player.invincible"] = {"team"},
  ["player.superArmor"] = {"team"},
  ["player.perfectDodge"] = {"team"},
  ["player.unlimitedExecution"] = {"team"},
  ["player.unlimitedUltimate"] = {"team"},
  ["battle.flowLog"] = {"global"},
  ["battle.fieldAttackTrace"] = {"global"},
  ["battle.preSimulationTrace"] = {"global"},
  ["battle.attackEffect"] = {"global"},
  ["battle.replayOnEnd"] = {"global"}
}
for _, name in ipairs({
  "addAffix",
  "startGroupAI",
  "stopGroupAI",
  "strafeMove",
  "tpsMove",
  "stopMove",
  "resetPosition",
  "recycle",
  "destroyByBodyPart",
  "deathByElement",
  "addElement",
  "removeElement",
  "releaseSkill",
  "releaseSkillByRule",
  "stopSkill",
  "setAttribute",
  "triggerHit"
}) do
  Scopes["npc." .. name] = {"selected", "all"}
end

local function point(v, twoDimensional)
  if not v then
    return nil
  end
  if twoDimensional then
    return {
      x = v.X,
      y = v.Y
    }
  end
  return {
    x = v.X,
    y = v.Y,
    z = v.Z
  }
end

local function mapInfo()
  local npc = native(UE.USPNPCDebugSystem)
  if not npc then
    return {available = false}
  end
  local grid = npc:GetNPCDebugWorldGridInfo()
  return {
    available = nil ~= grid,
    worldOrigin = grid and point(grid.WorldOrigin),
    gridSize = grid and point(grid.GridSize, true),
    resolution = grid and point(grid.Resolution, true),
    defaultBirthPosition = point(npc:GetDefaultBirthPosition())
  }
end

local function options(source)
  local result = array()
  for _, item in ipairs(type(source) == "table" and source or {}) do
    if #result >= 256 then
      break
    end
    result[#result + 1] = {
      id = item.name,
      label = item.name,
      enumValue = item.type
    }
  end
  return result
end

local function getCatalog(world, uid)
  local _, detail, inst, id = context()
  local cfg, configError = trainingConfig()
  local bindingConfig, bindingError = config(cfg, configError)
  refreshPlayerBindings(world, inst, id, bindingConfig)
  local pgm = system(module("PlayerGM"), "PlayerGM")
  local training = system(module("AITrainingSubModule"), "AITrainingSystem")
  local nativeNpc = native(UE.USPNPCDebugSystem)
  local npcConfigAvailable = nil ~= cfg and type(cfg.GMEditableAttributeConfig) == "table" and "table" == type(cfg.GMElementStateConfig)
  local npc = {
    attributes = options(cfg and cfg.GMEditableAttributeConfig),
    elements = options(cfg and cfg.GMElementStateConfig),
    archetypes = array(),
    instances = array(),
    teams = array(),
    skillGroups = array(),
    bodyParts = array(),
    attackCharacters = array(),
    available = nil ~= nativeNpc and npcConfigAvailable,
    entityUid = uid or 0,
    totalArchetypes = 0,
    reason = configError and configError.message or not npcConfigAvailable and "NPC attribute/element configuration is unavailable" or not nativeNpc and "NPC debug system is unavailable" or nil
  }
  local selectedArchetype
  local monsters = module("BattleMonsterSubModule")
  if monsters and uid and uid > 0 then
    selectedArchetype = monsters:GetBattleMonsterArcheTypeIDByUID(uid)
  end
  for _, source in ipairs(nativeNpc and list(nativeNpc:GetAllBattleMonsterConfig()) or {}) do
    local archetype = tonumber(source.MonsterArcheTypeID)
    if archetype and (archetype < 9001 or archetype > 9005) then
      npc.totalArchetypes = npc.totalArchetypes + 1
      if #npc.archetypes < 1024 then
        local item = {
          id = archetype,
          label = tostring(archetype) .. " | " .. string.sub(tostring(source.MonsterDes or ""), 1, 200)
        }
        if archetype == selectedArchetype then
          for _, skill in ipairs(list(source.SkillGroupArr)) do
            if #npc.skillGroups >= 128 then
              npc.truncated = true
              break
            end
            npc.skillGroups[#npc.skillGroups + 1] = {
              id = skill.ID,
              label = tostring(skill.ID) .. " | " .. string.sub(tostring(skill.Des or ""), 1, 200)
            }
          end
          for _, part in ipairs(list(source.BodyPartArr)) do
            if #npc.bodyParts >= 128 then
              npc.truncated = true
              break
            end
            npc.bodyParts[#npc.bodyParts + 1] = {
              id = part.ID,
              label = tostring(part.ID) .. " | " .. string.sub(tostring(part.Des or ""), 1, 200)
            }
          end
          item.skillGroups, item.bodyParts = npc.skillGroups, npc.bodyParts
        end
        npc.archetypes[#npc.archetypes + 1] = item
      end
    end
  end
  table.sort(npc.archetypes, function(a, b)
    return a.id < b.id
  end)
  npc.truncated = npc.truncated or npc.totalArchetypes > #npc.archetypes
  local hitTypes = {
    {"\230\158\129\232\189\187", 1},
    {"\232\189\187", 2},
    {"\233\135\141", 4},
    {"\230\181\174\231\169\186", 5},
    {
      "\228\184\139\231\160\184\229\128\146\229\156\176",
      6
    },
    {"\229\135\187\233\163\158", 7},
    {
      "\228\184\139\231\160\184\229\143\141\229\188\185",
      8
    },
    {"\232\189\187\229\140\150\232\167\163", 3},
    {"\233\135\141\229\140\150\232\167\163", 9}
  }
  for _, rawID in ipairs(training and training:GetAttackInfoCharacterIDList() or {}) do
    local character = number(rawID, 1, 2147483647, true)
    if character and #npc.attackCharacters < 256 then
      local hits, mapping = array(), training:GetAttackInfoIDListByCharacter(character)
      for _, hit in ipairs(hitTypes) do
        local attack = number(mapping[hit[2]], 1, 2147483647, true)
        hits[#hits + 1] = {
          id = hit[2],
          label = hit[1],
          attackInfoId = attack,
          available = nil ~= attack
        }
      end
      npc.attackCharacters[#npc.attackCharacters + 1] = {
        id = character,
        label = tostring(character),
        hits = hits
      }
    end
  end
  local constellation = detail and detail:GetSubModuleSystem("ConstellationData")
  local skills = playerSkills()
  local attributes, attributeError = playerAttributeConfig(pgm)
  local player = {
    available = nil ~= detail and nil ~= inst and nil ~= id,
    skills = skills,
    totalSkills = skills._aeuTotal or 0,
    truncated = (skills._aeuTotal or 0) > #skills,
    attributes = options(attributes),
    attributesAvailable = nil ~= attributes,
    attributesReason = attributeError and attributeError.message,
    bindingsAvailable = nil ~= bindingConfig and objectLike(bindingConfig.DebugKeyBindings),
    bindingsReason = bindingError and bindingError.message or not (not bindingConfig or objectLike(bindingConfig.DebugKeyBindings)) and "Debug skill bindings are unavailable" or nil,
    reason = not (detail and inst and id) and "Current player context is unavailable" or nil,
    maxConstellationLevel = constellation and constellation:GetMaxConstellationLevel() or 0
  }
  local actions = array()
  for name, scopes in pairs(Scopes) do
    local allowed = array()
    for _, scope in ipairs(scopes) do
      allowed[#allowed + 1] = scope
    end
    local available = string.sub(name, 1, 4) ~= "npc." or nil ~= nativeNpc
    local reason
    if string.sub(name, 1, 4) == "npc." and not npcConfigAvailable then
      available, reason = false, npc.reason
    end
    if "player.changeAttribute" == name and not attributes then
      available, reason = false, attributeError.message
    end
    if "player.bindSkill" == name and not player.bindingsAvailable then
      available, reason = false, player.bindingsReason
    end
    if "player.attributeMax" == name or "player.constellationEffect" == name then
      available = nil ~= pgm
    end
    if "npc.openAITree" == name or "player.slowMotion" == name then
      available = available and true == _SP.IsEditor
    end
    if not available then
    end
    actions[#actions + 1] = {
      id = name,
      scopes = allowed,
      available = available,
      reason = reason or "Existing GM entrypoint is unavailable in this world/build" or nil
    }
  end
  table.sort(actions, function(a, b)
    return a.id < b.id
  end)
  return {
    schemaVersion = 2,
    version = "lua-gm-v2",
    available = true,
    npc = npc,
    player = player,
    playerContext = {
      characterInstanceId = inst and tostring(inst) or nil,
      characterId = id
    },
    map = mapInfo(),
    actions = actions
  }
end

local function replayConfigurationState()
  local ok, enabled, writeOnEnd = pcall(function()
    local library = UE.USPFunctionLibrary
    if not library or not library.GetCVar_CPP then
      return nil, nil
    end
    
    local function read(name)
      local raw = library.GetCVar_CPP(name)
      if type(raw) ~= "string" and type(raw) ~= "number" then
        return nil
      end
      local value = number(raw, -2147483648, 2147483647, true)
      if nil == value then
        return nil
      end
      return 0 ~= value
    end
    
    return read("sp.Replay.Enabled"), read("sp.Replay.WriteOnEnd")
  end)
  if not ok or nil == enabled or nil == writeOnEnd then
    return {
      available = false,
      reason = "Replay \233\133\141\231\189\174\232\175\187\229\143\150\228\184\141\229\143\175\231\148\168\239\188\140\228\184\141\232\131\189\229\136\164\230\150\173\229\188\128\229\133\179\231\138\182\230\128\129\227\128\130"
    }
  end
  local mixed = enabled ~= writeOnEnd
  local result = {
    available = true,
    mixed = mixed,
    effective = mixed and "mixed" or enabled,
    enabled = enabled,
    writeOnEnd = writeOnEnd,
    reason = "\229\183\178\232\175\187\229\143\150 Replay \233\133\141\231\189\174\239\188\155\228\184\141\228\187\163\232\161\168\229\155\158\230\148\190\230\150\135\228\187\182\229\183\178\229\134\153\229\133\165\227\128\130"
  }
  if not mixed then
    result.requested = enabled
  end
  return result
end

local function playerState(world)
  local role, detail, inst, id = context()
  local lease = state(world)
  local cfg, configError = config()
  if configError then
    return configError
  end
  local bindings = refreshPlayerBindings(world, inst, id, cfg)
  if not bindings then
    return reject("dependencyUnavailable", "Debug skill bindings are unavailable")
  end
  local j, k, l = number(bindings.JSkillID, -1, 2147483647, true), number(bindings.KSkillID, -1, 2147483647, true), number(bindings.LSkillID, -1, 2147483647, true)
  if nil == j or nil == k or nil == l then
    return reject("dependencyUnavailable", "Debug skill bindings are incomplete or invalid")
  end
  local constellation = detail and detail:GetSubModuleSystem("ConstellationData")
  local pgm = system(module("PlayerGM"), "PlayerGM")
  local collector = system(module("Affix"), "AffixCollector")
  local states = {
    replayOnEnd = replayConfigurationState()
  }
  if collector and collector.GM_CharacterAffixesMap then
    local enabled = false
    for _, affix in ipairs(collector.GM_CharacterAffixesMap[id] or {}) do
      if 99 == affix then
        enabled = true
      end
    end
    states.constellationEffect = {
      available = true,
      requested = enabled,
      effective = enabled
    }
  end
  if pgm and type(pgm._bPlayerAttributeMax) == "boolean" then
    states.attributeMax = {
      available = true,
      requested = pgm._bPlayerAttributeMax,
      effective = pgm._bPlayerAttributeMaxApplied
    }
  end
  return {
    available = nil ~= role and nil ~= detail and nil ~= inst,
    reason = not (role and detail and inst) and "Current player context is unavailable" or nil,
    context = {
      characterInstanceId = inst and tostring(inst) or nil,
      characterId = id
    },
    values = {
      level = detail and inst and detail:GetCharacterLevel(inst) or nil,
      constellation = constellation and inst and constellation:GetCharacterConstellationLevel(inst) or nil
    },
    states = states,
    map = mapInfo(),
    skillBindings = {
      J = j,
      K = k,
      L = l
    },
    slomo = {
      available = true == _SP.IsEditor,
      enabled = lease.enabled,
      value = lease.value,
      viewActive = lease.active,
      pressed = lease.pressed,
      effectiveValue = UE.UGameplayStatics.GetGlobalTimeDilation(world)
    }
  }
end

local function call(owner, method, ...)
  if not (owner and method) or type(owner[method]) ~= "function" then
    return nil, reject("dependencyUnavailable", "AEU: existing GM method unavailable: " .. tostring(method))
  end
  local result = owner[method](owner, ...)
  if type(result) == "table" and result.status == "rejected" then
    return nil, result
  end
  if false == result then
    return nil, reject("commandRejected", "AEU: GM method rejected command: " .. method)
  end
  return true
end

local function validate(action, scope, args, identity)
  if type(action) ~= "string" or not Scopes[action] then
    return nil, reject("invalidArguments", "AEU: unknown action")
  end
  local valid = false
  for _, allowed in ipairs(Scopes[action]) do
    if scope == allowed then
      valid = true
    end
  end
  if not valid then
    return nil, reject("invalidArguments", "AEU: action scope is invalid")
  end
  if type(args) ~= "table" or type(identity) ~= "table" then
    return nil, reject("invalidArguments", "AEU: arguments/context must be tables")
  end
  local count = 0
  for key, value in pairs(args) do
    count = count + 1
    if count > 32 or type(key) ~= "string" or #key > 64 or not key:match("^[%a][%w_]*$") then
      return nil, reject("invalidArguments", "AEU: invalid arguments")
    end
    local kind = type(value)
    if not (("string" ~= kind or not (#value > 512)) and ("number" ~= kind or number(value, -9007199254740991, 9007199254740991))) or "string" ~= kind and "number" ~= kind and "boolean" ~= kind then
      return nil, reject("invalidArguments", "AEU: invalid scalar argument")
    end
  end
  if "selected" == scope then
    local _, err = needNumber(identity.entityUid, "entityUid", 1, 2147483647, true)
    if err then
      return nil, err
    end
    if "string" ~= type(identity.targetId) or 0 == #identity.targetId or #identity.targetId > 256 then
      return nil, reject("invalidArguments", "AEU: selected target identity required")
    end
  elseif identity.entityUid ~= nil or identity.targetId ~= nil then
    return nil, reject("invalidArguments", "AEU: non-selected actions must omit NPC identity")
  end
  return true
end

local function executeConsole(action, scope, args, identity)
  if not (_SP and _SP.GetWorld) or not currentWorld(_SP.GetWorld()) then
    return reject("worldUnavailable", "AEU: no active Lua game world")
  end
  if nil == args then
    args = {}
  end
  if nil == identity then
    identity = {}
  end
  local _, err = validate(action, scope, args, identity)
  if err then
    return err
  end
  if action:sub(1, 4) == "npc." then
    local _, failure = call(_SP.GMSystem, "AEU_NPCCommand", {
      action:sub(5)
    }, {
      scope = scope,
      arguments = args,
      entityUid = identity.entityUid
    })
    return failure or true
  end
  local world = _SP.GetWorld()
  if "player.slowMotion" == action then
    if not _SP.IsEditor then
      return reject("editorOnly", "AEU: Slomo input requires Editor")
    end
    local enabled, failure = boolean(args.enabled)
    if failure then
      return failure
    end
    local lease, value = state(world)
    if nil ~= args.value then
      value, failure = needNumber(args.value, "Slomo", 0.01, 1)
      if failure then
        return failure
      end
    end
    if not enabled then
      local _, timeError = setTime(lease, 1)
      if timeError then
        return timeError
      end
      lease.pressed = false
    end
    if nil ~= value then
      lease.value = value
    end
    lease.enabled = enabled
    return true
  end
  if action:sub(1, 7) == "battle." then
    local enabled, failure = boolean(args.enabled)
    if failure then
      return failure
    end
    if "battle.replayOnEnd" == action then
      if not UE.UKismetSystemLibrary or not UE.UKismetSystemLibrary.ExecuteConsoleCommand then
        return reject("dependencyUnavailable", "AEU: Console command library is unavailable")
      end
      for _, entry in ipairs({
        {
          "sp.Replay.Enabled",
          enabled and 1 or 0
        },
        {
          "sp.Replay.WriteOnEnd",
          enabled and 1 or 0
        },
        {
          "sp.Replay.FlushInterval",
          enabled and 15 or 0
        }
      }) do
        UE.UKismetSystemLibrary.ExecuteConsoleCommand(world, entry[1] .. " " .. entry[2])
      end
    else
      local methods = {
        ["battle.flowLog"] = "SetDebugEnable",
        ["battle.fieldAttackTrace"] = "SetDrawDebugEnable",
        ["battle.preSimulationTrace"] = "SetDrawDebugEnable_PreSimulation",
        ["battle.attackEffect"] = "SetDrawDebugEnable_AttackEffect"
      }
      local _, callError = call(native(UE.USPAttackSystem), methods[action], enabled)
      if callError then
        return callError
      end
    end
    return true
  end
  local role, detail, inst, id = context()
  if not (role and detail and inst) or not id then
    return reject("dependencyUnavailable", "AEU: current player context is unavailable")
  end
  if nil ~= identity.characterInstanceId and tostring(identity.characterInstanceId) ~= tostring(inst) or nil ~= identity.characterId and tostring(identity.characterId) ~= tostring(id) then
    return reject("staleContext", "AEU: current player identity changed")
  end
  if "player.setLevel" == action or "player.setConstellation" == action then
    if not _SP.NetWork or not _SP.NetWork.IsNetMode then
      return reject("dependencyUnavailable", "AEU: network mode is unavailable")
    end
    if _SP.NetWork:IsNetMode() then
      return reject("offlineOnly", "AEU: local character editing requires offline mode")
    end
    local constellation = detail:GetSubModuleSystem("ConstellationData")
    local max = "player.setLevel" == action and detail:GetCharacterMaxLevel(inst) or constellation and constellation:GetMaxConstellationLevel()
    if not max then
      return reject("dependencyUnavailable", "AEU: character catalog unavailable")
    end
    local value, failure = needNumber(args.level, "level", "player.setLevel" == action and 1 or 0, max, true)
    if failure then
      return failure
    end
    local operator = role:GetSubModuleSystem("CharacterOperatorSystem")
    if "player.setLevel" == action then
      _, failure = call(operator, "GM_LocalSetCharacterLevel", id, value)
    else
      _, failure = call(operator, "GM_LocalSetCharacterConstellation", inst, value)
    end
    if failure then
      return failure
    end
  elseif "player.bindSkill" == action then
    if args.key ~= "J" and args.key ~= "K" and args.key ~= "L" then
      return reject("invalidArguments", "AEU: invalid skill key")
    end
    local skill, failure = needNumber(args.skillId, "skillId", -1, 2147483647, true)
    if failure then
      return failure
    end
    local _, _, allowed = playerSkills()
    if -1 ~= skill and not allowed[skill] then
      return reject("invalidArguments", "AEU: skill unavailable for current character")
    end
    local cfg, configError = config()
    if configError then
      return configError
    end
    if not objectLike(cfg.DebugKeyBindings) then
      return reject("dependencyUnavailable", "AEU: debug skill binding config unavailable")
    end
    local bindings = cfg.DebugKeyBindings
    bindings[args.key .. "SkillID"] = skill
    cfg.DebugKeyBindings = bindings
  elseif "player.changeAttribute" == action then
    local attributes, failure = playerAttributeConfig()
    if failure then
      return failure
    end
    local attribute
    for _, item in ipairs(attributes) do
      if item.name == args.attribute then
        attribute = item.type
        break
      end
    end
    if nil == attribute then
      return reject("invalidArguments", "AEU: unknown player attribute")
    end
    local value
    value, failure = needNumber(args.value, "attribute value", -9.0E8, 9.0E8)
    if failure then
      return failure
    end
    _, failure = call(native(UE.USPNPCDebugSystem), "ExecuteChangePlayerAttribute", attribute, value)
    if failure then
      return failure
    end
  elseif "player.hit" == action then
    local attack, failure = needNumber(args.attackInfoId, "AttackInfo", 1, 2147483647, true)
    if failure then
      return failure
    end
    local monster
    monster, failure = needNumber(args.monsterInstanceId, "monster instance", 1, 2147483647, true)
    if failure then
      return failure
    end
    _, failure = call(native(UE.USPNPCDebugSystem), "ExecutePlayerHit", attack, monster)
    if failure then
      return failure
    end
  elseif "player.attributeMax" == action or "player.constellationEffect" == action then
    local enabled, failure = boolean(args.enabled)
    if failure then
      return failure
    end
    _, failure = call(system(module("PlayerGM"), "PlayerGM"), "player.attributeMax" == action and "SetPlayerAttributeMax" or "ToggleConstellationEffectAffix", enabled)
    if failure then
      return failure
    end
  else
    local npcMethods = {
      ["player.invincible"] = "ExecuteSetPlayerInvincible",
      ["player.superArmor"] = "ExecuteSetPlayerSuperArmor",
      ["player.infiniteStamina"] = "ExecuteSetPlayerInfiniteStamina",
      ["player.infiniteReactorEnergy"] = "ExecuteSetPlayerInfiniteReactorEnergy",
      ["player.unlimitedExecution"] = "ExecuteToggleExecutionSkillUnlimited"
    }
    local roleMethods = {
      ["player.infiniteWeaponEnergy"] = "K2_Debug_SetWeaponDepotEnergyUnlimited",
      ["player.perfectDodge"] = "K2_Debug_ToggleForcePerfectDodge",
      ["player.unlimitedUltimate"] = "K2_Debug_UnlimitedUltimate"
    }
    local enabled, failure = boolean(args.enabled)
    if failure then
      return failure
    end
    if npcMethods[action] then
      _, failure = call(native(UE.USPNPCDebugSystem), npcMethods[action], enabled)
    elseif roleMethods[action] then
      _, failure = call(native(UE.USPRoleManagerSystem), roleMethods[action], enabled)
    else
      return reject("invalidArguments", "AEU: unsupported player command")
    end
    if failure then
      return failure
    end
  end
  return true
end

function Adapter.ExecuteConsole(action, scope, args, identity)
  local ok, result = pcall(executeConsole, action, scope, args, identity)
  if not ok then
    result = reject("luaError", tostring(result))
  end
  if type(result) == "table" and result.status == "rejected" then
    pcall(logRejection, result)
  end
  return result
end

function Adapter.Dispatch(method, request, world)
  if "reset" == method then
    local lease = world and Worlds[world]
    if lease then
      local _, err = release(lease)
      if not lease.pressed then
        Worlds[world] = nil
      end
      if err then
        return err
      end
    end
    return {}
  end
  if not currentWorld(world) then
    return reject("worldMismatch", "Lua environment does not own the requested World")
  end
  request = request or {}
  if "catalog" == method then
    return getCatalog(world, number(request.entityUid, 0, 2147483647, true) or 0)
  end
  if "playerState" == method then
    return playerState(world)
  end
  if "view" == method then
    return setView(world, request.active == true)
  end
  return reject("unknownMethod", "unknown read-only adapter method")
end

return Adapter
