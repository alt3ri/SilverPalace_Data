local SM_DT_DungeonTestGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_DT_DungeonTestGameplay.SubModuleConfig = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_DungeonTestGameplay/SMC_DT_DungeonTestGameplay"):New()
SM_DT_DungeonTestGameplay.SystemListConfig = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_DungeonTestGameplay/SL_DT_DungeonTestGameplay"):New()

function SM_DT_DungeonTestGameplay:OnConstruct(MainModuleConfig)
end

function SM_DT_DungeonTestGameplay:OnInitialize(MainModuleConfig)
end

function SM_DT_DungeonTestGameplay:OnUnInitialize()
end

function SM_DT_DungeonTestGameplay:GetGameplaySystem()
  return self:GetSubModuleSystem("DungeonTestGameplaySystem")
end

function SM_DT_DungeonTestGameplay:StartBattle()
  local System = self:GetGameplaySystem()
  if nil ~= System then
    System:StartBattle()
  end
end

function SM_DT_DungeonTestGameplay:StartDungeon(ID)
  local System = self:GetGameplaySystem()
  if nil ~= System then
    System:StartDungeon(ID)
  end
end

function SM_DT_DungeonTestGameplay:IsDungeonReady(ID)
  local System = self:GetGameplaySystem()
  if nil ~= System then
    local bReady = System:IsDungeonReady(ID)
    _SP.Logger.Log(string.format("[DungeonTest]:dungeon:[%d] is ready?[%s]", ID, tostring(bReady)))
    return bReady
  end
  return false
end

function SM_DT_DungeonTestGameplay:RegisterDungeonStateChange(luaobject, callback, ...)
  local System = self:GetGameplaySystem()
  if nil ~= System then
    return System:RegisterDungeonStateChange(luaobject, callback, ...)
  end
  return -1
end

function SM_DT_DungeonTestGameplay:UnRegisterDungeonStateChange(BindID)
  local System = self:GetGameplaySystem()
  if nil ~= System then
    return System:UnRegisterDungeonStateChange(BindID)
  end
end

function SM_DT_DungeonTestGameplay:RegisterDungeonResult(luaobject, callback, ...)
  local System = self:GetGameplaySystem()
  if nil ~= System then
    return System:RegisterDungeonResult(luaobject, callback, ...)
  end
  return -1
end

function SM_DT_DungeonTestGameplay:UnRegisterDungeonResult(BindID)
  local System = self:GetGameplaySystem()
  if nil ~= System then
    System:UnRegisterDungeonResult(BindID)
  end
end

function SM_DT_DungeonTestGameplay:RegisterMonsterCountChange(luaobject, callback, ...)
  local System = self:GetGameplaySystem()
  if nil ~= System then
    return System:RegisterMonsterCountChange(luaobject, callback, ...)
  end
  return -1
end

function SM_DT_DungeonTestGameplay:UnRegisterMonsterCountChange(BindID)
  local System = self:GetGameplaySystem()
  if nil ~= System then
    System:UnRegisterMonsterCountChange(BindID)
  end
end

return SM_DT_DungeonTestGameplay
