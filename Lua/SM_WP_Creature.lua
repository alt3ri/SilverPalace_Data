local SM_WP_Creature = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_Creature.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Creature/SMC_WP_Creature"):New()
SM_WP_Creature.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Creature/SL_WP_Creature"):New()

function SM_WP_Creature:OnConstruct()
end

function SM_WP_Creature:OnInitialize()
end

function SM_WP_Creature:OnUnInitialize()
end

function SM_WP_Creature:DispatchWPCreatureSelection(CreatureInfo)
  return self:GetCreatureSystem():DispatchWPCreatureSelection(CreatureInfo)
end

function SM_WP_Creature:DispatchWPCreatureObtainUI(CreatureInfo)
  return self:GetCreatureSystem():DispatchWPCreatureObtainUI(CreatureInfo)
end

function SM_WP_Creature:CloseWPCreatureObtainUI(CloseReason)
  return self:GetCreatureSystem():CloseWPCreatureObtainUI(CloseReason)
end

function SM_WP_Creature:ChooseCreature(StepAwardID, CreatureID, ReplacedCreatureUniqID)
  return self:GetCreatureSystem():ChooseCreature(StepAwardID, CreatureID, ReplacedCreatureUniqID)
end

function SM_WP_Creature:DropCreature(DropCreatureUniqID)
  return self:GetCreatureSystem():DropCreature(DropCreatureUniqID)
end

function SM_WP_Creature:GetCreatureMaxNum()
  return self:GetCreatureSystem().CreatureMaxCount
end

function SM_WP_Creature:GetCreatureMap()
  return self:GetCreatureSystem().CreatureList
end

function SM_WP_Creature:GetCreatureList()
  local list = {}
  for _, creature_data in pairs(self:GetCreatureSystem().CreatureList) do
    list[#list + 1] = creature_data
  end
  table.sort(list, function(left, right)
    return left.CreatureID < right.CreatureID
  end)
  return list
end

function SM_WP_Creature:GetCreature(CreatureUniqID)
  return self:GetCreatureSystem().CreatureList[CreatureUniqID]
end

function SM_WP_Creature:GetSilverCreatureID(CreatureUniqID)
  local creature_data = self:GetCreature(CreatureUniqID)
  if nil == creature_data then
    return 0
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterCreatureTable, creature_data.CreatureID)
  if nil == row then
    return 0
  end
  return row.SilverCreatureID or 0
end

function SM_WP_Creature:GetQuality(CreatureUniqID)
  local creature_data = self:GetCreature(CreatureUniqID)
  if nil == creature_data then
    return _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.White
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterCreatureTable, creature_data.CreatureID)
  if nil == row then
    return 0
  end
  return row.Quality
end

function SM_WP_Creature:GetLevel(CreatureUniqID)
  local GamePlayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if nil == GamePlayModule then
    return 1
  end
  local entry_id = GamePlayModule:GetWantedPosterID()
  local silver_creature_id = self:GetSilverCreatureID(CreatureUniqID)
  if 0 == silver_creature_id then
    return 1
  end
  local P_WPCreatureLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPCreatureLevelTable)
  if P_WPCreatureLevelTable then
    for _, row in pairs(P_WPCreatureLevelTable) do
      if row.WantedPosterEntryID == entry_id and row.SilverCreatureID == silver_creature_id then
        return row.Level
      end
    end
    _SP.Logger.LogWarn("SM_WP_Creature:GetLevel: P_WPCreatureLevelTable row not found by SilverCreatureID = %q and WantedPosterEntryID = %q", silver_creature_id, entry_id)
  else
    _SP.Logger.LogWarn("SM_WP_Creature:GetLevel: P_WPCreatureLevelTable not found")
  end
  return 1
end

function SM_WP_Creature:GetWPCreatureAffix(CreatureUniqID)
  return self:GetCreatureSystem():GetWPCreatureAffix(CreatureUniqID)
end

function SM_WP_Creature:RegisterWPCreatureListUpdate(LuaObject, Callback, ...)
  return self:GetCreatureSystem().OnCreatureListUpdateDelegate:Register(LuaObject, Callback)
end

function SM_WP_Creature:UnregisterWPCreatureListUpdate(BindID)
  return self:GetCreatureSystem().OnCreatureListUpdateDelegate:UnRegister(BindID)
end

function SM_WP_Creature:GetCreatureSystem()
  return self:GetSubModuleSystem("Creature")
end

return SM_WP_Creature
