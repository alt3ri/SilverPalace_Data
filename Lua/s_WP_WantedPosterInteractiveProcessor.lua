local s_WP_WantedPosterInteractiveProcessor = {}
local WantedPosterGameplayConfig = require("Module/MainModule_WantedPoster/SM_WP_WantedPosterGameplay/SMC_WP_WantedPosterGameplay")
local EWantedPosterBattleType = WantedPosterGameplayConfig.EWantedPosterBattleType

function s_WP_WantedPosterInteractiveProcessor:OnConstruct(InSystem)
  self.Gameplay = InSystem
  self.WantedPosterNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterNPC)
  local WantedNPCType = _SP.DataManager.DataEnumTypeConfig.WantedNPCType
  self.PreloadFunctionLUT = {
    [WantedNPCType.NormalBattle] = s_WP_WantedPosterInteractiveProcessor.PreloadBattleAsset,
    [WantedNPCType.EndlessBattle] = s_WP_WantedPosterInteractiveProcessor.PreloadBattleAsset,
    [WantedNPCType.ZombieBattle] = s_WP_WantedPosterInteractiveProcessor.PreloadBattleAsset,
    [WantedNPCType.UnInjuredBattle] = s_WP_WantedPosterInteractiveProcessor.PreloadBattleAsset,
    [WantedNPCType.Story] = s_WP_WantedPosterInteractiveProcessor.PreloadPlayScenario
  }
  self.UnloadFunctionLUT = {
    [WantedNPCType.NormalBattle] = s_WP_WantedPosterInteractiveProcessor.UnloadBattleAsset,
    [WantedNPCType.EndlessBattle] = s_WP_WantedPosterInteractiveProcessor.UnloadBattleAsset,
    [WantedNPCType.ZombieBattle] = s_WP_WantedPosterInteractiveProcessor.UnloadBattleAsset,
    [WantedNPCType.UnInjuredBattle] = s_WP_WantedPosterInteractiveProcessor.UnloadBattleAsset,
    [WantedNPCType.Story] = s_WP_WantedPosterInteractiveProcessor.UnloadPlayScenario
  }
  self.FunctionLUT = {
    [WantedNPCType.StaminaExchange] = s_WP_WantedPosterInteractiveProcessor.ExchangeStamina,
    [WantedNPCType.Settlement] = s_WP_WantedPosterInteractiveProcessor.RequestSettlement,
    [WantedNPCType.NormalBattle] = s_WP_WantedPosterInteractiveProcessor.RequestEnterBattle,
    [WantedNPCType.EndlessBattle] = s_WP_WantedPosterInteractiveProcessor.RequestEnterEndlessBattle,
    [WantedNPCType.Adventure] = s_WP_WantedPosterInteractiveProcessor.RequestEnterAdventure,
    [WantedNPCType.Shop] = s_WP_WantedPosterInteractiveProcessor.RequestOpenShop,
    [WantedNPCType.RecoverHP] = s_WP_WantedPosterInteractiveProcessor.RequestRecover,
    [WantedNPCType.Revive] = s_WP_WantedPosterInteractiveProcessor.RequestRevive,
    [WantedNPCType.Transmit] = s_WP_WantedPosterInteractiveProcessor.RequestTransmit,
    [WantedNPCType.ZombieBattle] = s_WP_WantedPosterInteractiveProcessor.RequestEnterZombieBattle,
    [WantedNPCType.UnInjuredBattle] = s_WP_WantedPosterInteractiveProcessor.RequestEnterUninjuredBattle,
    [WantedNPCType.Story] = s_WP_WantedPosterInteractiveProcessor.PlayScenario,
    [WantedNPCType.TreasureChest] = s_WP_WantedPosterInteractiveProcessor.RequestTreasureChest
  }
end

function s_WP_WantedPosterInteractiveProcessor:StartInteractive(Param1, InteractingObjectInstanceID)
  if self.Gameplay:IsInRequestTransmit() or self.Gameplay:IsInTransmit() then
    _SP.Logger.Log(string.format("s_WP_WantedPosterInteractiveProcessor:StartInteractive blocked, CurState:%s", tostring(self.Gameplay.State)))
    self:ShowTransmitBlockedToast()
    return
  end
  local NPCTableID = self.Gameplay:GetWPNPCTableID(InteractingObjectInstanceID)
  self:StartCommonInteraction(NPCTableID, true)
end

function s_WP_WantedPosterInteractiveProcessor:StartCommonInteraction(NPCTableID, bAssetPreloaded)
  local WantedPosterNPCData = self.WantedPosterNPCTable[NPCTableID]
  if nil ~= WantedPosterNPCData then
    local Function = self.FunctionLUT[WantedPosterNPCData.NPCType]
    if Function then
      if not bAssetPreloaded then
        self:OnInteractNPCActive(NPCTableID)
      end
      local success, result = pcall(Function, self, WantedPosterNPCData.Params, WantedPosterNPCData.ExtraParam1, WantedPosterNPCData.ExtraParam2, NPCTableID)
      if not success then
        _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:StartCommonInteraction failed, errormsg:", result)
      end
      return success
    else
      _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:StartCommonInteraction, empty function, id:%d", NPCTableID or -1)
      return false
    end
  else
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:StartCommonInteraction, empty data, id:%d", NPCTableID or -1)
    return false
  end
end

function s_WP_WantedPosterInteractiveProcessor:InteractivePreload(Param1)
end

function s_WP_WantedPosterInteractiveProcessor:InteractiveUnload(Param1)
end

function s_WP_WantedPosterInteractiveProcessor:OnInteractNPCActive(NPCTableID)
  self:DispatchNPCAssetFunction(NPCTableID, self.PreloadFunctionLUT, "OnInteractNPCActive")
end

function s_WP_WantedPosterInteractiveProcessor:OnInteractNPCDestroy(NPCTableID)
  self:DispatchNPCAssetFunction(NPCTableID, self.UnloadFunctionLUT, "OnInteractNPCDestroy")
end

function s_WP_WantedPosterInteractiveProcessor:DispatchNPCAssetFunction(NPCTableID, FunctionLUT, FunctionName)
  local WantedPosterNPCData = self.WantedPosterNPCTable[NPCTableID]
  if nil == WantedPosterNPCData then
    _SP.Logger.LogError(string.format("s_WP_WantedPosterInteractiveProcessor:%s, NPCID:%s not found in P_WantedPosterNPC.xlsx", FunctionName, tostring(NPCTableID)))
    return false
  end
  local Function = FunctionLUT[WantedPosterNPCData.NPCType]
  if nil == Function then
    return true
  end
  local success, result = pcall(Function, self, WantedPosterNPCData.Params, WantedPosterNPCData.ExtraParam1, WantedPosterNPCData.ExtraParam2, NPCTableID)
  if not success then
    _SP.Logger.LogError(string.format("s_WP_WantedPosterInteractiveProcessor:%s failed, NPCID:%s, error:%s", FunctionName, tostring(NPCTableID), tostring(result)))
  end
  return success
end

function s_WP_WantedPosterInteractiveProcessor:GetScenarioSystem()
  if self.ScenarioSystem ~= nil then
    return self.ScenarioSystem
  end
  local ScenarioSubModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  if ScenarioSubModule then
    self.ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  end
  return self.ScenarioSystem
end

function s_WP_WantedPosterInteractiveProcessor:PreloadPlayScenario(ScenarioID)
  _SP.Logger.Log(string.format("s_WP_WantedPosterInteractiveProcessor:PreloadPlayScenario, ScenarioID=%s", tostring(ScenarioID)))
  if nil == ScenarioID then
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:PreloadPlayScenario, ScenarioID is nil")
    return
  end
  local ScenarioSystem = self:GetScenarioSystem()
  if nil ~= ScenarioSystem then
    local PlayerParams = ScenarioSystem.GetPlayerParams()
    PlayerParams.ScenarioInstanceID = ScenarioID
    ScenarioSystem:PrepareAssets(PlayerParams)
  end
end

function s_WP_WantedPosterInteractiveProcessor:PreloadBattleAsset(BattleFieldID)
  if self.Gameplay then
    if self.Gameplay.BattleSystem then
      self.Gameplay.BattleSystem:LoadBattleField(BattleFieldID)
    else
      _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:PreloadBattleAsset, Gameplay.BattleSystem is nil")
    end
  else
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:PreloadBattleAsset, Gameplay is nil")
  end
end

function s_WP_WantedPosterInteractiveProcessor:UnloadBattleAsset(BattleFieldID)
  if self.Gameplay then
    if self.Gameplay.BattleSystem then
      self.Gameplay.BattleSystem:UnloadBattleField(BattleFieldID)
    else
      _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:UnloadBattleAsset, Gameplay.BattleSystem is nil")
    end
  else
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:UnloadBattleAsset, Gameplay is nil")
  end
end

function s_WP_WantedPosterInteractiveProcessor:UnloadPlayScenario(ScenarioID)
  _SP.Logger.Log(string.format("s_WP_WantedPosterInteractiveProcessor:UnloadPlayScenario, ScenarioID=%s", tostring(ScenarioID)))
  if nil == ScenarioID then
    return
  end
  local ScenarioSystem = self:GetScenarioSystem()
  if nil ~= ScenarioSystem then
    ScenarioSystem:TryUnloadAssets(ScenarioID)
  end
end

function s_WP_WantedPosterInteractiveProcessor:PlayScenario(ScenarioID, ExtraParam1, ExtraParam2, NPCTableID)
  _SP.Logger.Log(string.format("s_WP_WantedPosterInteractiveProcessor:PlayScenario, ScenarioID=%s, NPCTableID=%s", tostring(ScenarioID), tostring(NPCTableID)))
  local ScenarioSystem = self:GetScenarioSystem()
  if nil == ScenarioSystem then
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:PlayScenario, ScenarioSystem is nil")
    return
  end
  local PlayerParams = ScenarioSystem.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {ScenarioID}
  PlayerParams.LuaObj = self
  
  function PlayerParams.LuaCallBack()
    self:OnPlayScenarioFinished(NPCTableID)
  end
  
  PlayerParams.PlayReason = "WantedPosterNPC"
  ScenarioSystem:ControllerPlay(PlayerParams)
end

function s_WP_WantedPosterInteractiveProcessor:OnPlayScenarioFinished(NPCTableID)
  self:RequestNPCInteract(NPCTableID)
end

function s_WP_WantedPosterInteractiveProcessor:RequestTreasureChest(_, _, _, NPCTableID)
  self:RequestNPCInteract(NPCTableID)
end

function s_WP_WantedPosterInteractiveProcessor:RequestNPCInteract(NPCTableID)
  local Body = {npc_id = NPCTableID}
  _SP.Logger.Log(string.format("s_WP_WantedPosterInteractiveProcessor:RequestNPCInteract, NPCID:%s", tostring(NPCTableID)))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_NPC_INTERACT_REQ, Body, false)
end

function s_WP_WantedPosterInteractiveProcessor:ExchangeStamina(Params, ExtraParam1, ExtraParam2)
  local SettlementModule = self.Gameplay:GetOtherSubModule("WantedPosterSettlement")
  local WantedPosterID = self.Gameplay:GetWantedUID()
  if WantedPosterID > 0 then
    SettlementModule:OpenWPStaminaExchangePopup(WantedPosterID, Params, ExtraParam1, ExtraParam2)
  else
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:ExchangeStamina, WantedPosterID is nil")
  end
end

function s_WP_WantedPosterInteractiveProcessor:RequestSettlement()
  self.Gameplay:RequestSettlement()
end

function s_WP_WantedPosterInteractiveProcessor:RequestEnterBattle(InBattleFieldID, InTimeLimit, InToBeKilledBossTemplateID)
  local Params = {
    BattleFieldID = InBattleFieldID,
    TimeLimit = InTimeLimit,
    ToBeKilledBossTemplateID = InToBeKilledBossTemplateID,
    Type = EWantedPosterBattleType.Normal
  }
  self.Gameplay:RequestEnterBattle(Params)
end

function s_WP_WantedPosterInteractiveProcessor:RequestEnterUninjuredBattle(InBattleFieldID, InTimeLimit, InUninjuredGroupID, InToBeKilledBossTemplateID)
  local Params = {
    BattleFieldID = InBattleFieldID,
    TimeLimit = InTimeLimit,
    ToBeKilledBossTemplateID = InToBeKilledBossTemplateID,
    Type = EWantedPosterBattleType.Uninjured,
    UninjuredGroupID = InUninjuredGroupID
  }
  self.Gameplay:RequestEnterBattle(Params)
end

function s_WP_WantedPosterInteractiveProcessor:RequestEnterEndlessBattle(InBattleFieldID, InTimeLimit)
  local Params = {
    BattleFieldID = InBattleFieldID,
    TimeLimit = InTimeLimit,
    Type = EWantedPosterBattleType.Endless
  }
  self.Gameplay:RequestEnterBattle(Params)
end

function s_WP_WantedPosterInteractiveProcessor:RequestEnterZombieBattle(InBattleFieldID, InTimeLimit, InZombieGroupID)
  local Params = {
    BattleFieldID = InBattleFieldID,
    TimeLimit = InTimeLimit,
    Type = EWantedPosterBattleType.Zombie,
    ZombieGroupID = InZombieGroupID
  }
  self.Gameplay:RequestEnterBattle(Params)
end

function s_WP_WantedPosterInteractiveProcessor:RequestEnterAdventure(AdventureID)
  local AdventureModule = self.Gameplay:GetOtherSubModule("Adventure")
  if AdventureModule then
    AdventureModule:ShowAdventure(AdventureID)
  end
end

function s_WP_WantedPosterInteractiveProcessor:RequestOpenShop(ShopID)
  local WantedPosterShop = self.Gameplay:GetOtherSubModule("WantedPosterShop")
  if WantedPosterShop then
    WantedPosterShop:OpenShop(ShopID)
  else
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:RequestOpenShop, Empty Sub Module")
  end
end

function s_WP_WantedPosterInteractiveProcessor:RequestRecover()
  local WantedPosterRecover = self.Gameplay:GetOtherSubModule("WantedPosterRecover")
  if WantedPosterRecover then
    WantedPosterRecover:RequestRecover()
  else
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:RequestRecover, Empty Sub Module")
  end
end

function s_WP_WantedPosterInteractiveProcessor:RequestRevive()
  local WantedPosterRevive = self.Gameplay:GetOtherSubModule("WantedPosterRevive")
  if WantedPosterRevive then
    WantedPosterRevive:OpenRevivePopup()
  else
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:RequestRevive, Empty Sub Module")
  end
end

function s_WP_WantedPosterInteractiveProcessor:RequestTransmit(InTransmitID, _, _, NPCTableID)
  if nil == InTransmitID then
    self.Gameplay:RequestTransmit(NPCTableID)
    return
  end
  local TransmitSystem = self.Gameplay:GetOtherSubModule("TransmitSystem")
  if TransmitSystem then
    TransmitSystem:TransmitByID(InTransmitID)
  else
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:RequestTransmit, SubModule is nil")
  end
end

function s_WP_WantedPosterInteractiveProcessor:ShowTransmitBlockedToast()
  local PopupModule = self.Gameplay:GetOtherSubModule("Popup")
  if nil == PopupModule then
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:ShowTransmitBlockedToast, Popup sub module is nil")
    return
  end
  local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
  if nil == PopupSystem then
    _SP.Logger.LogError("s_WP_WantedPosterInteractiveProcessor:ShowTransmitBlockedToast, PopupSystem is nil")
    return
  end
  PopupSystem:ShowToastWidgetByID(1910000320)
end

return s_WP_WantedPosterInteractiveProcessor
