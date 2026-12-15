local SM_Common_SPSilverCreature = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SPSilverCreature.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SPSequenceManager/SMC_Common_SPSequenceManager"):New()
SM_Common_SPSilverCreature.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SilverCreature/SL_SilverCreature_SCS"):New()

function SM_Common_SPSilverCreature:RegisterOnSCDataChange(luaobject, callback, ...)
  return self:GetSubModuleSystem("SCData"):RegisterOnSCDataChange(luaobject, callback, ...)
end

function SM_Common_SPSilverCreature:UnRegisterOnSCDataChange(bind_id)
  return self:GetSubModuleSystem("SCData"):UnRegisterOnSCDataChange(bind_id)
end

function SM_Common_SPSilverCreature:RegisterOnAcquireNewSC(luaobject, callback, ...)
  return self:GetSubModuleSystem("SCData"):RegisterOnAcquireNewSC(luaobject, callback, ...)
end

function SM_Common_SPSilverCreature:UnRegisterOnAcquireNewSC(bind_id)
  return self:GetSubModuleSystem("SCData"):UnRegisterOnAcquireNewSC(bind_id)
end

function SM_Common_SPSilverCreature:RegisterOnSCCombined(luaobject, callback, ...)
  return self:GetSubModuleSystem("SCData"):RegisterOnSCCombined(luaobject, callback, ...)
end

function SM_Common_SPSilverCreature:UnRegisterOnSCCombined(bind_id)
  return self:GetSubModuleSystem("SCData"):UnRegisterOnSCCombined(bind_id)
end

function SM_Common_SPSilverCreature:RegisterOnSCCollectFail(luaobject, callback, ...)
  return self:GetSubModuleSystem("SCData"):RegisterOnSCCollectFail(luaobject, callback, ...)
end

function SM_Common_SPSilverCreature:UnRegisterOnSCCollectFail(bind_id)
  return self:GetSubModuleSystem("SCData"):UnRegisterOnSCCollectFail(bind_id)
end

function SM_Common_SPSilverCreature:SummonAllSilverCreature()
  self:UnSummonAllSilverCreature()
  local OutsideBuffSubModule = self:GetOtherSubModule("OutsideBuff")
  local MainModuleType = _SP.ModuleManager.CurrentModuleType
  if MainModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    local WantedPosterCreature = self:GetOtherSubModule("WantedPosterCreature")
    if nil == WantedPosterCreature then
      return
    end
    local SCSSystem = self:GetSubModuleSystem("SCSSystem")
    local creature_data_list = WantedPosterCreature:GetCreatureList()
    for index, creature_data in pairs(creature_data_list) do
      local uid = creature_data.CreatureUniqID
      local tid = creature_data.CreatureID
      local silver_creature_id = WantedPosterCreature:GetSilverCreatureID(uid)
      local attribute_data_map = self.OutsideAttribute:GetWantedSilverCreatureAttributeDataMap(uid)
      if 0 ~= silver_creature_id and nil ~= attribute_data_map then
        local FSP_AttributeInitDatas = self.OutsideAttribute.Utility:BuildFSPAttributeInitDatas(0, silver_creature_id, 0, attribute_data_map)
        if nil ~= FSP_AttributeInitDatas then
          SCSSystem:AddSPSilverCreatureSummoned(index, silver_creature_id, index, FSP_AttributeInitDatas, nil ~= OutsideBuffSubModule and OutsideBuffSubModule:GetSilverCreatureBuffEffectIDList(silver_creature_id) or UE.TArray(0), WantedPosterCreature:GetWPCreatureAffix(uid))
          self.SummonedSCSlotIndexes[#self.SummonedSCSlotIndexes + 1] = index
        else
          _SP.Logger.LogWarn("SM_Common_SPSilverCreature:SummonAllSilverCreature: Build FSP_AttributeInitDatas failed ! uid = %s, tid = %s", uid, tid)
        end
      else
        if 0 == silver_creature_id then
          _SP.Logger.LogWarn("SM_Common_SPSilverCreature:SummonAllSilverCreature: P_WantedPosterCreatureTable row not found by id = %s", tostring(tid))
        end
        if nil == attribute_data_map then
          _SP.Logger.LogWarn("SM_Common_SPSilverCreature:SummonAllSilverCreature: Attribute not found by id = %s", tostring(uid))
        end
      end
    end
  else
    local SCList = self:GetOwnedSilverCreatureList()
    local battleID = self:GetBattleCreatureID()
    local CreatureData = self:GetSCDataByBindID(battleID)
    if nil ~= CreatureData then
      local summonID = CreatureData.summonedID
      local index = 1
      self:GetSubModuleSystem("SCSSystem"):AddSPSilverCreatureSummoned(index, summonID, index, self.OutsideAttribute.Utility:BuildFSPAttributeInitDatas(0, summonID, 0, self.OutsideAttribute:GetSilverCreatureAttributeDataMap(battleID)), nil ~= OutsideBuffSubModule and OutsideBuffSubModule:GetSilverCreatureBuffEffectIDList(summonID) or UE.TArray(0))
      self.SummonedSCSlotIndexes[#self.SummonedSCSlotIndexes + 1] = index
    end
  end
end

function SM_Common_SPSilverCreature:UnSummonAllSilverCreature()
  if self.SummonedSCSlotIndexes ~= nil then
    for _, index in pairs(self.SummonedSCSlotIndexes) do
      self:GetSubModuleSystem("SCSSystem"):RemoveSPSilverCreatureSummoned(index)
    end
  end
  self.SummonedSCSlotIndexes = {}
end

function SM_Common_SPSilverCreature:GetMaxSilverCreatureCost()
  return _SP.NetWork.ServerGlobalConfig.max_silver_creature_cost
end

function SM_Common_SPSilverCreature:GetMaxSilverCreatureNum()
  return _SP.NetWork.ServerGlobalConfig.max_silver_creature_num
end

function SM_Common_SPSilverCreature:GetOwnedSilverCreatureList()
  return self:GetSubModuleSystem("SCData"):GetSCList()
end

function SM_Common_SPSilverCreature:GetSCDataByBindID(bind_id)
  return self:GetSubModuleSystem("SCData"):GetSCDataByBindID(bind_id)
end

function SM_Common_SPSilverCreature:CombineSilverCreature(bind_id1, bind_id2)
  return self:GetSubModuleSystem("SCData"):CombineSC(bind_id1, bind_id2)
end

function SM_Common_SPSilverCreature:ReleaseSilverCreature(bind_id)
  return self:GetSubModuleSystem("SCData"):ReleaseSC(bind_id)
end

function SM_Common_SPSilverCreature:GetSCNextUpgradeItemID(item_id)
  return self:GetSubModuleSystem("SCData"):GetSCNextUpgradeItemID(item_id)
end

function SM_Common_SPSilverCreature:GetSCShowAttributesByBindID(bind_id)
  return self:GetSubModuleSystem("SCData"):GetSCShowAttributesByBindID(bind_id)
end

function SM_Common_SPSilverCreature:GetSCPreviewCombineAttributes(bind_id1, bind_id2)
  return self:GetSubModuleSystem("SCData"):GetSCCombinePreview(bind_id1, bind_id2)
end

function SM_Common_SPSilverCreature:GetBattleCreatureID()
  return self:GetSubModuleSystem("SCData"):GetBattleCreatureID()
end

function SM_Common_SPSilverCreature:SetBattleCreatureID(unique_Id)
  self:GetSubModuleSystem("SCData"):SetSilverCreatureInBattle(unique_Id)
end

function SM_Common_SPSilverCreature:SetBattleCreatureBySlot(slot)
  self:GetSubModuleSystem("SCData"):SetSilverCreatureInBattleBySlot(slot)
end

function SM_Common_SPSilverCreature:SetLeaveBattleCreatureID(unique_Id)
  self:GetSubModuleSystem("SCData"):SetSilverCreatureLeaveBattleByID(unique_Id)
end

function SM_Common_SPSilverCreature:GetSCMaxLevelByID(bind_id)
  return self:GetSubModuleSystem("SCData"):GetSCMaxLevelByID(bind_id)
end

function SM_Common_SPSilverCreature:RegisterOnSCLeaveBattleIDCahanged(luaobject, callback, ...)
  return self:GetSubModuleSystem("SCData"):RegisterOnSCLeaveBattleIDCahanged(luaobject, callback, ...)
end

function SM_Common_SPSilverCreature:UnRegisterOnSCLeaveBattleIDCahanged(bind_id)
  self:GetSubModuleSystem("SCData"):UnRegisterOnSCLeaveBattleIDCahanged(bind_id)
end

function SM_Common_SPSilverCreature:RegisterOnSCBattleIDCahanged(luaobject, callback, ...)
  return self:GetSubModuleSystem("SCData"):RegisterOnSCBattleIDCahanged(luaobject, callback, ...)
end

function SM_Common_SPSilverCreature:UnRegisterOnSCBattleIDCahanged(bind_id)
  self:GetSubModuleSystem("SCData"):UnRegisterOnSCBattleIDCahanged(bind_id)
end

function SM_Common_SPSilverCreature:GetSCDataAttributeDesc(bindID, TransID)
  return self:GetSubModuleSystem("SCData"):GetSCDataAttributeDesc(bindID, TransID)
end

function SM_Common_SPSilverCreature:SetDefaultAttackSkillID(Slot, DefaultAttackSkillID)
  self:GetSubModuleSystem("SCSSystem"):SetDefaultAttackSkillID(Slot, DefaultAttackSkillID)
end

function SM_Common_SPSilverCreature:OnInitialize(MainModuleConfig)
  self.OutsideAttribute = self:GetOtherSubModule("OutsideAttribute")
end

function SM_Common_SPSilverCreature:OnUnInitialize()
end

return SM_Common_SPSilverCreature
