local s_CSM_BTI_BattleTutorialInfoDataSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BTI_BattleTutorialInfoDataSystem:OnConstruct(waitingList)
  self.BattleMonsterSubModule = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  self.BattleFieldSubModule = self.ParentSubModule:GetOtherSubModule("BattleFieldSubModule")
  if self.BattleFieldSubModule then
    self.OnBattleFieldStartRegisterID = self.BattleFieldSubModule:RegisterOnStartBattleField(self, self.OnBattleFieldStart)
  end
  self.PlayerTutorialTableNameByCharacterID = {}
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:OnInitialize(waitingList)
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:OnActive()
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:OnClear(waitingList)
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:OnUnInitialize()
  if self.OnBattleFieldStartRegisterID then
    self.BattleFieldSubModule:UnregisterOnStartBattleField(self.OnBattleFieldStartRegisterID)
  end
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetPlayerDetailModule()
  if self.PlayerDetailModule == nil then
    self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  end
  return self.PlayerDetailModule
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetCharacterDataSystem()
  if self.CharacterDataSystem ~= nil then
    return self.CharacterDataSystem
  end
  local PlayerDetail = self:GetPlayerDetailModule()
  if nil == PlayerDetail then
    if not self.ElementTeamMissingLogged then
      self.ElementTeamMissingLogged = true
      _SP.Logger.LogWarn("s_CSM_BTI_BattleTutorialInfoDataSystem:GetCharacterDataSystem PlayerDetailDataModule nil")
    end
    return nil
  end
  self.CharacterDataSystem = PlayerDetail:GetSubModuleSystem("CharacterData")
  return self.CharacterDataSystem
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetHandBookSystem()
  local HandBookModule = self:GetOtherSubModule("UIGraphicHandBook")
  return HandBookModule and HandBookModule:GetSubModuleSystem("HandBook") or nil
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:OnBattleFieldStart()
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:IsCurrentBattleFieldDisableAdaptive()
  local BattleFieldSubModule = self:GetOtherSubModule("BattleFieldModule")
  if not BattleFieldSubModule then
    return false
  end
  local BattleFieldID = BattleFieldSubModule:GetCurrentBattleFieldID()
  if not BattleFieldID then
    return false
  end
  local BattleFieldTableConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleFieldSystemTable, BattleFieldID)
  return BattleFieldTableConfig and BattleFieldTableConfig.DisableModernMode or false
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:IsAdaptiveSystemEnable()
  local BattleCommonSubModule = self:GetOtherSubModule("BattleCommon")
  if not BattleCommonSubModule then
    return false
  end
  local AdaptiveDifficultySystem = BattleCommonSubModule:GetAdaptiveDifficultySystem()
  if not AdaptiveDifficultySystem then
    return false
  end
  return AdaptiveDifficultySystem:IsSystemEnabled()
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetCurrentAbyssBuffDescTransId()
  local DungeonUIDispatcherModule = self:GetOtherSubModule("DungeonUIDispatcher")
  if not DungeonUIDispatcherModule then
    return nil
  end
  local CurLayerID = DungeonUIDispatcherModule:GetCurAbyssLayerID()
  if CurLayerID then
    local DungeonsTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AbyssLayerTable, CurLayerID)
    if not DungeonsTableInfo then
      _SP.Logger.LogFormat("s_CSM_BTI_BattleTutorialInfoDataSystem:GetCurrentAbyssBuffDesc - AbyssLayer=%s is missing in P_AbyssLayerTable", tostring(CurLayerID))
      return nil
    end
    return DungeonsTableInfo.BuffDesc
  end
  return nil
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetCurrentBattleMonsterInfoList()
  local MonsterInfoDataList = {}
  if self.BattleMonsterSubModule then
    local AllBattleMonsterInstanceIDs = UE.USPBattleFieldSystem.GetCurrentBattleFieldAllMonsterInstID_CPP(_SP.GetWorld())
    if nil ~= AllBattleMonsterInstanceIDs then
      for _, MonsterInstanceId in pairs(AllBattleMonsterInstanceIDs) do
        local MonsterInfo = self.BattleMonsterSubModule:GetMonsterInfoByInstanceID(MonsterInstanceId)
        if MonsterInfo then
          MonsterInfoDataList[#MonsterInfoDataList + 1] = {Row = MonsterInfo, InstanceID = MonsterInstanceId}
        end
      end
    end
  end
  return MonsterInfoDataList
end

local function AsElementId(Value)
  if type(Value) == "string" then
    Value = tonumber(Value)
  end
  if type(Value) == "number" and Value > 0 then
    return Value
  end
  return nil
end

local function DescribeResistance(Resistance)
  if nil == Resistance then
    return "nil"
  end
  if type(Resistance) ~= "table" then
    return type(Resistance) .. ":" .. tostring(Resistance)
  end
  local Parts = {}
  local Count = 0
  for Key, Value in pairs(Resistance) do
    Count = Count + 1
    if Count <= 4 then
      Parts[#Parts + 1] = tostring(Key) .. "=" .. tostring(Value)
    end
  end
  if 0 == Count then
    return "empty"
  end
  return table.concat(Parts, ",")
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:ReadMonsterElementType(Resistance)
  local Direct = AsElementId(Resistance)
  if Direct then
    return Direct
  end
  if type(Resistance) ~= "table" then
    return nil
  end
  local Indexed = AsElementId(Resistance[1]) or AsElementId(Resistance[0]) or AsElementId(Resistance["1"])
  if Indexed then
    return Indexed
  end
  for _, Value in pairs(Resistance) do
    local ElementType = AsElementId(Value)
    if ElementType then
      return ElementType
    end
  end
  return nil
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetCharacterElementIconPath(CharacterID)
  local PlayerDetail = self:GetPlayerDetailModule()
  if not PlayerDetail or not PlayerDetail.GetCharacterElementFromTable then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo role element empty id=%s element=%s", tostring(CharacterID), tostring(nil))
    return nil
  end
  local ElementType = PlayerDetail:GetCharacterElementFromTable(CharacterID)
  if type(ElementType) ~= "number" then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo role element empty id=%s element=%s", tostring(CharacterID), tostring(ElementType))
    return nil
  end
  if ElementType <= 0 then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo role element empty id=%s element=%s", tostring(CharacterID), tostring(ElementType))
    return nil
  end
  local ElementRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementType)
  local IconPath = ElementRow and ElementRow.ElementIconColor
  if type(IconPath) ~= "string" or "" == IconPath then
    IconPath = ElementRow and ElementRow.BigElementIcon
  end
  if type(IconPath) ~= "string" or "" == IconPath then
    IconPath = ElementRow and ElementRow.ElementIcon
  end
  if type(IconPath) ~= "string" or "" == IconPath then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo role element no icon id=%s element=%s", tostring(CharacterID), tostring(ElementType))
    return nil
  end
  return IconPath
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetMonsterElementIconPath(Row, bQuiet)
  local Resistance = Row and Row.ElementResistance
  local ElementType = self:ReadMonsterElementType(Resistance)
  if nil == ElementType then
    if not bQuiet then
      _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy element empty id=%s resistance=%s", tostring(Row and Row.ID), DescribeResistance(Resistance))
    end
    return nil
  end
  local ElementRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementType)
  local IconPath = ElementRow and ElementRow.ElementIconColor
  if type(IconPath) ~= "string" or "" == IconPath then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo enemy element no icon id=%s element=%s", tostring(Row and Row.ID), tostring(ElementType))
    return nil
  end
  return IconPath
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetCurrentBattleMonsterDisplayList()
  local Result = {}
  local RawList = self:GetCurrentBattleMonsterInfoList()
  if nil == RawList then
    return Result
  end
  local BattleMonster = self.BattleMonsterSubModule
  for Index = 1, #RawList do
    local Entry = RawList[Index]
    local Row = Entry and Entry.Row
    if Row then
      local IconPath
      if BattleMonster and Row.IconID and 0 ~= Row.IconID then
        IconPath = BattleMonster:GetMonsterIconPathByIconID(Row.IconID)
      end
      local Level
      if BattleMonster and BattleMonster.GetBattleMonsterFinalLevel and nil ~= Entry.InstanceID then
        local FinalLevel = BattleMonster:GetBattleMonsterFinalLevel(Entry.InstanceID)
        if type(FinalLevel) == "number" and FinalLevel > 0 then
          Level = math.floor(FinalLevel)
        end
      end
      Result[#Result + 1] = {
        Name = Row.Name,
        Desc = Row.Desc,
        IconPath = IconPath,
        ElementIconPath = self:GetMonsterElementIconPath(Row),
        Level = Level
      }
    end
  end
  return Result
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:BuildMockEnemyInfoList()
  local Result = {}
  local MonsterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable)
  if nil == MonsterTable then
    _SP.Logger.LogWarn("[MOCK] BattleTutorialInfo C_MonsterInfoTable nil")
    return Result
  end
  local WithElement = {}
  local WithoutElement = {}
  for Id, Row in pairs(MonsterTable) do
    if type(Id) == "number" and Row and "number" == type(Row.Name) and Row.Name > 0 then
      if self:GetMonsterElementIconPath(Row, true) then
        WithElement[#WithElement + 1] = Id
      else
        WithoutElement[#WithoutElement + 1] = Id
      end
    end
  end
  table.sort(WithElement)
  table.sort(WithoutElement)
  local IdList = {}
  for Index = 1, #WithElement do
    IdList[#IdList + 1] = WithElement[Index]
  end
  for Index = 1, #WithoutElement do
    IdList[#IdList + 1] = WithoutElement[Index]
  end
  local BattleMonster = self.BattleMonsterSubModule
  local MockCount = math.min(3, #IdList)
  for Index = 1, MockCount do
    local Row = MonsterTable[IdList[Index]]
    local IconPath
    if BattleMonster and Row.IconID and 0 ~= Row.IconID then
      IconPath = BattleMonster:GetMonsterIconPathByIconID(Row.IconID)
    end
    Result[#Result + 1] = {
      Name = Row.Name,
      Desc = Row.Desc,
      IconPath = IconPath,
      ElementIconPath = self:GetMonsterElementIconPath(Row)
    }
  end
  _SP.Logger.LogFormat("[MOCK] BattleTutorialInfo enemy list rows=%s elementRows=%s", tostring(#Result), tostring(#WithElement))
  return Result
end

local function CompareMoveStep(Left, Right)
  return (Left.StepID or 0) < (Right.StepID or 0)
end

local function CompareMoveGroup(Left, Right)
  return (Left.GuideGroupID or 0) < (Right.GuideGroupID or 0)
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:MatchSkillIcon(SkillName, CharacterName)
  if not SkillName or 0 == SkillName then
    return "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/Munin/icon_Skill_Munin_Attack01.icon_Skill_Munin_Attack01"
  end
  local commonIconPath = self.ParentSubModule.SubModuleConfig.CommonIconPath
  if commonIconPath and commonIconPath[SkillName] then
    return commonIconPath[SkillName]
  end
  if type(CharacterName) ~= "string" or "" == CharacterName then
    _SP.Logger.Log("s_CSM_BTI_BattleTutorialInfoDataSystem:MatchSkillIcon CharacterName nil")
    return "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/Munin/icon_Skill_Munin_Attack01.icon_Skill_Munin_Attack01"
  end
  return table.concat({
    "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/",
    CharacterName,
    "/icon_Skill_",
    CharacterName,
    "_",
    SkillName,
    ".icon_Skill_",
    CharacterName,
    "_",
    SkillName
  })
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetCharacterCommandGroupData(CharacterID)
  if next(self.PlayerTutorialTableNameByCharacterID) == nil then
    local PlayerTutorialSystemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PlayerTutorialSystem)
    for _, Config in pairs(PlayerTutorialSystemTable or {}) do
      self.PlayerTutorialTableNameByCharacterID[Config.CharacterID] = {
        TutorialGroupCfgName = Config.TutorialGroupCfgName,
        TutorialStepCfgName = Config.TutorialStepCfgName
      }
    end
  end
  if not self.PlayerTutorialTableNameByCharacterID[CharacterID] then
    return nil
  end
  local TutorialGroupCfgName = self.PlayerTutorialTableNameByCharacterID[CharacterID].TutorialGroupCfgName
  local TutorialStepCfgName = self.PlayerTutorialTableNameByCharacterID[CharacterID].TutorialStepCfgName
  local TutorialGroupCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[TutorialGroupCfgName])
  local TutorialStepCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[TutorialStepCfgName])
  if not TutorialGroupCfg or not TutorialStepCfg then
    return nil
  end
  local CharacterNameIcon = ""
  local PlayerDetailSubModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailSubModule then
    local MaleMainCharacterID = PlayerDetailSubModule:GetMainCharacterID_Male()
    if CharacterID == MaleMainCharacterID then
      local FemaleMainCharacterID = PlayerDetailSubModule:GetMainCharacterID_Female()
      CharacterNameIcon = PlayerDetailSubModule:GetCharacterNameIconFromTable(FemaleMainCharacterID)
    else
      CharacterNameIcon = PlayerDetailSubModule:GetCharacterNameIconFromTable(CharacterID)
    end
  end
  local CommandGroup = {}
  for _, StepCfg in pairs(TutorialStepCfg) do
    local GroupSteps = CommandGroup[StepCfg.GuideGroupID]
    if nil == GroupSteps then
      GroupSteps = {}
      local GroupRow = TutorialGroupCfg[StepCfg.GuideGroupID]
      GroupSteps.QuestPanelTitleID = GroupRow and GroupRow.QuestPanelTitleID or nil
      GroupSteps.QuestPanelContentID = GroupRow and GroupRow.QuestPanelContentID or nil
      CommandGroup[StepCfg.GuideGroupID] = GroupSteps
    end
    local SkillIconPath = self:MatchSkillIcon(StepCfg.SkillIcon, CharacterNameIcon)
    GroupSteps[#GroupSteps + 1] = {
      StepID = StepCfg.ID,
      SkillIconPath = SkillIconPath,
      InputType = StepCfg.InputType,
      InputLogicKey = StepCfg.LogicKey,
      CommandIcon = StepCfg.CommandIcon,
      BottomCommandDesc = StepCfg.BottomCommandDesc,
      TopCommandDesc = StepCfg.TopCommandDesc
    }
  end
  return CommandGroup
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetCharacterMoveList(CharacterID)
  local RawGroup = self:GetCharacterCommandGroupData(CharacterID)
  if nil == RawGroup then
    return nil
  end
  local GroupList = {}
  for GuideGroupID, StepList in pairs(RawGroup) do
    local Steps = {}
    if StepList then
      for Index = 1, #StepList do
        local Step = StepList[Index]
        if Step then
          Steps[#Steps + 1] = {
            StepID = Step.StepID,
            SkillIconPath = Step.SkillIconPath,
            InputType = Step.InputType,
            InputLogicKey = Step.InputLogicKey,
            CommandIcon = Step.CommandIcon,
            BottomCommandDesc = Step.BottomCommandDesc,
            TopCommandDesc = Step.TopCommandDesc
          }
        end
      end
      table.sort(Steps, CompareMoveStep)
      GroupList[#GroupList + 1] = {
        GuideGroupID = GuideGroupID,
        QuestPanelTitleID = StepList.QuestPanelTitleID,
        QuestPanelContentID = StepList.QuestPanelContentID,
        StepList = Steps
      }
    end
  end
  table.sort(GroupList, CompareMoveGroup)
  return GroupList
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetTeamMoveCharacters()
  local Result = {}
  local PlayerDetail = self:GetPlayerDetailModule()
  local CharacterIDs
  if PlayerDetail and PlayerDetail.GetCurrentTeamCharacterCIDsConst then
    CharacterIDs = PlayerDetail:GetCurrentTeamCharacterCIDsConst()
  end
  if nil == CharacterIDs then
    _SP.Logger.LogWarn("s_CSM_BTI_BattleTutorialInfoDataSystem:GetTeamMoveCharacters team character ids nil")
    return Result
  end
  local SlotCount = 4
  for SlotIndex = 1, SlotCount do
    local CharacterID = CharacterIDs[SlotIndex]
    if type(CharacterID) == "number" and CharacterID > 0 then
      local RawGroup = self:GetCharacterCommandGroupData(CharacterID)
      if RawGroup then
        local ClientRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
        local IconPath
        if PlayerDetail.GetCharacterHeadIconFromTable then
          IconPath = PlayerDetail:GetCharacterHeadIconFromTable(CharacterID)
        end
        local RareType
        if PlayerDetail.GetCharacterRareFromTable then
          RareType = PlayerDetail:GetCharacterRareFromTable(CharacterID)
        end
        local CornerTagID, OverrideIconPath
        local SourceEnum = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource
        if SourceEnum and PlayerDetail.GetCharacterDataByTID then
          local TrialData = PlayerDetail:GetCharacterDataByTID(CharacterID, SourceEnum.Trial, true)
          if TrialData and TrialData.GetTempDataTag then
            CornerTagID = TrialData:GetTempDataTag()
          end
          local OverrideData = PlayerDetail:GetCharacterDataByTID(CharacterID, SourceEnum.Override, true)
          if OverrideData and OverrideData.GetOverrideDataIcon then
            OverrideIconPath = OverrideData:GetOverrideDataIcon()
          end
        end
        Result[SlotIndex] = {
          CharacterID = CharacterID,
          Name = ClientRow and ClientRow.Name or nil,
          IconPath = IconPath,
          ElementIconPath = self:GetCharacterElementIconPath(CharacterID),
          RareType = RareType,
          CornerTagID = CornerTagID,
          OverrideIconPath = OverrideIconPath
        }
      else
        _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo team character skip id=%s no command config", tostring(CharacterID))
      end
    end
  end
  local IdText = {}
  for SlotIndex = 1, SlotCount do
    local Info = Result[SlotIndex]
    if Info then
      IdText[#IdText + 1] = string.format("slot=%s id=%s rare=%s tag=%s override=%s element=%s", tostring(SlotIndex), tostring(Info.CharacterID), tostring(Info.RareType), tostring(Info.CornerTagID), tostring(Info.OverrideIconPath), tostring(Info.ElementIconPath))
    end
  end
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo team move characters count=%s ids=%s", tostring(#IdText), table.concat(IdText, ","))
  return Result
end

local function CompareElementInfo(Left, Right)
  if Left.Active == Right.Active then
    return Left.Priority < Right.Priority
  end
  return Left.Active
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:GetCurrentTeamInstIDList()
  local PlayerDetail = self:GetPlayerDetailModule()
  if nil == PlayerDetail or nil == PlayerDetail.GetCurrentTeamInstIDList then
    return nil
  end
  return PlayerDetail:GetCurrentTeamInstIDList()
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:BuildElementList()
  local ElementList = {}
  local ElementEnum = _SP.DataManager.DataEnumTypeConfig.ElementType
  if nil == ElementEnum then
    _SP.Logger.LogWarn("s_CSM_BTI_BattleTutorialInfoDataSystem:BuildElementList ElementType nil")
    return ElementList
  end
  local ByPriority = {}
  for _, Priority in pairs(ElementEnum) do
    if type(Priority) == "number" and Priority > 0 then
      ByPriority[Priority] = {Priority = Priority, Active = false}
    end
  end
  local PlayerDetail = self:GetPlayerDetailModule()
  local CharacterIDs
  if PlayerDetail and PlayerDetail.GetCurrentTeamCharacterCIDsConst then
    CharacterIDs = PlayerDetail:GetCurrentTeamCharacterCIDsConst()
  end
  local CharacterData = self:GetCharacterDataSystem()
  if CharacterData and CharacterIDs and CharacterData.GetCharacterElementFromTable then
    for _, CharacterID in pairs(CharacterIDs) do
      if type(CharacterID) == "number" and CharacterID > 0 then
        local ElementType = CharacterData:GetCharacterElementFromTable(CharacterID)
        local Info = ElementType and ByPriority[ElementType]
        if Info then
          Info.Active = true
        end
        _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo element character id=%s element=%s", tostring(CharacterID), tostring(ElementType))
      end
    end
  end
  for _, Info in pairs(ByPriority) do
    ElementList[#ElementList + 1] = Info
  end
  table.sort(ElementList, CompareElementInfo)
  return ElementList
end

function s_CSM_BTI_BattleTutorialInfoDataSystem:QueryMediaPageList(GroupID)
  local HandBook = self:GetHandBookSystem()
  if nil == HandBook or nil == HandBook.GetGuideTableDataContentByID then
    _SP.Logger.LogWarn(string.format("s_CSM_BTI_BattleTutorialInfoDataSystem:QueryMediaPageList HandBook nil group=%s", tostring(GroupID)))
    return {}
  end
  local PageList = HandBook:GetGuideTableDataContentByID(GroupID)
  if nil == PageList then
    return {}
  end
  return PageList
end

return s_CSM_BTI_BattleTutorialInfoDataSystem
