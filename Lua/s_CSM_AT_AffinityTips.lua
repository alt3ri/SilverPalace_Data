local s_CSM_AT_AffinityTips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AT_AffinityTips:OnConstruct()
  self.LevelMap = {}
  self.LevelExpMap = {}
  self._HUDCollectBuffer = {}
  self.bLevelExpMapValid = false
  self.CharacterAffinityStageInfo = {}
  self.NetHandlerAffinityNtf = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_AFFINITY_UPDATE_NTF.cmd, self, self.OnRecvAffinityUpdateNtf)
  self.NetHandlerAllAffinity = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_AFFINITY_INFO.cmd, self, self.OnRecvAllAffinityInfo)
end

function s_CSM_AT_AffinityTips:OnInitialize()
  self:InitCharacterAffinityStageInfoCache()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_AT_AffinityTips:OnInitialize PlayerDetailDataModule is nil")
  end
  self.TextMaskModule = self:GetOtherSubModule("TextMask")
  if not self.TextMaskModule then
    _SP.Logger.LogError("s_CSM_AT_AffinityTips:OnInitialize TextMask module is missing, MainModule registering AffinityTips must also register TextMask; HUD tips fall back to unfiltered")
  end
end

function s_CSM_AT_AffinityTips:GetCharacterIDByUID(CharUID)
  if not self.PlayerDetailDataModule then
    return 0
  end
  local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server
  local CharacterBaseData = self.PlayerDetailDataModule:GetCharacterData(CharUID, CharacterDataSource)
  if not CharacterBaseData then
    return 0
  end
  return CharacterBaseData.character_id or 0
end

function s_CSM_AT_AffinityTips:IsHUDTipsAllowed(CharacterID)
  if type(CharacterID) ~= "number" or CharacterID <= 0 or 0 ~= CharacterID % 1 then
    return true
  end
  local TableType = _SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo
  if not _SP.DataManager:GetTable(TableType) then
    _SP.Logger.LogWarn("s_CSM_AT_AffinityTips:IsHUDTipsAllowed affinity base info table unavailable CharacterID:%d", CharacterID)
    return true
  end
  local ConfigRow = _SP.DataManager:GetTableRowByID(TableType, CharacterID)
  if not ConfigRow then
    return false
  end
  local RawRevealID = ConfigRow.RevealID
  if nil == RawRevealID or "" == RawRevealID then
    return true
  end
  local RevealID = tonumber(RawRevealID)
  if nil == RevealID then
    _SP.Logger.LogWarn("s_CSM_AT_AffinityTips:IsHUDTipsAllowed invalid RevealID CharacterID:%d value:%s", CharacterID, tostring(RawRevealID))
    return true
  end
  RevealID = math.floor(RevealID)
  if RevealID <= 0 then
    if RevealID < 0 then
      _SP.Logger.LogWarn("s_CSM_AT_AffinityTips:IsHUDTipsAllowed invalid RevealID CharacterID:%d value:%s", CharacterID, tostring(RawRevealID))
    end
    return true
  end
  local TextMaskModule = self.TextMaskModule
  if not TextMaskModule then
    return true
  end
  local bConditionReached = TextMaskModule:IsTextMaskUnlockConditionReached(RevealID) == true
  local bPlayerRevealed = true == TextMaskModule:IsTextMaskPlayerRevealed(RevealID)
  return bConditionReached or bPlayerRevealed
end

function s_CSM_AT_AffinityTips:GetCharacterUIDByID(CharacterID)
  if not self.PlayerDetailDataModule then
    return 0
  end
  local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server
  local CharacterData = self.PlayerDetailDataModule:GetCharacterDataByTID(CharacterID, CharacterDataSource)
  if not CharacterData then
    return 0
  end
  return CharacterData.inst_id or 0
end

function s_CSM_AT_AffinityTips:OnInitializeNetworkData(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_AFFINITY_INFO, {}, false, false, nil)
end

function s_CSM_AT_AffinityTips:OnUnInitialize()
  if self.NetHandlerAffinityNtf then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerAffinityNtf)
    self.NetHandlerAffinityNtf = nil
  end
  if self.NetHandlerAllAffinity then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerAllAffinity)
    self.NetHandlerAllAffinity = nil
  end
  self.LevelMap = nil
  self.LevelExpMap = nil
  self.CharacterAffinityStageInfo = nil
  self.bLevelExpMapValid = false
  self.TextMaskModule = nil
end

function s_CSM_AT_AffinityTips:InitCharacterAffinityStageInfoCache()
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "s_CSM_AT_AffinityTips:InitCharacterAffinityStageInfoCache P_AffinityLevel is nil")
    return
  end
  self.CharacterAffinityStageInfo = {}
  for _, ConfigRow in pairs(P_AffinityLevel) do
    local CharacterID = ConfigRow.CharacterID
    local Stage = ConfigRow.Stage or 0
    local Level = ConfigRow.Level or 0
    local BreakTaskID = ConfigRow.BreakTaskId or 0
    local CharacterAffinityStageInfo = self.CharacterAffinityStageInfo[CharacterID]
    if not CharacterAffinityStageInfo then
      local StageInfo = {
        MinLevel = Level,
        MaxLevel = Level,
        Stage = Stage,
        BreakTaskID = BreakTaskID
      }
      CharacterAffinityStageInfo = {
        CharacterID = CharacterID,
        StageInfos = {
          [Stage] = StageInfo
        }
      }
      self.CharacterAffinityStageInfo[CharacterID] = CharacterAffinityStageInfo
    else
      local StageInfo = CharacterAffinityStageInfo.StageInfos[Stage]
      if not StageInfo then
        StageInfo = {
          MinLevel = Level,
          MaxLevel = Level,
          Stage = Stage,
          BreakTaskID = BreakTaskID
        }
        CharacterAffinityStageInfo.StageInfos[Stage] = StageInfo
      else
        if Level < StageInfo.MinLevel then
          StageInfo.MinLevel = Level
        end
        if Level > StageInfo.MaxLevel then
          StageInfo.MaxLevel = Level
        end
        if BreakTaskID > 0 then
          StageInfo.BreakTaskID = BreakTaskID
        end
      end
    end
  end
end

function s_CSM_AT_AffinityTips:GetCharacterAffinityStageInfo(CharacterID, Level)
  local CharacterAffinityStageInfo = self.CharacterAffinityStageInfo[CharacterID]
  if not CharacterAffinityStageInfo then
    return nil
  end
  for _, StageInfo in pairs(CharacterAffinityStageInfo.StageInfos) do
    if Level >= StageInfo.MinLevel and Level <= StageInfo.MaxLevel then
      return StageInfo
    end
  end
  return nil
end

function s_CSM_AT_AffinityTips:OnRecvAllAffinityInfo(Msg)
  if 0 ~= Msg.result then
    _SP.Logger.LogError("s_CSM_AT_AffinityTips:OnRecvAllAffinityInfo result = %q", _SP.NetWork:GetErrorMessage(Msg.result))
  elseif Msg.affinity_list then
    for _, info in ipairs(Msg.affinity_list) do
      self.LevelMap[info.char_uid] = info.level or 0
      self.LevelExpMap[info.char_uid] = info.exp or 0
      self.bLevelExpMapValid = true
    end
  end
end

function s_CSM_AT_AffinityTips:_CollectUnlockHUDTipTextIDs(CharacterID, OldLevel, NewLevel)
  local Entries = {}
  OldLevel = OldLevel or 0
  NewLevel = NewLevel or 0
  if OldLevel >= NewLevel then
    return Entries
  end
  local C_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityLevel)
  if not C_AffinityLevel then
    return Entries
  end
  local Rows = {}
  for _, ConfigRow in pairs(C_AffinityLevel) do
    if ConfigRow.CharacterID == CharacterID and OldLevel < ConfigRow.Level and NewLevel >= ConfigRow.Level and ConfigRow.UnlockHUDTips and type(ConfigRow.UnlockHUDTips) == "table" then
      Rows[#Rows + 1] = ConfigRow
    end
  end
  table.sort(Rows, function(a, b)
    return a.Level < b.Level
  end)
  for _, Row in ipairs(Rows) do
    local JumpIDs = Row.UnlockHUDTipsJumpID
    for Index, TextID in ipairs(Row.UnlockHUDTips) do
      if TextID and TextID > 0 then
        local JumpID = 0
        if JumpIDs and type(JumpIDs) == "table" then
          JumpID = tonumber(JumpIDs[Index]) or 0
          if JumpID <= 0 then
            JumpID = 0
          end
        end
        Entries[#Entries + 1] = {TextID = TextID, JumpID = JumpID}
      end
    end
  end
  return Entries
end

function s_CSM_AT_AffinityTips:ClearHUDTips()
  self._HUDCollectBuffer = {}
end

function s_CSM_AT_AffinityTips:AddHUDContent(Phase, Action, Data, ItemType)
  local entry = {
    Phase = Phase,
    Action = Action,
    Data = Data
  }
  if ItemType then
    entry.ItemType = ItemType
  end
  self._HUDCollectBuffer[#self._HUDCollectBuffer + 1] = entry
end

function s_CSM_AT_AffinityTips:PushHUDTips()
  if 0 == #self._HUDCollectBuffer then
    return
  end
  local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
  if not ItemsidePanelModule then
    _SP.Logger.LogError("s_CSM_AT_AffinityTips:PushHUDTips ItemsidePanelModule is nil.")
    self._HUDCollectBuffer = {}
    return
  end
  table.sort(self._HUDCollectBuffer, function(a, b)
    return a.Phase < b.Phase
  end)
  for _, item in ipairs(self._HUDCollectBuffer) do
    if item.Action == "SideTip" then
      ItemsidePanelModule:PushNewSideTip({
        item.Data
      })
      if 10 == item.Data.TipType then
        _SP.Logger.LogFormat("[AffinityTips][HUDNotice] PushUnlock CharID:%d TextID:%d JumpID:%d", item.Data.CharacterID or 0, item.Data.TextID or 0, item.Data.JumpID or 0)
      else
        _SP.Logger.LogFormat("[AffinityTips][HUDNotice] PushLevelUp CharID:%d Lv:%d->%d Exp:%d->%d ExpAdd:%d Max:%s", item.Data.CharacterID or 0, item.Data.OldLevel or 0, item.Data.NewLevel or 0, item.Data.OldExp or 0, item.Data.NewExp or 0, item.Data.ExpAddition or 0, tostring(item.Data.bMaxLevel or false))
      end
    elseif item.Action == "NormalItem" then
      ItemsidePanelModule:PushNewNormalItem(item.Data, item.ItemType)
      if item.Data.bTeamTipsStyle then
        _SP.Logger.LogFormat("[AffinityTips][HUDNotice] PushTeamExp TeamExpAdd:%d", item.Data.TeamExpAddition or 0)
      else
        _SP.Logger.LogFormat("[AffinityTips][HUDNotice] PushExp CharID:%d ExpAdd:%d", item.Data.CharacterID or 0, item.Data.ExpAddition or 0)
      end
    end
  end
  self._HUDCollectBuffer = {}
end

function s_CSM_AT_AffinityTips:OnRecvAffinityUpdateNtf(Msg)
  local bCurrentMainModuleHomeDecorate = _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.HomeDecorate
  if Msg.update_type ~= _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_TEAM then
    if Msg.update_type == _SP.MsgEnum.EnmAffinityUpdateType.ENM_AFFINITY_UPDATE_TYPE_CHARACTER then
      if not bCurrentMainModuleHomeDecorate then
        return
      end
    else
      return
    end
  end
  self:ClearHUDTips()
  local bHasAllowedCharacter = false
  local bHasUnknownCharacter = false
  for _, info in ipairs(Msg.affinity_list or {}) do
    local CharacterID = self:GetCharacterIDByUID(info.char_uid)
    if CharacterID <= 0 then
      bHasUnknownCharacter = true
    elseif self:IsHUDTipsAllowed(CharacterID) then
      bHasAllowedCharacter = true
      break
    end
  end
  local TeamExpAddition = Msg.team_delta_exp or 0
  if TeamExpAddition > 0 and (bHasAllowedCharacter or bHasUnknownCharacter) then
    local TeamTipsData = {
      CharacterID = 0,
      OldLevel = 0,
      OldExp = 0,
      NewLevel = 0,
      NewExp = 0,
      UpdateType = Msg.update_type,
      bLevelChanged = false,
      bTeamTipsStyle = true,
      TeamExpAddition = TeamExpAddition,
      ExpAddition = 0,
      bMaxLevel = false
    }
    self:AddHUDContent(4, "NormalItem", TeamTipsData, 2)
  end
  if not self.bLevelExpMapValid then
    _SP.Logger.LogError("s_CSM_AT_AffinityTips:OnRecvAffinityUpdateNtf LevelExpMap is not valid, skip level up tips.")
    self:PushHUDTips()
    return
  end
  if Msg.affinity_list then
    for _, info in ipairs(Msg.affinity_list) do
      local CharUID = info.char_uid
      local NewLevel = info.level or 0
      local NewExp = info.exp or 0
      local OldLevel = self.LevelMap[CharUID] or NewLevel
      local CharacterID = self:GetCharacterIDByUID(CharUID)
      if (NewLevel > OldLevel or NewExp ~= (self.LevelExpMap[CharUID] or 0)) and CharacterID > 0 and self:IsHUDTipsAllowed(CharacterID) then
        local OldExp = self.LevelExpMap[CharUID] or 0
        if bCurrentMainModuleHomeDecorate and NewExp ~= OldExp then
          local LevelUpTipsData = {
            CharacterID = CharacterID,
            OldLevel = OldLevel,
            OldExp = OldExp,
            NewLevel = NewLevel,
            NewExp = NewExp,
            UpdateType = Msg.update_type,
            bLevelChanged = false,
            bTeamTipsStyle = false,
            TeamExpAddition = 0,
            ExpAddition = self:CalcAffinityExpAddition(CharacterID, OldLevel, OldExp, NewLevel, NewExp),
            bMaxLevel = false,
            UnlockEntries = {}
          }
          self:AddHUDContent(3, "NormalItem", LevelUpTipsData, 2)
        end
        if NewLevel > OldLevel then
          local LevelUpTipsData = {
            CharacterID = CharacterID,
            OldLevel = OldLevel,
            OldExp = OldExp,
            NewLevel = NewLevel,
            NewExp = NewExp,
            UpdateType = Msg.update_type,
            bLevelChanged = true,
            bTeamTipsStyle = false,
            TeamExpAddition = 0,
            ExpAddition = 0,
            bMaxLevel = false,
            TipType = 7
          }
          self:AddHUDContent(1, "SideTip", LevelUpTipsData)
          local UnlockEntries = self:_CollectUnlockHUDTipTextIDs(CharacterID, OldLevel, NewLevel)
          if UnlockEntries and #UnlockEntries > 0 then
            for _, Entry in ipairs(UnlockEntries) do
              self:AddHUDContent(2, "SideTip", {
                CharacterID = CharacterID,
                TextID = Entry.TextID,
                JumpID = Entry.JumpID or 0,
                TipType = 10
              })
            end
          end
        end
      end
      self.LevelMap[CharUID] = NewLevel
      self.LevelExpMap[CharUID] = NewExp
    end
  end
  self:PushHUDTips()
end

function s_CSM_AT_AffinityTips:CalcAffinityExpAddition(CharacterID, OldLevel, OldExp, NewLevel, NewExp)
  if NewLevel < OldLevel then
    _SP.Logger.LogError("s_CSM_AT_AffinityTips:CalcAffinityExpAddition NewLevel < OldLevel CharacterID:%d OldLevel:%d NewLevel:%d", CharacterID, OldLevel, NewLevel)
    return 0
  end
  if NewLevel == OldLevel then
    return NewExp - OldExp
  end
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    _SP.Logger.LogCfgError("P_AffinityLevel", nil, nil, "s_CSM_AT_AffinityTips:CalcAffinityExpAddition P_AffinityLevel is nil")
    return NewExp - OldExp
  end
  local LevelMaxExpMap = {}
  for _, ConfigRow in pairs(P_AffinityLevel) do
    if ConfigRow.CharacterID == CharacterID then
      LevelMaxExpMap[ConfigRow.Level] = ConfigRow.Exp or 0
    end
  end
  local Addition = 0
  local OldLevelMaxExp = LevelMaxExpMap[OldLevel] or 0
  Addition = Addition + (OldLevelMaxExp - OldExp)
  for Level = OldLevel + 1, NewLevel - 1 do
    Addition = Addition + (LevelMaxExpMap[Level] or 0)
  end
  Addition = Addition + NewExp
  return Addition
end

function s_CSM_AT_AffinityTips:GetCharacterAffinityLevelByCharacterID(CharacterID)
  return self:GetCharacterAffinityLevelByCharacterUID(self:GetCharacterUIDByID(CharacterID))
end

function s_CSM_AT_AffinityTips:GetCharacterAffinityLevelByCharacterUID(CharacterUID)
  return self.LevelMap[CharacterUID] or 0
end

function s_CSM_AT_AffinityTips:GetCharacterAffinityStageByCharacterID(CharacterID)
  local AffinityLevel = self:GetCharacterAffinityLevelByCharacterID(CharacterID)
  local AffinityStageInfo = self:GetCharacterAffinityStageInfo(CharacterID, AffinityLevel)
  return AffinityStageInfo and AffinityStageInfo.Stage or 0
end

function s_CSM_AT_AffinityTips:GetCharacterAffinityStageByCharacterUID(CharacterUID)
  local CharacterID = self:GetCharacterIDByUID(CharacterUID)
  local AffinityLevel = self:GetCharacterAffinityLevelByCharacterUID(CharacterUID)
  local AffinityStageInfo = self:GetCharacterAffinityStageInfo(CharacterID, AffinityLevel)
  return AffinityStageInfo and AffinityStageInfo.Stage or 0
end

return s_CSM_AT_AffinityTips
