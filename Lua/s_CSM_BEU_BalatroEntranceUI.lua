local s_CSM_BEU_BalatroEntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local RunStatusMap = ProtoCommMacroEnum.EnmBalatroRunStatus

function s_CSM_BEU_BalatroEntranceUI:OnConstruct()
  self.LOG_TAG = "[BalatroEntranceUI]"
  self.WIDGET_OUTSIDE = "UMG_Balatro_OutsideTheGame_V2"
  self.WIDGET_ENTRY = "UMG_Balatro_DifficultySelect_Main_V2"
  self.WIDGET_DIFFICULTY = "UMG_Balatro_DifficultySelect_V2"
  self.WIDGET_BATTLEPASS = "UMG_Balatro_BattlePass_Main"
  _SP.Logger.Log(self.LOG_TAG .. " OnConstruct")
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BalatroEntranceUI,
    AudioID = self.ParentSubModule.SubModuleConfig.AudioIDs.Audio_EnterEntry or 0
  })
  self.OnEventRefreshEntry = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventRefreshDifficulty = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventBalatroEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventBalatroStartFailed = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_BEU_BalatroEntranceUI:OnInitialize()
  _SP.Logger.Log(self.LOG_TAG .. " OnInitialize")
  self.SystemDisable = false
  self.CurrentPlayerID = nil
  self.CurrentCharacterID = nil
  self.BalatroEntranceModule = self:GetOtherSubModule("BalatroEntrance")
  if not self.BalatroEntranceModule then
    _SP.Logger.LogError(self.LOG_TAG .. " OnInitialize BalatroEntranceModule is nil")
    return
  end
  self._BindID_OnGetRunInfo = self.BalatroEntranceModule:RegistOnGetRunInfo(self, self._OnGetRunInfo)
  self._BindID_OnBalatroEnd = self.BalatroEntranceModule:RegistOnBalatroEnd(self, self._OnBalatroEnd)
  self._BindID_OnBalatroStart = self.BalatroEntranceModule:RegistOnBalatroStart(self, self._OnBalatroStart)
  self._BindID_OnBalatroStartFailed = self.BalatroEntranceModule:RegistOnBalatroStartFailed(self, self._OnBalatroStartFailed)
end

function s_CSM_BEU_BalatroEntranceUI:OnUnInitialize()
  _SP.Logger.Log(self.LOG_TAG .. " OnUnInitialize")
  if self.BalatroEntranceModule ~= nil then
    if nil ~= self._BindID_OnGetRunInfo then
      self.BalatroEntranceModule:UnRegistOnGetRunInfo(self._BindID_OnGetRunInfo)
      self._BindID_OnGetRunInfo = nil
    end
    if nil ~= self._BindID_OnBalatroEnd then
      self.BalatroEntranceModule:UnRegistOnBalatroEnd(self._BindID_OnBalatroEnd)
      self._BindID_OnBalatroEnd = nil
    end
    if nil ~= self._BindID_OnBalatroStart then
      self.BalatroEntranceModule:UnRegistOnBalatroStart(self._BindID_OnBalatroStart)
      self._BindID_OnBalatroStart = nil
    end
    if nil ~= self._BindID_OnBalatroStartFailed then
      self.BalatroEntranceModule:UnRegistOnBalatroStartFailed(self._BindID_OnBalatroStartFailed)
      self._BindID_OnBalatroStartFailed = nil
    end
  end
  if nil ~= self.OnEventRefreshEntry then
    self.OnEventRefreshEntry:RemoveAll()
  end
  if nil ~= self.OnEventRefreshDifficulty then
    self.OnEventRefreshDifficulty:RemoveAll()
  end
  if nil ~= self.OnEventBalatroEnd then
    self.OnEventBalatroEnd:RemoveAll()
  end
  if nil ~= self.OnEventBalatroStartFailed then
    self.OnEventBalatroStartFailed:RemoveAll()
  end
  self.SystemDisable = false
  self.CurrentPlayerID = nil
  self.CurrentCharacterID = nil
end

function s_CSM_BEU_BalatroEntranceUI:OnSystemFunctionEnable(Params, SystemFunctionType)
  self.SystemDisable = false
end

function s_CSM_BEU_BalatroEntranceUI:OnSystemFunctionDisable(Params, SystemFunctionType)
  self.SystemDisable = true
  self:TryExitSystem()
end

function s_CSM_BEU_BalatroEntranceUI:OnSystemFunctionLoad(Params, WaitingList)
  _SP.Logger.Log(self.LOG_TAG .. " OnSystemFunctionLoad")
  if WaitingList then
    self._WaitQueryHandle = WaitingList:RegisterWaitingList(self.LOG_TAG .. ":WaitQuery")
  end
  self:Req_BalatroQuery()
end

function s_CSM_BEU_BalatroEntranceUI:OnSystemFunctionActive(Params, SystemFunctionType)
  _SP.Logger.LogFormat("%s OnSystemFunctionActive SystemFunctionType=%s", self.LOG_TAG, tostring(SystemFunctionType))
  if self.SystemDisable then
    _SP.Logger.LogFormat("s_CSM_BEU_BalatroEntranceUI:OnSystemFunctionActive SystemDisable!")
    if self.HandleProxy then
      self.HandleProxy:OnSystemFunctionActiveFinish()
    end
    return
  end
  if not self.CurrentPlayerID then
    self:_ResolveDefaultPlayer()
  end
  self.ViewModel:OpenWidget(self.WIDGET_OUTSIDE)
end

function s_CSM_BEU_BalatroEntranceUI:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  _SP.Logger.LogFormat("%s OnSystemFunctionUpdate Reason=%s SystemFunctionType=%s", self.LOG_TAG, tostring(Reason), tostring(SystemFunctionType))
end

function s_CSM_BEU_BalatroEntranceUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  _SP.Logger.LogFormat("%s OnSystemFunctionDeActive SystemFunctionType=%s", self.LOG_TAG, tostring(SystemFunctionType))
  self:_FinishWaitQuery()
  local battlePassCtrl = self.ViewModel:GetWidgetLuaObject(self.WIDGET_BATTLEPASS)
  if battlePassCtrl and battlePassCtrl.bIsShow then
    local bNeedPlayCommonOutAnimation = battlePassCtrl.bNeedPlayCommonOutAnimation
    battlePassCtrl.bNeedPlayCommonOutAnimation = false
    self.ViewModel:CloseWidget(self.WIDGET_BATTLEPASS)
    battlePassCtrl.bNeedPlayCommonOutAnimation = bNeedPlayCommonOutAnimation
  end
  self.ViewModel:CloseWidget(self.WIDGET_OUTSIDE)
end

function s_CSM_BEU_BalatroEntranceUI:_FinishWaitQuery()
  if self._WaitQueryHandle then
    self._WaitQueryHandle:OnWaitingOver()
    self._WaitQueryHandle = nil
  end
end

function s_CSM_BEU_BalatroEntranceUI:OnSystemFunctionUnLoad(Params, SystemFunctionType)
  _SP.Logger.LogFormat("%s OnSystemFunctionUnLoad SystemFunctionType=%s", self.LOG_TAG, tostring(SystemFunctionType))
end

function s_CSM_BEU_BalatroEntranceUI:TryExitSystem()
  local BalatroModule = self:GetOtherSubModule("Balatro")
  if BalatroModule then
    local LogicDriver = BalatroModule:GetLogicDriver()
    if LogicDriver then
      LogicDriver:BackToBigWorld()
      return
    end
  end
  self:ExitSystemOnly()
end

function s_CSM_BEU_BalatroEntranceUI:ExitSystemOnly()
  self:_FinishWaitQuery()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_BEU_BalatroEntranceUI:_GetOutsideMainCtrl()
  return self.ViewModel:GetWidgetLuaObject(self.WIDGET_OUTSIDE)
end

function s_CSM_BEU_BalatroEntranceUI:OpenDifficultySelect(playerID)
  if playerID and not self:SelectPlayer(playerID) then
    return false
  end
  if not self.CurrentPlayerID or not self:IsCurrentPlayerChallengeAvailable() then
    _SP.Logger.LogWarn(self.LOG_TAG .. " OpenDifficultySelect ignored: current player cannot challenge")
    return false
  end
  local mainCtrl = self:_GetOutsideMainCtrl()
  if not mainCtrl or not mainCtrl.SwitchToPanel then
    return false
  end
  if mainCtrl.GetCurrentPanel and mainCtrl:GetCurrentPanel() ~= "Entry" then
    _SP.Logger.Log("[BalatroEntranceUI] OpenDifficultySelect ignored: currentPanel=" .. tostring(mainCtrl:GetCurrentPanel()))
    return false
  end
  mainCtrl:SwitchToPanel("DifficultySelect")
  return true
end

function s_CSM_BEU_BalatroEntranceUI:OpenEntry()
  local mainCtrl = self:_GetOutsideMainCtrl()
  if mainCtrl and mainCtrl.SwitchToPanel then
    mainCtrl:SwitchToPanel("Entry")
  end
end

function s_CSM_BEU_BalatroEntranceUI:OpenBattlePass()
  local mainCtrl = self:_GetOutsideMainCtrl()
  if not mainCtrl or not mainCtrl.SwitchToPanel then
    return
  end
  if mainCtrl.GetCurrentPanel and mainCtrl:GetCurrentPanel() ~= "Entry" then
    _SP.Logger.Log("[BalatroEntranceUI] OpenBattlePass ignored: currentPanel=" .. tostring(mainCtrl:GetCurrentPanel()))
    return
  end
  mainCtrl:SwitchToPanel("BattlePass")
end

function s_CSM_BEU_BalatroEntranceUI:GetCurFeatureKey()
  return "Balatro"
end

function s_CSM_BEU_BalatroEntranceUI:RegistOnRefreshEntry(luaobject, func, ...)
  return self.OnEventRefreshEntry:Register(luaobject, func, ...)
end

function s_CSM_BEU_BalatroEntranceUI:UnRegistOnRefreshEntry(handleid)
  return self.OnEventRefreshEntry:UnRegister(handleid)
end

function s_CSM_BEU_BalatroEntranceUI:RegistOnRefreshDifficulty(luaobject, func, ...)
  return self.OnEventRefreshDifficulty:Register(luaobject, func, ...)
end

function s_CSM_BEU_BalatroEntranceUI:UnRegistOnRefreshDifficulty(handleid)
  return self.OnEventRefreshDifficulty:UnRegister(handleid)
end

function s_CSM_BEU_BalatroEntranceUI:RegistOnBalatroEnd(luaobject, func, ...)
  return self.OnEventBalatroEnd:Register(luaobject, func, ...)
end

function s_CSM_BEU_BalatroEntranceUI:UnRegistOnBalatroEnd(handleid)
  return self.OnEventBalatroEnd:UnRegister(handleid)
end

function s_CSM_BEU_BalatroEntranceUI:RegistOnBalatroStartFailed(luaobject, func, ...)
  return self.OnEventBalatroStartFailed:Register(luaobject, func, ...)
end

function s_CSM_BEU_BalatroEntranceUI:UnRegistOnBalatroStartFailed(handleid)
  return self.OnEventBalatroStartFailed:UnRegister(handleid)
end

function s_CSM_BEU_BalatroEntranceUI:HasUnFinishedRun()
  return self.BalatroEntranceModule and self.BalatroEntranceModule:HasUnFinishedRun() or false
end

function s_CSM_BEU_BalatroEntranceUI:GetUnFinishedRunPlayerID()
  return self.BalatroEntranceModule and self.BalatroEntranceModule:GetUnFinishedRunPlayerID() or nil
end

function s_CSM_BEU_BalatroEntranceUI:GetUnFinishedRunInfo()
  return self.BalatroEntranceModule and self.BalatroEntranceModule:GetUnFinishedRunInfo() or nil
end

function s_CSM_BEU_BalatroEntranceUI:GetUnlockFields()
  return self.BalatroEntranceModule and self.BalatroEntranceModule:GetUnlockFields() or {}
end

function s_CSM_BEU_BalatroEntranceUI:GetCharacterCatalog()
  return self.BalatroEntranceModule and self.BalatroEntranceModule:GetCharacterCatalog() or {}
end

function s_CSM_BEU_BalatroEntranceUI:GetCurrentPlayerID()
  return self.CurrentPlayerID
end

function s_CSM_BEU_BalatroEntranceUI:GetCurrentCharacterID()
  return self.CurrentCharacterID
end

function s_CSM_BEU_BalatroEntranceUI:GetCurrentCharacter()
  return self.CurrentPlayerID and self:GetCharacterByPlayerID(self.CurrentPlayerID) or nil
end

function s_CSM_BEU_BalatroEntranceUI:GetCharacterByPlayerID(playerID)
  return self.BalatroEntranceModule and self.BalatroEntranceModule:GetCharacterByPlayerID(playerID) or nil
end

function s_CSM_BEU_BalatroEntranceUI:IsCharacterUnlocked(playerID)
  return self.BalatroEntranceModule and self.BalatroEntranceModule:IsCharacterUnlocked(playerID) or false
end

function s_CSM_BEU_BalatroEntranceUI:GetUnlockedPlayerIDs()
  return self.BalatroEntranceModule and self.BalatroEntranceModule:GetUnlockedPlayerIDs() or {}
end

function s_CSM_BEU_BalatroEntranceUI:GetCurrentPlayerLevels()
  return self:GetPlayerLevels(self.CurrentPlayerID)
end

function s_CSM_BEU_BalatroEntranceUI:GetPlayerLevels(playerID)
  if not self.BalatroEntranceModule or not self.CurrentPlayerID then
    return {}
  end
  return self.BalatroEntranceModule:GetLevelsByPlayerID(playerID)
end

function s_CSM_BEU_BalatroEntranceUI:IsCurrentPlayerChallengeAvailable()
  return self.BalatroEntranceModule and self.CurrentPlayerID and self.BalatroEntranceModule:IsPlayerChallengeAvailable(self.CurrentPlayerID) or false
end

function s_CSM_BEU_BalatroEntranceUI:GetCharacterProgress(playerID)
  if not self.BalatroEntranceModule then
    return 0, 0, false
  end
  return self.BalatroEntranceModule:GetCharacterProgress(playerID)
end

function s_CSM_BEU_BalatroEntranceUI:IsLevelUnlocked(levelID)
  return self.BalatroEntranceModule and self.BalatroEntranceModule:IsLevelUnlocked(levelID) or false
end

function s_CSM_BEU_BalatroEntranceUI:GetCurrentHighestUnlockedLevelID()
  return self:GetHighestUnlockedLevelIDByPlayerID(self.CurrentPlayerID)
end

function s_CSM_BEU_BalatroEntranceUI:GetHighestUnlockedLevelIDByPlayerID(playerID)
  if not self.BalatroEntranceModule or not self.CurrentPlayerID then
    return nil, false
  end
  return self.BalatroEntranceModule:GetHighestUnlockedLevelIDByPlayerID(playerID)
end

function s_CSM_BEU_BalatroEntranceUI:GetDifficultyDisplayIndex(levelId)
  local levelIdNum = tonumber(levelId)
  if not levelIdNum or levelIdNum <= 0 then
    _SP.Logger.LogWarn(self.LOG_TAG .. " GetDifficultyDisplayIndex invalid levelId=" .. tostring(levelId))
    return nil
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, levelIdNum)
  if not levelRow then
    _SP.Logger.LogWarn(string.format("%s GetDifficultyDisplayIndex level_id=%s not found", self.LOG_TAG, tostring(levelIdNum)))
    return nil
  end
  local playerID = tonumber(levelRow.CharacterID)
  if not playerID or playerID <= 0 or not self.BalatroEntranceModule then
    _SP.Logger.LogWarn(string.format("%s GetDifficultyDisplayIndex invalid PlayerID=%s level_id=%s", self.LOG_TAG, tostring(levelRow.CharacterID), tostring(levelIdNum)))
    return nil
  end
  for displayIndex, row in ipairs(self.BalatroEntranceModule:GetLevelsByPlayerID(playerID)) do
    if row and tonumber(row.ID) == levelIdNum then
      return displayIndex
    end
  end
  _SP.Logger.LogWarn(string.format("%s GetDifficultyDisplayIndex level_id=%s not in PlayerID=%s level list", self.LOG_TAG, tostring(levelIdNum), tostring(playerID)))
  return nil
end

function s_CSM_BEU_BalatroEntranceUI:_ShowToast(locID)
  if not locID or locID <= 0 then
    return
  end
  local popupModule = self:GetOtherSubModule("Popup")
  if popupModule then
    popupModule:ShowToastWidgetByID(locID)
  end
end

function s_CSM_BEU_BalatroEntranceUI:_ResolveDefaultPlayer()
  if not self.BalatroEntranceModule then
    self.CurrentPlayerID = nil
    self.CurrentCharacterID = nil
    return
  end
  local catalog = self:GetCharacterCatalog()
  local candidate = self.BalatroEntranceModule:GetUnFinishedRunPlayerID()
  if not self.BalatroEntranceModule:GetCharacterByPlayerID(candidate) then
    candidate = self.BalatroEntranceModule:GetLastPassedPlayerID()
  end
  if not self.BalatroEntranceModule:GetCharacterByPlayerID(candidate) then
    candidate = nil
    for _, character in ipairs(catalog) do
      if self.BalatroEntranceModule:IsCharacterUnlocked(character.PlayerID) then
        candidate = character.PlayerID
        break
      end
    end
  end
  if not candidate and catalog[1] then
    candidate = catalog[1].PlayerID
  end
  self.CurrentPlayerID = candidate
  self.CurrentCharacterID = candidate and self.BalatroEntranceModule:GetCharacterIDByPlayerID(candidate) or nil
end

function s_CSM_BEU_BalatroEntranceUI:SelectPlayer(playerID)
  if not self.BalatroEntranceModule then
    return false
  end
  local character = self.BalatroEntranceModule:GetCharacterByPlayerID(playerID)
  if not character then
    _SP.Logger.LogWarn(self.LOG_TAG .. " SelectPlayer invalid PlayerID=" .. tostring(playerID))
    return false
  end
  if self.CurrentPlayerID == playerID then
    return true
  end
  local runPlayerID = self.BalatroEntranceModule:GetUnFinishedRunPlayerID()
  if runPlayerID and runPlayerID ~= playerID then
    self:_ShowToast(self.ParentSubModule.SubModuleConfig.LocIDs.Toast_HasUnFinishedRun_OnSwitch)
    return false
  end
  self.CurrentPlayerID = playerID
  self.CurrentCharacterID = character.CharacterID
  if self.OnEventRefreshEntry then
    self.OnEventRefreshEntry:Broadcast()
  end
  if self.OnEventRefreshDifficulty then
    self.OnEventRefreshDifficulty:Broadcast()
  end
  return true
end

function s_CSM_BEU_BalatroEntranceUI:SelectPlayerByOffset(offset)
  local catalog = self:GetCharacterCatalog()
  if not (0 ~= #catalog and offset) or 0 == offset then
    return false
  end
  local currentIndex = 1
  for index, character in ipairs(catalog) do
    if character.PlayerID == self.CurrentPlayerID then
      currentIndex = index
      break
    end
  end
  local targetIndex = (currentIndex - 1 + offset) % #catalog + 1
  return self:SelectPlayer(catalog[targetIndex].PlayerID)
end

function s_CSM_BEU_BalatroEntranceUI:GetHellStartRoundIndex(levelId)
  if not levelId or levelId <= 0 then
    _SP.Logger.LogWarn(self.LOG_TAG .. " GetHellStartRoundIndex invalid levelId=" .. tostring(levelId))
    return nil
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, levelId)
  if not levelRow then
    _SP.Logger.LogWarn(string.format("%s GetHellStartRoundIndex level_id=%d not found", self.LOG_TAG, levelId))
    return nil
  end
  return levelRow.HellStartRoundIndex or 0
end

function s_CSM_BEU_BalatroEntranceUI:GetMaxRoundAndHellMaxRoundByFieldID(fieldID)
  if not fieldID or fieldID <= 0 then
    _SP.Logger.LogWarn(self.LOG_TAG .. " GetMaxRoundAndHellMaxRoundByFieldID invalid fieldID=" .. tostring(fieldID))
    return 0, 0
  end
  local fieldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVEFieldTable)
  if not fieldTable then
    _SP.Logger.LogCfgError("P_BalatroPVEFieldTable", nil, nil, "%s GetMaxRoundAndHellMaxRoundByFieldID PVEFieldTable not loaded", self.LOG_TAG)
    return 0, 0
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, fieldID)
  if not levelRow then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", fieldID, nil, "%s GetMaxRoundAndHellMaxRoundByFieldID fieldID=%d not found", self.LOG_TAG, fieldID)
    return 0, 0
  end
  local NormalMaxRound = 0
  for _, row in pairs(fieldTable) do
    if row.FieldID == fieldID and NormalMaxRound < row.RoundIndex then
      NormalMaxRound = row.RoundIndex
    end
  end
  local bHasHellMode = levelRow.HellStartRoundIndex and levelRow.HellStartRoundIndex > 0
  local HellMaxRound = 0
  if bHasHellMode then
    HellMaxRound = NormalMaxRound
    NormalMaxRound = levelRow.HellStartRoundIndex - 1
  end
  return NormalMaxRound, HellMaxRound
end

function s_CSM_BEU_BalatroEntranceUI:Req_BalatroQuery()
  if not self.BalatroEntranceModule then
    _SP.Logger.LogError(self.LOG_TAG .. " Req_BalatroQuery BalatroEntranceModule is nil")
    return
  end
  self.BalatroEntranceModule:Req_BalatroQuery()
end

function s_CSM_BEU_BalatroEntranceUI:Req_BalatroStart(level_id)
  if not self.BalatroEntranceModule then
    _SP.Logger.LogWarn(self.LOG_TAG .. " Req_BalatroStart BalatroEntranceModule is nil")
    return false
  end
  return self.BalatroEntranceModule:Req_BalatroStart(level_id)
end

function s_CSM_BEU_BalatroEntranceUI:Req_BalatroHellContinue()
  if not self.BalatroEntranceModule then
    _SP.Logger.LogWarn(self.LOG_TAG .. " Req_BalatroStart BalatroEntranceModule is nil")
    return false
  end
  return self.BalatroEntranceModule:Req_BalatroHellContinue()
end

function s_CSM_BEU_BalatroEntranceUI:TravelToGameScene()
  if self.BalatroEntranceModule then
    self.BalatroEntranceModule:TravelToGameScene(self)
  end
end

function s_CSM_BEU_BalatroEntranceUI:ContinueOrStartRun(level_id)
  if not level_id or level_id <= 0 then
    _SP.Logger.LogWarn(self.LOG_TAG .. " ContinueOrStartRun invalid level_id=" .. tostring(level_id))
    return false
  end
  if not self.BalatroEntranceModule then
    _SP.Logger.LogWarn(self.LOG_TAG .. " ContinueOrStartRun BalatroEntranceModule is nil")
    return false
  end
  if self.BalatroEntranceModule:IsBalatroStartPending() then
    _SP.Logger.LogWarn(self.LOG_TAG .. " ContinueOrStartRun start request pending, skip duplicate")
    return false
  end
  if not self.CurrentPlayerID then
    _SP.Logger.LogWarn(self.LOG_TAG .. " ContinueOrStartRun missing current player")
    return false
  end
  local levelPlayerID = self.BalatroEntranceModule:GetPlayerIDByLevelID(level_id)
  if levelPlayerID ~= self.CurrentPlayerID then
    _SP.Logger.LogWarn(string.format("%s ContinueOrStartRun level/player mismatch level_id=%s playerID=%s current=%s", self.LOG_TAG, tostring(level_id), tostring(levelPlayerID), tostring(self.CurrentPlayerID)))
    return false
  end
  local runInfo = self:GetUnFinishedRunInfo()
  if runInfo and runInfo.level_id ~= level_id then
    self:_ShowToast(self.ParentSubModule.SubModuleConfig.LocIDs.Toast_HasUnFinishedRun_OnSwitch)
    return false
  end
  if runInfo and runInfo.level_id == level_id and runInfo.run_status == RunStatusMap.BALATRO_RUN_STATUS_PLAYING then
    _SP.Logger.LogFormat("%s ContinueOrStartRun PLAYING level_id=%d \226\134\146 TravelToGameScene", self.LOG_TAG, level_id)
    self:TravelToGameScene()
    return true
  elseif runInfo and runInfo.level_id == level_id and runInfo.run_status == RunStatusMap.BALATRO_RUN_STATUS_HELL_GATEWAY then
    _SP.Logger.LogFormat("%s ContinueOrStartRun HELL_GATEWAY level_id=%d \226\134\146 TravelToGameScene", self.LOG_TAG, level_id)
    self:Req_BalatroHellContinue()
    return true
  end
  if not self.BalatroEntranceModule:IsCharacterUnlocked(self.CurrentPlayerID) or not self.BalatroEntranceModule:IsLevelUnlocked(level_id) then
    _SP.Logger.LogWarn(self.LOG_TAG .. " ContinueOrStartRun locked player or level")
    return false
  end
  _SP.Logger.LogFormat("%s ContinueOrStartRun level_id=%d \226\134\146 Req_BalatroStart", self.LOG_TAG, level_id)
  return self:Req_BalatroStart(level_id)
end

function s_CSM_BEU_BalatroEntranceUI:GetPassedLevels()
  if not self.BalatroEntranceModule then
    return {}
  end
  return self.BalatroEntranceModule:GetPassedLevels() or {}
end

function s_CSM_BEU_BalatroEntranceUI:IsNewUnlock(level_id)
  if not self.BalatroEntranceModule then
    return false
  end
  return self.BalatroEntranceModule:IsNewUnlock(level_id)
end

function s_CSM_BEU_BalatroEntranceUI:SetUnlockRead(level_id)
  if self.BalatroEntranceModule then
    self.BalatroEntranceModule:SetUnlockRead(level_id)
  end
end

function s_CSM_BEU_BalatroEntranceUI:Req_BalatroEnd(claim_count, fail_reason)
  if self.BalatroEntranceModule then
    self.BalatroEntranceModule:Req_BalatroEnd(claim_count or 0, fail_reason)
  end
end

function s_CSM_BEU_BalatroEntranceUI:RequestStartSettlement()
  if not self.BalatroEntranceModule then
    _SP.Logger.LogWarn(self.LOG_TAG .. " RequestStartSettlement BalatroEntranceModule is nil")
    return
  end
  local data = self.BalatroEntranceModule:GetBalatroSettlementParams()
  if not data then
    _SP.Logger.LogWarn(self.LOG_TAG .. " RequestStartSettlement no settlement data, abort switch")
    return
  end
  _SP.Logger.LogFormat("%s RequestStartSettlement \226\134\146 IntelSettlementUI LevelID=%d", self.LOG_TAG, data.LevelID)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("IntelSettlementUI", data, "BalatroEntranceUI")
end

function s_CSM_BEU_BalatroEntranceUI:_OnGetRunInfo(unlockFields, runInfo)
  _SP.Logger.LogFormat("%s _OnGetRunInfo unlockFieldsCount=%d hasRunInfo=%s", self.LOG_TAG, unlockFields and #unlockFields or 0, tostring(nil ~= runInfo))
  self:_ResolveDefaultPlayer()
  self:_FinishWaitQuery()
  if self.OnEventRefreshEntry then
    self.OnEventRefreshEntry:Broadcast()
  end
  if self.OnEventRefreshDifficulty then
    self.OnEventRefreshDifficulty:Broadcast()
  end
end

function s_CSM_BEU_BalatroEntranceUI:_OnBalatroEnd(result, first_pass_rewards, repeated_rewards)
  _SP.Logger.LogFormat("%s _OnBalatroEnd result=%s firstCount=%d repeatCount=%d", self.LOG_TAG, tostring(result), first_pass_rewards and #first_pass_rewards or 0, repeated_rewards and #repeated_rewards or 0)
  if 0 == result then
    if self.OnEventRefreshEntry then
      self.OnEventRefreshEntry:Broadcast()
    end
    if self.OnEventRefreshDifficulty then
      self.OnEventRefreshDifficulty:Broadcast()
    end
    if self.BalatroEntranceModule then
      self.BalatroEntranceModule:Req_BalatroQuery()
    end
  end
  if self.OnEventBalatroEnd then
    self.OnEventBalatroEnd:Broadcast(result, first_pass_rewards, repeated_rewards)
  end
end

function s_CSM_BEU_BalatroEntranceUI:_OnBalatroStart()
  _SP.Logger.Log(self.LOG_TAG .. " _OnBalatroStart \226\134\146 TravelToGameScene")
  self:TravelToGameScene()
end

function s_CSM_BEU_BalatroEntranceUI:_OnBalatroStartFailed(result)
  _SP.Logger.Log(self.LOG_TAG .. " _OnBalatroStartFailed")
  if self.OnEventBalatroStartFailed then
    self.OnEventBalatroStartFailed:Broadcast(result)
  end
end

return s_CSM_BEU_BalatroEntranceUI
