local s_CSM_WPS_WantedPosterSettlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_CSM_WPS_WantedPosterSettlement:OnConstruct()
  self.OnSettlementOverDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSettlementUICloseDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.OnSettlementConfirmResultDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.OnStaminaRewardResultDelegate = _SP.DeclarationUtil.LuaDelegate()
  self.WPStaminaExchangeHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_STAMINA_EXCHANGE.cmd, self, self.OnWPStaminaExchangeRsp)
  self.IsDisConnected = false
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.onDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.onEstablished)
end

function s_CSM_WPS_WantedPosterSettlement:OnInitialize()
  self.WPGemModule = self:GetOtherSubModule("WantedPosterGemSystem")
  if self.WPGemModule == nil then
    _SP.Logger.LogWarn("s_CSM_WPS_WantedPosterSettlement:Init Warn [WPGemModule not Find]")
  end
end

function s_CSM_WPS_WantedPosterSettlement:OnUnInitialize()
  if self.OutsideSettlementHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OutsideSettlementHandle)
    self.OutsideSettlementHandle = nil
  end
  if nil ~= self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if nil ~= self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  _SP.NetWork:UnRegisterNetHandler(self.WPStaminaExchangeHandle)
end

function s_CSM_WPS_WantedPosterSettlement:RequestOutsideWPSettlement(EntryID)
  if self.OutsideSettlementHandle == nil then
    self.OutsideSettlementHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_OVER.cmd, self, self.OnOutsideSettlementRsp)
  end
  local RequestBody = {wanted_id = EntryID}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_OVER, RequestBody, true)
end

function s_CSM_WPS_WantedPosterSettlement:OnOutsideSettlementRsp(MsgInfo)
  if self.OutsideSettlementHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OutsideSettlementHandle)
    self.OutsideSettlementHandle = nil
  end
  if 0 == MsgInfo.result then
    self.OnSettlementOverDelegate:Broadcast()
    local SettlementParam = self:ParseWPSettlementMsg(MsgInfo)
    self:OpenWPSettlementUI(SettlementParam)
  else
    _SP.Logger.LogWarn("s_CSM_WPS_WantedPosterSettlement:OnOutsideSettlementRsp, result=%q", MsgInfo.result)
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_WPS_WantedPosterSettlement:onDisConnected()
  self.IsDisConnected = true
  self:CloseWPStaminaExchangePopup(false)
end

function s_CSM_WPS_WantedPosterSettlement:onEstablished()
  self.IsDisConnected = false
end

function s_CSM_WPS_WantedPosterSettlement:OpenWPSettlementUI(SettlementParam)
  if nil == SettlementParam then
    _SP.Logger.LogWarn("s_CSM_WPS_WantedPosterSettlement:OpenWPSettlementUI SettlementParam is nil")
  end
  self.SettlementSwitchHandle = _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterSettlement", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "FinalSettlement", {Settlement = SettlementParam})
end

function s_CSM_WPS_WantedPosterSettlement:CloseWPSettlementUI()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    _SP.Logger.Log("s_CSM_WPS_WantedPosterSettlement:CloseWPSettlementUI CurrentModuleType == WantedPoster, skip ui close")
  elseif self.SettlementSwitchHandle then
    self.SettlementSwitchHandle:OnSystemExit()
    self.SettlementSwitchHandle = nil
  end
  self.OnSettlementUICloseDelegate:ExecuteIfBind()
end

function s_CSM_WPS_WantedPosterSettlement:OpenWPSettlementConfirmPopup(EntryID, FinishStepCount, HistoryUnlimitedNum)
  local WantedPosterStepCountTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterStepCountTable)
  if not WantedPosterStepCountTable then
    _SP.Logger.LogCfgError("P_WantedPosterStepCountTable", nil, nil, "s_CSM_WPS_WantedPosterSettlement:OpenWPSettlementConfirmPopup P_WantedPosterStepCountTable not found")
    return
  end
  local StepUniID = 0
  for _, v in pairs(WantedPosterStepCountTable) do
    if v.EntryID == EntryID and v.StepCount == FinishStepCount then
      StepUniID = v.ID
      break
    end
  end
  if 0 == StepUniID then
    _SP.Logger.LogWarn("s_CSM_WPS_WantedPosterSettlement:OpenWPSettlementConfirmPopup StepUniID not found with EntryID:%q, FinishedStepCount:%q", EntryID, FinishStepCount)
  end
  HistoryUnlimitedNum = HistoryUnlimitedNum or 0
  local EnterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, EntryID)
  if not EnterData then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", nil, nil, "s_CSM_WPS_WantedPosterSettlement:OpenWPSettlementConfirmPopup P_WantedPosterEntryTable not found" .. tostring(EntryID))
    return
  end
  local MaxWorldLevel = EnterData.MaxWorldLevel or 0
  local CurWorldLevel = _SP.NetWork:GetWorldLevelCur()
  self.SecondSwitchHandle = _SP.SystemFunctionController:SwitchDependentGroup("WantedPosterSecondComfirm", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "ComfirmSettlement", {
    StepUniID = StepUniID,
    HistoryUnlimitedNum = HistoryUnlimitedNum,
    bCanObtainReward = MaxWorldLevel >= CurWorldLevel
  }, true)
end

function s_CSM_WPS_WantedPosterSettlement:CloseWPSettlementConfirmPopup(ConfirmSettle)
  self.OnSettlementConfirmResultDelegate:ExecuteIfBind(ConfirmSettle)
end

function s_CSM_WPS_WantedPosterSettlement:OpenWPStaminaExchangePopup(EntryID, RateNum, TransID)
  if self.IsDisConnected then
    _SP.Logger.LogError("s_CSM_WPS_WantedPosterSettlement:OpenWPStaminaExchangePopup Net Work Error.")
    return
  end
  self.WPStaminaExchangePopupSwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("WantedPosterRedeemRewardUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "WantedPosterRedeemRewardUI", {
    EntryID = EntryID,
    RateNum = RateNum,
    TransID = TransID
  }, false)
end

function s_CSM_WPS_WantedPosterSettlement:CloseWPStaminaExchangePopup(IsRewardGet)
  if self.WPStaminaExchangePopupSwitcherHandle then
    self.WPStaminaExchangePopupSwitcherHandle:OnSystemExit()
    self.WPStaminaExchangePopupSwitcherHandle = nil
  end
  self.OnStaminaRewardResultDelegate:ExecuteIfBind(IsRewardGet)
end

function s_CSM_WPS_WantedPosterSettlement:RequestWPStaminaExchange(EntryID, RateNum)
  local body = {wanted_id = EntryID, times = RateNum}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_STAMINA_EXCHANGE, body, true)
end

function s_CSM_WPS_WantedPosterSettlement:OnWPStaminaExchangeRsp(MsgInfo)
  if 0 == MsgInfo.result then
    self:CloseWPStaminaExchangePopup(true)
    if MsgInfo.rounds then
      local RewardItems = {}
      local doubleTagTable = {
        corner_tag_index = 1,
        corner_tag_type = 1,
        corner_tag_text = 1910000309
      }
      local actTagTable = {
        corner_tag_index = 1,
        corner_tag_type = 9,
        corner_tag_text = 1030000107
      }
      
      local function formatRewardFunc(sourceItem, rewardItems, skipFirstTag)
        for roundId, roundItems in ipairs(sourceItem or {}) do
          local tag
          if not skipFirstTag or 1 ~= roundId then
            tag = roundItems.is_multi_reward_act and actTagTable or doubleTagTable
          end
          for _, itemInfo in ipairs(roundItems and roundItems.items or {}) do
            local rewardItem = {
              id = itemInfo.item_id,
              num = itemInfo.item_count
            }
            if tag then
              rewardItem.CornerTagTable = tag
            end
            rewardItems[#rewardItems + 1] = rewardItem
          end
        end
      end
      
      formatRewardFunc(MsgInfo.rounds, RewardItems, true)
      formatRewardFunc(MsgInfo.choose_rounds, RewardItems, true)
      local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
      if nil ~= SystemFunctionController and #RewardItems > 0 then
        SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", RewardItems, "ObtainItemsUI")
      end
    end
  else
    self:CloseWPStaminaExchangePopup(false)
    _SP.Logger.LogWarn("s_CSM_WPS_WantedPosterSettlement:OnWPStaminaExchangeRsp, result=%q", MsgInfo.result)
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_WPS_WantedPosterSettlement:ParseWPSettlementMsg(MsgInfo)
  if nil == MsgInfo then
    _SP.Logger.LogWarn("s_CSM_WPS_WantedPosterSettlement:ParseSettlementMsg Invalid NetWorkData")
    return nil
  end
  local SettlementParam = {
    EntryID = MsgInfo.wanted_id,
    FinishStep = MsgInfo.finish_step,
    MaxStep = MsgInfo.max_step,
    UnLimitedNum = MsgInfo.unlimited_num,
    Victory = MsgInfo.victory,
    FinishCount = MsgInfo.finish_count,
    BattlePassID = MsgInfo.battle_pass_id,
    BattlePassAddScore = MsgInfo.battle_pass_add_score,
    BattlePassTotalScore = MsgInfo.battle_pass_total_score,
    CharacterInstIDs = {},
    TalentPoint = 0,
    RouteID = MsgInfo.router_id,
    bIsTalentPointMax = false
  }
  if MsgInfo.award_first then
    SettlementParam.AwardFirst = {}
    for _, v in pairs(MsgInfo.award_first) do
      local RewardItem = {
        ItemID = v.item_id,
        ItemNum = v.item_num
      }
      table.insert(SettlementParam.AwardFirst, RewardItem)
    end
  end
  if MsgInfo.award_common then
    SettlementParam.AwardCommon = {}
    for _, v in pairs(MsgInfo.award_common) do
      local RewardItem = {
        ItemID = v.item_id,
        ItemNum = v.item_num
      }
      table.insert(SettlementParam.AwardCommon, RewardItem)
    end
  end
  if MsgInfo.resource then
    SettlementParam.Resource = {
      BlessIDs = MsgInfo.resource.bless_ids,
      CoinsTotal = MsgInfo.resource.coins_total,
      RelicIDs = MsgInfo.resource.relics_ids
    }
    SettlementParam.Resource.Bonds = {}
    if MsgInfo.resource.bonds then
      for _, v in pairs(MsgInfo.resource.bonds) do
        local Bond = {
          ID = v.id,
          Point = v.point
        }
        table.insert(SettlementParam.Resource.Bonds, Bond)
      end
    end
    SettlementParam.Resource.BionicsIDs = {}
    if MsgInfo.resource.bionics then
      for _, v in pairs(MsgInfo.resource.bionics) do
        table.insert(SettlementParam.Resource.BionicsIDs, v.bionics_id)
      end
    end
    SettlementParam.Resource.EffectIDs = {}
    if MsgInfo.resource.effect_ids then
      for _, v in pairs(MsgInfo.resource.effect_ids) do
        table.insert(SettlementParam.Resource.EffectIDs, v)
      end
    end
    SettlementParam.Resource.Gems = {}
    if MsgInfo.resource.gems then
      for _, v in pairs(MsgInfo.resource.gems) do
        local TempGem = {
          ID = v.gem_id,
          Level = v.level
        }
        table.insert(SettlementParam.Resource.Gems, TempGem)
      end
    end
  end
  if MsgInfo.team_data and MsgInfo.team_data.member_data then
    for i = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_CHARACTER_TEAM_MEMBERS do
      if nil ~= MsgInfo.team_data.member_data[i] then
        SettlementParam.CharacterInstIDs[i] = MsgInfo.team_data.member_data[i].inst_id
      else
        SettlementParam.CharacterInstIDs[i] = 0
      end
    end
  end
  if nil ~= MsgInfo.cur_team then
    SettlementParam.TeamData, SettlementParam.Character_Gem_Data = self:ParseWPTeamData(MsgInfo.cur_team, SettlementParam.Resource.Gems)
  end
  local EnterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, MsgInfo.wanted_id)
  if EnterData then
    local WantedPosterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, EnterData.WantedPosterID)
    if WantedPosterData then
      local TalentModule = self:GetOtherSubModule("WantedPosterTalent")
      if nil ~= TalentModule then
        SettlementParam.TalentPoint = TalentModule:GetSettlementTalentPoint(WantedPosterData.TreeID)
        SettlementParam.bIsTalentPointMax = TalentModule:IsTalentPointMax(WantedPosterData.TreeID)
      end
    end
  end
  return SettlementParam
end

function s_CSM_WPS_WantedPosterSettlement:ParseWPTeamData(TeamData, GemList)
  local teamData = {
    characters = {},
    character_ids = {},
    name = "temp_team"
  }
  local memberData = TeamData.team_data.member_data
  for i = 1, 4 do
    if not teamData.characters[i] then
      teamData.characters[i] = 0
    end
    if not teamData.character_ids[i] then
      teamData.character_ids[i] = 0
    end
    if memberData[i] then
      teamData.characters[i] = memberData[i].inst_id
      teamData.character_ids[i] = memberData[i].character_id
    end
  end
  local character_gem_data = {}
  for indexGem = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_CHARACTER_TEAM_MEMBERS do
    character_gem_data[indexGem] = {}
    for i = 1, ProtoCommMacroEnum.EnmSizeLimit.MAX_GEM_SLOTS do
      local temData = {GemID = 0, Level = 0}
      character_gem_data[indexGem][i] = temData
    end
  end
  local member_data = TeamData.team_data.member_data
  if #member_data > 0 then
    for _, value in ipairs(member_data) do
      local member_slot_id = value.member_slot_id
      local gem_slots = value.gem_slots
      for _, v in ipairs(gem_slots) do
        character_gem_data[member_slot_id][v.gem_slot_id].GemID = v.gem_itemid
      end
    end
  end
  for _, charGemList in pairs(character_gem_data) do
    for _, charGemInfo in pairs(charGemList) do
      for _, gemInfo in pairs(GemList) do
        if gemInfo.ID == charGemInfo.GemID then
          charGemInfo.Level = gemInfo.Level
        end
      end
    end
  end
  return teamData, character_gem_data
end

function s_CSM_WPS_WantedPosterSettlement:ShowDescTip(targetWidget, itemTypeName, itemID, titleKey, subTitleText, contentText)
  local tipsModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  if nil == tipsModule or nil == targetWidget or nil == itemID or nil == titleKey or nil == contentText then
    return
  end
  local itemTypes = tipsModule.SubModuleConfig and tipsModule.SubModuleConfig.CommonDescTipItemType
  local itemType = itemTypes and itemTypes[itemTypeName]
  if nil == itemType then
    _SP.Logger.LogWarn("s_CSM_WPS_WantedPosterSettlement:ShowDescTip invalid item type %q", itemTypeName)
    return
  end
  local displayData = {
    ShowStyle = 0,
    ItemInfo = {ItemType = itemType, ItemID = itemID},
    MainTitle = _SP.MultiLanguageManager:TryGetLocalizedText(titleKey),
    SubTitle = subTitleText,
    Content = _SP.RichTextUtil.TryRichTextConversation(contentText)
  }
  tipsModule:ShowFloatingDescTip(targetWidget, displayData)
end

function s_CSM_WPS_WantedPosterSettlement:ShowRelicsDescTips(relicsWidget, relicsID)
  local relicsRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, relicsID)
  if nil == relicsRowData then
    return
  end
  local descKey = self:IsBriefDescEnable(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic) and (relicsRowData.BriefDesc or relicsRowData.Desc) or relicsRowData.Desc
  local descText = _SP.MultiLanguageManager:GetLanguageTransData(descKey)
  if relicsRowData.DescValue and #relicsRowData.DescValue > 0 then
    descText = _SP.LocalizeUtil.FormatText(descText, table.unpack(relicsRowData.DescValue))
  end
  self:ShowDescTip(relicsWidget, "Relic", relicsRowData.ID, relicsRowData.Name, nil, descText)
end

function s_CSM_WPS_WantedPosterSettlement:ShowBlessDescTips(blessWidget, blessID)
  local blessRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, blessID)
  if nil == blessRowData then
    return
  end
  local descKey = self:IsBriefDescEnable(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless) and (blessRowData.BriefDesc or blessRowData.Desc) or blessRowData.Desc
  local descText = _SP.MultiLanguageManager:GetLanguageTransData(descKey)
  if blessRowData.DescValue and #blessRowData.DescValue > 0 then
    descText = _SP.LocalizeUtil.FormatText(descText, table.unpack(blessRowData.DescValue))
  end
  self:ShowDescTip(blessWidget, "Bless", blessRowData.ID, blessRowData.Name, nil, descText)
end

function s_CSM_WPS_WantedPosterSettlement:ShowGemDescTips(gemWidget, gemID, gemLvl)
  local gemRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, gemID)
  if nil == gemRowData then
    return
  end
  local ShowLevelText = _SP.MultiLanguageManager:TryGetLocalizedText(1910000191, nil, gemLvl)
  self:ShowDescTip(gemWidget, "Gem", gemRowData.ID, gemRowData.GemName, ShowLevelText, self:GetGemDescText(gemID, gemLvl))
end

function s_CSM_WPS_WantedPosterSettlement:GetGemDescText(gemID, gemLevel)
  if nil == gemID or nil == gemLevel or nil == self.WPGemModule then
    return ""
  end
  local GemDataConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, gemID)
  if nil == GemDataConfig then
    _SP.Logger.LogCfgError("P_WPGem", gemID, nil, "s_CSM_WPS_WantedPosterSettlement:GetGemDescText: Gem data not found for id = %s", tostring(gemID))
    return
  end
  local DescSource = self:IsBriefDescEnable(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem) and GemDataConfig.BriefDesc or GemDataConfig.GemEffectDesc
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(DescSource)
  local ParamList = self.WPGemModule:GetGemLevelParamByLevel(gemID, gemLevel)
  if ParamList then
    for index, value in pairs(ParamList) do
      local valueText = self:FormatValue(value.paramValue, value.format)
      valueText = string.gsub(valueText, "%%", "%%%%")
      Text = string.gsub(Text, "{" .. index - 1 .. "}", valueText)
    end
  end
  local DescPrefixID = GemDataConfig.AllGemEffectPrefix
  if self.WPGemModule then
    local HeroIndex = self.WPGemModule:GetGemInBag(gemID)
    if HeroIndex and 1 == HeroIndex then
      DescPrefixID = GemDataConfig.MainGemEffectPrefix
    end
  end
  if DescPrefixID then
    Text = _SP.MultiLanguageManager:GetLanguageTransData(DescPrefixID) .. Text
  end
  return Text
end

function s_CSM_WPS_WantedPosterSettlement:FormatValue(value, type)
  if nil == value then
    return ""
  end
  local v = math.abs(value)
  if 3 == type then
    v = v * 100
  elseif 4 == type then
    v = v / 100
  end
  v = math.floor(v * 100 + 0.5) / 100
  local str = string.format("%.2f", v)
  str = str:gsub("%.?0+$", "")
  if 2 == type or 3 == type or 4 == type then
    return str .. "%"
  end
  return str
end

function s_CSM_WPS_WantedPosterSettlement:IsBriefDescEnable(briefType)
  local subModuleName = _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster and "WantedPosterGameplay" or "WantedPosterEnter"
  local wantedPosterSystem = self:GetOtherSubModule(subModuleName)
  if nil ~= wantedPosterSystem then
    return wantedPosterSystem:IsDescBriefEnable(briefType)
  end
  return false
end

return s_CSM_WPS_WantedPosterSettlement
