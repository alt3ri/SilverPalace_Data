local s_CSM_EAUI_ExplorationAbilityUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_EAUI_ExplorationAbilityUI:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ExplorationAbilityUI,
    WidgetName = "UMG_ExplorationAbility_Main",
    AudioID = 0
  })
end

function s_CSM_EAUI_ExplorationAbilityUI:OnInitialize(waitingList)
end

function s_CSM_EAUI_ExplorationAbilityUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_EAUI_ExplorationAbilityUI:OnActive()
  self.AbilityConfigs = {}
  self.FieldAbilities = {}
  self.GameplayAbilities = {}
  self.bJumpBack = _SP.SystemFunctionController:IsGroupJumpingBack("ExplorationAbilityUI")
  local TableType = _SP.DataManager.DBConfig.TableType.C_AbilityDataTable
  local AbilityTable = _SP.DataManager:GetTable(TableType)
  if not AbilityTable then
    _SP.Logger.LogCfgError(TableType, nil, nil, "Exploration ability table is missing")
    return
  end
  local AbilityType = _SP.DataManager.DataEnumTypeConfig.EAbilityType
  for _, Config in pairs(AbilityTable) do
    self.AbilityConfigs[Config.ID] = Config
    if Config.AbilityType == AbilityType.GamePlay then
      table.insert(self.GameplayAbilities, Config)
    elseif Config.AbilityType == AbilityType.BigWorld then
      if 2 == Config.ID then
        self.FieldAbilities[1] = Config
      elseif 1 == Config.ID then
        self.FieldAbilities[2] = Config
      else
        _SP.Logger.LogCfgError(TableType, Config.ID, "AbilityType", "No field ability slot configured for this ID")
      end
    else
      _SP.Logger.LogCfgError(TableType, Config.ID, "AbilityType", "Unknown exploration ability type")
    end
  end
  table.sort(self.GameplayAbilities, function(Left, Right)
    return Left.ID < Right.ID
  end)
end

function s_CSM_EAUI_ExplorationAbilityUI:TryExitSystem()
  self.HandleProxy:TryExitSystem()
end

function s_CSM_EAUI_ExplorationAbilityUI:OpenSkillDescription(Config)
  self.SkillDescriptionConfig = Config
  self.ViewModel:OpenWidget("UMG_ExplorationAbility_SkillDesc_Popup")
end

function s_CSM_EAUI_ExplorationAbilityUI:OnClear(waitingList)
end

function s_CSM_EAUI_ExplorationAbilityUI:OnUnInitialize()
  self.AbilityConfigs = nil
  self.FieldAbilities = nil
  self.GameplayAbilities = nil
  self.SkillDescriptionConfig = nil
end

return s_CSM_EAUI_ExplorationAbilityUI
