local SM_WP_GemData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_GemData.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_WantedPosterGemData/SMC_WP_GemData"):New()
SM_WP_GemData.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_WantedPosterGemData/SL_WP_GemData"):New()

function SM_WP_GemData:OnConstruct(MainModuleConfig)
end

function SM_WP_GemData:OnInitialize(MainModuleConfig)
end

function SM_WP_GemData:OnUnInitialize()
end

function SM_WP_GemData:NeedAutoTickSystem()
  return false
end

function SM_WP_GemData:GetGameplaySystem()
  return self.SubSystems.GemSystem or nil
end

function SM_WP_GemData:GetGemChainSystem()
  return self.SubSystems.GemChainSystem or nil
end

function SM_WP_GemData:GetGemChainViewData(GemID)
  local GemChainSystem = self:GetGemChainSystem()
  return GemChainSystem and GemChainSystem:GetGemChainViewData(GemID) or nil
end

function SM_WP_GemData:GetGemChainBriefData(GemID)
  local GemChainSystem = self:GetGemChainSystem()
  return GemChainSystem and GemChainSystem:GetGemChainBriefData(GemID) or nil
end

function SM_WP_GemData:RequestGemChainIfNeed(bForce)
  local GemChainSystem = self:GetGemChainSystem()
  return nil ~= GemChainSystem and GemChainSystem:RequestGemChainIfNeed(bForce)
end

function SM_WP_GemData:HasGemChainSource(GemID)
  local GemChainSystem = self:GetGemChainSystem()
  return nil ~= GemChainSystem and GemChainSystem:HasGemChainSource(GemID)
end

function SM_WP_GemData:GetCompendiumGemChainViewData(CompendiumType, ContentID)
  local WantedGemType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedGem
  if CompendiumType ~= WantedGemType then
    return {
      bSupported = false,
      ErrorCode = "Unsupported",
      CompendiumType = CompendiumType
    }
  end
  local ViewData = self:GetGemChainViewData(ContentID)
  if not ViewData then
    return {
      bSupported = true,
      ErrorCode = "SystemNotReady",
      CompendiumType = CompendiumType
    }
  end
  ViewData.bSupported = true
  ViewData.CompendiumType = CompendiumType
  return ViewData
end

function SM_WP_GemData:HasGemChainRelation(GemID)
  local GemChainSystem = self:GetGemChainSystem()
  return nil ~= GemChainSystem and GemChainSystem:HasGemChainRelation(GemID)
end

function SM_WP_GemData:GetCompendiumIDByGemID(GemID)
  local GemChainSystem = self:GetGemChainSystem()
  return GemChainSystem and GemChainSystem:GetCompendiumIDByGemID(GemID) or nil
end

function SM_WP_GemData:GetGemIDByCompendiumID(CompendiumID)
  local GemChainSystem = self:GetGemChainSystem()
  return GemChainSystem and GemChainSystem:GetGemIDByCompendiumID(CompendiumID) or nil
end

function SM_WP_GemData:RegisterGemChainChangedEvent(LuaObject, Callback)
  local GemChainSystem = self:GetGemChainSystem()
  return GemChainSystem and GemChainSystem:RegisterGemChainChangedEvent(LuaObject, Callback) or nil
end

function SM_WP_GemData:UnRegisterGemChainChangedEvent(BindID)
  local GemChainSystem = self:GetGemChainSystem()
  if GemChainSystem then
    GemChainSystem:UnRegisterGemChainChangedEvent(BindID)
  end
end

function SM_WP_GemData:IsGemNewForCompendium(GemID)
  local CompendiumID = self:GetCompendiumIDByGemID(GemID)
  if not CompendiumID then
    return false, false
  end
  local CompendiumModule = self:GetOtherSubModule("Compendium")
  if not CompendiumModule or not CompendiumModule:IsCompendiumDataReady() then
    return false, false
  end
  local CompendiumState = CompendiumModule:GetCompendiumStateById(CompendiumID)
  return CompendiumState ~= _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED, true
end

function SM_WP_GemData:IsGemOwnedForChainDisplay(GemID)
  local GemSystem = self:GetGameplaySystem()
  return nil ~= GemSystem and GemSystem:IsGemOwnedForChainDisplay(GemID)
end

function SM_WP_GemData:IsGemDataReady()
  local GemSystem = self:GetGameplaySystem()
  return nil ~= GemSystem and GemSystem:IsGemDataReady()
end

function SM_WP_GemData:GetAllGems()
  if self:GetGameplaySystem() == nil then
    return {}
  end
  return self:GetGameplaySystem():GetAllGems()
end

function SM_WP_GemData:GetAllGems_Sort()
  if self:GetGameplaySystem() == nil then
    return {}
  end
  return self:GetGameplaySystem():GetAllGems_Sort()
end

function SM_WP_GemData:GetGemData(gem_id)
  if self:GetGameplaySystem() == nil then
    return nil
  end
  return self:GetGameplaySystem():GetGemData(gem_id)
end

function SM_WP_GemData:GetGemLevel(gem_id)
  if self:GetGameplaySystem() == nil then
    return nil
  end
  return self:GetGameplaySystem():GetGemLevel(gem_id)
end

function SM_WP_GemData:IsGemLevelMax(gem_id)
  if self:GetGameplaySystem() == nil then
    return false
  end
  return self:GetGameplaySystem():IsGemLevelMax(gem_id)
end

function SM_WP_GemData:GetEvolveGem(catalyst_id)
  if self:GetGameplaySystem() == nil then
    return nil
  end
  return self:GetGameplaySystem():GetEvolveGem(catalyst_id)
end

function SM_WP_GemData:GetSynthesizeGems(catalyst_id)
  if self:GetGameplaySystem() == nil then
    return nil
  end
  return self:GetGameplaySystem():GetSynthesizeGem(catalyst_id)
end

function SM_WP_GemData:GetGemLevelParam(gem_id, param_index)
  if self:GetGameplaySystem() == nil then
    return nil
  end
  return self:GetGameplaySystem():GetGemLevelParam(gem_id, param_index)
end

function SM_WP_GemData:SetGemFilter(filterId, filterData)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():SetGemFilter(filterId, filterData)
  end
end

function SM_WP_GemData:GetGemFilter()
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():GetGemFilter()
  end
end

function SM_WP_GemData:SetSortOrder(order)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():SetSortOrder(order)
  end
end

function SM_WP_GemData:GetSortOrder()
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():GetSortOrder()
  end
end

function SM_WP_GemData:GetGemAutoEquip()
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():GetGemAutoEquip()
  end
end

function SM_WP_GemData:SetGemAutoEquip(bEquip)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():SetGemAutoEquip(bEquip)
  end
end

function SM_WP_GemData:RegisterGemAutoEquipOffDataDelegate(luaObject, callback)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():RegisterGemAutoEquipOffDataDelegate(luaObject, callback)
  end
end

function SM_WP_GemData:UnRegisterGemAutoEquipOffDataDelegate(BindID)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():UnRegisterGemAutoEquipOffDataDelegate(BindID)
  end
end

function SM_WP_GemData:DispatchNewGemSelectEvent(EventGemInfo)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():Event_NewGemSelect(EventGemInfo)
  end
end

function SM_WP_GemData:RegisterGemSelectDataDelegate(luaObject, callback)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():RegisterGemSelectDataDelegate(luaObject, callback)
  end
end

function SM_WP_GemData:UnRegisterGemSelectDataDelegate(BindID)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():UnRegisterGemSelectDataDelegate(BindID)
  end
end

function SM_WP_GemData:RegisterGemSelectData_ResultDelegate(luaObject, callback)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():RegisterGemSelectData_ResultDelegate(luaObject, callback)
  end
end

function SM_WP_GemData:UnRegisterGemSelectData_ResultDelegate(BindID)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():UnRegisterGemSelectData_ResultDelegate(BindID)
  end
end

function SM_WP_GemData:Confirm_AddGem_SelectEvt(rewardID, gem_id)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():Confirm_AddGem_SelectEvt(rewardID, gem_id)
  end
end

function SM_WP_GemData:RegisterGemEvolutionDataDelegate(luaObject, callback)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():RegisterGemEvolutionDataDelegate(luaObject, callback)
  end
end

function SM_WP_GemData:UnRegisterGemEvolutionDataDelegate(BindID)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():UnRegisterGemEvolutionDataDelegate(BindID)
  end
end

function SM_WP_GemData:Confirm_GemEvolution_SelectEvt(gem_id)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():Confirm_GemEvolution_SelectEvt(gem_id)
  end
end

function SM_WP_GemData:RegisterGemMergeDataDelegate(luaObject, callback)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():RegisterGemMergeDataDelegate(luaObject, callback)
  end
end

function SM_WP_GemData:UnRegisterGemMergeDataDelegate(BindID)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():UnRegisterGemMergeDataDelegate(BindID)
  end
end

function SM_WP_GemData:Confirm_GemMerge_SelectEvt(meageData)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():Confirm_GemMerge_SelectEvt(meageData)
  end
end

function SM_WP_GemData:RegisterGemRandomDataDelegate(luaObject, callback)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():RegisterGemRandomDataDelegate(luaObject, callback)
  end
end

function SM_WP_GemData:UnRegisterGemRandomDataDelegate(BindID)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():UnRegisterGemRandomDataDelegate(BindID)
  end
end

function SM_WP_GemData:RegisterGemEvolveResultDataDelegate(luaObject, callback)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():RegisterGemEvolveResultDataDelegate(luaObject, callback)
  end
end

function SM_WP_GemData:UnRegisterGemEvolveResultDataDelegate(BindID)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():UnRegisterGemEvolveResultDataDelegate(BindID)
  end
end

function SM_WP_GemData:RegisterGemMergeResultDataDelegate(luaObject, callback)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():RegisterGemMergeResultDataDelegate(luaObject, callback)
  end
end

function SM_WP_GemData:UnRegisterGemMergeResultDataDelegate(BindID)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():UnRegisterGemMergeResultDataDelegate(BindID)
  end
end

function SM_WP_GemData:RegisterGemBagDataUpdateDelegate(luaObject, callback)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():RegisterGemBagDataUpdateDelegate(luaObject, callback)
  end
end

function SM_WP_GemData:UnRegisterGemBagDataUpdateDelegate(BindID)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():UnRegisterGemBagDataUpdateDelegate(BindID)
  end
end

function SM_WP_GemData:GetCurCharacterGemParams(inst_id)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():GetCurCharacterGemParams(inst_id)
  end
end

function SM_WP_GemData:GetGemInBag(gem_id)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():GetGemInBag(gem_id)
  end
end

function SM_WP_GemData:GetGemLevelParamByLevel(gem_id, level)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():GetGemLevelParamByLevel(gem_id, level)
  end
end

function SM_WP_GemData:ApplyRecommendGem_WantedPoster()
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():ApplyRecommendGem_WantedPoster()
  end
end

function SM_WP_GemData:ApplyGem_WantedPoster(CharacterIndex, SlotIndex, GemID, ExchangeCharacterIndex, ExchangeSlotIndex)
  if self:GetGameplaySystem() then
    self:GetGameplaySystem():ApplyGem_WantedPoster(CharacterIndex, SlotIndex, GemID, ExchangeCharacterIndex, ExchangeSlotIndex)
  end
end

function SM_WP_GemData:GetTmpTeamGemData_WantedPoster()
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():GetTmpTeamGemData_WantedPoster()
  end
end

function SM_WP_GemData:GetGemEquipTargetCharacterIndex(gemID_1, bMerge)
  if self:GetGameplaySystem() then
    return self:GetGameplaySystem():GetGemEquipTargetCharacterIndex(gemID_1, bMerge)
  end
  return 0, {}
end

return SM_WP_GemData
