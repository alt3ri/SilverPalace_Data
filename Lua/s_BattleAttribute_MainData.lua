local s_BattleAttribute_MainData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SwitchState = UE.ESPGameMainLevelSwitchState

function s_BattleAttribute_MainData:OnConstruct()
  _SP.Logger.Log("============>s_BattleAttribute_MainData:OnConstruct")
  self.PlayerInitAttributes = {}
  self.bIsPlayerInitAttributesLoaded = false
  self.bIsDebugMode = false
  self.ElementAttributeInitInfo = {
    CharacterTemporaryLiquid = {}
  }
end

function s_BattleAttribute_MainData:OnInitialize()
  self.AttributesCollector = self:GetSubModuleOtherSystem("AttributesCollector")
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PDDModule then
    self:OnElementAttributeChange(PDDModule.SubSystems.TeamData:GetCurTeamTemporaryLiquid())
    self.TemporaryLiquidListenerBindID = PDDModule.SubSystems.TeamData:RegisterOnTemporary_Liquid_Pool_Change(self, self.OnElementAttributeChange)
    self.ActiveTeamCharacterChangeHandle = PDDModule.SubSystems.TeamData:RegisterOnActiveTeamCharacterChange(self, self.OnTeamChanged)
    local TeamCharacterList = PDDModule.SubSystems.TeamData:GetCurrentTeamCharacterIDs()
    if TeamCharacterList then
      self:OnTeamInfoPrepared(TeamCharacterList)
    else
      _SP.Logger.LogError("s_BattleAttribute_MainData:OnInitialize TeamCharacterList is nil")
    end
  else
    _SP.Logger.LogError("s_BattleAttribute_MainData:OnInitialize PlayerDetailDataModule is nil")
  end
end

function s_BattleAttribute_MainData:OnUnInitialize()
  local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PDDModule and self.ActiveTeamCharacterChangeHandle then
    PDDModule.SubSystems.TeamData:UnRegisterOnActiveTeamCharacterChange(self.ActiveTeamCharacterChangeHandle)
  end
  if PDDModule and self.TemporaryLiquidListenerBindID then
    PDDModule.SubSystems.TeamData:UnRegisterOnTemporary_Liquid_Pool_Change(self.TemporaryLiquidListenerBindID)
  end
  self.PlayerInitAttributes = nil
  self.bIsPlayerInitAttributesLoaded = false
end

function s_BattleAttribute_MainData:_GetPawnIDByCharacterID(CharacterPawnIDTable, character_id)
  local pawn_id = CharacterPawnIDTable[character_id] and CharacterPawnIDTable[character_id].PawnID or nil
  return pawn_id
end

function s_BattleAttribute_MainData:OnTeamInfoPrepared(teamInfo)
  local CharacterAttributes = self.AttributesCollector:CollectCharactersAttributes(teamInfo)
  local t_PlayerInitAttributes = {}
  for slot_idx, instID in pairs(teamInfo) do
    if 0 ~= instID then
      local teamIdx = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData:GetCurrentCharacterSlotToIndex(slot_idx)
      local CharacterInfoList = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule:GetCharacterData(instID)
      if CharacterInfoList then
        local CharacterData = {}
        CharacterData.inst_id = instID
        CharacterData.character_id = CharacterInfoList.character_id
        t_PlayerInitAttributes[#t_PlayerInitAttributes + 1] = CharacterData
        t_PlayerInitAttributes[teamIdx].Level = CharacterInfoList.level
        t_PlayerInitAttributes[teamIdx].skillGrowthData = CharacterAttributes[instID].skillGrowthData
        t_PlayerInitAttributes[teamIdx].InitDatas = {}
        for k, v in pairs(CharacterAttributes[instID].battleAttributeData) do
          t_PlayerInitAttributes[teamIdx].InitDatas[k] = {}
          t_PlayerInitAttributes[teamIdx].InitDatas[k].AttributeType = v.Attr_Enum
          t_PlayerInitAttributes[teamIdx].InitDatas[k].InitValue = v.BaseValue_NoRatio
          t_PlayerInitAttributes[teamIdx].InitDatas[k].ModValue_Add = v.ExtraValue_Add_NoRatio
          t_PlayerInitAttributes[teamIdx].InitDatas[k].ModValue_Multi = v.ExtraValue_Multi_NoRatio
        end
      end
    end
  end
  self:OnTeamInfoLoaded(t_PlayerInitAttributes)
  if self.WaitingEnterMapMsgHandle ~= nil then
    self.WaitingEnterMapMsgHandle:OnWaitingOver()
    self.WaitingEnterMapMsgHandle = nil
  end
end

function s_BattleAttribute_MainData:OnTeamInfoLoaded(InPlayerInitAttributes)
  self.bIsPlayerInitAttributesLoaded = true
  self.PlayerInitAttributes = InPlayerInitAttributes
  self:OnReadyToCreateCharacters()
end

function s_BattleAttribute_MainData:OnReadyToCreateCharacters()
  self:CreatePlayerList(self.PlayerInitAttributes)
end

function s_BattleAttribute_MainData:OnPlayerAttributeUpdate(InCharacterID, InAttributeID, InNewValue, InBaseValue)
  local InsideAttribute_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_InsideAttributeTable)
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  local pawn_id_for_update = self:_GetPawnIDByCharacterID(CharacterPawnIDTable, InCharacterID)
  if InsideAttribute_table[InAttributeID] and nil ~= pawn_id_for_update then
    local AttributeOverrideData = {}
    AttributeOverrideData.PawnID = pawn_id_for_update
    AttributeOverrideData.CharacterID = InCharacterID
    AttributeOverrideData.AttributeType = InsideAttribute_table[InAttributeID].Attr_Enum
    AttributeOverrideData.BaseValue = InBaseValue
    AttributeOverrideData.BaseValue_Extra = InNewValue
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if RoleManager then
      RoleManager:UpdateCharacterAttribute(AttributeOverrideData)
    else
      _SP.Logger.LogWarn("s_BattleAttribute_MainData:CreatePlayerList RoleManager is nil")
    end
  end
end

function s_BattleAttribute_MainData:CreatePlayerList(InCharacterInit_table)
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if not CharacterPawnIDTable then
    return false
  end
  local t_CharacterInitList = {}
  for teamIdx, t_attributedata_table in pairs(InCharacterInit_table) do
    local inst_id = t_attributedata_table.inst_id
    local t_character_id = t_attributedata_table.character_id
    local pawn_id = self:_GetPawnIDByCharacterID(CharacterPawnIDTable, t_character_id)
    if nil ~= pawn_id then
      local CharacterInit = {}
      CharacterInit.InstID = inst_id
      CharacterInit.PawnID = pawn_id
      CharacterInit.CharacterID = t_character_id
      CharacterInit.Level = t_attributedata_table.Level
      CharacterInit.InitDatas = t_attributedata_table.InitDatas
      CharacterInit.skillGrowthData = t_attributedata_table.skillGrowthData
      table.insert(t_CharacterInitList, CharacterInit)
    end
  end
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if RoleManager then
    RoleManager:CreateCharacterList(t_CharacterInitList, self.ElementAttributeInitInfo)
  else
    _SP.Logger.LogWarn("s_BattleAttribute_MainData:CreatePlayerList RoleManager is nil")
  end
end

function s_BattleAttribute_MainData:OnTeamChanged()
  local TeamCharacterList = {}
  TeamCharacterList = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData:GetCurrentTeamCharacterIDs()
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  local CharacterInfoList = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GetCharacterList()
  local CharacterAttributes = self.AttributesCollector:CollectCharactersAttributes(TeamCharacterList)
  if CharacterAttributes then
    local t_PlayerInitAttributes = {}
    local LocalCharacterIdx = 0
    for slot_idx, inst_id in pairs(TeamCharacterList) do
      if 0 ~= inst_id then
        LocalCharacterIdx = LocalCharacterIdx + 1
        local teamIdx = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.TeamData:GetCurrentCharacterSlotToIndex(slot_idx)
        if nil == teamIdx then
          _SP.Logger.LogWarn(string.format("s_BattleAttribute_MainData:OnTeamChanged SlotToIndex is nil, slot = %s, inst_id = %s, fallback = %d", tostring(slot_idx), tostring(inst_id), LocalCharacterIdx))
          teamIdx = LocalCharacterIdx
        end
        if CharacterAttributes[inst_id] then
          local Attributes = CharacterAttributes[inst_id].battleAttributeData
          t_PlayerInitAttributes[teamIdx] = {}
          t_PlayerInitAttributes[teamIdx].inst_id = inst_id
          local t_CharacterInfo = PlayerDetailDataModule:GetCharacterData(inst_id)
          if t_CharacterInfo then
            t_PlayerInitAttributes[teamIdx].character_id = t_CharacterInfo.character_id
            t_PlayerInitAttributes[teamIdx].Level = t_CharacterInfo.level
            t_PlayerInitAttributes[teamIdx].skillGrowthData = CharacterAttributes[inst_id].skillGrowthData
            if nil == t_PlayerInitAttributes[teamIdx].InitDatas then
              t_PlayerInitAttributes[teamIdx].InitDatas = {}
            end
          end
          if Attributes then
            for k, v in pairs(Attributes) do
              local t_AttributeInfo = t_PlayerInitAttributes[teamIdx]
              if nil == t_AttributeInfo then
                t_PlayerInitAttributes[teamIdx] = {}
              end
              if nil == t_PlayerInitAttributes[teamIdx].InitDatas then
                t_PlayerInitAttributes[teamIdx].InitDatas = {}
              end
              if nil == t_PlayerInitAttributes[teamIdx].InitDatas[k] then
                t_PlayerInitAttributes[teamIdx].InitDatas[k] = {}
              end
              t_PlayerInitAttributes[teamIdx].InitDatas[k].AttributeType = v.Attr_Enum
              t_PlayerInitAttributes[teamIdx].InitDatas[k].InitValue = v.BaseValue_NoRatio
              t_PlayerInitAttributes[teamIdx].InitDatas[k].ModValue_Add = v.ExtraValue_Add_NoRatio
              t_PlayerInitAttributes[teamIdx].InitDatas[k].ModValue_Multi = v.ExtraValue_Multi_NoRatio
            end
          end
        end
      end
    end
    local t_CharacterInitList = {}
    local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
    if not CharacterPawnIDTable then
      return false
    end
    for teamIdx, t_attributedata_table in pairs(t_PlayerInitAttributes) do
      local t_character_id = t_attributedata_table.character_id
      local pawn_id = self:_GetPawnIDByCharacterID(CharacterPawnIDTable, t_character_id)
      if nil ~= pawn_id then
        local CharacterInit = {}
        CharacterInit.InstID = t_attributedata_table.inst_id
        CharacterInit.PawnID = pawn_id
        CharacterInit.CharacterID = t_character_id
        CharacterInit.Level = t_attributedata_table.Level
        CharacterInit.InitDatas = t_attributedata_table.InitDatas
        CharacterInit.skillGrowthData = t_attributedata_table.skillGrowthData
        table.insert(t_CharacterInitList, CharacterInit)
      end
    end
    self.ParentSubModule.MainModule.SubModules.RoleManager.SubSystems.CharacterOperatorSystem:ChangeCharacterTeam(t_CharacterInitList)
  end
end

function s_BattleAttribute_MainData:GetElementAttributeData()
  return self.ElementAttributeInitInfo
end

function s_BattleAttribute_MainData:GetPlayerOverrideAttributeList(In_InstID)
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if not CharacterPawnIDTable then
    return false
  end
  local CharacterInit = {}
  local CharacterInfoList = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GetCharacterList()
  local CharacterAttributes = self.AttributesCollector:CollectCharactersAttributes({In_InstID})
  if CharacterAttributes then
    local t_PlayerInitAttributes = {}
    if nil ~= CharacterInfoList[In_InstID] and nil ~= CharacterAttributes[In_InstID] then
      local Attributes = CharacterAttributes[In_InstID].battleAttributeData
      t_PlayerInitAttributes = {}
      t_PlayerInitAttributes.inst_id = In_InstID
      t_PlayerInitAttributes.character_id = CharacterInfoList[In_InstID].character_id
      t_PlayerInitAttributes.Level = CharacterInfoList[In_InstID].level
      if nil == t_PlayerInitAttributes.InitDatas then
        t_PlayerInitAttributes.InitDatas = {}
      end
      for k, v in pairs(Attributes) do
        t_PlayerInitAttributes.InitDatas[k] = {}
        t_PlayerInitAttributes.InitDatas[k].AttributeType = v.Attr_Enum
        t_PlayerInitAttributes.InitDatas[k].InitValue = v.BaseValue_NoRatio
        t_PlayerInitAttributes.InitDatas[k].ModValue_Add = v.ExtraValue_Add_NoRatio
        t_PlayerInitAttributes.InitDatas[k].ModValue_Multi = v.ExtraValue_Multi_NoRatio
      end
      local override_pawn_id = self:_GetPawnIDByCharacterID(CharacterPawnIDTable, t_PlayerInitAttributes.character_id)
      if nil ~= override_pawn_id then
        CharacterInit.InstID = In_InstID
        CharacterInit.PawnID = override_pawn_id
        CharacterInit.CharacterID = t_PlayerInitAttributes.character_id
        CharacterInit.Level = t_PlayerInitAttributes.Level
        CharacterInit.InitDatas = t_PlayerInitAttributes.InitDatas
        CharacterInit.skillGrowthData = CharacterAttributes[In_InstID].skillGrowthData
      end
    end
  end
  return CharacterInit
end

function s_BattleAttribute_MainData:GetPlayerOverrideAttributeList_Part(In_InstID, InAttributeTypeList)
  local CharacterPawnIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable)
  if not CharacterPawnIDTable then
    return false
  end
  local CharacterOverride = {}
  local CharacterInfoList = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule.SubSystems.CharacterData:GetCharacterList()
  local CharacterAttributes = self.AttributesCollector:CollectCharactersAttributes({In_InstID})
  if nil ~= CharacterInfoList[In_InstID] and nil ~= CharacterAttributes then
    local t_PlayerInitAttributes = {}
    if CharacterAttributes[In_InstID] then
      local Attributes = CharacterAttributes[In_InstID].battleAttributeData
      t_PlayerInitAttributes = {}
      t_PlayerInitAttributes.inst_id = In_InstID
      t_PlayerInitAttributes.character_id = CharacterInfoList[In_InstID].character_id
      t_PlayerInitAttributes.Level = CharacterInfoList[In_InstID].level
      if nil == t_PlayerInitAttributes.InitDatas then
        t_PlayerInitAttributes.InitDatas = {}
      end
      for k, AttrType in pairs(InAttributeTypeList) do
        local AttributeValue = Attributes[AttrType]
        if nil == AttributeValue then
        else
          t_PlayerInitAttributes.InitDatas[AttrType] = {}
          t_PlayerInitAttributes.InitDatas[AttrType].AttributeType = AttributeValue.Attr_Enum
          t_PlayerInitAttributes.InitDatas[AttrType].InitValue = AttributeValue.BaseValue_NoRatio
          t_PlayerInitAttributes.InitDatas[AttrType].ModValue_Add = AttributeValue.ExtraValue_Add_NoRatio
          t_PlayerInitAttributes.InitDatas[AttrType].ModValue_Multi = AttributeValue.ExtraValue_Multi_NoRatio
        end
      end
      local part_pawn_id = self:_GetPawnIDByCharacterID(CharacterPawnIDTable, t_PlayerInitAttributes.character_id)
      if nil ~= part_pawn_id then
        CharacterOverride.InstID = In_InstID
        CharacterOverride.PawnID = part_pawn_id
        CharacterOverride.CharacterID = t_PlayerInitAttributes.character_id
        CharacterOverride.Level = t_PlayerInitAttributes.Level
        CharacterOverride.InitDatas = t_PlayerInitAttributes.InitDatas
        CharacterOverride.skillGrowthData = CharacterAttributes[In_InstID].skillGrowthData
      end
    end
  end
  return CharacterOverride
end

function s_BattleAttribute_MainData:GetMonsterInitAttributeList(InMonsterAttributeMetaDatas)
  local MonsterBattleAttributeInit_table = {}
  local InsideAttribute_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_InsideAttributeTable)
  for t_ID, t_InsideAttribute in pairs(InsideAttribute_table) do
    local InitData = {}
    InitData.AttributeType = t_InsideAttribute.Attr_Enum
    InitData.MinValue = t_InsideAttribute.Minimum
    InitData.MaxValue = t_InsideAttribute.Maximum
    InitData.ModValue_Multi = 1
    InitData.bIsPermyriadValue = t_InsideAttribute.Allow_Permyriad
    InitData.FormulaType = 1
    local BaseAttributeInfo = {BaseValue = 0, BaseValue_Extra = 0}
    if InMonsterAttributeMetaDatas[t_ID] then
      BaseAttributeInfo = InMonsterAttributeMetaDatas[t_ID]
    end
    if BaseAttributeInfo then
      if 1 == t_InsideAttribute.CharacterAttributeStatFormulaEnumeration or 2 == t_InsideAttribute.CharacterAttributeStatFormulaEnumeration then
        InitData.InitValue = BaseAttributeInfo.BaseValue
        InitData.ModValue_Add = 0
        InitData.ModValue_Multi = 1
        InitData.CurrentValue = BaseAttributeInfo.BaseValue
      end
      if 3 == t_InsideAttribute.CharacterAttributeStatFormulaEnumeration then
        InitData.InitValue = BaseAttributeInfo.BaseValue
        InitData.ModValue_Add = 0
        InitData.ModValue_Multi = 1
        InitData.CurrentValue = BaseAttributeInfo.BaseValue
      end
      if 4 == t_InsideAttribute.CharacterAttributeStatFormulaEnumeration then
        InitData.InitValue = BaseAttributeInfo.BaseValue
        InitData.ModValue_Add = 0
        InitData.ModValue_Multi = 1
        InitData.CurrentValue = BaseAttributeInfo.BaseValue
        InitData.FormulaType = 0
      end
      if 5 == t_InsideAttribute.CharacterAttributeStatFormulaEnumeration then
        InitData.InitValue = BaseAttributeInfo.BaseValue
        InitData.ModValue_Add = 0
        InitData.ModValue_Multi = 1
        InitData.CurrentValue = BaseAttributeInfo.BaseValue
        InitData.FormulaType = 2
      end
      InitData.ModValue_Multi = InitData.ModValue_Multi * 10000
      if not InitData.bIsPermyriadValue then
        InitData.InitValue = InitData.InitValue * 10000
        InitData.ModValue_Add = InitData.ModValue_Add * 10000
        InitData.MinValue = InitData.MinValue * 10000
        InitData.MaxValue = InitData.MaxValue * 10000
      end
      table.insert(MonsterBattleAttributeInit_table, InitData)
    end
  end
  return MonsterBattleAttributeInit_table
end

function s_BattleAttribute_MainData:OnElementAttributeChange(character_temporary_liquid)
  if character_temporary_liquid then
    self.ElementAttributeInitInfo.CharacterTemporaryLiquid = character_temporary_liquid
  end
  self.ParentSubModule.MainModule.SubModules.RoleManager:UpdateElementInfo()
end

function s_BattleAttribute_MainData:OnLeaveBattle(InElementAttributeInfo)
  self.ElementAttributeInitInfo = InElementAttributeInfo
end

function s_BattleAttribute_MainData:SetDebugMode()
  self.bIsDebugMode = true
end

function s_BattleAttribute_MainData:SetCharacterPermanentLiquidPercentage_Internal(inst_id, PERMANENT_LIQUID_Percentage)
  local attributeTypeList = {
    _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID,
    _SP.DataManager.DataEnumTypeConfig.Attr_Enum.PERMANENT_LIQUID_MAX
  }
  local attributeInitData = self:GetPlayerOverrideAttributeList_Part(inst_id, attributeTypeList)
  local InitDatas = {}
  for _, attribute in pairs(attributeInitData.InitDatas) do
    InitDatas[#InitDatas + 1] = attribute
  end
  attributeInitData.InitDatas = InitDatas
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if RoleManager then
    RoleManager:InitSingleCharacterAttribute(attributeInitData)
  else
    _SP.Logger.LogWarn("s_BattleAttribute_MainData:CreatePlayerList RoleManager is nil")
  end
end

function s_BattleAttribute_MainData:SetCharacterHPPercentage_Internal(inst_id, HP_Percentage)
  local attributeTypeList = {
    _SP.DataManager.DataEnumTypeConfig.Attr_Enum.HP,
    _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP
  }
  local attributeInitData = self:GetPlayerOverrideAttributeList_Part(inst_id, attributeTypeList)
  local InitDatas = {}
  for _, attribute in pairs(attributeInitData.InitDatas) do
    InitDatas[#InitDatas + 1] = attribute
  end
  attributeInitData.InitDatas = InitDatas
  local RoleManager = self:GetOtherSubModule("RoleManager")
  if RoleManager then
    RoleManager:InitSingleCharacterAttribute(attributeInitData)
  else
    _SP.Logger.LogWarn("s_BattleAttribute_MainData:CreatePlayerList RoleManager is nil")
  end
end

return s_BattleAttribute_MainData
