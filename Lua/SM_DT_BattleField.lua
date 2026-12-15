local SM_DT_BattleField = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_DT_BattleField.SubModuleConfig = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_BattleField/SMC_DT_BattleField"):New()
SM_DT_BattleField.SystemListConfig = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_BattleField/SL_DT_BattleField"):New()

function SM_DT_BattleField:OnConstruct(MainModuleConfig)
end

function SM_DT_BattleField:OnInitialize(MainModuleConfig)
end

function SM_DT_BattleField:GetBattleAreaID()
  local System = self:GetSubModuleSystem("BattleFieldSystem")
  if nil ~= System then
    return System.BattleAreaID
  end
  return nil
end

function SM_DT_BattleField:OnUnInitialize()
end

return SM_DT_BattleField
