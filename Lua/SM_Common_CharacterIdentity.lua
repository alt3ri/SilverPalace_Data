local SM_Common_CharacterIdentity = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingModuleBase")
SM_Common_CharacterIdentity.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterIdentity/SMC_Common_CharacterIdentity"):New()
SM_Common_CharacterIdentity.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterIdentity/SL_Common_CharacterIdentity"):New()

function SM_Common_CharacterIdentity:OnConstruct(MainModuleConfig)
  self:SetTabWidgetName("UMG_CharacterIdentity")
end

function SM_Common_CharacterIdentity:OnInitialize(MainModuleConfig)
  self._dataSystem = self:GetSubModuleSystem("Data")
end

function SM_Common_CharacterIdentity:OnUnInitialize()
end

function SM_Common_CharacterIdentity:NeedAutoTickSystem()
  return true
end

function SM_Common_CharacterIdentity:OnGetCharacterNameWithJop(CharacterID)
  return self._dataSystem:OnGetCharacterNameWithJop(CharacterID)
end

function SM_Common_CharacterIdentity:OnGetIdentityData(IdentityID)
  return self._dataSystem:OnGetIdentityData(IdentityID)
end

function SM_Common_CharacterIdentity:OnGetElementData(ElementID)
  return self._dataSystem:OnGetElementData(ElementID)
end

function SM_Common_CharacterIdentity:EnterLevelUpFlow(inst_id, materialItemList)
  self._dataSystem:EnterLevelUpFlow(inst_id, materialItemList)
end

function SM_Common_CharacterIdentity:OnLevelUpResultOpen()
  self._dataSystem:OnLevelUpResultOpen()
end

function SM_Common_CharacterIdentity:OnLevelUpResultClose()
  self._dataSystem:OnLevelUpResultClose()
end

function SM_Common_CharacterIdentity:EnterBreakUpFlow(inst_id)
  self._dataSystem:EnterBreakUpFlow(inst_id)
end

function SM_Common_CharacterIdentity:OnBreakUpResultOpen()
  self._dataSystem:OnBreakUpResultOpen()
end

function SM_Common_CharacterIdentity:OnBreakUpResultClose()
  self._dataSystem:OnBreakUpResultClose()
end

function SM_Common_CharacterIdentity:OpenCharacterViewPortrait()
  local TrainingModule = self:GetTrainingModule()
  local CharacterID = TrainingModule:GetCurrentCharacterTableID()
  local luaWidget = self.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_ViewPortrait")
  luaWidget:PreparePortraitData(CharacterID)
  self.ViewModel:OpenWidget("UMG_CharacterIdentity_ViewPortrait")
  TrainingModule:ReportCharacterTraining("Click", "Character_Illustration", "Character_Illustration")
end

function SM_Common_CharacterIdentity:OpenCharacterTutorial()
  local TrainingModule = self:GetTrainingModule()
  local CharacterID = TrainingModule:GetCurrentCharacterTableID()
  local CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if not CharacterClientTable then
    _SP.Logger.LogCfgError("C_CharacterClientTable", nil, nil, "[SM_Common_CharacterIdentity] C_CharacterClientTable not found")
    return
  end
  local CharacterData = CharacterClientTable[CharacterID]
  if not CharacterData then
    _SP.Logger.LogWarn("[SM_Common_CharacterIdentity] CharacterID not found: " .. tostring(CharacterID))
    return
  end
  local DungeonID = CharacterData.TutorialDungeonID
  if not DungeonID or 0 == DungeonID then
    _SP.Logger.LogWarn("[SM_Common_CharacterIdentity] No TutorialDungeonID configured for CharacterID=" .. tostring(CharacterID))
    return
  end
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if RepeatableDungeonSystem then
    RepeatableDungeonSystem:ReqEnterDungeon(DungeonID)
  else
    _SP.Logger.LogWarn("[SM_Common_CharacterIdentity] RepeatableDungeonSystem not found")
  end
end

function SM_Common_CharacterIdentity:GetIsPreviewMaxLevel()
  if not self._dataSystem then
    return false
  end
  return self._dataSystem:GetIsPreviewMaxLevel()
end

function SM_Common_CharacterIdentity:SetIsPreviewMaxLevel(bPreviewMaxLevel)
  if self._dataSystem then
    self._dataSystem:SetIsPreviewMaxLevel(bPreviewMaxLevel)
  end
end

return SM_Common_CharacterIdentity
