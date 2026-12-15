local Func = require("Module.MainModule_WantedPoster.SM_WP_WantedPosterGameplay.ChallengeEndlessContent.lt_WP_WPG_EndlessStageData").Func
local SM_Common_CharacterMotive = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingModuleBase")
SM_Common_CharacterMotive.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterMotive/SMC_Common_CharacterMotive"):New()
SM_Common_CharacterMotive.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterMotive/SL_Common_CharacterMotive"):New()

function SM_Common_CharacterMotive:OnConstruct(MainModuleConfig)
  self:SetTabWidgetName("UMG_CharacterMotive")
end

function SM_Common_CharacterMotive:OnInitialize(MainModuleConfig)
  self._dataSystem = self:GetSubModuleSystem("Data")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
end

function SM_Common_CharacterMotive:OnTrainingTabOpen(character_data, training_func, training_func_before, params)
  self:ReportCharacterMotive(true, training_func, training_func_before)
  if type(params) == "number" then
    self:OnSetCurMotiveUID(params)
  end
end

function SM_Common_CharacterMotive:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
  self:ReportCharacterMotive(false, training_func_current, training_func_before)
end

function SM_Common_CharacterMotive:OnUnInitialize()
end

function SM_Common_CharacterMotive:NeedAutoTickSystem()
  return true
end

function SM_Common_CharacterMotive:EnterLevelUpFlow(MotiveUID, materialItemList)
  self._dataSystem:EnterLevelUpFlow(MotiveUID, materialItemList)
end

function SM_Common_CharacterMotive:OnLevelUpResultOpen()
  self._dataSystem:OnLevelUpResultOpen()
end

function SM_Common_CharacterMotive:OnLevelUpResultClose()
  self._dataSystem:OnLevelUpResultClose()
end

function SM_Common_CharacterMotive:EnterBreakUpFlow(MotiveUID)
  self._dataSystem:EnterBreakUpFlow(MotiveUID)
end

function SM_Common_CharacterMotive:OnBreakUpResultClose()
  self._dataSystem:OnBreakUpResultClose()
end

function SM_Common_CharacterMotive:EnterRefineUpFlow(target_unique_id, cost_list)
  self._dataSystem:EnterRefineUpFlow(target_unique_id, cost_list)
end

function SM_Common_CharacterMotive:OnRefineUpResultOpen()
  self._dataSystem:OnRefineUpResultOpen()
end

function SM_Common_CharacterMotive:OnRefineUpResultClose()
  self._dataSystem:OnRefineUpResultClose()
end

function SM_Common_CharacterMotive:EnterExtraBreakUpFlow(MotiveUID)
  self._dataSystem:EnterExtraBreakUpFlow(MotiveUID)
end

function SM_Common_CharacterMotive:OnExtraBreakUpResultClose()
  self._dataSystem:OnExtraBreakUpResultClose()
end

function SM_Common_CharacterMotive:EnterChangeSkinFlow(Controller, MotiveUID, SkinID)
  self._dataSystem:EnterChangeSkinFlow(Controller, MotiveUID, SkinID)
end

function SM_Common_CharacterMotive:OnGetIdentityData(IdentityID)
  return self._dataSystem:OnGetIdentityData(IdentityID)
end

function SM_Common_CharacterMotive:OnGetSortData()
  return self._dataSystem:OnGetSortData()
end

function SM_Common_CharacterMotive:SetFilterRareIndex(FilterRareIndex)
  self._dataSystem:SetFilterRareIndex(FilterRareIndex)
end

function SM_Common_CharacterMotive:GetFilterRareIndex()
  return self._dataSystem:GetFilterRareIndex()
end

function SM_Common_CharacterMotive:OnShowFilter()
  self._dataSystem:OnShowFilter()
end

function SM_Common_CharacterMotive:RegisterCoreTickDelegate(lua_object, callback, ...)
  return self._dataSystem:RegisterCoreTickDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterMotive:UnRegisterCoreTickDelegate(bind_id)
  self._dataSystem:UnRegisterCoreTickDelegate(bind_id)
end

function SM_Common_CharacterMotive:RegisterShowFilterMotiveDelegate(lua_object, callback, ...)
  return self._dataSystem:RegisterShowFilterMotiveDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterMotive:UnRegisterShowFilterMotiveDelegate(bindID)
  return self._dataSystem:UnRegisterShowFilterMotiveDelegate(bindID)
end

function SM_Common_CharacterMotive:RegisterMotiveLvListChangedDelegate(lua_object, callback, ...)
  return self._dataSystem:RegisterMotiveLvListChangedDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterMotive:UnRegisterMotiveLvListChangedDelegate(bindID)
  return self._dataSystem:UnRegisterMotiveLvListChangedDelegate(bindID)
end

function SM_Common_CharacterMotive:RegisterFilterRareChangedDelegate(lua_object, callback, ...)
  return self._dataSystem:RegisterFilterRareChangedDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterMotive:UnRegisterFilterRareChangedDelegate(bindID)
  return self._dataSystem:UnRegisterFilterRareChangedDelegate(bindID)
end

function SM_Common_CharacterMotive:OnShowMotiveLvUptList(isShow)
  self._dataSystem:OnShowMotiveLvUptList(isShow)
end

function SM_Common_CharacterMotive:SetChooseMotiveLVItemList(itemList)
  self._dataSystem:SetChooseMotiveLVItemList(itemList)
end

function SM_Common_CharacterMotive:SetAutoMotiveLVItemList(itemList)
  self._dataSystem:SetAutoMotiveLVItemList(itemList)
end

function SM_Common_CharacterMotive:GetMotiveLvCostList()
  return self._dataSystem:GetMotiveLvCostList()
end

function SM_Common_CharacterMotive:GetAllMotiveLvCostList()
  return self._dataSystem:OnGetAllMotiveLvCostList()
end

function SM_Common_CharacterMotive:OnSetCurMotiveUID(motiveUID)
  return self._dataSystem:OnSetCurMotiveUID(motiveUID)
end

function SM_Common_CharacterMotive:OnGetCurMotiveUID()
  return self._dataSystem:OnGetCurMotiveUID()
end

function SM_Common_CharacterMotive:OnCanAddMotiveLvCostItem()
  return self._dataSystem:OnCanAddMotiveLvCostItem()
end

function SM_Common_CharacterMotive:RegisterMotiveLvVisChangedDelegate(lua_object, callback, ...)
  return self._dataSystem:RegisterMotiveLvVisChangedDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterMotive:UnRegisterMotiveLvVisChangedDelegate(bindID)
  return self._dataSystem:UnRegisterMotiveLvVisChangedDelegate(bindID)
end

function SM_Common_CharacterMotive:GetMotiveRefineCostList()
  return self.MaterialMotiveRefineCostList
end

function SM_Common_CharacterMotive:SetAutoMotiveRefineItemList(itemList)
  self._dataSystem:SetAutoMotiveRefineItemList(itemList)
end

function SM_Common_CharacterMotive:GetMotiveRefineCostList()
  return self._dataSystem:GetMotiveRefineCostList()
end

function SM_Common_CharacterMotive:SetChooseMotiveRefineItemList(itemList)
  self._dataSystem:SetChooseMotiveRefineItemList(itemList)
end

function SM_Common_CharacterMotive:OnShowMotiveRefineList(isShow)
  self._dataSystem:OnShowMotiveRefineList(isShow)
end

function SM_Common_CharacterMotive:RegisterMotiveRefineListVisChangedDelegate(lua_object, callback, ...)
  return self._dataSystem:RegisterMotiveRefineListVisChangedDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterMotive:UnRegisterMotiveRefineListVisChangedDelegate(bindID)
  return self._dataSystem:UnRegisterMotiveRefineListVisChangedDelegate(bindID)
end

function SM_Common_CharacterMotive:RegisterMotiveRefineListChangedDelegate(lua_object, callback, ...)
  return self._dataSystem:RegisterMotiveRefineListChangedDelegate(lua_object, callback, ...)
end

function SM_Common_CharacterMotive:UnRegisterMotiveRefineListChangedDelegate(bindID)
  return self._dataSystem:UnRegisterMotiveRefineListChangedDelegate(bindID)
end

function SM_Common_CharacterMotive:OnGetAllMotiveRefineCostList()
  return self._dataSystem:OnGetAllMotiveRefineCostList()
end

function SM_Common_CharacterMotive:OnCanAddMotiveRefineCostItem()
  return self._dataSystem:OnCanAddMotiveRefineCostItem()
end

function SM_Common_CharacterMotive:ClearAutoMotiveLVItemList()
  self._dataSystem:ClearAutoMotiveLVItemList()
end

function SM_Common_CharacterMotive:ClearAutoMotiveRefineItemList()
  self._dataSystem:ClearAutoMotiveRefineItemList()
end

function SM_Common_CharacterMotive:ReportCharacterMotive(is_enter, training_func_current, training_func_before)
  local ignore_training_func = _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Select
  if is_enter and training_func_before == ignore_training_func or not is_enter and training_func_current == ignore_training_func then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:ReportCharacterTraining("Click", "Weapon", is_enter and "Weapon_Enter" or "Weapon_Leave")
end

function SM_Common_CharacterMotive:OnGetMotiveSkinID(MotiveTID)
  return self._dataSystem:OnGetMotiveSkinID(MotiveTID)
end

function SM_Common_CharacterMotive:GetMotiveSkinData(MotiveTID)
  return self._dataSystem:GetMotiveSkinData(MotiveTID)
end

return SM_Common_CharacterMotive
