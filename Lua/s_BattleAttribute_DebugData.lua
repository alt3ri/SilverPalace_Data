local s_BattleAttribute_DebugData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BattleAttribute_DebugData:OnConstruct()
  _SP.Logger.Log("============>s_BattleAttribute_DebugData:OnConstruct")
end

function s_BattleAttribute_DebugData:OnUnInitialize()
end

function s_BattleAttribute_DebugData:Debug_ChangeCharacterBattleAttribute(InCharacterAttributeInfo)
end

function s_BattleAttribute_DebugData:Debug_ChangeCharacterHPPercentTo(character_id, HPPercent)
end

function s_BattleAttribute_DebugData:Attribute_Debug_ChangeCharacterAttackToMAX()
end

function s_BattleAttribute_DebugData:Attribute_Debug_RaiseCharacterAttack(character_id, value)
end

function s_BattleAttribute_DebugData:Attribute_Debug_ReduceCharacterAttack(character_id, value)
end

function s_BattleAttribute_DebugData:Attribute_Debug_RaiseCharacterHP(character_id, value)
end

function s_BattleAttribute_DebugData:Attribute_Debug_RaiseCharacterMAXHP(character_id, value)
end

function s_BattleAttribute_DebugData:Attribute_Debug_RevertCharacterAttackToMAX()
end

function s_BattleAttribute_DebugData:Attribute_Debug_ChangeCharacterDEFToMAX()
end

function s_BattleAttribute_DebugData:Attribute_Debug_RaiseCharacterStunAdd(character_id, value)
end

function s_BattleAttribute_DebugData:Attribute_Debug_ReduceCharacterStunAdd(character_id, value)
end

function s_BattleAttribute_DebugData:ChangeTeam(InCharacterID, Index)
  local CharacterInfo = {}
  local CharacterTeamDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTeamDebugTable)
  local TeamCount = 1
  local TeamCharacterList = {}
  for teamIdx, debug_characterinfo in pairs(CharacterTeamDebugTable) do
    if debug_characterinfo.character_id == InCharacterID then
      CharacterInfo.character_id = debug_characterinfo.character_id
      CharacterInfo.level = debug_characterinfo.level
      CharacterInfo.exp = debug_characterinfo.exp
      CharacterInfo.star = debug_characterinfo.star
      CharacterInfo.current_hp = debug_characterinfo.current_hp
      CharacterInfo.permanent_liquid = debug_characterinfo.permanent_liquid
      break
    end
  end
  self.ParentSubModule.MainModule.SubModules.BattleAttribute.SubSystems.MainData:OnTeamChanged()
end

return s_BattleAttribute_DebugData
