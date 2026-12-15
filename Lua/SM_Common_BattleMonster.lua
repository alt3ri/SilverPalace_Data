local SM_Common_BattleMonster = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BattleMonster.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleMonster/SMC_Common_BattleMonster"):New()
SM_Common_BattleMonster.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleMonster/SL_Common_BattleMonster"):New()

function SM_Common_BattleMonster:OnInitialize(MainModuleConfig)
  _SP.Logger.Log(string.format("SM_Common_BattleMonster:OnInitialize"))
  self:InitMonsterTypeName()
end

function SM_Common_BattleMonster:InitMonsterTypeName()
  self.MonsterType_ValToName = {}
  self.MonsterType_NameToVal = {}
  local maxVal = UE.ESP_MonsterType.GetMaxValue()
  for i = 0, maxVal - 1 do
    local name = UE.ESP_MonsterType.GetNameByValue(i)
    if name and "" ~= name then
      self.MonsterType_NameToVal[name] = i
      self.MonsterType_ValToName[i] = name
    end
  end
end

function SM_Common_BattleMonster:OnUnInitialize(MainModuleConfig)
  _SP.Logger.Log(string.format("SM_Common_BattleMonster:OnUnInitialize"))
end

function SM_Common_BattleMonster:GetBattleMonsterArcheTypeIDByInstanceID(InstanceID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetBattleMonsterArcheTypeIDByInstanceID(InstanceID)
  end
  return 0
end

function SM_Common_BattleMonster:GetDistrictLevelCorrectionID()
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetDistrictLevelCorrectionID()
  end
  return 0
end

function SM_Common_BattleMonster:GetBattleMonsterFinalLevel(MonsterInstanceID, DistrictLevelCorrectionID, MonsterLevelIDByGameplay, BattleFieldID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetBattleMonsterFinalLevel(MonsterInstanceID, DistrictLevelCorrectionID, MonsterLevelIDByGameplay, BattleFieldID)
  end
  return 0
end

function SM_Common_BattleMonster:GetBattleMonsterArcheTypeIDByUID(UID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetBattleMonsterArcheTypeIDByUID(UID)
  end
  return 0
end

function SM_Common_BattleMonster:RegisterOnBattleMonsterSpawn(luaobj, callback)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:RegisterOnBattleMonsterSpawn(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleMonster:UnregisterOnBattleMonsterSpawn(InEventID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    battlemonster_sys:UnregisterOnBattleMonsterSpawn(InEventID)
  end
end

function SM_Common_BattleMonster:RegisterOnBattleMonsterDied(luaobj, callback)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:RegisterOnBattleMonsterDied(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleMonster:UnregisterOnBattleMonsterDied(InEventID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    battlemonster_sys:UnregisterOnBattleMonsterDied(InEventID)
  end
end

function SM_Common_BattleMonster:RegisterOnBattleMonsterDieEnd(luaobj, callback)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:RegisterOnBattleMonsterDieEnd(luaobj, callback)
  end
  return nil
end

function SM_Common_BattleMonster:UnregisterOnBattleMonsterDieEnd(InEventID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    battlemonster_sys:UnregisterOnBattleMonsterDieEnd(InEventID)
  end
end

function SM_Common_BattleMonster:GetMonsterInfoIDByInstanceID(MonsterInsID)
  local INVALID_MONSTER_INFO_ID = -1
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetMonsterInfoIDByInstanceID(MonsterInsID)
  end
  return INVALID_MONSTER_INFO_ID
end

function SM_Common_BattleMonster:GetHealthBarStyleIDByInstanceID(MonsterInsID)
  local INVALID_HealthBar_StyleID = -1
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetHealthBarStyleIDByInstanceID(MonsterInsID)
  end
  return INVALID_HealthBar_StyleID
end

function SM_Common_BattleMonster:GetAllBattleMonsterInstanceIDs()
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetAllBattleMonsterInstanceIDs()
  end
  return nil
end

function SM_Common_BattleMonster:GetIsWarningRed(TutorialType)
  local tutorial_sys = self.SubSystems.TutorialSystem
  if nil ~= tutorial_sys then
    return tutorial_sys:GetIsWarningRed(TutorialType)
  end
  return false
end

function SM_Common_BattleMonster:GetIsWarningYellow(TutorialType)
  local tutorial_sys = self.SubSystems.TutorialSystem
  if nil ~= tutorial_sys then
    return tutorial_sys:GetIsWarningYellow(TutorialType)
  end
  return false
end

function SM_Common_BattleMonster:GetIsWarningBlue(TutorialType)
  local tutorial_sys = self.SubSystems.TutorialSystem
  if nil ~= tutorial_sys then
    return tutorial_sys:GetIsWarningBlue(TutorialType)
  end
  return false
end

function SM_Common_BattleMonster:SetIsNewTutorial(NewTutorial, TutorialType, bForce)
  local tutorial_sys = self.SubSystems.TutorialSystem
  if nil ~= tutorial_sys then
    tutorial_sys:SetIsNewTutorial(NewTutorial, TutorialType, bForce)
  end
end

function SM_Common_BattleMonster:GetMonsterArcheTypeIDByActor(MonsterActor)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetBattleMonsterArcheTypeIDByActor(MonsterActor)
  end
end

function SM_Common_BattleMonster:GetMonsterInfoByInstanceID(InstanceID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetMonsterInfoByInstanceID(InstanceID)
  end
end

function SM_Common_BattleMonster:GetMonsterTypeIDByMonsterTypeName(MonsterTypeName)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    return battlemonster_sys:GetMonsterTypeIDByMonsterTypeName(MonsterTypeName)
  end
end

function SM_Common_BattleMonster:GetMonsterTypeIDByUEMonsterType(MonsterType)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    local MonsterTypeName = self.MonsterType_ValToName[MonsterType]
    return battlemonster_sys:GetMonsterTypeIDByMonsterTypeName(MonsterTypeName)
  end
end

function SM_Common_BattleMonster:GetMonsterTypeByInstanceID(MonsterInsID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    local UEMonsterType = battlemonster_sys:GetMonsterTypeByInstanceID(MonsterInsID)
    local MonsterType = self:GetMonsterTypeIDByUEMonsterType(UEMonsterType)
    if not MonsterType then
      _SP.Logger.LogWarn("SM_Common_BattleMonster:GetMonsterTypeByInstanceID can not find MonsterTier  ! MonsterInsID is %q. UEMonsterType is %q", MonsterInsID, UEMonsterType)
      return _SP.DataManager.DataEnumTypeConfig.MonsterTier.Boss
    end
    return MonsterType
  end
  _SP.Logger.LogWarn("SM_Common_BattleMonster:GetMonsterTypeByInstanceID battlemonster_sys is nil ! MonsterInsID is %q.", MonsterInsID)
  return _SP.DataManager.DataEnumTypeConfig.MonsterTier.Boss
end

function SM_Common_BattleMonster:GetMonsterTypeByArcheTypeID(MonsterArcheTypeID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if nil ~= battlemonster_sys then
    local UEMonsterType = battlemonster_sys:GetMonsterTypeByArcheTypeID(MonsterArcheTypeID)
    local MonsterType = self:GetMonsterTypeIDByUEMonsterType(UEMonsterType)
    if not MonsterType then
      _SP.Logger.LogWarn("SM_Common_BattleMonster:GetMonsterTypeByArcheTypeID can not find MonsterTier  ! MonsterArcheTypeID is %q. UEMonsterType is %q", MonsterArcheTypeID, UEMonsterType)
      return _SP.DataManager.DataEnumTypeConfig.MonsterTier.Boss
    end
    return MonsterType
  end
  _SP.Logger.LogWarn("SM_Common_BattleMonster:GetMonsterTypeByArcheTypeID battlemonster_sys is nil ! MonsterArcheTypeID is %q.", MonsterArcheTypeID)
  return _SP.DataManager.DataEnumTypeConfig.MonsterTier.Boss
end

function SM_Common_BattleMonster:GetMonsterIconPathByIconID(IconID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if not battlemonster_sys then
    return
  end
  return battlemonster_sys:GetMonsterIconPathByIconID(IconID)
end

function SM_Common_BattleMonster:GetMonsterInfoByMonsterInfoID(MonsterInfoID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if not battlemonster_sys then
    return
  end
  return battlemonster_sys:GetMonsterInfoByMonsterInfoID(MonsterInfoID)
end

function SM_Common_BattleMonster:GetMonsterHealthPercent(MonsterUID)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if not battlemonster_sys then
    return 0
  end
  return battlemonster_sys:GetMonsterHealthPercent(MonsterUID)
end

function SM_Common_BattleMonster:SetHiddenAllMonsterCharacters(bHidden)
  local battlemonster_sys = self.SubSystems.BattleMonster
  if not battlemonster_sys then
    return
  end
  battlemonster_sys:SetHiddenAllMonsterCharacters(bHidden)
end

return SM_Common_BattleMonster
