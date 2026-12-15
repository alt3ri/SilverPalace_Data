local Util = {}
Util.PREPARE_STATE_IDLE = "Idle"
Util.PREPARE_STATE_PREPARING = "Preparing"
Util.PREPARE_STATE_READY = "Ready"
Util.WORLD_MAPS = {
  [100] = true,
  [211] = true,
  [213] = true,
  [217] = true,
  [900] = true
}

function Util.HasValidPos(X, Y, Z)
  if nil == X or nil == Y or nil == Z then
    return false
  end
  X, Y, Z = tonumber(X), tonumber(Y), tonumber(Z)
  if nil == X or nil == Y or nil == Z then
    return false
  end
  return 0 ~= X or 0 ~= Y or 0 ~= Z
end

function Util.ToWorldId(MapValue)
  local Id = tonumber(MapValue)
  if nil == Id or Id <= 0 then
    return nil
  end
  if Id >= 1000000 then
    return math.floor(Id / 1.0E9)
  end
  return Id
end

function Util.IsWorldMap(MapValue)
  local WorldId = Util.ToWorldId(MapValue)
  return nil ~= WorldId and Util.WORLD_MAPS[WorldId] == true
end

function Util.ToJumpMap(WorldId)
  local Id = Util.ToWorldId(WorldId)
  if nil == Id then
    return nil
  end
  return string.format("%03d001001001", Id)
end

function Util.GetFallbackParentWorld(_DungeonWorldId)
  return 100
end

function Util.IsDungeonWorld(MapValue)
  local WorldId = Util.ToWorldId(MapValue)
  return nil ~= WorldId and not Util.IsWorldMap(WorldId)
end

function Util.GetEntryKey(Entry)
  if nil == Entry then
    return nil
  end
  return Entry.Index
end

function Util.FormatEntryLog(Entry)
  if nil == Entry then
    return "\230\151\160"
  end
  return string.format("[%s] %s %s", tostring(Entry.PlayType or "?"), tostring(Entry.Id or "?"), tostring(Entry.Name or ""))
end

function Util.GetScenarioModuleFrom(Owner)
  if nil == Owner then
    return nil
  end
  if Owner.GetSubModule then
    local Module = Owner:GetSubModule("ScenarioModule")
    if nil ~= Module then
      return Module
    end
  end
  if Owner.GetOtherSubModule then
    local Module = Owner:GetOtherSubModule("ScenarioModule")
    if nil ~= Module then
      return Module
    end
  end
  return Owner.SubModules and Owner.SubModules.ScenarioModule
end

function Util.GetScenarioSys(DebugPanel)
  local ScenarioModule = Util.GetScenarioModuleFrom(DebugPanel)
  if nil == ScenarioModule then
    ScenarioModule = Util.GetScenarioModuleFrom(_SP.ModuleManager and _SP.ModuleManager.CurrentModule)
  end
  if nil == ScenarioModule and _SP.ModuleManager and _SP.ModuleManager.GetSubModule then
    ScenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  end
  if nil == ScenarioModule then
    return nil
  end
  if ScenarioModule.GetSubModuleSystem then
    return ScenarioModule:GetSubModuleSystem("ScenarioSys")
  end
  return ScenarioModule.SubSystems and ScenarioModule.SubSystems.ScenarioSys
end

return Util
