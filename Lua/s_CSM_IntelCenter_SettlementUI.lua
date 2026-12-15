local s_CSM_IntelCenter_SettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function _GetSystemFunctionTypeBalatro()
  return _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Balatro
end

local function _GetSystemFunctionTypeGinkgoCafe()
  return _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GinkgoCafe
end

local function _GetSystemFunctionTypeBalatroEntranceUI()
  return _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BalatroEntranceUI
end

local function _GetSystemFunctionTypeSettlementUI()
  return _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.IntelSettlementUI
end

function s_CSM_IntelCenter_SettlementUI:OnConstruct()
  self._Data = nil
  self._RewardItemsBase = {}
  self._BoxReward = {
    CurrentBoxNum = 1,
    bSubmitting = false,
    bBalatroSettled = false
  }
  self._DataChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._SysControlHandle = nil
  self._StaminaSubSystem = nil
  self._StaminaChangedBindID = nil
  self._RewardItems = {}
  self._OnGameEndedBindID = nil
  self._bCoffeeRewardClaimedBound = false
  self._OnEventBalatroEndBindID = nil
  self._bEntranceSettlementCompleted = false
  self._BattlePassId = nil
  self._BattlePassModule = nil
  self._BattlePassDataUpdateBindID = nil
end

function s_CSM_IntelCenter_SettlementUI:OnInitialize()
  local typeId = _GetSystemFunctionTypeSettlementUI()
  if nil == typeId then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI] SystemFunctionType.IntelSettlementUI \230\156\170\229\174\154\228\185\137")
    return
  end
  self._SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(typeId)
  if self._SysControlHandle then
    self._SysControlHandle:RegisterOnSystemFunctionLoad(self, self.OnSystemFuncLoad)
    self._SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self._SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
  end
  self._BattlePassId = self:_GetBattlePassId()
  self._BattlePassModule = self:GetOtherSubModule("BattlePass")
  if self._BattlePassModule and self._BattlePassModule.RegisterBattlePassDataUpdate then
    self._BattlePassDataUpdateBindID = self._BattlePassModule:RegisterBattlePassDataUpdate(self, self._OnBattlePassDataUpdate)
  else
    _SP.Logger.LogWarn("[IntelCenterSettlementUI] BattlePass module nil \230\136\150\231\188\186\229\176\145 RegisterBattlePassDataUpdate\239\188\140Bonus \229\173\144\228\187\182\228\190\157\232\181\150\233\166\150\229\177\143\229\144\140\230\173\165\229\143\150\229\128\188")
  end
end

function s_CSM_IntelCenter_SettlementUI:OnUnInitialize()
  self:_UnregisterStaminaListener()
  self:_UnregisterRewardEventListeners()
  if self._BattlePassDataUpdateBindID ~= nil and self._BattlePassModule and self._BattlePassModule.UnregisterBattlePassDataUpdate then
    self._BattlePassModule:UnregisterBattlePassDataUpdate(self._BattlePassDataUpdateBindID)
  end
  self._BattlePassDataUpdateBindID = nil
  self._BattlePassModule = nil
  self._BattlePassId = nil
  if self._SysControlHandle then
    self._SysControlHandle:UnRegisterOnSystemFunctionLoad()
    self._SysControlHandle:UnRegisterOnSystemFunctionActive()
    self._SysControlHandle:UnRegisterOnSystemFunctionDeActive()
    self._SysControlHandle = nil
  end
end

function s_CSM_IntelCenter_SettlementUI:OnSystemFuncLoad(Params, WaitingList)
  local settlement_flow = self.ParentSubModule.SubSystems.SettlementFlow
  if nil ~= Params and Params.LoadParams[settlement_flow:GetCurrentProxyName()] then
    settlement_flow:OnSystemFunctionLoad(Params, WaitingList)
  end
end

function s_CSM_IntelCenter_SettlementUI:_GetBattlePassId()
  local v = self:_GetBalatroConstByKey("BattlePassId")
  return tonumber(v)
end

function s_CSM_IntelCenter_SettlementUI:OnSystemFuncActive(Params)
  local settlement_flow = self.ParentSubModule.SubSystems.SettlementFlow
  if nil ~= Params and Params.ActiveParams[settlement_flow:GetCurrentProxyName()] then
    settlement_flow:OnSystemFunctionActive(Params)
    return
  end
  if nil == Params or nil == Params.ActiveParams then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:OnSystemFuncActive] Params or ActiveParams is nil")
    return
  end
  self._SwitcherHandle = Params.SwitcherHandle
  local active = Params.ActiveParams.Balatro or Params.ActiveParams.BalatroEntranceUI or Params.ActiveParams.GinkgoCafe
  if nil == active then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:OnSystemFuncActive] ActiveParams.Balatro/BalatroEntranceUI/GinkgoCafe all nil")
    return
  end
  self:_Init(active)
  local widgetName, otherWidgetName
  if active.bWin == true then
    widgetName, otherWidgetName = "UMG_IntelCenter_CompleteSettlement_V2", "UMG_IntelCenter_InterruptSettlement_V2"
  else
    widgetName, otherWidgetName = "UMG_IntelCenter_InterruptSettlement_V2", "UMG_IntelCenter_CompleteSettlement_V2"
  end
  self.ParentSubModule:CloseWidget(otherWidgetName)
  _SP.Logger.LogFormat("[IntelCenterSettlementUI] OpenWidget %s (bWin=%s, sft=%s)", widgetName, tostring(active.bWin), tostring(self:GetSettlementSystemFunctionType()))
  self.ParentSubModule:OpenWidget(widgetName)
end

function s_CSM_IntelCenter_SettlementUI:OnSystemFuncDeActive(Params)
  local settlement_flow = self.ParentSubModule.SubSystems.SettlementFlow
  if nil ~= settlement_flow and settlement_flow:IsFlowActive() then
    settlement_flow:OnSystemFunctionDeActive(Params)
    return
  end
  self.ParentSubModule:CloseWidget("UMG_CoffeeMake_Settlement_Info")
  self.ParentSubModule:CloseWidget("UMG_IntelCenter_CompleteSettlement_V2")
  self.ParentSubModule:CloseWidget("UMG_IntelCenter_InterruptSettlement_V2")
  self:_UnregisterRewardEventListeners()
  self:_UnregisterStaminaListener()
end

function s_CSM_IntelCenter_SettlementUI:_Init(active)
  self._Data = active
  if self:IsBalatro() or self:IsBalatroEntranceUI() then
    local context = self:_BuildBalatroCharacterContext(active.LevelID)
    self._BalatroCharacterContext = context
  end
  self._RewardItemsBase = self:_ParseRewardItems(active)
  self._BoxReward = {
    CurrentBoxNum = self:_CalcInitialBoxNum(),
    bSubmitting = false,
    bBalatroSettled = false
  }
  self._RewardItems = {}
  self._bPendingBalatroRestart = nil
  self._PendingEntranceRestartLevelId = nil
  self._bEntranceSettlementCompleted = false
  self:_RegisterStaminaListener()
  self:_RegisterRewardEventListeners()
  self:_NotifyDataChanged()
end

function s_CSM_IntelCenter_SettlementUI:_GetBalatroConstByKey(key)
  local constTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroConst)
  if nil == constTable then
    _SP.Logger.LogCfgError("P_BalatroConst", nil, nil, "[s_CSM_IntelCenter_SettlementUI:_GetBalatroConstByKey] P_BalatroConst table not loaded")
    return nil
  end
  for _, row in pairs(constTable) do
    if row.Key == key then
      return row.Value
    end
  end
  return nil
end

function s_CSM_IntelCenter_SettlementUI:RegisterDataChangedDelegate(luaObject, callback)
  return self._DataChangedDelegate:Register(luaObject, callback)
end

function s_CSM_IntelCenter_SettlementUI:UnRegisterDataChangedDelegate(bindID)
  if nil ~= bindID then
    self._DataChangedDelegate:UnRegister(bindID)
  end
end

function s_CSM_IntelCenter_SettlementUI:GetActiveParams()
  return self._Data
end

function s_CSM_IntelCenter_SettlementUI:_GetBalatroDifficultyDisplayIndex(levelId, playerId)
  local tableType = _SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable
  local levelTable = tableType and _SP.DataManager:GetTable(tableType) or nil
  if not levelTable then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", levelId, nil, "[IntelCenterSettlementUI] cannot build Balatro difficulty display index")
    return nil
  end
  local levelIds = {}
  for _, row in pairs(levelTable) do
    if row.CharacterID == playerId and row.ID then
      levelIds[#levelIds + 1] = row.ID
    end
  end
  table.sort(levelIds)
  for index, id in ipairs(levelIds) do
    if id == levelId then
      return index
    end
  end
  _SP.Logger.LogCfgError("P_BalatroPVELevelTable", levelId, "CharacterID", "[IntelCenterSettlementUI] level is not present in PlayerID=%s difficulty list", tostring(playerId))
  return nil
end

function s_CSM_IntelCenter_SettlementUI:_BuildBalatroCharacterContext(levelId)
  local levelType = _SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable
  local levelRow = levelType and _SP.DataManager:GetTableRowByID(levelType, levelId) or nil
  if not levelRow then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", levelId, nil, "[IntelCenterSettlementUI] Balatro settlement character mapping failed")
    return nil
  end
  local playerId = tonumber(levelRow.CharacterID)
  if not playerId or playerId <= 0 then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", levelId, "CharacterID", "[IntelCenterSettlementUI] invalid Balatro PlayerID=%s", tostring(levelRow.CharacterID))
    return nil
  end
  local context = {
    LevelID = levelId,
    PlayerID = playerId,
    LevelConfig = levelRow,
    DisplayIndex = self:_GetBalatroDifficultyDisplayIndex(levelId, playerId)
  }
  local displayType = _SP.DataManager.DBConfig.TableType.C_BalatroPlayerDisplayTable
  if not displayType then
    _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", playerId, nil, "[IntelCenterSettlementUI] table is not exported; use generic settlement presentation")
    return context
  end
  local displayRow = _SP.DataManager:GetTableRowByID(displayType, playerId)
  if not displayRow then
    _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", playerId, nil, "[IntelCenterSettlementUI] no display row for PlayerID=%s", tostring(playerId))
    return context
  end
  context.DisplayConfig = displayRow
  context.CharacterID = tonumber(displayRow.CharacterID)
  if not context.CharacterID or context.CharacterID <= 0 then
    _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", playerId, "CharacterID", "[IntelCenterSettlementUI] invalid display CharacterID=%s", tostring(displayRow.CharacterID))
    return context
  end
  local characterType = _SP.DataManager.DBConfig.TableType.C_CharacterClientTable
  context.CharacterConfig = characterType and _SP.DataManager:GetTableRowByID(characterType, context.CharacterID) or nil
  if not context.CharacterConfig then
    _SP.Logger.LogCfgError("C_CharacterClientTable", context.CharacterID, nil, "[IntelCenterSettlementUI] no character display row for PlayerID=%s", tostring(playerId))
  end
  return context
end

function s_CSM_IntelCenter_SettlementUI:GetBalatroCharacterContext()
  return self._BalatroCharacterContext
end

function s_CSM_IntelCenter_SettlementUI:GetCurrentStamina()
  local sm = self:GetOtherSubModule("IntelCenter")
  if nil == sm then
    return 0
  end
  return sm:GetCurrentStamina() or 0
end

function s_CSM_IntelCenter_SettlementUI:GetGameKey()
  if self:IsBalatro() then
    return "Balatro"
  end
  if self:IsBalatroEntranceUI() then
    return "Balatro"
  end
  if self:IsGinkgoCafe() then
    return "GinkgoCafe"
  end
  return nil
end

function s_CSM_IntelCenter_SettlementUI:GetSettlementSystemFunctionType()
  local SFT = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  if self:IsBalatro() or self:IsBalatroEntranceUI() then
    return SFT.Balatro
  end
  if self:IsGinkgoCafe() then
    return SFT.GinkgoCafe
  end
  return nil
end

function s_CSM_IntelCenter_SettlementUI:GetSettlementSettingRow(systemFunctionType, bWin)
  if not systemFunctionType or 0 == systemFunctionType then
    return nil
  end
  local tableType = _SP.DataManager.DBConfig.TableType.C_IntelCenterSettlement
  if not tableType then
    _SP.Logger.LogWarn("[s_CSM_IntelCenter_SettlementUI:GetSettlementSettingRow] C_IntelCenterSettlement TableType missing (table not exported yet)")
    return nil
  end
  local settlementTable = _SP.DataManager:GetTable(tableType)
  if nil == settlementTable then
    _SP.Logger.LogWarn("[s_CSM_IntelCenter_SettlementUI:GetSettlementSettingRow] C_IntelCenterSettlement table not loaded")
    return nil
  end
  for _, row in pairs(settlementTable) do
    if row.SystemFunctionType == systemFunctionType and row.IsWin == bWin then
      return row
    end
  end
  _SP.Logger.LogWarn(string.format("[s_CSM_IntelCenter_SettlementUI:GetSettlementSettingRow] no row matched SystemFunctionType=%s IsWin=%s", tostring(systemFunctionType), tostring(bWin)))
  return nil
end

function s_CSM_IntelCenter_SettlementUI:GetStaminaRestoreItemID()
  local sm = self:GetOtherSubModule("IntelCenter")
  if nil == sm then
    return nil
  end
  return sm:GetStaminaRestoreItemID()
end

function s_CSM_IntelCenter_SettlementUI:ExitGroup()
  if self._SwitcherHandle then
    self._SwitcherHandle:OnSystemExit()
  end
end

function s_CSM_IntelCenter_SettlementUI:BuildBalatroDifficultyText()
  if not (self:IsBalatro() or self:IsBalatroEntranceUI()) or self._Data == nil then
    return ""
  end
  local levelId = self._Data.LevelID or 0
  local currentRound = self._Data.RoundNum or 0
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local context = self._BalatroCharacterContext
  local displayIndex = context and context.DisplayIndex or nil
  local roman = displayIndex and _SP.LocalizeUtil.GetRomaNumberText(displayIndex) or ""
  local difficultyFmt = _SP.MultiLanguageManager:GetLanguageTransData(locIDs.Settlement_DifficultyFormat)
  local difficultyText = _SP.LocalizeUtil.FormatText(difficultyFmt, roman)
  local maxRound = self:GetMaxRoundByLevelId(levelId)
  return string.format("%s %d/%d", difficultyText, currentRound, maxRound or 0)
end

function s_CSM_IntelCenter_SettlementUI:IsInNightmare()
  if self._Data == nil then
    return false
  end
  local levelId = self._Data.LevelID or 0
  if levelId <= 0 then
    return false
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, levelId)
  if not levelRow then
    return false
  end
  local hellStart = levelRow.HellStartRoundIndex or 0
  local currentRound = self._Data.RoundNum or 0
  return hellStart > 0 and hellStart < currentRound
end

function s_CSM_IntelCenter_SettlementUI:GetTotalRoundsIncludingHell(levelId)
  return self:GetMaxRoundByLevelId(levelId)
end

function s_CSM_IntelCenter_SettlementUI:GetBlindRewardBreakdown()
  if not self:IsBalatro() and not self:IsBalatroEntranceUI() then
    return {}
  end
  local balatro = self:GetOtherSubModule("Balatro")
  if nil == balatro then
    return {}
  end
  local logicDriver = balatro:GetSubModuleSystem("LogicDriver")
  local gameController = logicDriver and logicDriver.GameController
  local gameManager = gameController and gameController.GameManager
  if nil == gameManager or nil == gameManager.CalcBlindReward then
    return {}
  end
  local isWin = self._Data and self._Data.bWin or false
  local result = gameManager:CalcBlindReward(isWin)
  return result and result.breakdown or {}
end

function s_CSM_IntelCenter_SettlementUI:GetBattlePassUpdateParam()
  if self._BattlePassModule == nil or nil == self._BattlePassId then
    return nil
  end
  return self._BattlePassModule:GetBattlePassUpdateParam(self._BattlePassId)
end

function s_CSM_IntelCenter_SettlementUI:RegisterBattlePassDataUpdate(luaObject, callback)
  if self._BattlePassModule == nil then
    _SP.Logger.LogWarn("[IntelCenterSettlementUI] BattlePass module nil\239\188\140\230\179\168\229\134\140\232\167\130\229\175\159\232\128\133\229\164\177\232\180\165")
    return 0
  end
  return self._BattlePassModule:RegisterBattlePassDataUpdate(luaObject, callback)
end

function s_CSM_IntelCenter_SettlementUI:UnRegisterBattlePassDataUpdate(bindID)
  if nil == bindID or 0 == bindID then
    return
  end
  if self._BattlePassModule and self._BattlePassModule.UnregisterBattlePassDataUpdate then
    self._BattlePassModule:UnregisterBattlePassDataUpdate(bindID)
  end
end

function s_CSM_IntelCenter_SettlementUI:_OnBattlePassDataUpdate(updateParam)
  _SP.Logger.LogFormat("[IntelCenterSettlementUI] OnBattlePassDataUpdate updateParam=%s", updateParam and tostring(updateParam.GainedExp) or "nil")
  self:_NotifyDataChanged()
end

function s_CSM_IntelCenter_SettlementUI:_GetSegmentTotalRounds(levelID, levelRow, roundNum)
  local hellStart = levelRow.HellStartRoundIndex or 0
  local bNormalOnly = self._Data and self._Data.bNormalSegmentOnly and true or false
  if hellStart <= 0 then
    return self:GetMaxRoundByLevelId(levelID)
  end
  if bNormalOnly then
    return hellStart - 1
  end
  if roundNum >= hellStart then
    return self:GetTotalRoundsIncludingHell(levelID)
  end
  return hellStart - 1
end

function s_CSM_IntelCenter_SettlementUI:_GetBattlePassExpByField(fieldID, roundIndex)
  if not (fieldID and not (fieldID <= 0) and roundIndex) or roundIndex <= 0 then
    return 0
  end
  local fieldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVEFieldTable)
  if not fieldTable then
    return 0
  end
  for _, row in pairs(fieldTable) do
    if row.FieldID == fieldID and row.RoundIndex == roundIndex then
      return row.BattlePassExpNum or 0
    end
  end
  _SP.Logger.LogCfgError("P_BalatroPVEFieldTable", nil, "BattlePassExpNum", "[s_CSM_IntelCenter_SettlementUI:_GetBattlePassExpByField] no row for fieldID=%d roundIndex=%d", fieldID, roundIndex)
  return 0
end

function s_CSM_IntelCenter_SettlementUI:CalcSettlementBattlePassExp()
  if not self._Data then
    return 0
  end
  local levelID = self._Data.LevelID
  local roundNum = self._Data.RoundNum or 0
  local bWin = self._Data.bWin and true or false
  local failReason = self._Data.FailReason
  local failReasonNone = _SP.MsgEnum.EnmBalatroFailReason.BALATRO_FAIL_REASON_NONE
  local bTrueClear = bWin and (nil == failReason or failReason == failReasonNone)
  if not levelID or levelID <= 0 then
    return 0
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, levelID)
  if not levelRow then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", levelID, nil, "[s_CSM_IntelCenter_SettlementUI:CalcSettlementBattlePassExp] levelID=%d \228\184\141\229\156\168\232\161\168\228\184\173", levelID)
    return 0
  end
  local fieldID = levelRow.FieldID
  if not fieldID or fieldID <= 0 then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", levelID, "FieldID", "[s_CSM_IntelCenter_SettlementUI:CalcSettlementBattlePassExp] levelID=%d FieldID \231\169\186", levelID)
    return 0
  end
  local upperRound
  if bTrueClear then
    upperRound = self:_GetSegmentTotalRounds(levelID, levelRow, roundNum)
  else
    upperRound = roundNum - 1
  end
  return self:_GetBattlePassExpByField(fieldID, upperRound)
end

function s_CSM_IntelCenter_SettlementUI:GetMaxRoundByLevelId(levelId)
  if not levelId or levelId <= 0 then
    return 0
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, levelId)
  if not levelRow or not levelRow.FieldID then
    return 0
  end
  local fieldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVEFieldTable)
  if not fieldTable then
    return 0
  end
  local maxRound = 0
  for _, row in pairs(fieldTable) do
    if row.FieldID == levelRow.FieldID and row.RoundIndex and maxRound < row.RoundIndex then
      maxRound = row.RoundIndex
    end
  end
  return maxRound
end

function s_CSM_IntelCenter_SettlementUI:OpenCoffeeSettlement(LevelID, StarIndexes, bSuccess, TotalScore, OrderCount, CostSeconds, FirstRewardList, bSkipFirstPage)
  local activeParams = {
    SystemFunctionType = _GetSystemFunctionTypeGinkgoCafe(),
    LevelID = LevelID,
    StarIndexes = StarIndexes,
    bSuccess = true == bSuccess,
    bWin = true == bSuccess,
    TotalScore = TotalScore,
    OrderCount = OrderCount,
    CostSeconds = CostSeconds,
    FirstRewardList = FirstRewardList,
    bSkipFirstPage = bSkipFirstPage
  }
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("IntelSettlementUI", activeParams, "GinkgoCafe")
end

function s_CSM_IntelCenter_SettlementUI:GetSkipFirstPage()
  if self:IsGinkgoCafe() then
    return self._Data and self._Data.bSkipFirstPage == true
  end
  return false
end

function s_CSM_IntelCenter_SettlementUI:CloseCoffeeSettlement()
  self.ParentSubModule:CloseWidget("UMG_CoffeeMake_Settlement_Info")
  self.ParentSubModule:CloseWidget("UMG_IntelCenter_CompleteSettlement_V2")
  self.ParentSubModule:CloseWidget("UMG_IntelCenter_InterruptSettlement_V2")
  self:_UnregisterRewardEventListeners()
  self:_UnregisterStaminaListener()
  self._Data = nil
  self._RewardItems = {}
end

function s_CSM_IntelCenter_SettlementUI:Reward_GetItems()
  return self._RewardItems or {}
end

function s_CSM_IntelCenter_SettlementUI:Reward_OnRetryClicked()
  self:_BoxReward_DoRestart()
end

function s_CSM_IntelCenter_SettlementUI:Reward_OnLeaveClicked()
  self:_BoxReward_DoExit()
end

function s_CSM_IntelCenter_SettlementUI:GMTest_FireBalatroGameEnded(data)
  self:_OnBalatroGameEnded(data)
end

function s_CSM_IntelCenter_SettlementUI:GMTest_FireCoffeeRepeatableRewardClaimed(rewards)
  self:_OnCoffeeRepeatableRewardClaimed(rewards)
end

function s_CSM_IntelCenter_SettlementUI:IsComplete()
  if self._Data == nil then
    return false
  end
  return self._Data.bWin == true
end

function s_CSM_IntelCenter_SettlementUI:IsClaimable()
  if self._Data == nil then
    return false
  end
  if self._Data.bWin == true then
    return true
  end
  if self:IsBalatro() or self:IsBalatroEntranceUI() then
    return (self._Data.MaxBoxNum or 0) > 0
  end
  return false
end

function s_CSM_IntelCenter_SettlementUI:IsFirstWin()
  if self._Data == nil then
    return false
  end
  if self._Data.bFirstPass == true then
    return true
  end
  if nil ~= self._Data.FirstRewardList and #self._Data.FirstRewardList > 0 then
    return true
  end
  return false
end

function s_CSM_IntelCenter_SettlementUI:IsBalatro()
  return self._Data ~= nil and self._Data.SystemFunctionType == _GetSystemFunctionTypeBalatro()
end

function s_CSM_IntelCenter_SettlementUI:IsGinkgoCafe()
  return self._Data ~= nil and self._Data.SystemFunctionType == _GetSystemFunctionTypeGinkgoCafe()
end

function s_CSM_IntelCenter_SettlementUI:IsBalatroEntranceUI()
  return self._Data ~= nil and self._Data.SystemFunctionType == _GetSystemFunctionTypeBalatroEntranceUI()
end

function s_CSM_IntelCenter_SettlementUI:ShouldShowStarRow()
  return self:IsGinkgoCafe()
end

function s_CSM_IntelCenter_SettlementUI:ShouldShowDifficulty()
  return self:IsBalatro() or self:IsBalatroEntranceUI()
end

function s_CSM_IntelCenter_SettlementUI:GetStarLitFlags()
  if not self:IsGinkgoCafe() then
    return {
      false,
      false,
      false
    }
  end
  local lvl = self._Data and self._Data.Star or 0
  return {
    lvl >= 1,
    lvl >= 2,
    lvl >= 3
  }
end

function s_CSM_IntelCenter_SettlementUI:_CalcInitialBoxNum()
  if not self:IsClaimable() then
    return 0
  end
  local maxBox = self:BoxReward_GetMaxBoxNum()
  local staminaPerBox = self:BoxReward_GetStaminaPerBox()
  if staminaPerBox <= 0 then
    return math.max(1, maxBox)
  end
  local affordable = math.floor(self:GetCurrentStamina() / staminaPerBox)
  return math.max(1, math.min(maxBox, affordable))
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_GetCurrentBoxNum()
  return self._BoxReward.CurrentBoxNum
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_GetMaxBoxNum()
  if self._Data == nil then
    return 0
  end
  if self:IsGinkgoCafe() then
    return self:BoxReward_GetCoffeeMaxBoxNum()
  end
  return self._Data.MaxBoxNum or 0
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_GetStaminaPerBox()
  if self._Data == nil then
    return 0
  end
  if self:IsBalatro() or self:IsBalatroEntranceUI() then
    return tonumber(self:_GetBalatroConstByKey("RepeatedStaminaCost")) or 0
  elseif self:IsGinkgoCafe() then
    local row = self:_GetCoffeeStageRow()
    if row then
      return tonumber(row.ReplayRiskCost) or 0
    end
  end
  return 0
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_GetStaminaCost()
  return self._BoxReward.CurrentBoxNum * self:BoxReward_GetStaminaPerBox()
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_IsStaminaSufficient()
  return self:GetCurrentStamina() >= self:BoxReward_GetStaminaCost()
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_CanPrev()
  return self._BoxReward.CurrentBoxNum > 1
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_CanNext()
  return self._BoxReward.CurrentBoxNum < self:BoxReward_GetMaxBoxNum()
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_GetCoffeeMaxBoxNum()
  if not self._Data or not self._Data.bSuccess then
    return 0
  end
  local StageData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeStage, self._Data.LevelID)
  if not StageData then
    _SP.Logger.LogCfgError("P_CoffeeStage", self._Data.LevelID, nil, "[s_CSM_IntelCenter_SettlementUI:BoxReward_GetCoffeeMaxBoxNum] P_CoffeeStage not found for LevelID: %d", self._Data.LevelID)
    return 0
  end
  if StageData.CoffeeGameMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Normal then
    return 1
  elseif StageData.CoffeeGameMode == _SP.DataManager.DataEnumTypeConfig.ECoffeeGameMode.Endless then
    local ScoreRewardNum = StageData.ScoreRewardNum
    if not ScoreRewardNum or 0 == #ScoreRewardNum then
      return 0
    end
    local MaxNum = 0
    for _, ScoreRewardNumStr in pairs(ScoreRewardNum) do
      local RequireScore, Num = ScoreRewardNumStr:match("^%s*(%d+)%s*=%s*(%d+)%s*$")
      RequireScore = tonumber(RequireScore)
      Num = tonumber(Num)
      if RequireScore <= self._Data.TotalScore then
        MaxNum = Num
      end
    end
    return MaxNum
  end
  return 0
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_ShouldShowBoxArea()
  return true
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_ShouldShowBoxControls()
  if not self:IsClaimable() then
    return false
  end
  if self:IsGinkgoCafe() then
    return self:BoxReward_GetCoffeeMaxBoxNum() > 1
  end
  return self:BoxReward_GetMaxBoxNum() > 1
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_GetRewardItems()
  local result = {}
  local mul = self._BoxReward.CurrentBoxNum
  for i, base in ipairs(self._RewardItemsBase) do
    result[i] = {
      itemId = base.itemId,
      itemNum = base.baseItemNum * mul
    }
  end
  return result
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_GetLeftBtnAction()
  if self:IsBalatro() or self:IsBalatroEntranceUI() then
    if self:IsFirstWin() then
      return "SkipAndExit"
    end
    return "Skip"
  end
  if not self:IsClaimable() then
    return "Restart"
  end
  if self:IsFirstWin() then
    return "Skip"
  end
  return "SkipAndExit"
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_GetRightBtnAction()
  if self:IsBalatro() or self:IsBalatroEntranceUI() then
    return "Claim"
  end
  if self:IsClaimable() then
    return "Claim"
  end
  return "Exit"
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_OnPrevClicked()
  if not self:BoxReward_CanPrev() then
    return
  end
  self._BoxReward.CurrentBoxNum = self._BoxReward.CurrentBoxNum - 1
  self:_NotifyDataChanged()
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_OnNextClicked()
  if not self:BoxReward_CanNext() then
    return
  end
  self._BoxReward.CurrentBoxNum = self._BoxReward.CurrentBoxNum + 1
  self:_NotifyDataChanged()
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_OnLeftBtnClicked()
  local action = self:BoxReward_GetLeftBtnAction()
  if "Skip" == action then
    self:_BoxReward_DoSkip()
  elseif "SkipAndExit" == action then
    self:_BoxReward_DoSkipAndExit()
  elseif "Restart" == action then
    self:_BoxReward_DoRestart()
  end
end

function s_CSM_IntelCenter_SettlementUI:BoxReward_OnRightBtnClicked()
  local action = self:BoxReward_GetRightBtnAction()
  if "Claim" == action then
    if self:BoxReward_IsStaminaSufficient() then
      self:_BoxReward_DoClaim()
    else
      self:_BoxReward_DoOpenStaminaInsufficientPopup()
    end
  elseif "Exit" == action then
    self:_BoxReward_DoExit()
  end
end

function s_CSM_IntelCenter_SettlementUI:_BoxReward_DoClaim()
  if self._BoxReward.bBalatroSettled and (not self:IsBalatro() or not self._Data.bGiveUpPreSent) then
    return
  end
  local failReason = self._Data and self._Data.FailReason or _SP.MsgEnum.EnmBalatroFailReason.BALATRO_FAIL_REASON_NONE
  if self:IsBalatro() then
    if self._Data and self._Data.bGiveUpPreSent then
      self:_BalatroBackToBigWorld()
      return
    end
    local logicDriver = self:_GetBalatroLogicDriver()
    if nil == logicDriver or nil == logicDriver.Req_BalatroEndAndClaim then
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoClaim] LogicDriver or Req_BalatroEndAndClaim missing, fallback to BalatroCommon")
      local sm = self:GetOtherSubModule("BalatroCommon")
      if sm then
        sm:ReqBalatroEnd(self._BoxReward.CurrentBoxNum, failReason)
      end
      return
    end
    logicDriver:Req_BalatroEndAndClaim(self._BoxReward.CurrentBoxNum, failReason)
  elseif self:IsBalatroEntranceUI() then
    local sm = self:GetOtherSubModule("BalatroEntrance")
    if nil == sm then
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoClaim] SubModule BalatroEntrance not found")
      return
    end
    sm:Req_BalatroEnd(self._BoxReward.CurrentBoxNum, failReason)
  elseif self:IsGinkgoCafe() then
    local sm = self:GetOtherSubModule("CoffeeMake")
    if nil == sm then
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoClaim] SubModule CoffeeMake not found")
      return
    end
    sm:RequestClaimRepeatableReward(self._Data.LevelID, self._BoxReward.CurrentBoxNum)
  end
end

function s_CSM_IntelCenter_SettlementUI:_BoxReward_DoSkip()
  if self._BoxReward.bBalatroSettled and (not self:IsBalatro() or not self._Data.bGiveUpPreSent) then
    return
  end
  local failReason = self._Data and self._Data.FailReason or _SP.MsgEnum.EnmBalatroFailReason.BALATRO_FAIL_REASON_NONE
  if self:IsBalatro() then
    if self._Data and self._Data.bGiveUpPreSent then
      self:_BalatroBackToBigWorld()
      return
    end
    local logicDriver = self:_GetBalatroLogicDriver()
    if nil == logicDriver or nil == logicDriver.Req_BalatroEndAndSkip then
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoSkip] LogicDriver or Req_BalatroEndAndSkip missing, fallback to BalatroCommon")
      local sm = self:GetOtherSubModule("BalatroCommon")
      if sm then
        sm:ReqBalatroEnd(0, failReason)
      end
      return
    end
    logicDriver:Req_BalatroEndAndSkip(failReason)
  elseif self:IsBalatroEntranceUI() then
    local sm = self:GetOtherSubModule("BalatroEntrance")
    if nil == sm then
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoSkip] SubModule BalatroEntrance not found")
      return
    end
    sm:Req_BalatroEnd(0, failReason)
  elseif self:IsGinkgoCafe() then
    self._RewardItems = self:_BuildRewardItemsFromTyped(self._Data.FirstRewardList, true)
    self:_NotifyDataChanged({bGotoDetailPhase = true})
  end
end

function s_CSM_IntelCenter_SettlementUI:_BoxReward_DoSkipAndExit()
  if self._BoxReward.bBalatroSettled and (not self:IsBalatro() or not self._Data.bGiveUpPreSent) then
    return
  end
  local failReason = self._Data and self._Data.FailReason or _SP.MsgEnum.EnmBalatroFailReason.BALATRO_FAIL_REASON_NONE
  if self:IsBalatro() then
    if self._Data and self._Data.bGiveUpPreSent then
      self:_BalatroBackToBigWorld()
      return
    end
    local logicDriver = self:_GetBalatroLogicDriver()
    if nil == logicDriver or nil == logicDriver.Req_BalatroEndAndExitToEntrance then
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoSkipAndExit] LogicDriver or Req_BalatroEndAndSkipAndExit missing, fallback to BalatroCommon")
      local sm = self:GetOtherSubModule("BalatroCommon")
      if sm then
        sm:ReqBalatroEnd(0, failReason)
      end
      return
    end
    logicDriver:Req_BalatroEndAndExitToEntrance(0, failReason)
  elseif self:IsBalatroEntranceUI() then
    local sm = self:GetOtherSubModule("BalatroEntrance")
    if sm then
      sm:Req_BalatroEnd(0, failReason)
    else
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoSkipAndExit] SubModule BalatroEntrance not found")
    end
  elseif self:IsGinkgoCafe() then
    self:CloseCoffeeSettlement()
    self:_CompleteCoffeeSettlementStep()
    _SP.SystemFunctionController:SwitchMutexGroup("GinkgoCafe", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "GinkgoCafe", {}, false)
  end
end

function s_CSM_IntelCenter_SettlementUI:_RestartBalatroGame(levelId, failReason)
  self._bPendingBalatroRestart = true
  local balatro = self:GetOtherSubModule("Balatro")
  if nil == balatro then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BalatroBackToBigWorld] SubModule Balatro not found")
    return
  end
  local logicDriver = balatro:GetSubModuleSystem("LogicDriver")
  if nil == logicDriver then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BalatroBackToBigWorld] System LogicDriver not found")
    return
  end
  logicDriver:RestartGame(self, levelId, failReason)
end

function s_CSM_IntelCenter_SettlementUI:_RestartEntranceBalatroGame(levelId)
  self:ExitGroup()
  local sm = self:GetOtherSubModule("BalatroEntrance")
  if sm and sm.Req_BalatroStart then
    sm._bPendingRestartTravel = true
    sm:Req_BalatroStart(levelId)
  else
    _SP.Logger.LogWarn("[_RestartEntranceBalatroGame] BalatroEntrance module or Req_BalatroStart missing")
  end
end

function s_CSM_IntelCenter_SettlementUI:_BoxReward_DoRestart()
  local levelId = self._Data and self._Data.LevelID or 0
  local failReason = self._Data and self._Data.FailReason or _SP.MsgEnum.EnmBalatroFailReason.BALATRO_FAIL_REASON_GIVE_UP
  if self:IsBalatro() then
    self:_RestartBalatroGame(levelId, failReason)
  elseif self:IsBalatroEntranceUI() then
    if self._bEntranceSettlementCompleted then
      self:_RestartEntranceBalatroGame(levelId)
      return
    end
    local sm = self:GetOtherSubModule("BalatroEntrance")
    if sm then
      self._PendingEntranceRestartLevelId = levelId
      sm:Req_BalatroEnd(0, failReason)
    else
      _SP.Logger.LogError("[_BoxReward_DoRestart] SubModule BalatroEntrance not found")
    end
  elseif self:IsGinkgoCafe() then
    local CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
    if CoffeeMakeModule then
      local CurrentStageID = self._Data and self._Data.LevelID or 0
      if CurrentStageID > 0 then
        CoffeeMakeModule:RequestStartStage(CurrentStageID)
      else
        _SP.Logger.LogWarn("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoRestart] CurrentStageID is not found")
      end
    else
      _SP.Logger.LogWarn("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoRestart] SubModule CoffeeMake not found")
    end
    self:CloseCoffeeSettlement()
    self:_CompleteCoffeeSettlementStep()
  end
end

function s_CSM_IntelCenter_SettlementUI:_BoxReward_DoExit()
  if self:IsBalatro() then
    self:_BalatroBackToEntranceUI()
  elseif self:IsBalatroEntranceUI() then
    self:ExitGroup()
  elseif self:IsGinkgoCafe() then
    self:CloseCoffeeSettlement()
    self:_CompleteCoffeeSettlementStep()
    _SP.SystemFunctionController:SwitchMutexGroup("GinkgoCafe", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "GinkgoCafe", {}, false)
  end
end

function s_CSM_IntelCenter_SettlementUI:_BoxReward_DoOpenStaminaInsufficientPopup()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.IntelCenter
  }, "StaminaExchangeUI")
  local popup = self:GetOtherSubModule("Popup")
  if nil == popup then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BoxReward_DoOpenStaminaInsufficientPopup] SubModule Popup not found")
    return
  end
  local locID = self.ParentSubModule.SubModuleConfig.LocIDTable.StaminaInsufficient
  popup:ShowToastWidgetByID(locID)
end

function s_CSM_IntelCenter_SettlementUI:_CompleteCoffeeSettlementStep()
  local CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  if nil == CoffeeMakeModule then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_CompleteCoffeeSettlementStep] SubModule CoffeeMake not found")
    return
  end
  local Process = CoffeeMakeModule:GetCoffeeMakeProcessV2()
  if nil == Process or nil == Process.CurrentStepInstance then
    return
  end
  local Instance = Process.CurrentStepInstance
  local SettlementStepType = CoffeeMakeModule.SubModuleConfig.CoffeeMakeProcessStepType.Settlement
  if Instance.StepType == SettlementStepType then
    Instance:CompleteStep()
  end
end

function s_CSM_IntelCenter_SettlementUI:_BalatroBackToEntranceUI()
  local balatro = self:GetOtherSubModule("Balatro")
  if nil == balatro then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BalatroBackToEntranceUI] SubModule Balatro not found")
    return
  end
  local logicDriver = balatro:GetSubModuleSystem("LogicDriver")
  if nil == logicDriver then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_BalatroBackToEntranceUI] System LogicDriver not found")
    return
  end
  logicDriver:OnSettlementEnd(self)
end

function s_CSM_IntelCenter_SettlementUI:_BalatroBackToBigWorld()
  self:_BalatroBackToEntranceUI()
end

function s_CSM_IntelCenter_SettlementUI:_RegisterRewardEventListeners()
  if self:IsBalatro() then
    local logicDriver = self:_GetBalatroLogicDriver()
    if logicDriver and logicDriver.OnGameEnded then
      self._OnGameEndedBindID = logicDriver.OnGameEnded:Register(self, self._OnBalatroGameEnded)
    else
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_RegisterRewardEventListeners] LogicDriver or OnGameEnded not found for Balatro path")
    end
  elseif self:IsBalatroEntranceUI() then
    local sm = self:GetOtherSubModule("BalatroEntrance")
    if sm then
      self._OnEventBalatroEndBindID = sm:RegistOnBalatroEnd(self, self._OnEntranceBalatroEnd)
    else
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_RegisterRewardEventListeners] SubModule BalatroEntrance not found for BalatroEntranceUI path")
    end
  elseif self:IsGinkgoCafe() then
    local coffeeSys = self:_GetCoffeeMakeSystem()
    if coffeeSys and coffeeSys.Delegate_RepeatableRewardClaimed then
      coffeeSys.Delegate_RepeatableRewardClaimed:Bind(self, self._OnCoffeeRepeatableRewardClaimed)
      self._bCoffeeRewardClaimedBound = true
    else
      _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_RegisterRewardEventListeners] CoffeeMakeSystem or Delegate_RepeatableRewardClaimed not found for GinkgoCafe path")
    end
  end
end

function s_CSM_IntelCenter_SettlementUI:_UnregisterRewardEventListeners()
  if self._OnGameEndedBindID ~= nil then
    local logicDriver = self:_GetBalatroLogicDriver()
    if logicDriver and logicDriver.OnGameEnded then
      logicDriver.OnGameEnded:UnRegister(self._OnGameEndedBindID)
    end
    self._OnGameEndedBindID = nil
  end
  if nil ~= self._OnEventBalatroEndBindID then
    local sm = self:GetOtherSubModule("BalatroEntrance")
    if sm then
      sm:UnRegistOnBalatroEnd(self._OnEventBalatroEndBindID)
    end
    self._OnEventBalatroEndBindID = nil
  end
  if self._bCoffeeRewardClaimedBound then
    local coffeeSys = self:_GetCoffeeMakeSystem()
    if coffeeSys and coffeeSys.Delegate_RepeatableRewardClaimed then
      coffeeSys.Delegate_RepeatableRewardClaimed:UnBind()
    end
    self._bCoffeeRewardClaimedBound = false
  end
end

function s_CSM_IntelCenter_SettlementUI:_OnBalatroGameEnded(data)
  self._BoxReward.bBalatroSettled = true
  if self._bPendingBalatroRestart then
    self._bPendingBalatroRestart = nil
    self._RewardItems = self:_MergeRewardItems(data and data.first_pass_rewards or {}, data and data.repeated_rewards or {})
    return
  end
  if nil == data then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_OnBalatroGameEnded] data is nil, fallback to BackToBigWorld")
    self:_BalatroBackToBigWorld()
    return
  end
  if self._Data and self._Data.bGiveUpPreSent then
    self._RewardItems = self:_MergeRewardItems(data.first_pass_rewards or {}, data.repeated_rewards or {})
    return
  end
  self._RewardItems = self:_MergeRewardItems(data.first_pass_rewards or {}, data.repeated_rewards or {})
  if _SP.SPUtil.CountTableNum(self._RewardItems) <= 0 then
    self:_BalatroBackToBigWorld()
  else
    self:_NotifyDataChanged({bGotoDetailPhase = true})
  end
end

function s_CSM_IntelCenter_SettlementUI:_OnEntranceBalatroEnd(result, first_pass_rewards, repeated_rewards)
  local pendingRestartLevelId = self._PendingEntranceRestartLevelId
  self._PendingEntranceRestartLevelId = nil
  if 0 ~= result then
    _SP.Logger.LogError(string.format("[s_CSM_IntelCenter_SettlementUI:_OnEntranceBalatroEnd] result=%s, fallback to ExitGroup", tostring(result)))
    self:ExitGroup()
    return
  end
  self._BoxReward.bBalatroSettled = true
  if pendingRestartLevelId and pendingRestartLevelId > 0 then
    self:_RestartEntranceBalatroGame(pendingRestartLevelId)
    return
  end
  self._bEntranceSettlementCompleted = true
  self._RewardItems = self:_MergeRewardItems(first_pass_rewards or {}, repeated_rewards or {})
  if _SP.SPUtil.CountTableNum(self._RewardItems) <= 0 then
    self:ExitGroup()
  else
    self:_NotifyDataChanged({bGotoDetailPhase = true})
  end
end

function s_CSM_IntelCenter_SettlementUI:_OnCoffeeRepeatableRewardClaimed(rewards)
  local firstRewardsItemIdCount = self:_TypedRewardListToItemIdCount(self._Data and self._Data.FirstRewardList)
  self._RewardItems = self:_MergeRewardItems(firstRewardsItemIdCount, rewards or {})
  self:_NotifyDataChanged({bGotoDetailPhase = true})
end

function s_CSM_IntelCenter_SettlementUI:_MergeRewardItems(firstPassList, repeatedList)
  local result = {}
  for _, v in ipairs(firstPassList or {}) do
    result[#result + 1] = {
      itemId = v.item_id,
      itemNum = v.count,
      bIsFirstClear = true
    }
  end
  for _, v in ipairs(repeatedList or {}) do
    result[#result + 1] = {
      itemId = v.item_id,
      itemNum = v.count,
      bIsFirstClear = false
    }
  end
  return result
end

function s_CSM_IntelCenter_SettlementUI:_TypedRewardListToItemIdCount(typedList)
  local result = {}
  if nil == typedList then
    return result
  end
  for _, v in ipairs(typedList) do
    result[#result + 1] = {
      item_id = v.itemId,
      count = v.itemNum
    }
  end
  return result
end

function s_CSM_IntelCenter_SettlementUI:_BuildRewardItemsFromTyped(typedList, bFirstClear)
  local result = {}
  if nil == typedList then
    return result
  end
  for _, v in ipairs(typedList) do
    result[#result + 1] = {
      itemId = v.itemId,
      itemNum = v.itemNum,
      bIsFirstClear = bFirstClear
    }
  end
  return result
end

function s_CSM_IntelCenter_SettlementUI:_GetBalatroLogicDriver()
  local balatro = self:GetOtherSubModule("Balatro")
  if nil == balatro then
    _SP.Logger.LogWarn("[s_CSM_IntelCenter_SettlementUI:_GetBalatroLogicDriver] SubModule Balatro not found")
    return nil
  end
  return balatro:GetSubModuleSystem("LogicDriver")
end

function s_CSM_IntelCenter_SettlementUI:_GetCoffeeMakeSystem()
  local coffeeMake = self:GetOtherSubModule("CoffeeMake")
  if nil == coffeeMake then
    _SP.Logger.LogWarn("[s_CSM_IntelCenter_SettlementUI:_GetCoffeeMakeSystem] SubModule CoffeeMake not found")
    return nil
  end
  if coffeeMake.GetCoffeeMakeSystem then
    return coffeeMake:GetCoffeeMakeSystem()
  end
  return nil
end

function s_CSM_IntelCenter_SettlementUI:_GetStaminaSubSystem()
  if self._StaminaSubSystem ~= nil then
    return self._StaminaSubSystem
  end
  local intelCenter = self:GetOtherSubModule("IntelCenter")
  if nil == intelCenter then
    _SP.Logger.LogWarn("[s_CSM_IntelCenter_SettlementUI:_GetStaminaSubSystem] SubModule IntelCenter not found")
    return nil
  end
  self._StaminaSubSystem = intelCenter:GetSubModuleSystem("Stamina")
  if self._StaminaSubSystem == nil then
    _SP.Logger.LogWarn("[s_CSM_IntelCenter_SettlementUI:_GetStaminaSubSystem] System 'Stamina' not found")
  end
  return self._StaminaSubSystem
end

function s_CSM_IntelCenter_SettlementUI:_RegisterStaminaListener()
  self:_UnregisterStaminaListener()
  local sub = self:_GetStaminaSubSystem()
  if nil == sub then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_RegisterStaminaListener] Stamina SubSystem not found")
    return
  end
  self._StaminaChangedBindID = sub:RegisterStaminaChangedDelegate(self, self._OnStaminaChanged)
end

function s_CSM_IntelCenter_SettlementUI:_UnregisterStaminaListener()
  if self._StaminaChangedBindID == nil then
    return
  end
  local sub = self:_GetStaminaSubSystem()
  if nil ~= sub then
    sub:UnRegisterStaminaChangedDelegate(self._StaminaChangedBindID)
  end
  self._StaminaChangedBindID = nil
end

function s_CSM_IntelCenter_SettlementUI:_OnStaminaChanged(staminaCurrent, staminaBefore)
  self:_NotifyDataChanged()
end

function s_CSM_IntelCenter_SettlementUI:_ParseRewardItems(active)
  if nil == active then
    _SP.Logger.LogError("[s_CSM_IntelCenter_SettlementUI:_ParseRewardItems] active is nil")
    return {}
  end
  local raw
  if active.SystemFunctionType == _GetSystemFunctionTypeBalatro() or active.SystemFunctionType == _GetSystemFunctionTypeBalatroEntranceUI() then
    raw = self:_GetBalatroConstByKey("RepeatedDropID")
    if nil == raw or "" == raw then
      _SP.Logger.LogWarn("[s_CSM_IntelCenter_SettlementUI:_ParseRewardItems] P_BalatroConst[Key=RepeatedDropID] \228\184\186\231\169\186")
    end
  elseif active.SystemFunctionType == _GetSystemFunctionTypeGinkgoCafe() then
    local row = self:_GetCoffeeStageRowByLevelID(active.LevelID)
    if nil == row then
      _SP.Logger.LogWarn(string.format("[s_CSM_IntelCenter_SettlementUI:_ParseRewardItems] P_CoffeeStage \230\137\190\228\184\141\229\136\176 LevelID=%s \232\161\140", tostring(active.LevelID)))
    else
      raw = row.ReplayReward
      local bEmpty = nil == raw or "string" == type(raw) and "" == raw or type(raw) == "table" and 0 == #raw
      if bEmpty then
        _SP.Logger.LogWarn(string.format("[s_CSM_IntelCenter_SettlementUI:_ParseRewardItems] P_CoffeeStage[%s].ReplayReward \228\184\186\231\169\186", tostring(active.LevelID)))
      end
    end
  else
    _SP.Logger.LogError(string.format("[s_CSM_IntelCenter_SettlementUI:_ParseRewardItems] \230\156\170\232\175\134\229\136\171\231\154\132 SystemFunctionType=%s", tostring(active.SystemFunctionType)))
  end
  return self:_ParseItemString(raw)
end

function s_CSM_IntelCenter_SettlementUI:_AppendItemEntry(result, segment)
  if type(segment) ~= "string" or "" == segment then
    return
  end
  local idStr, numStr = string.match(segment, "([^=]+)=([^=]+)")
  if idStr and numStr then
    local itemId = tonumber(idStr)
    local itemNum = tonumber(numStr)
    if itemId and itemNum then
      result[#result + 1] = {itemId = itemId, baseItemNum = itemNum}
    end
  end
end

function s_CSM_IntelCenter_SettlementUI:_ParseItemString(raw)
  local result = {}
  if nil == raw then
    return result
  end
  if type(raw) == "table" then
    for _, segment in ipairs(raw) do
      self:_AppendItemEntry(result, segment)
    end
  elseif type(raw) == "string" then
    if "" == raw then
      return result
    end
    for segment in string.gmatch(raw, "([^#]+)") do
      self:_AppendItemEntry(result, segment)
    end
  end
  return result
end

function s_CSM_IntelCenter_SettlementUI:_GetCoffeeStageRow()
  if self._Data == nil then
    return nil
  end
  return self:_GetCoffeeStageRowByLevelID(self._Data.LevelID)
end

function s_CSM_IntelCenter_SettlementUI:_GetCoffeeStageRowByLevelID(levelID)
  if nil == levelID then
    return nil
  end
  local tab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CoffeeStage)
  if nil == tab then
    return nil
  end
  return tab[levelID]
end

function s_CSM_IntelCenter_SettlementUI:_NotifyDataChanged(Params)
  if self._DataChangedDelegate ~= nil then
    self._DataChangedDelegate:Broadcast(Params)
  end
end

return s_CSM_IntelCenter_SettlementUI
