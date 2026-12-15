local s_WP_WPG_WPCommonData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPG_WPCommonData:OnConstruct(waitingList)
  self.WantedPosterID = nil
  self.WP_EntryID = nil
  self.GemAutoEquip = false
  self.FreeStaminaRemaining = 0
  self.WPDescBriefSwitches = {}
  self.CurWantedPosterCfgRow = nil
  self.CurWPEntryCfgRow = nil
  self.CurWPGroupCfgRow = nil
  self.BlackBoardData = {}
  self.BlackBoardKeyMap = {}
  self.OnFreeStaminaRemainingDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDescBriefChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  if _SP.NetWork:IsNetMode() then
    self.OnFreeStaminaRemainingHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_STAMINA_WEEK_FREE_NTF.cmd, self, self.OnRecvFreeStaminaRemainingNTF)
    self.OnRspDescBriefHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_WP_SWITCH_SET_RSP.cmd, self, self.OnRsp_SwitchDescBrief)
    self.OnRspBlackBoardHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BLACKBOARD_QUERY_RSP.cmd, self, self.OnRsp_BlackBoardData)
  end
  self.RoleManager = self:GetOtherSubModule("RoleManager")
  if nil == self.RoleManager then
    _SP.Logger.LogError("s_WP_WPG_WPCommonData:init RoleManager not Find.")
  end
  self.WPGameplaySys = self:GetSubModuleOtherSystem("WantedPosterGameplaySystem")
  if nil ~= self.WPGameplaySys then
    self.InitWPCommonDataHandler = self.WPGameplaySys.OnWPDataChangeDelegate:Register(self, self.OnInitWPCommonData)
    self.BattleEndHandler = self.WPGameplaySys.OnStepRoleBattleLeaveDelegate:Register(self, self.OnBattleEnd)
    _SP.Logger.Log("s_WP_WPG_WPCommonData:Bind OnWPDataChangeDelegate Success.")
  end
  self.PDD_Module = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == self.PDD_Module then
    _SP.Logger.LogError("s_WP_WPG_WPCommonData:init PDD not Find.")
  end
  self.PDD_TeamGemDataChangeHandler = self.PDD_Module:RegisterOnTmpTeamGemDataChange(self, self.OnTeamGemDataChange)
  self.PDD_TeamDta = self.PDD_Module:GetSubModuleSystem("TeamData")
  if not self.PDD_TeamDta then
    _SP.Logger.LogError("s_WP_WPG_WPCommonData:init TeamData not Find.")
  end
end

function s_WP_WPG_WPCommonData:OnInitializeNetworkData(waitingList)
end

function s_WP_WPG_WPCommonData:OnInitialize(waitingList)
end

function s_WP_WPG_WPCommonData:OnActive()
  self:CalcCharActivatorCost_Base()
end

function s_WP_WPG_WPCommonData:OnUnInitialize()
  if self.OnRspDescBriefHandle ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.OnRspDescBriefHandle)
    self.OnRspDescBriefHandle = nil
  end
  if nil ~= self.OnFreeStaminaRemainingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnFreeStaminaRemainingHandle)
    self.OnFreeStaminaRemainingHandle = nil
  end
  if nil ~= self.OnRspBlackBoardHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnRspBlackBoardHandle)
    self.OnRspBlackBoardHandle = nil
  end
  if nil ~= self.WPGameplaySys then
    if nil ~= self.InitWPCommonDataHandler then
      self.WPGameplaySys.OnWPDataChangeDelegate:UnRegister(self.InitWPCommonDataHandler)
      self.InitWPCommonDataHandler = nil
    end
    if nil ~= self.BattleEndHandler then
      self.WPGameplaySys.OnStepRoleBattleLeaveDelegate:UnRegister(self.BattleEndHandler)
      self.BattleEndHandler = nil
    end
    self.WPGameplaySys = nil
  end
  if nil ~= self.PDD_Module then
    if nil ~= self.PDD_TeamGemDataChangeHandler then
      self.PDD_Module:UnRegisterTmpTeamChange(self.PDD_TeamGemDataChangeHandler)
      self.PDD_TeamGemDataChangeHandler = nil
    end
    self.PDD_Module = nil
  end
end

function s_WP_WPG_WPCommonData:CalcCharActivatorCost_Base()
  self.ActivatorCost = {}
  local curTeamList = self.PDD_TeamDta:GetCurrentTeamCharacterCharacterIDsConst()
  for characterIdx, characterID in pairs(curTeamList) do
    self.ActivatorCost[characterIdx] = {}
    if not curTeamList[characterIdx] or 0 == curTeamList[characterIdx] then
      self.ActivatorCost[characterIdx].BaseCost = 0
    else
      local curBaseCostInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPCharacterLiquidCost, characterID)
      if not curBaseCostInfo then
        _SP.Logger.LogCfgError("C_WPCharacterLiquidCost", characterID, nil, "s_WP_WPG_WPCommonData:CalcCharActivatorCost_Base character_id=%s is nil in table C_WPCharacterLiquidCost!!!", tostring(characterID))
        self.ActivatorCost[characterIdx].BaseCost = 0
      else
        self.ActivatorCost[characterIdx].BaseCost = curBaseCostInfo.Cost
      end
    end
    self:CalcCharActivatorCost_Gem(characterIdx)
  end
  return true
end

function s_WP_WPG_WPCommonData:CalcCharActivatorCost_Gem(characterIndex)
  if self.WPGem_Module == nil then
    self.WPGem_Module = self:GetOtherSubModule("WantedPosterGemSystem")
  end
  local curTeamInsMap = self.PDD_Module:GetCurrentTeamCharacterInstIDsConst()
  local gemList = self.WPGem_Module:GetTmpTeamGemData_WantedPoster()
  if nil == gemList then
    return
  end
  if nil == gemList[characterIndex] then
    self.ActivatorCost[characterIndex].GemCost = 0
  else
    local gemCost = 0
    for _, gemInfo in pairs(gemList[characterIndex]) do
      if 0 ~= gemInfo.GemID then
        local wpGemCfgData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, gemInfo.GemID)
        local gemLevel = self.WPGem_Module:GetGemLevel(gemInfo.GemID)
        local curCost = wpGemCfgData.Cost and (wpGemCfgData.Cost[gemLevel] or wpGemCfgData.Cost[#wpGemCfgData.Cost]) or 0
        local effectCost = wpGemCfgData.EffectCostAmend and (wpGemCfgData.EffectCostAmend[gemLevel] or wpGemCfgData.EffectCostAmend[#wpGemCfgData.EffectCostAmend]) or 0
        gemCost = gemCost + curCost + effectCost
      end
    end
    self.ActivatorCost[characterIndex].GemCost = gemCost
  end
  local WPCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterConfig)
  local customAttrVal = self.ActivatorCost[characterIndex].BaseCost + self.ActivatorCost[characterIndex].GemCost - WPCfg.DefaultCostAbnElem
  local customAttr = {
    {
      Attr_Enum = "Cost_AbnElem_Modify",
      BaseValue_NoRatio = customAttrVal * 10000
    }
  }
  _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WPCommonData:CalcCharActivatorCost_Gem Base = %s, Gem = %s", tostring(self.ActivatorCost[characterIndex].BaseCost), tostring(self.ActivatorCost[characterIndex].GemCost))
  if curTeamInsMap[characterIndex] > 0 then
    self.RoleManager:UpdateCharacterAttributes(curTeamInsMap[characterIndex], customAttr, "Local")
    _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WPCommonData:CalcCharActivatorCost_Gem Slot = %d value = %s", characterIndex, customAttrVal)
  end
end

function s_WP_WPG_WPCommonData:OnTeamGemDataChange(changeData)
  if changeData.team_type == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED and changeData.team_Index == self.WP_EntryID then
    local curTeamList = self.PDD_TeamDta:GetCurrentTeamCharacterCharacterIDsConst()
    for characterIdx, _ in pairs(curTeamList) do
      self:CalcCharActivatorCost_Gem(characterIdx)
    end
  end
end

function s_WP_WPG_WPCommonData:OnInitWPCommonData(wpData)
  self.WP_EntryID = wpData.wanted_id
  self.GemAutoEquip = wpData.gem_auto_equip_off or false
  self.FreeStaminaRemaining = wpData.stamina_week_free_remaining or 0
  self:UpdateSwitchData(wpData.switches)
  _SP.Logger.Log(string.format("s_WP_WPG_WPCommonData:OnRecvWPCommonData, Wanted Entry id:[%d]", self.WP_EntryID))
  self.CurWPEntryCfgRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.WP_EntryID)
  if self.CurWPEntryCfgRow ~= nil then
    self.WantedPosterID = self.CurWPEntryCfgRow.WantedPosterID
    self.CurWantedPosterCfgRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, self.WantedPosterID)
  end
  if nil ~= self.CurWantedPosterCfgRow then
    self.CurWPGroupCfgRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGroupTable, self.CurWantedPosterCfgRow.Group)
    self:Req_WPBlackBoardData(self.CurWantedPosterCfgRow.BlackboardGroupID or 0)
  end
end

function s_WP_WPG_WPCommonData:UpdateSwitchData(switchData)
  if nil == switchData then
    return
  end
  for _, switchInfo in ipairs(switchData) do
    local switchCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPSwitch, switchInfo.id)
    if nil ~= switchCfg then
      self.WPDescBriefSwitches[switchCfg.ShopType] = switchInfo.value
    end
  end
end

function s_WP_WPG_WPCommonData:Req_WPBlackBoardData(blackboardGroupID)
  if blackboardGroupID > 0 then
    _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WPCommonData:Req_WPBlackBoardData %s.", tostring(blackboardGroupID))
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BLACKBOARD_QUERY_REQ, {group_id = blackboardGroupID}, false)
  end
end

function s_WP_WPG_WPCommonData:OnRsp_BlackBoardData(msg)
  if msg.result < 0 then
    _SP.Logger.LogError("s_WP_WPG_WPCommonData:OnRsp_BlackBoardData Error %q !", msg.result)
    return
  end
  self.BlackBoardData = {}
  self.BlackBoardKeyMap = {}
  for slot, blackboardInfo in pairs(msg.chars) do
    local charAttr = {}
    for _, info in pairs(blackboardInfo.entries) do
      charAttr[info.key] = info.value
      self.BlackBoardKeyMap[info.key] = info.value
    end
    self.BlackBoardData[slot] = charAttr
  end
  _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WPCommonData:OnRsp_BlackBoardData Success.")
end

function s_WP_WPG_WPCommonData:OnBattleEnd()
  if self.CurWantedPosterCfgRow ~= nil then
    _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WPCommonData:OnBattleEnd Req blackboard attr.")
    self:Req_WPBlackBoardData(self.CurWantedPosterCfgRow.BlackboardGroupID or 0)
  end
end

function s_WP_WPG_WPCommonData:OnRecvFreeStaminaRemainingNTF(msg)
  if self.FreeStaminaRemaining ~= msg.stamina_week_free_remaining then
    self.FreeStaminaRemaining = msg.stamina_week_free_remaining
    self.OnFreeStaminaRemainingDelegate:Broadcast(self.FreeStaminaRemaining)
  end
end

function s_WP_WPG_WPCommonData:Req_SwitchDescBrief(briefType)
  if self.WPDescBriefSwitches[briefType] == nil then
    return
  end
  local switchID = 0
  local switchCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPSwitch)
  for _, switchInfo in ipairs(switchCfg) do
    if switchInfo.ShopType == briefType then
      switchID = switchInfo.ID
    end
  end
  if 0 == switchID then
    return
  end
  local msgBody = {
    id = switchID,
    value = 1 == self.WPDescBriefSwitches[briefType] and 0 or 1
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_WP_SWITCH_SET_REQ, msgBody, true)
  return true
end

function s_WP_WPG_WPCommonData:OnRsp_SwitchDescBrief(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError("s_WP_WPG_WPCommonData:OnRsp_SwitchDescBrief " .. msg.result)
    return
  end
  local switchCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPSwitch, msg.id)
  if nil ~= switchCfg then
    self.WPDescBriefSwitches[switchCfg.ShopType] = msg.value
  end
  self.OnDescBriefChangeDelegate:Broadcast()
end

function s_WP_WPG_WPCommonData:GetWantedPosterCfgData()
  return self.CurWantedPosterCfgRow
end

function s_WP_WPG_WPCommonData:GetWPEntryCfgData()
  return self.CurWPEntryCfgRow
end

function s_WP_WPG_WPCommonData:GetWPGroupCfgData()
  return self.CurWPGroupCfgRow
end

function s_WP_WPG_WPCommonData:IsDescBriefEnable(briefType)
  if self.WPDescBriefSwitches[briefType] == nil then
    return false
  end
  return 1 == self.WPDescBriefSwitches[briefType]
end

function s_WP_WPG_WPCommonData:GetFreeStaminaRemaining()
  return self.FreeStaminaRemaining
end

function s_WP_WPG_WPCommonData:IsGemAutoEquip()
  return self.GemAutoEquip
end

function s_WP_WPG_WPCommonData:SetGemAutoEquip(bEquip)
  self.GemAutoEquip = bEquip
end

function s_WP_WPG_WPCommonData:GetBlackboardValue(characterIdx, blackboardKey)
  local blackVal = 0
  if self.BlackBoardData[characterIdx] ~= nil then
    for key, val in pairs(self.BlackBoardData[characterIdx]) do
      if key == blackboardKey then
        blackVal = math.floor(val)
        break
      end
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_WP_WPG_WPCommonData:charSlot = %s blackKey = %s val = %s", tostring(characterIdx), tostring(blackboardKey), tostring(blackVal))
  return blackVal
end

return s_WP_WPG_WPCommonData
