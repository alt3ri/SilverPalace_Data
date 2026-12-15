local s_CSM_B_LogicDriver = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum") or {}
local RunStatusMap = ProtoCommMacroEnum.EnmBalatroRunStatus or {}
local BlindStatusMap = ProtoCommMacroEnum.EnmBalatroBlindStatus or {}
local FOVZoomCurveFunc = {
  Linear = function(Alpha)
    return Alpha
  end,
  EaseIn = function(Alpha, Power)
    return Alpha ^ Power
  end,
  EaseOut = function(Alpha, Power)
    return 1 - (1 - Alpha) ^ Power
  end,
  EaseInOut = function(Alpha, Power)
    if Alpha < 0.5 then
      return 0.5 * (2 * Alpha) ^ Power
    end
    return 1 - 0.5 * (2 * (1 - Alpha)) ^ Power
  end
}

function s_CSM_B_LogicDriver:OnConstruct()
  self.Handle_BalatroQuit = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_QUIT_RSP.cmd, self, self.OnRecv_BalatroQuit)
  self.Handle_BalatroEnd = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_END_RSP.cmd, self, self.OnRecv_BalatroEnd)
  self.Handle_BalatroSellItem = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_SELL_ITEM_RSP.cmd, self, self.OnRecv_BalatroSellItem)
  self.Handle_BalatroQuery = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_QUERY_RSP.cmd, self, self.OnRecv_BalatroQuery)
  self.Handle_BalatroStart = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_START_RSP.cmd, self, self.OnRecv_BalatroStart)
  self.Handle_BalatroBlindStart = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_BLIND_START_RSP.cmd, self, self.OnRecv_BalatroBlindStart)
  self.Handle_BalatroBlindEnd = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_BLIND_END_RSP.cmd, self, self.OnRecv_BalatroBlindEnd)
  self.Handle_BalatroShopBuy = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_SHOP_BUY_RSP.cmd, self, self.OnRecv_BalatroShopBuy)
  self.Handle_BalatroShopRefresh = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_SHOP_REFRESH_RSP.cmd, self, self.OnRecv_BalatroShopRefresh)
  self.Handle_BalatroUseItem = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_USE_ITEM_RSP.cmd, self, self.OnRecv_BalatroUseItem)
  self.Handle_BalatroSyncSnapshot = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_SYNC_SNAPSHOT_RSP.cmd, self, self.OnRecv_BalatroSyncSnapshot)
  self.Handle_BalatroHellContinue = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_HELL_CONTINUE_RSP.cmd, self, self.OnRecv_BalatroHellContinue)
  self.Handle_BalatroShopSyncInventory = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BALATRO_SHOP_SYNC_INVENTORY_RSP.cmd, self, self.OnRecv_BalatroShopSyncInventory)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetworkDisConnected)
  self.OnGameStarted = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGameEnded = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGameQuit = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHellContinued = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGameStartShop = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRunStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBlindStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBlindEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDealerHoldCard = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDealerDealCard = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PassLevels = {}
  self.CurrentPlayVoiceID = nil
  self._PendingPlayerCommandAudioID = 0
  self._PlayerCommandAudioTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self._PlayerCommandAudioTimer:Bind(self, self._OnPlayerCommandAudioTimerTick)
  self.BalatroRunInfo = nil
  self.bHellContinuePending = false
  self.FOVDefault = nil
  self.FOVMax = nil
  self.FOVCurrent = nil
  self.FOVTarget = nil
  self.bFOVZoomPressing = false
  self.bFOVModifyEnabled = false
  self._MoveAxisX = 0
  self._MoveAxisY = 0
  self._MoveVector = {X = 0, Y = 0}
  self._bMovePressing = false
  self._MoveKeyPhase = "Idle"
  self._MoveHoldTime = 0
  self._MovePulseLeft = 0
  self._MovePulseX = 0
  self._MovePulseY = 0
end

function s_CSM_B_LogicDriver:OnInitialize()
  self._lastSnapshotBytes = nil
  self._PendingRestartLevelId = nil
  self._PendingRestartSettlement = nil
  self._PendingExitToEntrance = nil
  self._PendingExitToBigWorld = nil
  self._PendingClaimRewards = nil
  local _NetSysName = "Network"
  if not _SP.NetWork:IsNetMode() then
    _NetSysName = "FakeNetwork"
  end
  self._NetSystem = self:GetSubModuleOtherSystem(_NetSysName)
  self:_InitDealerFOVZoom()
end

function s_CSM_B_LogicDriver:OnActive(WaitingList)
  self:BalatroRunInfoStart()
end

function s_CSM_B_LogicDriver:BalatroRunInfoStart()
  local run_info = self.BalatroRunInfo
  if not run_info then
    _SP.Logger.LogError("s_CSM_B_LogicDriver:BalatroRunInfoStart self.BalatroRunInfo is nil")
    return
  end
  local playerId = 0
  local levelData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, run_info.level_id)
  if levelData then
    playerId = levelData.CharacterID or 0
  end
  if 0 == playerId then
    playerId = math.floor(run_info.level_id / 100)
  end
  self:GetGameController(run_info.seed, playerId, run_info.level_id, run_info.round_index)
  self.Controller:Deserialize(run_info, true, "Query")
  self.OnGameStarted:Broadcast(self.Controller)
  if run_info.run_status == RunStatusMap.BALATRO_RUN_STATUS_PLAYING then
    self:Dealer_Enter()
    if run_info.blind_status == BlindStatusMap.BALATRO_BLIND_STATUS_READY then
      self.OnRunStart:Broadcast()
    elseif run_info.blind_status == BlindStatusMap.BALATRO_BLIND_STATUS_SHOPPING then
      self.OnGameStartShop:Broadcast()
    else
      _SP.Logger.LogError("\230\159\165\232\175\162\229\136\176\230\156\170\231\159\165\231\154\132\231\155\178\230\179\168\231\138\182\230\128\129: %d", run_info.blind_status)
    end
  end
end

function s_CSM_B_LogicDriver:OnCoreTick(DeltaTime)
  if self._PlayerCommandAudioTimer then
    self._PlayerCommandAudioTimer:TickEvent(DeltaTime)
  end
  self:_TickDealerFOVZoom(DeltaTime)
  self:_TickDealerMoveInput(DeltaTime)
end

function s_CSM_B_LogicDriver:OnUnInitialize()
  if self.Handle_BalatroQuit then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroQuit)
    self.Handle_BalatroQuit = nil
  end
  if self.Handle_BalatroEnd then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroEnd)
    self.Handle_BalatroEnd = nil
  end
  if self.Handle_BalatroSellItem then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroSellItem)
    self.Handle_BalatroSellItem = nil
  end
  if self.Handle_BalatroQuery then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroQuery)
    self.Handle_BalatroQuery = nil
  end
  if self.Handle_BalatroStart then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroStart)
    self.Handle_BalatroStart = nil
  end
  if self.Handle_BalatroBlindStart then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroBlindStart)
    self.Handle_BalatroBlindStart = nil
  end
  if self.Handle_BalatroBlindEnd then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroBlindEnd)
    self.Handle_BalatroBlindEnd = nil
  end
  if self.Handle_BalatroShopBuy then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroShopBuy)
    self.Handle_BalatroShopBuy = nil
  end
  if self.Handle_BalatroShopRefresh then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroShopRefresh)
    self.Handle_BalatroShopRefresh = nil
  end
  if self.Handle_BalatroUseItem then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroUseItem)
    self.Handle_BalatroUseItem = nil
  end
  if self.Handle_BalatroSyncSnapshot then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroSyncSnapshot)
    self.Handle_BalatroSyncSnapshot = nil
  end
  if self.Handle_BalatroHellContinue then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroHellContinue)
    self.Handle_BalatroHellContinue = nil
  end
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.Handle_BalatroShopSyncInventory then
    _SP.NetWork:UnRegisterNetHandler(self.Handle_BalatroShopSyncInventory)
    self.Handle_BalatroShopSyncInventory = nil
  end
  self.OnGameStarted:RemoveAll()
  self.OnGameEnded:RemoveAll()
  self.OnGameQuit:RemoveAll()
  if self.OnHellContinued then
    self.OnHellContinued:RemoveAll()
  end
  self.bHellContinuePending = false
  self._PendingRestartLevelId = nil
  self._PendingRestartSettlement = nil
  self._PendingExitToEntrance = nil
  self._PendingExitToBigWorld = nil
  self._PendingClaimRewards = nil
  self:DestoryController()
  self:StopPlayerCommandAudio()
  if self._PlayerCommandAudioTimer then
    self._PlayerCommandAudioTimer:UnBind()
    self._PlayerCommandAudioTimer = nil
  end
end

function s_CSM_B_LogicDriver:GetGameController(Seed, playerID, level_id, round_index)
  if not Seed or not level_id then
    return self.Controller
  end
  if not self.Controller then
    local Random = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.RandomObjectPath).New(Seed)
    self.Controller = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_GameController").New(Random, self.ParentSubModule.SubModuleConfig, playerID, level_id, round_index, self.ParentSubModule.bEnableDebug)
    self.Controller.GameManager:InitializeDeck()
  end
  return self.Controller
end

function s_CSM_B_LogicDriver:DestoryController()
  self._lastSnapshotBytes = nil
  if self.Controller then
    self.Controller:Destroy()
    self.Controller = nil
  end
end

function s_CSM_B_LogicDriver:GetNetWorkSystem()
  if self._NetSystem == nil then
    local _NetSysName = "Network"
    if not _SP.NetWork:IsNetMode() then
      _NetSysName = "FakeNetwork"
    end
    self._NetSystem = self:GetSubModuleOtherSystem(_NetSysName)
  end
  return self._NetSystem
end

function s_CSM_B_LogicDriver:PlayHand(cardIndices, newJokerIDs)
  if type(newJokerIDs) == "table" and #newJokerIDs > 0 then
    self.Controller:ReorderJokers(newJokerIDs)
  end
  return self.Controller:PlayHand(cardIndices)
end

function s_CSM_B_LogicDriver:DiscardCards(cardIndices)
  self.Controller:DiscardCards(cardIndices)
end

function s_CSM_B_LogicDriver:GMAddGoldReward(count)
  self.Controller:GMAddGoldReward(count)
end

function s_CSM_B_LogicDriver:_UsePendingPlanets(count)
  return self.Controller:UsePendingPlanets(count)
end

function s_CSM_B_LogicDriver:_UseConsumable(consumableIndex, selectedCardIndices)
  local success, item_info = self.Controller:UseConsumable(consumableIndex, selectedCardIndices)
  if success then
    _SP.Logger.LogFormat("\232\175\183\230\177\130\228\189\191\231\148\168\233\129\147\229\133\183\230\136\144\229\138\159: type=%d, id=%d", item_info.item_type, item_info.item_id)
  end
  return success, item_info
end

function s_CSM_B_LogicDriver:PrintGameStatus()
  self.Controller:PrintGameStatus()
end

function s_CSM_B_LogicDriver:Req_BalatroStart(level_id)
  if not level_id or level_id <= 0 then
    local PopupModule = self.ParentSubModule:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowErrorCodeToast(self.ParentSubModule.SubModuleConfig.ClientValidationText.InvalidLevel)
    end
    return false
  end
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroStart(level_id)
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroBlindStart()
  local client_snapshot
  if self.Controller then
    client_snapshot = self.Controller.GameManager:BuildSnapshot()
    self._lastSnapshotBytes = client_snapshot
  end
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroBlindStart(client_snapshot)
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroBlindEnd(is_win, gold_delta, client_snapshot, score)
  if not client_snapshot and self.Controller then
    client_snapshot = self.Controller.GameManager:BuildSnapshot()
    self._lastSnapshotBytes = client_snapshot
  end
  local inventory = {}
  if self.Controller then
    inventory = self.Controller.GameManager:_BuildInventory()
  end
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroBlindEnd(is_win, gold_delta, client_snapshot, score, inventory)
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroShopBuy(item_index)
  if not item_index or item_index < 0 then
    local PopupModule = self.ParentSubModule:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowErrorCodeToast(self.ParentSubModule.SubModuleConfig.ClientValidationText.InvalidItemIndex)
    end
    return false
  end
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroShopBuy(item_index)
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroShopRefresh()
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroShopRefresh()
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroUseItem(consumableIndex, selectedCardIndices)
  if not consumableIndex or not selectedCardIndices then
    return false
  end
  local success, item_info = self:_UseConsumable(consumableIndex, selectedCardIndices)
  if not success then
    return false
  end
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroUseItem(item_info.item_type, item_info.item_id)
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroSellJoker(item_type, item_id)
  if item_type ~= _SP.DataManager.DataEnumTypeConfig.EBalatroShopItemType.Joker then
    _SP.Logger.LogWarn("s_CSM_B_LogicDriver:Req_BalatroSellJoker: Unsupported item type: %d", item_type)
    return false
  end
  local GameController = self:GetGameController()
  if not GameController then
    _SP.Logger.LogWarn("s_CSM_B_LogicDriver:Req_BalatroSellJoker: GameController not found")
    return false
  end
  if not item_type or not item_id then
    return false
  end
  GameController:SellJokerByID(item_id)
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroSellItem(item_type, item_id)
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroSellItem(item_type, item_id)
  if not item_type or not item_id then
    return false
  end
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroSellItem(item_type, item_id)
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroQuit()
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroQuit()
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroEnd(claim_count, fail_reason)
  local Sys = self:GetNetWorkSystem()
  local played_hands = {}
  local edition_cards = {}
  if self.Controller then
    played_hands = self.Controller:GetPlayedHandsRecordForProto()
    edition_cards = self.Controller:GetEditionCardsRecord()
    self:_TrackPlayEndSettlement()
  end
  Sys:Req_BalatroEnd(claim_count, played_hands, edition_cards, fail_reason)
  self:Dealer_Reset()
  return true
end

function s_CSM_B_LogicDriver:_TrackPlayEndSettlement()
  if not self.Controller then
    return
  end
  local ClientProto = require("Module/CommonSubModule/SubModule_Balatro/SM_Balatro_ClientProto")
  local gm = self.Controller.GameManager
  local snapshotBytes = gm:BuildSnapshot()
  local params = ClientProto.BuildTrackParamsFromSnapshot(snapshotBytes, self.Controller:GetFieldID(), gm.CurrentRound, gm.CurrentMoney, gm.RunUid)
  ClientProto.ReportPlayEndSettlement(params)
end

function s_CSM_B_LogicDriver:Req_BalatroHellContinue()
  if self.bHellContinuePending then
    _SP.Logger.LogWarn("s_CSM_B_LogicDriver:Req_BalatroHellContinue request pending, skip duplicate")
    return false
  end
  if self.Controller then
    local runStatus = self.Controller:GetGameState()
    if runStatus ~= RunStatusMap.BALATRO_RUN_STATUS_HELL_GATEWAY then
      _SP.Logger.LogWarn("s_CSM_B_LogicDriver:Req_BalatroHellContinue invalid run_status=%s", tostring(runStatus))
      return false
    end
  end
  local Sys = self:GetNetWorkSystem()
  self.bHellContinuePending = true
  Sys:Req_BalatroHellContinue()
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroQuery()
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroQuery()
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroSyncSnapshot(snapshotBytes)
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroSyncSnapshot(snapshotBytes)
end

function s_CSM_B_LogicDriver:Req_UsePendingPlanets(count)
  local usedPlanets = self:_UsePendingPlanets(count)
  if not usedPlanets or 0 == #usedPlanets then
    return false
  end
  local Sys = self:GetNetWorkSystem()
  for _, planet in ipairs(usedPlanets) do
    Sys:Req_BalatroUseItem(planet.item_type, planet.item_id)
  end
  return true
end

function s_CSM_B_LogicDriver:Req_BalatroShopSyncInventory(newJokerIDs)
  local inventory = {}
  if self.Controller then
    self.Controller:ReorderJokers(newJokerIDs)
    inventory = self.Controller.GameManager:_BuildInventory()
  end
  local Sys = self:GetNetWorkSystem()
  Sys:Req_BalatroShopSyncInventory(inventory)
end

function s_CSM_B_LogicDriver:OnRecv_BalatroStart(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroStart", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroStart")
  if msg.run_info then
    local run_info = msg.run_info
    local playerId = math.floor(run_info.level_id / 100)
    self:GetGameController(run_info.seed, playerId, run_info.level_id, run_info.round_index)
    self.Controller:Deserialize(msg.run_info, nil, "Start")
    self.OnGameStarted:Broadcast(self.Controller)
  end
  self:Req_BalatroQuery()
end

function s_CSM_B_LogicDriver:OnRecv_BalatroBlindStart(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroBlindStart", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroBlindStart")
  if self.Controller then
    self.Controller:LeaveShop()
    self.OnBlindStart:Broadcast()
  end
end

function s_CSM_B_LogicDriver:OnRecv_BalatroBlindEnd(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroBlindEnd", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroBlindEnd")
  if msg.run_info and self.Controller then
    self.Controller:Deserialize(msg.run_info, nil, "BlindEnd")
  end
  self.OnBlindEnd:Broadcast()
end

function s_CSM_B_LogicDriver:OnRecv_BalatroShopBuy(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroShopBuy", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroShopBuy")
  if msg.run_info and self.Controller then
    self.Controller:Deserialize(msg.run_info, nil, "ShopBuy")
  end
  self:_CheckAndSyncSnapshot()
end

function s_CSM_B_LogicDriver:OnRecv_BalatroShopRefresh(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroShopRefresh", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroShopRefresh")
  if msg.run_info and self.Controller then
    self.Controller:Deserialize(msg.run_info, nil, "ShopRefresh")
  end
end

function s_CSM_B_LogicDriver:OnRecv_BalatroUseItem(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroUseItem", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroUseItem")
  if not (msg.run_info and self.Controller) or msg.run_info.run_status == RunStatusMap.BALATRO_RUN_STATUS_PLAYING and msg.run_info.blind_status == BlindStatusMap.BALATRO_BLIND_STATUS_PLAYING then
  else
    local localGold = self.Controller.GameManager.CurrentMoney
    local serverGold = msg.run_info.gold
    if serverGold and serverGold ~= localGold then
      _SP.Logger.LogError("[Balatro] UseItem \230\149\176\230\141\174\228\184\141\228\184\128\232\135\180\239\188\154\229\174\162\230\136\183\231\171\175 gold=%s\239\188\140\230\156\141\229\138\161\231\171\175 gold=%s\239\188\136\229\183\178\231\148\168\230\156\141\229\138\161\231\171\175\229\128\188\232\166\134\231\155\150\239\188\155\229\155\158\230\187\154\230\156\186\229\136\182\229\190\133\232\161\165\229\133\168\239\188\137", tostring(localGold), tostring(serverGold))
    end
    self.Controller:Deserialize(msg.run_info, nil, "UseItem")
  end
  self:_CheckAndSyncSnapshot()
end

function s_CSM_B_LogicDriver:OnRecv_BalatroSellItem(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroSellItem", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroSellItem")
  if msg.run_info and self.Controller then
    self.Controller:Deserialize(msg.run_info, nil, "SellItem")
  end
  self:_CheckAndSyncSnapshot()
end

function s_CSM_B_LogicDriver:OnRecv_BalatroEnd(msg)
  if 0 ~= msg.result then
    self._PendingRestartLevelId = nil
    self._PendingRestartSettlement = nil
    self._PendingExitToEntrance = nil
    self._PendingExitToBigWorld = nil
    self._PendingClaimRewards = nil
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroEnd", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroEnd")
  local PendingRestartLevelId = self._PendingRestartLevelId
  self._PendingRestartLevelId = nil
  local PendingRestartSettlement = self._PendingRestartSettlement
  self._PendingRestartSettlement = nil
  local PendingExitToEntrance = self._PendingExitToEntrance
  self._PendingExitToEntrance = nil
  local PendingExitToBigWorld = self._PendingExitToBigWorld
  self._PendingExitToBigWorld = nil
  local PendingClaimRewards = self._PendingClaimRewards
  self._PendingClaimRewards = nil
  local BuildInfo
  if self.Controller then
    BuildInfo = self.Controller:Serialize()
  else
    _SP.Logger.LogWarn("s_CSM_B_LogicDriver:OnRecv_BalatroEnd: Controller already destroyed, skip Serialize")
  end
  self.OnGameEnded:Broadcast({
    buildInfo = BuildInfo,
    first_pass_rewards = msg.first_pass_rewards or {},
    repeated_rewards = msg.repeated_rewards or {}
  })
  self:DestoryController()
  if PendingRestartLevelId and PendingRestartLevelId > 0 then
    if PendingRestartSettlement then
      PendingRestartSettlement:ExitGroup()
    end
    self:Req_BalatroStart(PendingRestartLevelId)
  elseif PendingExitToEntrance then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("BalatroEntranceUI", nil, "Settlement")
  elseif PendingExitToBigWorld then
    self:BackToBigWorld()
  elseif PendingClaimRewards then
    _SP.Logger.Log("[OnRecv_BalatroEnd] PendingClaimRewards, defer to OnGameEnded subscriber")
  end
end

function s_CSM_B_LogicDriver:OnRecv_BalatroQuit(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroQuit", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroQuit")
  local BuildInfo = self.Controller:Serialize()
  self.OnGameQuit:Broadcast({buildInfo = BuildInfo})
  self:DestoryController()
  if _SP.NetWork:IsNetMode() then
    self:BackToBigWorld()
  end
end

function s_CSM_B_LogicDriver:OnSettlementEnd(SysSettlement)
  if SysSettlement then
    SysSettlement:ExitGroup()
  end
  _SP.SystemFunctionController:SwitchGroupByUserOperation("BalatroEntranceUI", nil, "GM")
end

function s_CSM_B_LogicDriver:_ClearAllPending()
  self._PendingRestartLevelId = nil
  self._PendingRestartSettlement = nil
  self._PendingExitToEntrance = nil
  self._PendingExitToBigWorld = nil
  self._PendingClaimRewards = nil
end

function s_CSM_B_LogicDriver:Req_BalatroEndAndClaim(claimCount, failReason)
  _SP.Logger.LogFormat("[s_CSM_B_LogicDriver:Req_BalatroEndAndClaim] claimCount=%s, failReason=%s", tostring(claimCount), tostring(failReason))
  self:_ClearAllPending()
  self._PendingClaimRewards = true
  self:Req_BalatroEnd(claimCount, failReason)
end

function s_CSM_B_LogicDriver:Req_BalatroEndAndSkip(failReason)
  _SP.Logger.LogFormat("[s_CSM_B_LogicDriver:Req_BalatroEndAndSkip] failReason=%s", tostring(failReason))
  self:_ClearAllPending()
  self._PendingClaimRewards = true
  self:Req_BalatroEnd(0, failReason)
end

function s_CSM_B_LogicDriver:Req_BalatroEndAndSkipAndExit(failReason)
  _SP.Logger.LogFormat("[s_CSM_B_LogicDriver:Req_BalatroEndAndSkipAndExit] failReason=%s", tostring(failReason))
  self:_ClearAllPending()
  self._PendingExitToBigWorld = true
  self:Req_BalatroEnd(0, failReason)
end

function s_CSM_B_LogicDriver:Req_BalatroEndAndExitToEntrance(claimCount, failReason)
  _SP.Logger.LogFormat("[s_CSM_B_LogicDriver:Req_BalatroEndAndExitToEntrance] failReason=%s", tostring(failReason))
  self:_ClearAllPending()
  self._PendingExitToEntrance = true
  self:Req_BalatroEnd(claimCount, failReason)
end

function s_CSM_B_LogicDriver:RestartGame(SysSettlement, levelId, failReason)
  if not levelId or levelId <= 0 then
    _SP.Logger.LogError("s_CSM_B_LogicDriver:RestartGame: invalid levelId")
    return
  end
  local bGiveUpPreSent = SysSettlement and SysSettlement._Data and SysSettlement._Data.bGiveUpPreSent
  if self.Controller == nil then
    if SysSettlement then
      SysSettlement:ExitGroup()
    end
    self:Req_BalatroStart(levelId)
    return
  end
  self:_ClearAllPending()
  self._PendingRestartLevelId = levelId
  self._PendingRestartSettlement = SysSettlement
  if bGiveUpPreSent then
    return
  end
  self:Req_BalatroEnd(0, failReason)
end

function s_CSM_B_LogicDriver:BackToBigWorld()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if not WorldRegionModule then
    _SP.Logger.LogError("s_CSM_B_LogicDriver:BackToBigWorld: WorldRegionModule not found")
    return
  end
  local FinishEnterMapMsg = WorldRegionModule:GetCurrentFinishEnterMapMsg()
  if not FinishEnterMapMsg then
    _SP.Logger.LogError("s_CSM_B_LogicDriver:BackToBigWorld: FinishEnterMapMsg not found")
    return
  end
  local TransitToMapID = FinishEnterMapMsg.world_map_id
  WorldRegionModule:TravelToMap(TransitToMapID)
end

function s_CSM_B_LogicDriver:IsLevelPassed(levelID)
  if not levelID or not self.PassLevels then
    return false
  end
  for _, lid in ipairs(self.PassLevels) do
    if lid == levelID then
      return true
    end
  end
  return false
end

function s_CSM_B_LogicDriver:OnRecv_BalatroQuery(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroQuery", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroQuery")
  self.PassLevels = msg.pass_levels or {}
  if msg.run_info then
    local run_info = msg.run_info
    self.BalatroRunInfo = _SP.DeepCopyTable(run_info, {})
    if self.ParentSubModule:GetBIsActive() then
      self:BalatroRunInfoStart()
    end
  end
end

function s_CSM_B_LogicDriver:OnRecv_BalatroSyncSnapshot(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroSyncSnapshot", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroSyncSnapshot")
end

function s_CSM_B_LogicDriver:OnRecv_BalatroHellContinue(msg)
  if 0 ~= msg.result then
    self.bHellContinuePending = false
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroHellContinue", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroHellContinue")
  if msg.run_info and self.Controller then
    self.Controller:Deserialize(msg.run_info, nil, "HellContinue")
  end
  self:_CheckAndSyncSnapshot()
  if self.OnHellContinued then
    self.OnHellContinued:Broadcast()
  end
  self.bHellContinuePending = false
end

function s_CSM_B_LogicDriver:OnRecv_BalatroShopSyncInventory(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_B_LogicDriver:OnRecv_BalatroShopSyncInventory", msg.result)
    return
  end
  _SP.Logger.Log("s_CSM_B_LogicDriver:OnRecv_BalatroShopSyncInventory")
end

function s_CSM_B_LogicDriver:OnNetworkDisConnected(msg)
  _SP.Logger.Log("[s_CSM_B_LogicDriver:OnNetworkDisConnected]")
  if _SP.NetWork:IsNetMode() then
    self:BackToBigWorld()
  end
end

function s_CSM_B_LogicDriver:_CheckAndSyncSnapshot()
  if not self.Controller then
    return
  end
  if self.Controller.BlindState == BlindStatusMap.BALATRO_BLIND_STATUS_PLAYING then
    return
  end
  local newBytes = self.Controller.GameManager:BuildSnapshot()
  if newBytes == self._lastSnapshotBytes then
    return
  end
  self._lastSnapshotBytes = newBytes
  self:Req_BalatroSyncSnapshot(newBytes)
end

function s_CSM_B_LogicDriver:GetCurrentRoundID()
  if self.Controller == nil then
    return 0
  end
  return self.Controller:GetCurrentRoundID() or 0
end

function s_CSM_B_LogicDriver:Dealer_Enter()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_Enter: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_Debug_Enter")
  DealerModule:EnterDealer()
end

function s_CSM_B_LogicDriver:Dealer_Reset()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_Reset: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_Reset")
  DealerModule:ExecuteStageCommand("ResetAnim")
end

function s_CSM_B_LogicDriver:Dealer_Leave()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_Leave: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_Debug_Leave")
  DealerModule:LeaveDealer()
end

function s_CSM_B_LogicDriver:Dealer_StageHoldCard()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_StageHoldCard: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_StageHoldCard")
  DealerModule:OnHoldCard()
end

function s_CSM_B_LogicDriver:Dealer_StageDealCard()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_StageDealCard: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_StageDealCard")
  self:PlayPlayerCommandAudioPending("deal")
  DealerModule:OnDealCard()
end

function s_CSM_B_LogicDriver:Dealer_StageInteractCard()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_StageInteractCard: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_StageInteractCard")
  self:PlayPlayerCommandAudioPending("interact")
  DealerModule:ExecuteStageCommand("TouchCharacter")
end

function s_CSM_B_LogicDriver:Dealer_StageWinCard()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_StageWinCard: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_StageWinCard")
  self:PlayPlayerCommandAudioPending("win")
  DealerModule:WinCard()
end

function s_CSM_B_LogicDriver:Dealer_StageDefeatCard()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_Debug_StageDefeatCard: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_StageDefeatCard")
  self:PlayPlayerCommandAudioPending("defeat")
  DealerModule:DefeatCard()
end

function s_CSM_B_LogicDriver:PlayPlayerCommandAudioPending(command)
  local playerID = self.Controller and self.Controller:GetCurPlayerID() or 0
  if not playerID or playerID <= 0 then
    return
  end
  local audioId, delay = self.ParentSubModule:GetCharacterCommandAudioByID(playerID, command)
  if not audioId or audioId <= 0 then
    return
  end
  delay = tonumber(delay) or 0
  if delay <= 0 then
    self:PlayPlayerCommandAudio(audioId)
  else
    self:StopPlayerCommandAudio()
    if not self._PlayerCommandAudioTimer then
      _SP.Logger.LogError("s_CSM_B_LogicDriver:PlayPlayerCommandAudioPending: timer not found")
      self:PlayPlayerCommandAudio(audioId)
      return
    end
    self._PendingPlayerCommandAudioID = audioId
    self._PlayerCommandAudioTimer:Start(false, delay / 1000)
  end
end

function s_CSM_B_LogicDriver:_OnPlayerCommandAudioTimerTick()
  local audioId = self._PendingPlayerCommandAudioID
  self._PendingPlayerCommandAudioID = 0
  if audioId and audioId > 0 then
    self:PlayPlayerCommandAudio(audioId)
  end
end

function s_CSM_B_LogicDriver:PlayPlayerCommandAudio(audioId)
  self:StopPlayerCommandAudio()
  self.CurrentPlayVoiceID = _SP.AudioUtil.PlayAudioAt2DSync(audioId)
end

function s_CSM_B_LogicDriver:StopPlayerCommandAudio()
  if self._PlayerCommandAudioTimer then
    self._PlayerCommandAudioTimer:Reset()
  end
  self._PendingPlayerCommandAudioID = 0
  if not self.CurrentPlayVoiceID then
    return
  end
  _SP.AudioUtil.StopPlayAudio(self.CurrentPlayVoiceID)
  self.CurrentPlayVoiceID = nil
end

function s_CSM_B_LogicDriver:Dealer_EnterObserve()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_EnterObserve: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_EnterObserve")
  self:Dealer_ResetFOVZoom()
  self:Dealer_ResetMoveInput()
  DealerModule:EnterObserve()
end

function s_CSM_B_LogicDriver:Dealer_ExitObserve()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_ExitObserve: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_ExitObserve")
  self:Dealer_ResetFOVZoom()
  self:Dealer_ResetMoveInput()
  DealerModule:ExitObserve()
end

function s_CSM_B_LogicDriver:Dealer_OnZoomButtonPress()
  self:Dealer_SetFOVZoomExternalHold(true)
end

function s_CSM_B_LogicDriver:Dealer_OnZoomButtonRelease()
  self:Dealer_SetFOVZoomExternalHold(false)
end

function s_CSM_B_LogicDriver:Dealer_OnPressMoveKey(Vect2D)
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_OnPressMoveKey: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_OnPressMoveKey")
  DealerModule:OnPressMoveKey(Vect2D)
end

function s_CSM_B_LogicDriver:Dealer_OnHoldMoveKey(Vect2D)
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_OnHoldMoveKey: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_OnHoldMoveKey")
  DealerModule:OnHoldMoveKey(Vect2D)
end

function s_CSM_B_LogicDriver:Dealer_OnReleaseMoveKey(Vect2D)
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_OnReleaseMoveKey: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_OnReleaseMoveKey")
  DealerModule:OnReleaseMoveKey(Vect2D)
end

function s_CSM_B_LogicDriver:Dealer_SetCameraWave(Vect2D)
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_SetCameraWave: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_SetCameraWave")
  DealerModule:SetCameraWave(Vect2D)
end

function s_CSM_B_LogicDriver:Dealer_SetFixedState()
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("Dealer_SetFixedState: DealerModule not found")
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_B_LogicDriver:Dealer_SetFixedState")
  self:Dealer_ResetFOVZoom()
  self:Dealer_ResetMoveInput()
  DealerModule:SetFixedState()
end

function s_CSM_B_LogicDriver:_InitDealerFOVZoom()
  local Data = self:_GetFOVZoomConfig()
  self.FOVDefault = tonumber(Data.DefaultFOV) or 0
  self.FOVMax = tonumber(Data.MaxFOV) or self.FOVDefault
  self.FOVCurrent = self.FOVDefault
  self.FOVTarget = self.FOVDefault
  self.FOVInterp = nil
  self.bFOVZoomPressing = false
  self.bFOVModifyEnabled = false
  self._FOVZoomExternalHold = false
  self._FOVZoomMouseHold = false
  self._FOVReleaseTime = 0
  self._FOVHoldLeft = 0
  self._FOVDebugTime = 0
end

function s_CSM_B_LogicDriver:Dealer_SetFOVZoomExternalHold(bHold)
  self._FOVZoomExternalHold = true == bHold
end

function s_CSM_B_LogicDriver:Dealer_NotifyZoomHoldActivity()
  self._FOVHoldLeft = tonumber(self:_GetFOVZoomConfig().HoldTimeoutTime) or 0.45
end

function s_CSM_B_LogicDriver:Dealer_ReleaseZoomHold()
  self._FOVZoomMouseHold = false
  self._FOVHoldLeft = 0
  self._FOVReleaseTime = 0
  self:_SetDealerFOVZoomPressing(false)
end

function s_CSM_B_LogicDriver:Dealer_SetFOVZoomMouseHold(bHold)
  self._FOVZoomMouseHold = true == bHold
  if self._FOVZoomMouseHold then
    self._FOVHoldLeft = tonumber(self:_GetFOVZoomConfig().HoldTimeoutTime) or 0.45
  end
end

function s_CSM_B_LogicDriver:_IsRightMouseDown()
  if self._bRightMouseCheckFailed then
    return false
  end
  local bOk, bDown = pcall(function()
    local PlayerController = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
    if nil == PlayerController then
      return false
    end
    return PlayerController:IsInputKeyDown(UE.EKeys.RightMouseButton) == true
  end)
  if not bOk then
    self._bRightMouseCheckFailed = true
    _SP.Logger.LogError("s_CSM_B_LogicDriver:_IsRightMouseDown failed: " .. tostring(bDown))
    return false
  end
  return true == bDown
end

function s_CSM_B_LogicDriver:_GetFOVZoomConfig()
  local SMC = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  return SMC and SMC.PhotoFOVZoomData or {}
end

function s_CSM_B_LogicDriver:_SetDealerFOVZoomPressing(bPressing)
  local bNewPressing = true == bPressing
  if self.bFOVZoomPressing == bNewPressing then
    return
  end
  self.bFOVZoomPressing = bNewPressing
  _SP.Logger.LogWarn(string.format("[BalatroPhotoUI] FOVZoom pressing=%s", tostring(self.bFOVZoomPressing)))
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    _SP.Logger.LogError("s_CSM_B_LogicDriver:_SetDealerFOVZoomPressing DealerModule not found")
    return
  end
  local bOk = self.bFOVZoomPressing and DealerModule:OnZoomButtonPress() or DealerModule:OnZoomButtonRelease()
  if not bOk then
    _SP.Logger.LogWarn(string.format("[BalatroPhotoUI] FOVZoom rejected pressing=%s, see Dealer camera log above", tostring(self.bFOVZoomPressing)))
  end
end

function s_CSM_B_LogicDriver:_TickDealerFOVZoom(DeltaTime)
  if self.FOVCurrent == nil then
    return
  end
  local Dt = tonumber(DeltaTime) or 0
  local Data = self:_GetFOVZoomConfig()
  local ReleaseConfirm = tonumber(Data.ReleaseConfirmTime) or 0.15
  local bPollDown = self:_IsRightMouseDown()
  self._LastPollDown = bPollDown
  if self._FOVZoomMouseHold then
    self._FOVHoldLeft = tonumber(Data.HoldTimeoutTime) or 0.45
  elseif bPollDown then
    self._FOVHoldLeft = tonumber(Data.HoldTimeoutTime) or 0.45
  else
    self._FOVHoldLeft = 0
  end
  local bRawHold = self._FOVZoomMouseHold == true or bPollDown or (self._FOVHoldLeft or 0) > 0 or true == self._FOVZoomExternalHold
  if bRawHold then
    self._FOVReleaseTime = 0
    self:_SetDealerFOVZoomPressing(true)
  elseif self.bFOVZoomPressing then
    self._FOVReleaseTime = (self._FOVReleaseTime or 0) + Dt
    if ReleaseConfirm <= self._FOVReleaseTime then
      self:_SetDealerFOVZoomPressing(false)
    end
  end
end

function s_CSM_B_LogicDriver:_DisableDealerFOVModify()
  if not self.bFOVModifyEnabled or _SP.CameraSystem ~= nil then
  end
  self.bFOVModifyEnabled = false
end

function s_CSM_B_LogicDriver:Dealer_ResetFOVZoom()
  if self.bFOVZoomPressing then
    self:_SetDealerFOVZoomPressing(false)
  end
  if self.FOVCurrent == nil then
    return
  end
  self.bFOVZoomPressing = false
  self._FOVZoomExternalHold = false
  self._FOVZoomMouseHold = false
  self._FOVReleaseTime = 0
  self._FOVHoldLeft = 0
  self.FOVInterp = nil
  self.FOVCurrent = self.FOVDefault
  self.FOVTarget = self.FOVDefault
  self:_DisableDealerFOVModify()
end

function s_CSM_B_LogicDriver:Dealer_SetMoveAxis(AxisValue)
  if self._MoveAxisX == nil then
    return
  end
  self._MoveAxisX = tonumber(AxisValue and AxisValue.X) or 0
  self._MoveAxisY = tonumber(AxisValue and AxisValue.Y) or 0
end

function s_CSM_B_LogicDriver:Dealer_ResetMoveInput()
  if self._MoveAxisX == nil then
    return
  end
  self._MoveAxisX = 0
  self._MoveAxisY = 0
  self._MoveKeyPhase = "Idle"
  self._MoveHoldTime = 0
  self._MovePulseLeft = 0
  if self._bMovePressing then
    self:_SendDealerMoveRelease()
  end
end

function s_CSM_B_LogicDriver:_TickDealerMoveInput(DeltaTime)
  if self._MoveAxisX == nil then
    return
  end
  local Dt = tonumber(DeltaTime) or 0
  local Delay = tonumber(self:_GetMoveKeyConfig().HoldDelay) or 0.2
  local X = self._MoveAxisX
  local Y = self._MoveAxisY
  if X > 1 then
    X = 1
  elseif X < -1 then
    X = -1
  end
  if Y > 1 then
    Y = 1
  elseif Y < -1 then
    Y = -1
  end
  local bHasInput = 0 ~= X or 0 ~= Y
  if not bHasInput then
    if self._MoveKeyPhase == "Pending" then
      self._MovePulseLeft = tonumber(self:_GetMoveKeyConfig().PulseTime) or 0.12
    end
    self._MoveKeyPhase = "Idle"
    self._MoveHoldTime = 0
    if (self._MovePulseLeft or 0) > 0 then
      self._MovePulseLeft = self._MovePulseLeft - Dt
      self._MoveVector.X = self._MovePulseX or 0
      self._MoveVector.Y = self._MovePulseY or 0
      if not self._bMovePressing then
        self._bMovePressing = true
        self:_ApplyDealerMove(true, self._MoveVector)
      else
        self:_ApplyDealerMove(false, self._MoveVector)
      end
      return
    end
    if self._bMovePressing then
      self:_SendDealerMoveRelease()
    end
    return
  end
  self._MovePulseLeft = 0
  self._MovePulseX = X
  self._MovePulseY = Y
  if self._MoveKeyPhase == "Idle" then
    self._MoveKeyPhase = "Pending"
    self._MoveHoldTime = 0
  end
  if self._MoveKeyPhase == "Pending" then
    self._MoveHoldTime = self._MoveHoldTime + Dt
    if Delay > self._MoveHoldTime then
      return
    end
    self._MoveKeyPhase = "Moving"
  end
  self._MoveVector.X = X
  self._MoveVector.Y = Y
  if not self._bMovePressing then
    self._bMovePressing = true
    self:_ApplyDealerMove(true, self._MoveVector)
  else
    self:_ApplyDealerMove(false, self._MoveVector)
  end
end

function s_CSM_B_LogicDriver:_GetMoveKeyConfig()
  local SMC = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  return SMC and SMC.PhotoUIMoveKeyData or {}
end

function s_CSM_B_LogicDriver:_ApplyDealerMove(bPress, Vect2D)
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    return
  end
  if bPress then
    DealerModule:OnPressMoveKey(Vect2D)
  else
    DealerModule:OnHoldMoveKey(Vect2D)
  end
end

function s_CSM_B_LogicDriver:_SendDealerMoveRelease()
  self._bMovePressing = false
  local DealerModule = self:GetOtherSubModule("DealerModule")
  if nil == DealerModule then
    return
  end
  DealerModule:OnReleaseMoveKey(nil)
end

function s_CSM_B_LogicDriver:GM_MoveJokerTo(JokerID, NewIndex)
  local GameController = self:GetGameController()
  if not GameController then
    _SP.Logger.LogWarn("s_CSM_B_LogicDriver:Req_BalatroSellJoker: GameController not found")
    return false
  end
  local gm = GameController.GameManager
  local count = #gm.JokerSlots
  if 0 == count then
    _SP.Logger.LogWarn("[Balatro_GM] MoveJokerTo: JokerSlots \228\184\186\231\169\186")
    return
  end
  if NewIndex < 1 or NewIndex > count then
    _SP.Logger.LogWarn("[Balatro_GM] MoveJokerTo: NewIndex \232\182\138\231\149\140 newIndex=%d count=%d", NewIndex, count)
    return
  end
  local fromIndex
  for i, joker in ipairs(gm.JokerSlots) do
    if joker.JokerID == JokerID then
      fromIndex = i
      break
    end
  end
  if not fromIndex then
    _SP.Logger.LogWarn("[Balatro_GM] MoveJokerTo: \230\156\170\230\137\190\229\136\176 jokerId=%s", tostring(JokerID))
    return
  end
  if fromIndex == NewIndex then
    return
  end
  local newJokerIDs = {}
  for i = 1, count do
    newJokerIDs[i] = gm.JokerSlots[i].JokerID
  end
  local movedID = table.remove(newJokerIDs, fromIndex)
  table.insert(newJokerIDs, NewIndex, movedID)
  GameController:ReorderJokers(newJokerIDs)
  GameController:PrintGameStatus()
end

return s_CSM_B_LogicDriver
