local SM_BW_MapExplorationManger = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_MapExplorationManger.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_RegionalManager/SMC_BW_MapExplorationManger"):New()
SM_BW_MapExplorationManger.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_RegionalManager/SL_BW_MapExplorationManger"):New()

function SM_BW_MapExplorationManger:OnConstruct(MainModuleConfig)
end

function SM_BW_MapExplorationManger:OnInitialize(MainModuleConfig)
end

function SM_BW_MapExplorationManger:OnUnInitialize()
end

function SM_BW_MapExplorationManger:BindEnterNewSubRegionDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("RegionalProgressSystem"):BindEnterNewSubRegionDelegate(luaobject, callback, ...)
end

function SM_BW_MapExplorationManger:UnBindEnterNewSubRegionDelegate(bind_id)
  self:GetSubModuleSystem("RegionalProgressSystem"):UnBindEnterNewSubRegionDelegate(bind_id)
end

function SM_BW_MapExplorationManger:BindUpdateSubRegionDataDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("RegionalProgressSystem"):BindUpdateSubRegionDataDelegate(luaobject, callback, ...)
end

function SM_BW_MapExplorationManger:BindOnRewardProgressReachedDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("RegionalProgressSystem"):BindOnRewardProgressReachedDelegate(luaobject, callback, ...)
end

function SM_BW_MapExplorationManger:UnBindOnRewardProgressReachedDelegate(bind_id)
  self:GetSubModuleSystem("RegionalProgressSystem"):UnBindOnRewardProgressReachedDelegate(bind_id)
end

function SM_BW_MapExplorationManger:GetRegionData(RegionID)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetRegionDataForUI(RegionID)
end

function SM_BW_MapExplorationManger:GetSubRegionData(RegionID, SubRegionID)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetSubRegionDataForUI(RegionID, SubRegionID)
end

function SM_BW_MapExplorationManger:UnBindUpdateSubRegionDataDelegate(bind_id)
  self:GetSubModuleSystem("RegionalProgressSystem"):UnBindUpdateSubRegionDataDelegate(bind_id)
end

function SM_BW_MapExplorationManger:RequestReward(SubRegionID)
  self:GetSubModuleSystem("RegionalProgressSystem"):RequestReward(SubRegionID)
end

function SM_BW_MapExplorationManger:BindQueryRewardDelegate(luaobject, callback, ...)
  self:GetSubModuleSystem("RegionalProgressSystem"):BindQueryRewardDelegate(luaobject, callback, ...)
end

function SM_BW_MapExplorationManger:UnBindQueryRewardDelegate(bind_id)
  self:GetSubModuleSystem("RegionalProgressSystem"):UnBindQueryRewardDelegate(bind_id)
end

function SM_BW_MapExplorationManger:GetSubregionRewardProgress(RegionID, SubRegionID)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetSubregionRewardProgress(RegionID, SubRegionID)
end

function SM_BW_MapExplorationManger:GetRegionTotalProgress(RegionID)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetRegionTotalProgress(RegionID)
end

function SM_BW_MapExplorationManger:GetSubRegionTotalProgress(RegionID, SubRegionID)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetSubRegionTotalProgress(RegionID, SubRegionID)
end

function SM_BW_MapExplorationManger:GetReachedRewardTierCount(subRegionID, progressPercent)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetReachedRewardTierCount(subRegionID, progressPercent)
end

function SM_BW_MapExplorationManger:GetRewardTierIndex(subRegionID, rewardValue)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetRewardTierIndex(subRegionID, rewardValue)
end

function SM_BW_MapExplorationManger:GetRewardThresholdByIndex(subRegionID, index)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetRewardThresholdByIndex(subRegionID, index)
end

function SM_BW_MapExplorationManger:GetSortedSequenceProgress(RegionID, SubRegionID)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetSortedSequenceProgress(RegionID, SubRegionID)
end

function SM_BW_MapExplorationManger:IsSubRegionUnLock(SubRegionID)
  return self:GetSubModuleSystem("RegionalProgressSystem"):IsSubRegionUnLock(SubRegionID)
end

function SM_BW_MapExplorationManger:GetSubregionSafeProgress(RegionID, SubRegionID)
  return self:GetSubModuleSystem("RegionalProgressSystem"):GetSubregionSafeProgress(RegionID, SubRegionID)
end

function SM_BW_MapExplorationManger:GetSubRegionSequenceConfigTableByID(SubRegionID, SequenceID)
  return self:GetSubModuleSystem("RegionTableReader"):GetSubRegionSequenceConfigTableByID(SubRegionID, SequenceID)
end

function SM_BW_MapExplorationManger:GetSubRegionRegionSequenceUIConfigTableByID(SubRegionID, SequenceID)
  return self:GetSubModuleSystem("RegionTableReader"):GetSubRegionRegionSequenceUIConfigTableByID(SubRegionID, SequenceID)
end

function SM_BW_MapExplorationManger:GetSubRegionConfigTableByID(SubRegionID)
  return self:GetSubModuleSystem("RegionTableReader"):GetSubRegionConfigTableByID(SubRegionID)
end

function SM_BW_MapExplorationManger:GetSubRegionTotalRegisterType(SubRegionID)
  return self:GetSubModuleSystem("RegionTableReader"):GetSubRegionTotalRegisterType(SubRegionID)
end

function SM_BW_MapExplorationManger:GetSubRegionTotalSecequenceByType(SubRegionID, TypeID)
  return self:GetSubModuleSystem("RegionTableReader"):GetSubRegionTotalSecequenceByType(SubRegionID, TypeID)
end

function SM_BW_MapExplorationManger:GetSubRegionTotalSecequenceNumByType(SubRegionID, TypeID)
  return self:GetSubModuleSystem("RegionTableReader"):GetSubRegionTotalSecequenceNumByType(SubRegionID, TypeID)
end

function SM_BW_MapExplorationManger:CheckSubRegionInvaid(SubRegionID)
  return self:GetSubModuleSystem("RegionTableReader"):CheckSubRegionInvaid(SubRegionID)
end

function SM_BW_MapExplorationManger:GetZoneTableDataByID(ZoneID)
  return self:GetSubModuleSystem("RegionTableReader"):GetZoneTableDataByID(ZoneID)
end

function SM_BW_MapExplorationManger:GetZoneIDByRegionID(RegionID)
  return self:GetSubModuleSystem("RegionTableReader"):GetZoneIDByRegionID(RegionID)
end

function SM_BW_MapExplorationManger:GetRegionTableDataByID(RegionID)
  return self:GetSubModuleSystem("RegionTableReader"):GetRegionTableDataByID(RegionID)
end

function SM_BW_MapExplorationManger:GetSubRegionTableDataByID(SubRegionID)
  return self:GetSubModuleSystem("RegionTableReader"):GetSubRegionTableDataByID(SubRegionID)
end

function SM_BW_MapExplorationManger:GetInteractStateDataByID(interactive_type, interactive_inst_id)
  return self:GetSubModuleSystem("InteractStateDataSystem"):GetInteractStateDataByID(interactive_type, interactive_inst_id)
end

function SM_BW_MapExplorationManger:GetAllInteractStateData()
  return self:GetSubModuleSystem("InteractStateDataSystem"):GetAllInteractStateData()
end

function SM_BW_MapExplorationManger:SetInteractStateData(interactive_type, interactive_inst_id, interact_state)
  self:GetSubModuleSystem("InteractStateDataSystem"):SetInteractStateData(interactive_type, interactive_inst_id, interact_state)
end

function SM_BW_MapExplorationManger:ClearInteractStateDataByID(interactive_type, interactive_inst_id)
  self:GetSubModuleSystem("InteractStateDataSystem"):ClearInteractStateDataByID(interactive_type, interactive_inst_id)
end

function SM_BW_MapExplorationManger:RegisterOnInteractStateUpdate(luaobject, callback, ...)
  return self:GetSubModuleSystem("InteractStateDataSystem"):RegisterOnInteractStateUpdate(luaobject, callback, ...)
end

function SM_BW_MapExplorationManger:UnRegisterOnInteractStateUpdate(bindID)
  self:GetSubModuleSystem("InteractStateDataSystem"):UnRegisterOnInteractStateUpdate(bindID)
end

function SM_BW_MapExplorationManger:IsSubRegionAllRewardClaimed(RegionID, SubRegionID)
  return self:GetSubModuleSystem("RegionalProgressSystem"):IsSubRegionAllRewardClaimed(RegionID, SubRegionID)
end

function SM_BW_MapExplorationManger:ActivePOITask(POITaskID, BActive)
  return self:GetSubModuleSystem("POITriggerSystem"):OnActivePOITask(POITaskID, BActive)
end

function SM_BW_MapExplorationManger:NeedAutoTickSystem()
  return true
end

return SM_BW_MapExplorationManger
