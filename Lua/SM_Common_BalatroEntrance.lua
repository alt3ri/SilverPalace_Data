local SM_Common_BalatroEntrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BalatroEntrance.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BalatroEntrance/SMC_Common_BalatroEntrance"):New()
SM_Common_BalatroEntrance.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BalatroEntrance/SL_Common_BalatroEntrance"):New()
local SM_Balatro_ClientProto = require("Module/CommonSubModule/SubModule_Balatro/SM_Balatro_ClientProto")
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local RunStatusMap = ProtoCommMacroEnum.EnmBalatroRunStatus

function SM_Common_BalatroEntrance:OnConstruct(MainModuleConfig)
  self.Handle_BalatroQuery = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_QUERY_RSP.cmd, self, self.OnRecv_BalatroQuery)
  self.Handle_BalatroStart = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_START_RSP.cmd, self, self.OnRecv_BalatroStart)
  self.Handle_BalatroEnd = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_END_RSP.cmd, self, self.OnRecv_BalatroEnd)
  self.Handle_BalatroHellContinue = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_HELL_CONTINUE_RSP.cmd, self, self.OnRecv_BalatroHellContinue)
  self.Delegate_OnGetBalatroRunInfo = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnBalatroEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnBalatroStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnBalatroStartFailed = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RunInfo = {}
  self.bHasUnFinishedRun = false
  self.bBalatroStartPending = false
  self.P_LevelConfigs = {}
  self.MaximumLevelID = 0
  self.PassLevels = {}
  self.UnlockedPlayerIDs = {}
  self.UnlockedPlayerIDList = {}
  self.CharacterCatalog = {}
  self.CharacterByPlayerID = {}
  self.PlayerIDByCharacterID = {}
  self.LevelConfigsByPlayerID = {}
  self.PlayerIDByLevelID = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self:_InitLevelConfigs(1)
  self:_BuildCharacterCatalog()
  self:_InitSnapshotProtoc()
end

function SM_Common_BalatroEntrance:OnInitialize(MainModuleConfig)
end

function SM_Common_BalatroEntrance:_InitSnapshotProtoc()
  local protoc = _SP.protobuf.new()
  
  function protoc.unknown_import(_, name)
    _SP.Logger.LogWarn("Balatro Snapshot protoc: unknown_import %s", name)
    return false
  end
  
  function protoc.unknown_type(_, name)
    _SP.Logger.LogWarn("Balatro Snapshot protoc: unknown_type %s", name)
    return false
  end
  
  protoc:load(SM_Balatro_ClientProto.SnapshotProtoSchema)
end

function SM_Common_BalatroEntrance:_InitLevelConfigs(auto_unlock_level)
  local levelConfigs = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable)
  if not levelConfigs then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", nil, nil, "Failed to load P_BalatroPVELevelTable")
    return
  end
  for _, levelConfig in pairs(levelConfigs) do
    self.P_LevelConfigs[levelConfig.ID] = {
      IsUnlocked = levelConfig.ID == auto_unlock_level,
      Config = levelConfig
    }
    local playerID = tonumber(levelConfig.CharacterID)
    if playerID and playerID > 0 then
      self.LevelConfigsByPlayerID[playerID] = self.LevelConfigsByPlayerID[playerID] or {}
      self.LevelConfigsByPlayerID[playerID][#self.LevelConfigsByPlayerID[playerID] + 1] = levelConfig
      self.PlayerIDByLevelID[levelConfig.ID] = playerID
    else
      _SP.Logger.LogCfgError("P_BalatroPVELevelTable", levelConfig.ID, "CharacterID", "SM_Common_BalatroEntrance invalid PlayerID in CharacterID")
    end
  end
  for _, playerLevels in pairs(self.LevelConfigsByPlayerID) do
    table.sort(playerLevels, function(left, right)
      return (left.ID or 0) < (right.ID or 0)
    end)
  end
end

function SM_Common_BalatroEntrance:_BuildCharacterCatalog()
  self.CharacterCatalog = {}
  self.CharacterByPlayerID = {}
  self.PlayerIDByCharacterID = {}
  local tableTypes = _SP.DataManager.DBConfig.TableType
  local displayTableType = tableTypes.C_BalatroPlayerDisplayTable
  if not displayTableType then
    _SP.Logger.LogWarn("SM_Common_BalatroEntrance C_BalatroPlayerDisplayTable TableType missing")
    return
  end
  local displayTable = _SP.DataManager:GetTable(displayTableType)
  if not displayTable then
    _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", nil, nil, "SM_Common_BalatroEntrance failed to load character display table")
    return
  end
  local playerTableType = tableTypes.P_BalatroPlayerTable
  local characterTableType = tableTypes.C_CharacterClientTable
  local seenCharacterIDs = {}
  for _, displayConfig in pairs(displayTable) do
    local playerID = tonumber(displayConfig.ID)
    local playerConfig = playerTableType and playerID and _SP.DataManager:GetTableRowByID(playerTableType, playerID) or nil
    if not playerID or playerID <= 0 or not playerConfig then
      _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", displayConfig.ID, "ID", "SM_Common_BalatroEntrance missing P_BalatroPlayerTable row")
    elseif playerConfig.IsOpen == true or 1 == playerConfig.IsOpen then
      local characterID = tonumber(displayConfig.CharacterID)
      local characterConfig = characterTableType and characterID and _SP.DataManager:GetTableRowByID(characterTableType, characterID) or nil
      if self.CharacterByPlayerID[playerID] then
        _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", playerID, "ID", "SM_Common_BalatroEntrance duplicated PlayerID")
      elseif not characterID or characterID <= 0 or not characterConfig then
        _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", playerID, "CharacterID", "SM_Common_BalatroEntrance missing C_CharacterClientTable row")
      elseif seenCharacterIDs[characterID] then
        _SP.Logger.LogCfgError("C_BalatroPlayerDisplayTable", playerID, "CharacterID", "SM_Common_BalatroEntrance duplicated CharacterID")
      else
        local character = {
          PlayerID = playerID,
          CharacterID = characterID,
          Sort = tonumber(displayConfig.Sort) or 0,
          IsOpen = true,
          EffectName = displayConfig.EffectName,
          EffectDesc = displayConfig.EffectDesc,
          UnlockDesc = displayConfig.UnlockDesc,
          DeckBackIcon = displayConfig.DeckBackIcon,
          DisplayConfig = displayConfig,
          PlayerConfig = playerConfig,
          CharacterConfig = characterConfig
        }
        self.CharacterCatalog[#self.CharacterCatalog + 1] = character
        self.CharacterByPlayerID[playerID] = character
        self.PlayerIDByCharacterID[characterID] = playerID
        seenCharacterIDs[characterID] = true
      end
    end
  end
  table.sort(self.CharacterCatalog, function(left, right)
    if left.Sort == right.Sort then
      return left.PlayerID < right.PlayerID
    end
    return left.Sort < right.Sort
  end)
  self:_RegisterCharacterUnlockRedDots()
end

function SM_Common_BalatroEntrance:_RegisterCharacterUnlockRedDots()
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn("SM_Common_BalatroEntrance:_RegisterCharacterUnlockRedDots RedDotUI module nil, skip")
    return
  end
  for _, character in ipairs(self.CharacterCatalog) do
    self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.IntelCenter_GameplayEntry_Unlock,
        DynamicId = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Balatro
      },
      {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.IntelCenter_Balatro_CharacterUnlock,
        DynamicId = character.PlayerID
      }
    })
  end
end

function SM_Common_BalatroEntrance:RegistOnGetRunInfo(luaobject, func, ...)
  return self.Delegate_OnGetBalatroRunInfo:Register(luaobject, func, ...)
end

function SM_Common_BalatroEntrance:UnRegistOnGetRunInfo(handleid)
  return self.Delegate_OnGetBalatroRunInfo:UnRegister(handleid)
end

function SM_Common_BalatroEntrance:RegistOnBalatroEnd(luaobject, func, ...)
  return self.Delegate_OnBalatroEnd:Register(luaobject, func, ...)
end

function SM_Common_BalatroEntrance:UnRegistOnBalatroEnd(handleid)
  return self.Delegate_OnBalatroEnd:UnRegister(handleid)
end

function SM_Common_BalatroEntrance:RegistOnBalatroStart(luaobject, func, ...)
  return self.Delegate_OnBalatroStart:Register(luaobject, func, ...)
end

function SM_Common_BalatroEntrance:UnRegistOnBalatroStart(handleid)
  return self.Delegate_OnBalatroStart:UnRegister(handleid)
end

function SM_Common_BalatroEntrance:RegistOnBalatroStartFailed(luaobject, func, ...)
  return self.Delegate_OnBalatroStartFailed:Register(luaobject, func, ...)
end

function SM_Common_BalatroEntrance:UnRegistOnBalatroStartFailed(handleid)
  return self.Delegate_OnBalatroStartFailed:UnRegister(handleid)
end

function SM_Common_BalatroEntrance:OnUnInitialize()
  if self.Handle_BalatroQuery then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroQuery)
    self.Handle_BalatroQuery = nil
  end
  if self.Handle_BalatroStart then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroStart)
    self.Handle_BalatroStart = nil
  end
  if self.Handle_BalatroEnd then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroEnd)
    self.Handle_BalatroEnd = nil
  end
  if self.Handle_BalatroHellContinue then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroHellContinue)
    self.Handle_BalatroHellContinue = nil
  end
  self.Delegate_OnGetBalatroRunInfo:RemoveAll()
  self.Delegate_OnBalatroEnd:RemoveAll()
  self.Delegate_OnBalatroStart:RemoveAll()
  self.RunInfo = {}
  self.bBalatroStartPending = false
  self.ClientSnapshot = nil
  self.PassLevels = {}
  self.UnlockedPlayerIDs = {}
  self.UnlockedPlayerIDList = {}
  self.CharacterCatalog = {}
  self.CharacterByPlayerID = {}
  self.PlayerIDByCharacterID = {}
  self.LevelConfigsByPlayerID = {}
  self.PlayerIDByLevelID = {}
  self.RedDotUIModule = nil
end

function SM_Common_BalatroEntrance:HasUnFinishedRun()
  return self.bHasUnFinishedRun
end

function SM_Common_BalatroEntrance:IsBalatroStartPending()
  return self.bBalatroStartPending == true
end

function SM_Common_BalatroEntrance:IsNewUnlock(level_id)
  local local_storage = _SP.LocalCacheManager:GetLCUserSetting(1, _SP.LocalCacheManager.SystemType.GameSetting, "BalatroEntrance_NewUnlock_Level_" .. tostring(level_id))
  return nil == local_storage or "false" ~= local_storage
end

function SM_Common_BalatroEntrance:SetUnlockRead(level_id)
  _SP.LocalCacheManager:SaveUserSetting(1, _SP.LocalCacheManager.SystemType.GameSetting, "BalatroEntrance_NewUnlock_Level_" .. tostring(level_id), "false")
end

function SM_Common_BalatroEntrance:GetUnFinishedRunInfo()
  if not self.bHasUnFinishedRun then
    return nil
  end
  return self.RunInfo
end

function SM_Common_BalatroEntrance:GetCharacterCatalog()
  return self.CharacterCatalog or {}
end

function SM_Common_BalatroEntrance:GetCharacterByPlayerID(playerID)
  return self.CharacterByPlayerID and self.CharacterByPlayerID[playerID] or nil
end

function SM_Common_BalatroEntrance:GetCharacterIDByPlayerID(playerID)
  local character = self:GetCharacterByPlayerID(playerID)
  return character and character.CharacterID or nil
end

function SM_Common_BalatroEntrance:GetPlayerIDByCharacterID(characterID)
  return self.PlayerIDByCharacterID and self.PlayerIDByCharacterID[characterID] or nil
end

function SM_Common_BalatroEntrance:GetPlayerIDByLevelID(levelID)
  return self.PlayerIDByLevelID and self.PlayerIDByLevelID[levelID] or nil
end

function SM_Common_BalatroEntrance:GetCharacterByLevelID(levelID)
  local playerID = self:GetPlayerIDByLevelID(levelID)
  return playerID and self:GetCharacterByPlayerID(playerID) or nil
end

function SM_Common_BalatroEntrance:IsCharacterUnlocked(playerID)
  return self.UnlockedPlayerIDs and self.UnlockedPlayerIDs[playerID] == true or false
end

function SM_Common_BalatroEntrance:GetUnlockedPlayerIDs()
  return self.UnlockedPlayerIDList or {}
end

function SM_Common_BalatroEntrance:GetLevelsByPlayerID(playerID)
  return self.LevelConfigsByPlayerID and self.LevelConfigsByPlayerID[playerID] or {}
end

function SM_Common_BalatroEntrance:IsPlayerChallengeAvailable(playerID)
  if not self:GetCharacterByPlayerID(playerID) or not self:IsCharacterUnlocked(playerID) then
    return false
  end
  return self:GetHighestUnlockedLevelIDByPlayerID(playerID) ~= nil
end

function SM_Common_BalatroEntrance:IsLevelUnlocked(levelID)
  local levelInfo = self.P_LevelConfigs and self.P_LevelConfigs[levelID]
  return levelInfo and levelInfo.IsUnlocked == true or false
end

function SM_Common_BalatroEntrance:GetHighestUnlockedLevelIDByPlayerID(playerID)
  local highestLevelID
  local passedSet = {}
  for _, levelID in ipairs(self.PassLevels or {}) do
    passedSet[levelID] = true
  end
  local isCompleted = true
  for _, levelConfig in ipairs(self:GetLevelsByPlayerID(playerID)) do
    if self:IsLevelUnlocked(levelConfig.ID) then
      highestLevelID = levelConfig.ID
      isCompleted = passedSet[levelConfig.ID] or false
    else
      isCompleted = false
    end
  end
  return highestLevelID, isCompleted
end

function SM_Common_BalatroEntrance:GetCharacterProgress(playerID)
  local levels = self:GetLevelsByPlayerID(playerID)
  local passedSet = {}
  for _, levelID in ipairs(self.PassLevels or {}) do
    passedSet[levelID] = true
  end
  local passedCount = 0
  for _, levelConfig in ipairs(levels) do
    if passedSet[levelConfig.ID] then
      passedCount = passedCount + 1
    end
  end
  local totalCount = #levels
  return passedCount, totalCount, totalCount > 0 and passedCount == totalCount
end

function SM_Common_BalatroEntrance:GetUnFinishedRunPlayerID()
  local runInfo = self:GetUnFinishedRunInfo()
  if not runInfo or not runInfo.level_id then
    return nil
  end
  local playerID = self:GetPlayerIDByLevelID(runInfo.level_id)
  if not playerID then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", runInfo.level_id, "CharacterID", "SM_Common_BalatroEntrance unfinished run cannot map to PlayerID")
  end
  return playerID
end

function SM_Common_BalatroEntrance:GetLastPassedPlayerID()
  for index = #(self.PassLevels or {}), 1, -1 do
    local playerID = self:GetPlayerIDByLevelID(self.PassLevels[index])
    if playerID then
      return playerID
    end
  end
  return nil
end

function SM_Common_BalatroEntrance:_GetMaxBoxNumByLevelAndRound(levelId, roundIndex, isWin)
  if not levelId or levelId <= 0 or not roundIndex then
    return 0
  end
  local target
  if isWin then
    if roundIndex <= 0 then
      return 0
    end
    target = roundIndex
  else
    if roundIndex <= 1 then
      return 0
    end
    target = roundIndex - 1
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, levelId)
  if not levelRow or not levelRow.FieldID then
    return 0
  end
  local fieldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVEFieldTable)
  if not fieldTable then
    return 0
  end
  for _, row in pairs(fieldTable) do
    if row.FieldID == levelRow.FieldID and row.RoundIndex == target and row.RepeatedDropNum then
      return row.RepeatedDropNum
    end
  end
  return 0
end

function SM_Common_BalatroEntrance:GetBalatroSettlementParams()
  if not self.bHasUnFinishedRun or not self.RunInfo then
    _SP.Logger.LogWarn("SM_Common_BalatroEntrance:GetBalatroSettlementParams no unfinished run")
    return nil
  end
  local runInfo = self.RunInfo
  local snapshot = self.ClientSnapshot
  local highestScore = snapshot and tonumber(snapshot.max_hand_score) or 0
  local playedHandsMap = {}
  if snapshot and snapshot.played_hands then
    for _, handType in ipairs(snapshot.played_hands) do
      playedHandsMap[handType] = (playedHandsMap[handType] or 0) + 1
    end
  end
  local inventoryMap = {}
  local inventory = runInfo.inventory or {}
  for _, item in ipairs(inventory) do
    if 1 == item.item_type then
      inventoryMap[item.item_id] = {
        Edition = item.edition or 1,
        IsEternal = item.is_eternal or false
      }
    end
  end
  local jokerSlots = {}
  if snapshot and snapshot.joker_mods then
    local sorted = {}
    for _, mod in ipairs(snapshot.joker_mods) do
      sorted[#sorted + 1] = mod
    end
    table.sort(sorted, function(a, b)
      return (a.slot_index or 0) < (b.slot_index or 0)
    end)
    for _, mod in ipairs(sorted) do
      local inv = inventoryMap[mod.joker_id] or {}
      jokerSlots[#jokerSlots + 1] = {
        JokerType = mod.joker_id,
        Edition = inv.Edition or 1,
        IsEternal = inv.IsEternal or false
      }
    end
  end
  local levelId = runInfo.level_id or 0
  local roundIndex = runInfo.round_index or 0
  local bIsHellGateway = false
  local BalatroModule = self:GetOtherSubModule("Balatro")
  if BalatroModule then
    local segmentInfo = BalatroModule:GetCurrentRoundSegmentInfo()
    if segmentInfo.inHell then
      bIsHellGateway = true
    end
  end
  local BalatroEntranceUIModule = self:GetOtherSubModule("BalatroEntranceUI")
  local BalatroEntranceUISystem = BalatroEntranceUIModule and BalatroEntranceUIModule:GetBalatroEntranceUISystem()
  if BalatroEntranceUISystem then
    local maxRound, hellMaxRound = BalatroEntranceUISystem:GetMaxRoundAndHellMaxRoundByFieldID(levelId)
    if roundIndex > maxRound then
      bIsHellGateway = true
    end
  end
  local runStatus = runInfo.run_status
  local FailReasonEnum = _SP.MsgEnum.EnmBalatroFailReason
  local bWin, failReason
  local completedRound = roundIndex - 1
  if runStatus == RunStatusMap.BALATRO_RUN_STATUS_WIN or runStatus == RunStatusMap.BALATRO_RUN_STATUS_HELL_GATEWAY then
    completedRound = roundIndex
    bWin = true
    failReason = FailReasonEnum.BALATRO_FAIL_REASON_NONE
  elseif runStatus == RunStatusMap.BALATRO_RUN_STATUS_LOSE then
    bWin = false
    failReason = FailReasonEnum.BALATRO_FAIL_REASON_LOW_SCORE
  elseif runStatus == RunStatusMap.BALATRO_RUN_STATUS_PLAYING then
    bWin = bIsHellGateway
    failReason = FailReasonEnum.BALATRO_FAIL_REASON_GIVE_UP
  else
    _SP.Logger.LogWarn("SM_Common_BalatroEntrance:GetBalatroSettlementParams run_status missing, fallback to GIVE_UP (got=%s)", tostring(runStatus))
    bWin = false
    failReason = FailReasonEnum.BALATRO_FAIL_REASON_GIVE_UP
  end
  local bFirstPass = false
  if (bIsHellGateway or bWin) and levelId > 0 then
    local passedLevels = self:GetPassedLevels()
    if nil ~= passedLevels and not _SP.SPUtil.TableContains(passedLevels, levelId) then
      bFirstPass = true
    end
  end
  local data = {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BalatroEntranceUI,
    LevelID = levelId,
    RoundNum = roundIndex,
    bWin = bWin,
    bFirstPass = bFirstPass,
    FailReason = failReason,
    MaxBoxNum = self:_GetMaxBoxNumByLevelAndRound(levelId, completedRound, true),
    HighestScore = highestScore,
    PlayedHands = playedHandsMap,
    JokerSlots = jokerSlots
  }
  _SP.Logger.LogFormat("SM_Common_BalatroEntrance:GetBalatroSettlementParams LevelID=%d RoundNum=%d bWin=%s FailReason=%d MaxBoxNum=%d HighestScore=%d JokerSlots=%d PlayedHands=%d", data.LevelID, data.RoundNum, tostring(data.bWin), data.FailReason, data.MaxBoxNum, data.HighestScore, #jokerSlots, _SP.SPUtil.CountTableNum(playedHandsMap))
  return data
end

function SM_Common_BalatroEntrance:GetUnlockFields()
  local fields = {}
  for _, fieldInfo in pairs(self.P_LevelConfigs) do
    if fieldInfo.IsUnlocked then
      table.insert(fields, fieldInfo.Config)
    end
  end
  return fields
end

function SM_Common_BalatroEntrance:GetPassedLevels()
  return self.PassLevels
end

function SM_Common_BalatroEntrance:_BuildFakeClientSnapshot()
  local mockSnapshot = {
    deck_diff = {
      added = {},
      removed = {},
      modified = {}
    },
    joker_mods = {
      {
        slot_index = 0,
        joker_id = 1,
        chips = 0,
        mult = 0,
        mult_multiplier = 0,
        money = 0
      },
      {
        slot_index = 1,
        joker_id = 2,
        chips = 0,
        mult = 0,
        mult_multiplier = 0,
        money = 0
      },
      {
        slot_index = 2,
        joker_id = 3,
        chips = 0,
        mult = 0,
        mult_multiplier = 0,
        money = 0
      }
    },
    hand_levels = {},
    played_hands = {
      5,
      5,
      5,
      6,
      6,
      6,
      7
    },
    max_hand_score = 55500
  }
  local ok, bytes = pcall(_SP.pb.encode, SM_Balatro_ClientProto.SnapshotProtoMessage, mockSnapshot)
  if not ok or type(bytes) ~= "string" then
    _SP.Logger.LogWarn("SM_Common_BalatroEntrance:_BuildFakeClientSnapshot encode failed")
    return ""
  end
  return bytes
end

function SM_Common_BalatroEntrance:_getLogicDriver()
  local BalatroModule = self:GetOtherSubModule("Balatro")
  if not BalatroModule then
    return nil
  end
  return BalatroModule:GetLogicDriver()
end

function SM_Common_BalatroEntrance:Req_BalatroQuery()
  local LogicDriver = self:_getLogicDriver()
  if LogicDriver then
    return LogicDriver:Req_BalatroQuery()
  end
  if not _SP.NetWork:IsNetMode() then
    self._FakeQueryScenario = (self._FakeQueryScenario or 0) % 2 + 1
    local unlockedCount = 1 == self._FakeQueryScenario and 4 or 6
    local unlockedPlayerIDs = {}
    for playerID = 1, unlockedCount do
      unlockedPlayerIDs[#unlockedPlayerIDs + 1] = playerID
    end
    local passLevels = {}
    for playerID = 1, math.min(unlockedCount, 2) do
      local playerLevels = self:GetLevelsByPlayerID(playerID)
      local passCount = math.min(#playerLevels, 1 == self._FakeQueryScenario and 1 or 2)
      for index = 1, passCount do
        local levelConfig = playerLevels[index]
        passLevels[#passLevels + 1] = levelConfig.ID
      end
    end
    local runLevels = self:GetLevelsByPlayerID(2)
    local runLevelConfig = runLevels[#runLevels]
    local runLevelID = runLevelConfig and runLevelConfig.ID or nil
    local msg = {
      result = 0,
      has_run = 2 == self._FakeQueryScenario and nil ~= runLevelID,
      run_info = nil,
      pass_levels = passLevels,
      unlocked_character_ids = unlockedPlayerIDs
    }
    if msg.has_run then
      msg.run_info = {
        run_status = 1,
        seed = 1234567890,
        level_id = runLevelID,
        round_index = 4,
        blind_status = 1,
        gold = 1000,
        inventory = {
          {
            item_type = 1,
            item_id = 1,
            count = 1,
            edition = 1,
            is_eternal = false
          },
          {
            item_type = 1,
            item_id = 2,
            count = 1,
            edition = 2,
            is_eternal = false
          },
          {
            item_type = 1,
            item_id = 3,
            count = 1,
            edition = 1,
            is_eternal = true
          }
        },
        client_snapshot = self:_BuildFakeClientSnapshot(),
        shop_items = {}
      }
    else
      msg.run_info = {}
    end
    local response = {
      id = _SP.MsgInfo.MsgType.SC_BALATRO_QUERY_RSP.cmd,
      msg = msg
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_QUERY_REQ, {}, false, true, response)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_QUERY_REQ, {}, false)
end

function SM_Common_BalatroEntrance:_UpdateUnlockedCharacters(unlockedPlayerIDs)
  self.UnlockedPlayerIDs = {}
  self.UnlockedPlayerIDList = {}
  for _, playerID in ipairs(unlockedPlayerIDs or {}) do
    playerID = tonumber(playerID)
    if playerID and playerID > 0 and not self.UnlockedPlayerIDs[playerID] then
      self.UnlockedPlayerIDs[playerID] = true
      self.UnlockedPlayerIDList[#self.UnlockedPlayerIDList + 1] = playerID
    end
  end
end

function SM_Common_BalatroEntrance:Req_BalatroStart(level_id)
  if self.bBalatroStartPending then
    _SP.Logger.LogWarn("SM_Common_BalatroEntrance:Req_BalatroStart start request pending, skip duplicate")
    return false
  end
  local LogicDriver = self:_getLogicDriver()
  if LogicDriver then
    self.bBalatroStartPending = true
    local bSuccess = LogicDriver:Req_BalatroStart(level_id)
    if not bSuccess then
      self.bBalatroStartPending = false
    end
    return bSuccess
  end
  if type(level_id) ~= "number" or level_id <= 0 then
    _SP.Logger.LogWarn("SM_Common_BalatroEntrance:Req_BalatroStart invalid level_id")
    return false
  end
  local reqBody = {level_id = level_id}
  self.bBalatroStartPending = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_START_REQ, reqBody, false)
  return true
end

function SM_Common_BalatroEntrance:Req_BalatroHellContinue()
  if self.bBalatroStartPending then
    _SP.Logger.LogWarn("SM_Common_BalatroEntrance:Req_BalatroHellContinue start request pending, skip duplicate")
    return false
  end
  local LogicDriver = self:_getLogicDriver()
  local runStatus
  if LogicDriver and LogicDriver.Controller then
    runStatus = LogicDriver.Controller:GetGameState()
  else
    local runInfo = self:GetUnFinishedRunInfo()
    runStatus = runInfo and runInfo.run_status
  end
  if runStatus ~= RunStatusMap.BALATRO_RUN_STATUS_HELL_GATEWAY then
    _SP.Logger.LogWarn("SM_Common_BalatroEntrance:Req_BalatroHellContinue invalid run_status=%s", tostring(runStatus))
    return false
  end
  if LogicDriver then
    self.bBalatroStartPending = true
    local bSuccess = LogicDriver:Req_BalatroHellContinue()
    if not bSuccess then
      self.bBalatroStartPending = false
    end
    return bSuccess
  end
  self.bBalatroStartPending = true
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_HELL_CONTINUE_REQ, {}, false)
  return true
end

function SM_Common_BalatroEntrance:Req_BalatroPassedInfo()
  self:Req_BalatroQuery()
end

function SM_Common_BalatroEntrance:_BuildRepeatedRewardsByLevelId(levelId, multiplier)
  local result = {}
  if not (levelId and not (levelId <= 0) and multiplier) or multiplier <= 0 then
    return result
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, levelId)
  if not row or not row.Reward then
    return result
  end
  for _, segment in ipairs(row.Reward) do
    local seg = tostring(segment)
    local idStr, numStr = string.match(seg, "([^=]+)=([^=]+)")
    if idStr and numStr then
      local itemId = tonumber(idStr)
      local baseCount = tonumber(numStr)
      if itemId and baseCount then
        result[#result + 1] = {
          item_id = itemId,
          count = baseCount * multiplier
        }
      end
    end
  end
  return result
end

function SM_Common_BalatroEntrance:Req_BalatroEnd(claim_count, fail_reason)
  local BalatroCommon = self:GetOtherSubModule("BalatroCommon")
  if BalatroCommon then
    BalatroCommon:ReqBalatroEnd(claim_count, fail_reason, self.RunInfo)
    return
  end
  _SP.Logger.LogError("[SM_Common_BalatroEntrance:Req_BalatroEnd] SubModule BalatroCommon not found")
end

function SM_Common_BalatroEntrance:TravelToGameScene(SysBalatroEntranceUI)
  local WorldRegion = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  local MapID = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig, "BattleMapID")
  local mapID = tonumber(MapID) or 0
  if nil ~= WorldRegion and 0 ~= mapID then
    _SP.Logger.LogFormat("Balatro Tarvel to map %s", tostring(mapID))
    WorldRegion:TravelToMap(mapID)
  end
  return true
end

function SM_Common_BalatroEntrance:_OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "_OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  if nil == error_code then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil == PopupModule then
    return
  end
  PopupModule:ShowErrorCodeToast(error_code)
end

function SM_Common_BalatroEntrance:OnRecv_BalatroQuery(msg)
  if 0 ~= msg.result then
    self:_OnProtocolErrorCode("OnRecv_BalatroQuery", msg.result)
    return
  end
  _SP.Logger.Log("SM_Common_BalatroEntrance:OnRecv_BalatroQuery")
  self.PassLevels = msg.pass_levels or {}
  self:_UpdateUnlockedCharacters(msg.unlocked_character_ids)
  self:UpdateUnlockedLevels(self.PassLevels, self:_GetFakeIntelCenterLevel(msg))
  self:_BuildCharacterCatalog()
  self.bHasUnFinishedRun = msg.has_run == true and msg.run_info ~= nil
  if self.bHasUnFinishedRun then
    self.RunInfo = msg.run_info
    self.ClientSnapshot = self:Deserialize(msg.run_info)
    self:PrintGameStatus(self.RunInfo)
  else
    if msg.has_run == true then
      _SP.Logger.LogWarn("SM_Common_BalatroEntrance query has_run=true but run_info is missing")
    end
    self.RunInfo = {}
    self.ClientSnapshot = nil
  end
  self.Delegate_OnGetBalatroRunInfo:Broadcast(self:GetUnlockFields(), self.RunInfo, self:GetCharacterCatalog())
end

function SM_Common_BalatroEntrance:_GetFakeIntelCenterLevel(msg)
  if _SP.NetWork:IsNetMode() then
    return nil
  end
  local intelCenterLevel = 0
  for _, levelID in ipairs(msg.pass_levels or {}) do
    local levelInfo = self.P_LevelConfigs and self.P_LevelConfigs[tonumber(levelID)]
    local levelConfig = levelInfo and levelInfo.Config
    if levelConfig then
      intelCenterLevel = math.max(intelCenterLevel, tonumber(levelConfig.IntelCenterLevel) or 0)
    end
  end
  if msg.has_run and msg.run_info then
    local levelInfo = self.P_LevelConfigs and self.P_LevelConfigs[tonumber(msg.run_info.level_id)]
    local levelConfig = levelInfo and levelInfo.Config
    if levelConfig then
      intelCenterLevel = math.max(intelCenterLevel, tonumber(levelConfig.IntelCenterLevel) or 0)
    end
  end
  return intelCenterLevel > 0 and intelCenterLevel or nil
end

function SM_Common_BalatroEntrance:PrintGameStatus(RunInfo, ClientSnapshot)
  if not RunInfo then
    _SP.Logger.Log("No active run")
    return
  end
  local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
  local runStatusEnum = ProtoCommMacroEnum.EnmBalatroRunStatus or {}
  local blindStatusEnum = ProtoCommMacroEnum.EnmBalatroBlindStatus or {}
  
  local function enumName(enumTbl, value)
    for name, v in pairs(enumTbl) do
      if v == value then
        return name
      end
    end
    return "UNKNOWN"
  end
  
  _SP.Logger.LogFormat("Current Run Info:")
  _SP.Logger.LogFormat("  run_status   = %s (%s)", tostring(RunInfo.run_status), enumName(runStatusEnum, RunInfo.run_status))
  _SP.Logger.LogFormat("  seed         = %s", tostring(RunInfo.seed))
  _SP.Logger.LogFormat("  level_id     = %s", tostring(RunInfo.level_id))
  _SP.Logger.LogFormat("  round_index  = %s", tostring(RunInfo.round_index))
  _SP.Logger.LogFormat("  blind_status = %s (%s)", tostring(RunInfo.blind_status), enumName(blindStatusEnum, RunInfo.blind_status))
  _SP.Logger.LogFormat("  gold         = %s", tostring(RunInfo.gold))
  local inventory = RunInfo.inventory or {}
  _SP.Logger.LogFormat("  inventory    = %d item(s)", #inventory)
  for i, item in ipairs(inventory) do
    _SP.Logger.LogFormat("    [%d] item_type=%s, item_id=%s, count=%s, edition=%s, is_eternal=%s", i, tostring(item.item_type), tostring(item.item_id), tostring(item.count), tostring(item.edition), tostring(item.is_eternal))
  end
  local shopItems = RunInfo.shop_items or {}
  _SP.Logger.LogFormat("  shop_items   = %d item(s)", #shopItems)
  for i, item in ipairs(shopItems) do
    _SP.Logger.LogFormat("    [%d] item_type=%s, item_id=%s, is_sold=%s, edition=%s, is_eternal=%s", i, tostring(item.item_type), tostring(item.item_id), tostring(item.is_sold), tostring(item.edition), tostring(item.is_eternal))
  end
  local snapshotBytes = RunInfo.client_snapshot
  _SP.Logger.LogFormat("  client_snapshot = %d byte(s)", snapshotBytes and #snapshotBytes or 0)
end

function SM_Common_BalatroEntrance:Deserialize(runInfo)
  local snapshotBytes = runInfo and runInfo.client_snapshot
  if not snapshotBytes or "" == snapshotBytes then
    return nil
  end
  local snapshot = _SP.pb.decode(SM_Balatro_ClientProto.SnapshotProtoMessage, snapshotBytes)
  return snapshot
end

function SM_Common_BalatroEntrance:UpdateUnlockedLevels(pass_levels, intelCenterLevelOverride)
  local pass_level_tbl = {}
  for _, level_id in ipairs(pass_levels or {}) do
    pass_level_tbl[level_id] = true
  end
  local intelCenterLevel = tonumber(intelCenterLevelOverride)
  if not intelCenterLevel then
    local IntelCenterModule = self:GetOtherSubModule("IntelCenter")
    intelCenterLevel = IntelCenterModule and IntelCenterModule:GetIntelLevel() or 0
  end
  self.MaximumLevelID = 0
  for level_id, fieldInfo in pairs(self.P_LevelConfigs) do
    fieldInfo.IsUnlocked = false
    local unlockID = fieldInfo.Config.UnlockID
    if (not unlockID or 0 == unlockID or pass_level_tbl[unlockID]) and intelCenterLevel >= (fieldInfo.Config.IntelCenterLevel or 0) then
      fieldInfo.IsUnlocked = true
      self.MaximumLevelID = math.max(self.MaximumLevelID, level_id)
    end
  end
end

function SM_Common_BalatroEntrance:OnRecv_BalatroStart(msg)
  self.bBalatroStartPending = false
  if 0 ~= msg.result then
    self:_OnProtocolErrorCode("OnRecv_BalatroStart", msg.result)
    self.Delegate_OnBalatroStartFailed:Broadcast(msg.result)
    return
  end
  _SP.Logger.Log("SM_Common_BalatroEntrance:OnRecv_BalatroStart")
  self.Delegate_OnBalatroStart:Broadcast()
  if self._bPendingRestartTravel then
    self._bPendingRestartTravel = nil
    self:TravelToGameScene(nil)
  end
end

function SM_Common_BalatroEntrance:OnRecv_BalatroHellContinue(msg)
  if 0 ~= msg.result then
    self.bBalatroStartPending = false
    self:_OnProtocolErrorCode("OnRecv_BalatroHellContinue", msg.result)
    return
  end
  _SP.Logger.Log("SM_Common_BalatroEntrance:OnRecv_BalatroHellContinue")
  self.RunInfo = msg.run_info
  self.bHasUnFinishedRun = msg.run_info ~= nil
  self.ClientSnapshot = self:Deserialize(msg.run_info)
  self.Delegate_OnBalatroStart:Broadcast()
  self.bBalatroStartPending = false
end

function SM_Common_BalatroEntrance:OnRecv_BalatroEnd(msg)
  _SP.Logger.LogFormat("SM_Common_BalatroEntrance:OnRecv_BalatroEnd result=%s", tostring(msg.result))
  if 0 ~= msg.result then
    self:_OnProtocolErrorCode("OnRecv_BalatroEnd", msg.result)
    return
  end
  self.bHasUnFinishedRun = false
  self.RunInfo = {}
  self.ClientSnapshot = nil
  self.Delegate_OnBalatroEnd:Broadcast(msg.result, msg.first_pass_rewards, msg.repeated_rewards)
end

return SM_Common_BalatroEntrance
