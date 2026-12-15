local s_CSM_SSB_GMCommands = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SSB_GMCommands:OnConstruct()
  self._DataUpdateBindID = nil
  self._DrawResultBindID = nil
  self._CoinExchangeBindID = nil
end

function s_CSM_SSB_GMCommands:OnInitialize()
end

function s_CSM_SSB_GMCommands:OnUnInitialize()
  self:_UnListenDelegates()
end

function s_CSM_SSB_GMCommands:_GetSystem()
  return self:GetSubModuleOtherSystem("SkinBlindBox")
end

function s_CSM_SSB_GMCommands:_GetTableReader()
  return self:GetSubModuleOtherSystem("BlindBoxTableReader")
end

function s_CSM_SSB_GMCommands:_ParseActivityID(Param1, Index)
  local ActivityID = tonumber(Param1 and Param1[Index])
  if ActivityID then
    return ActivityID
  end
  return self:_GetTableReader():GetConfiguredActivityIDs()[1] or 0
end

function s_CSM_SSB_GMCommands:_GetConfigBlindBoxID(ActivityID)
  local Row = self:_GetTableReader():GetBlindBoxConfig(ActivityID)
  return Row and tonumber(Row.Blind_Box_ID) or 0
end

function s_CSM_SSB_GMCommands:_ParseBlindBoxDropID(Param1, Index, ActivityID)
  local BlindBoxDropID = tonumber(Param1 and Param1[Index])
  if BlindBoxDropID then
    return BlindBoxDropID
  end
  local Records = self:_GetSystem():GetDrawRecords(ActivityID)
  local LastRecord = Records[#Records]
  return LastRecord and LastRecord.BlindBoxDropID
end

function s_CSM_SSB_GMCommands:_LogFlatTable(Tag, Value)
  if not Value then
    _SP.Logger.LogFormat("[SkinBlindBox GM] %s=nil", Tag)
    return
  end
  local Parts = {}
  for Key, Field in pairs(Value) do
    Parts[#Parts + 1] = string.format("%s=%s", tostring(Key), tostring(Field))
  end
  table.sort(Parts)
  _SP.Logger.LogFormat("[SkinBlindBox GM] %s { %s }", Tag, table.concat(Parts, ", "))
end

function s_CSM_SSB_GMCommands:_UnListenDelegates()
  local System = self:_GetSystem()
  if System and self._DataUpdateBindID then
    System:UnRegisterDataUpdateDelegate(self._DataUpdateBindID)
  end
  if System and self._DrawResultBindID then
    System:UnRegisterDrawResultDelegate(self._DrawResultBindID)
  end
  if System and self._CoinExchangeBindID then
    System:UnRegisterCoinExchangeDelegate(self._CoinExchangeBindID)
  end
  self._DataUpdateBindID = nil
  self._DrawResultBindID = nil
  self._CoinExchangeBindID = nil
end

function s_CSM_SSB_GMCommands:_OnGMDataUpdate(ActivityID)
  _SP.Logger.LogFormat("[SkinBlindBox GM] <Delegate> DataUpdate ActivityID=%s", tostring(ActivityID))
end

function s_CSM_SSB_GMCommands:_OnGMDrawResult(Result, BlindBoxDropID)
  _SP.Logger.LogFormat("[SkinBlindBox GM] <Delegate> DrawResult Result=%s BlindBoxDropID=%s RewardVideo=%s", tostring(Result), tostring(BlindBoxDropID), tostring(BlindBoxDropID and self:_GetSystem():GetRewardVideo(BlindBoxDropID)))
end

function s_CSM_SSB_GMCommands:_OnGMCoinExchange(Result, CoinCount)
  _SP.Logger.LogFormat("[SkinBlindBox GM] <Delegate> CoinExchange Result=%s CoinCount=%s", tostring(Result), tostring(CoinCount))
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_Dump(Param1)
  local ActivityID = self:_ParseActivityID(Param1, 1)
  local System = self:_GetSystem()
  _SP.Logger.LogFormat("[SkinBlindBox GM] ===== Dump ActivityID=%d =====", ActivityID)
  _SP.Logger.LogFormat("[SkinBlindBox GM] ConfiguredActivityIDs=%s", table.concat(self:_GetTableReader():GetConfiguredActivityIDs(), ","))
  _SP.Logger.LogFormat("[SkinBlindBox GM] PendingData=%d PendingDraw=%d SkipAnimation=%s", System.PendingDataActivityID, System.PendingDrawActivityID, tostring(System:IsSkipAnimation()))
  _SP.Logger.LogFormat("[SkinBlindBox GM] PityRemainCount=%d ShowCaseVideo=%s", System:GetPityRemainCount(ActivityID), tostring(System:GetShowCaseVideo(ActivityID)))
  local Config = System:GetBlindBoxConfig(ActivityID)
  if not Config then
    _SP.Logger.LogWarn("[SkinBlindBox GM] Dump data not ready, try GM_SkinBlindBox_RequestData")
    return
  end
  _SP.Logger.Log("[SkinBlindBox GM] --- GetBlindBoxConfig ---")
  self:_LogFlatTable("BlindBoxConfig", Config)
  local Probability = System:GetDrawProbability(ActivityID)
  _SP.Logger.Log("[SkinBlindBox GM] --- RewardPool (BlindBoxDropID ItemID x Count Rare TierType Obtained Remain | Probability) ---")
  for _, Item in ipairs(System:GetRewardPool(ActivityID)) do
    local Probabilities = Probability[Item.ItemID] or {}
    _SP.Logger.LogFormat("[SkinBlindBox GM] %d  %d x%d  Rare=%d  TierType=%d  Obtained=%s  Remain=%d | %s", Item.BlindBoxDropID, Item.ItemID, Item.ItemCount, Item.Rare, Item.TierType, tostring(Item.bObtained), Item.RemainCount, table.concat(Probabilities, ","))
  end
  _SP.Logger.Log("[SkinBlindBox GM] --- DrawRecords (BlindBoxDropID ItemID x Count Rare TierType DrawTime) ---")
  for Index, Record in ipairs(System:GetDrawRecords(ActivityID)) do
    _SP.Logger.LogFormat("[SkinBlindBox GM] #%d  %d  %d x%d  Rare=%d  TierType=%d  DrawTime=%d", Index, Record.BlindBoxDropID, Record.ItemID, Record.ItemCount, Record.Rare, Record.TierType, Record.DrawTime)
  end
  _SP.Logger.Log("[SkinBlindBox GM] --- CoinExchange ---")
  _SP.Logger.LogFormat("[SkinBlindBox GM] CoinCosts=%s", table.concat(System:GetCoinCosts(ActivityID), ","))
  _SP.Logger.LogFormat("[SkinBlindBox GM] CheckDrawCoin=%s CoinExchangeRemain=%s", tostring(System:CheckDrawCoin(ActivityID)), tostring(System:GetCoinExchangeRemain(ActivityID)))
  self:_LogFlatTable("CoinExchangePlan", System:GetCoinExchangePlan(ActivityID))
  self:_LogFlatTable("CoinExchangeMax", System:GetCoinExchangeMax(ActivityID))
  _SP.Logger.Log("[SkinBlindBox GM] ===== Dump End =====")
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_DumpShow(Param1)
  local ActivityID = self:_ParseActivityID(Param1, 1)
  local BlindBoxID = self:_GetConfigBlindBoxID(ActivityID)
  local System = self:_GetSystem()
  _SP.Logger.LogFormat("[SkinBlindBox GM] ===== DumpShow ActivityID=%d BlindBoxID=%d ShowCaseVideo=%s =====", ActivityID, BlindBoxID, tostring(System:GetShowCaseVideo(ActivityID)))
  for _, DropConfig in ipairs(self:_GetTableReader():GetDropConfigList(BlindBoxID)) do
    local ShowConfig = System:GetDropShowConfig(DropConfig.BlindBoxDropID)
    if ShowConfig then
      _SP.Logger.LogFormat("[SkinBlindBox GM] BlindBoxDropID=%d ActivityID=%d ShowCase=%s ShowCaseVideo=%s RewardVideo=%s", DropConfig.BlindBoxDropID, ShowConfig.ActivityID, tostring(ShowConfig.ShowCase), tostring(ShowConfig.ShowCaseVideo), tostring(System:GetRewardVideo(DropConfig.BlindBoxDropID)))
    else
      _SP.Logger.LogFormat("[SkinBlindBox GM] BlindBoxDropID=%d <no C_BlindBoxTable row>", DropConfig.BlindBoxDropID)
    end
  end
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_DropInfo(Param1)
  local ActivityID = self:_ParseActivityID(Param1, 1)
  local System = self:_GetSystem()
  local BlindBoxDropID = self:_ParseBlindBoxDropID(Param1, 2, ActivityID)
  if not BlindBoxDropID then
    _SP.Logger.LogWarn("[SkinBlindBox GM] DropInfo no BlindBoxDropID and no draw record ActivityID:%d", ActivityID)
    return
  end
  self:_LogFlatTable(string.format("DropInfo ActivityID=%d BlindBoxDropID=%d", ActivityID, BlindBoxDropID), System:GetDropInfo(ActivityID, BlindBoxDropID))
  _SP.Logger.LogFormat("[SkinBlindBox GM] RewardVideo=%s", tostring(System:GetRewardVideo(BlindBoxDropID)))
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_CheckCoin(Param1)
  local ActivityID = self:_ParseActivityID(Param1, 1)
  local System = self:_GetSystem()
  local ConstMoneyID, ConstMoneyNum = System:GetDrawCost(ActivityID)
  _SP.Logger.LogFormat("[SkinBlindBox GM] ===== CheckCoin ActivityID=%d =====", ActivityID)
  _SP.Logger.LogFormat("[SkinBlindBox GM] DrawCost ConstMoneyID=%d ConstMoneyNum=%s CheckDrawCoin=%s", ConstMoneyID, tostring(ConstMoneyNum), tostring(System:CheckDrawCoin(ActivityID)))
  _SP.Logger.LogFormat("[SkinBlindBox GM] CoinExchangeRemain=%s", tostring(System:GetCoinExchangeRemain(ActivityID)))
  self:_LogFlatTable("CoinExchangePlan", System:GetCoinExchangePlan(ActivityID))
  self:_LogFlatTable("CoinExchangeMax", System:GetCoinExchangeMax(ActivityID))
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_RequestData(Param1)
  local ActivityID = self:_ParseActivityID(Param1, 1)
  _SP.Logger.LogFormat("[SkinBlindBox GM] RequestData ActivityID=%d Sent=%s", ActivityID, tostring(self:_GetSystem():RequestData(ActivityID)))
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_RequestDraw(Param1)
  local ActivityID = self:_ParseActivityID(Param1, 1)
  _SP.Logger.LogFormat("[SkinBlindBox GM] RequestDraw ActivityID=%d Sent=%s", ActivityID, tostring(self:_GetSystem():RequestDraw(ActivityID)))
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_RequestCoinExchange(Param1)
  local ActivityID = self:_ParseActivityID(Param1, 1)
  _SP.Logger.LogFormat("[SkinBlindBox GM] RequestCoinExchange ActivityID=%d Sent=%s", ActivityID, tostring(self:_GetSystem():RequestCoinExchange(ActivityID)))
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_ShowCoinExchangePopup(Param1)
  local ActivityID = self:_ParseActivityID(Param1, 1)
  _SP.Logger.LogFormat("[SkinBlindBox GM] ShowCoinExchangePopup ActivityID=%d Opened=%s", ActivityID, tostring(self:_GetSystem():ShowCoinExchangePopup(ActivityID)))
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_ShowUI(Param1)
  local ActivityID = self:_ParseActivityID(Param1, 1)
  local System = self:_GetSystem()
  local BlindBoxDropID = self:_ParseBlindBoxDropID(Param1, 2, ActivityID)
  local RewardItem = BlindBoxDropID and System:GetDropInfo(ActivityID, BlindBoxDropID)
  if not RewardItem then
    _SP.Logger.LogWarn("[SkinBlindBox GM] ShowUI RewardItem not found ActivityID:%d BlindBoxDropID:%s", ActivityID, tostring(BlindBoxDropID))
    return
  end
  local SkipParam = tonumber(Param1 and Param1[3])
  local bSkipAnim = System:IsSkipAnimation()
  if SkipParam then
    bSkipAnim = 0 ~= SkipParam
  end
  _SP.Logger.LogFormat("[SkinBlindBox GM] ShowUI ActivityID=%d BlindBoxDropID=%d SkipAnim=%s", ActivityID, BlindBoxDropID, tostring(bSkipAnim))
  _SP.SystemFunctionController:SwitchGroupBySystemLogic("SkinBlindBoxShowUI", {RewardItem = RewardItem, SkipAnim = bSkipAnim})
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_ListenDelegates(Param1)
  local bListen = 0 ~= tonumber(Param1 and Param1[1])
  self:_UnListenDelegates()
  if bListen then
    local System = self:_GetSystem()
    self._DataUpdateBindID = System:RegisterDataUpdateDelegate(self, self._OnGMDataUpdate)
    self._DrawResultBindID = System:RegisterDrawResultDelegate(self, self._OnGMDrawResult)
    self._CoinExchangeBindID = System:RegisterCoinExchangeDelegate(self, self._OnGMCoinExchange)
  end
  _SP.Logger.LogFormat("[SkinBlindBox GM] ListenDelegates=%s", tostring(bListen))
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_SetSkipAnimation(Param1)
  local bSkip = 0 ~= tonumber(Param1 and Param1[1])
  self:_GetSystem():SetSkipAnimation(bSkip)
  _SP.Logger.LogFormat("[SkinBlindBox GM] SetSkipAnimation=%s Now=%s", tostring(bSkip), tostring(self:_GetSystem():IsSkipAnimation()))
end

function s_CSM_SSB_GMCommands:GM_SkinBlindBox_Help()
  _SP.Logger.Log("[SkinBlindBox GM] ========================================")
  _SP.Logger.Log("[SkinBlindBox GM]      \231\154\174\232\130\164\231\155\178\231\155\146 GM \229\145\189\228\187\164\229\184\174\229\138\169\239\188\136ActivityID \231\156\129\231\149\165\229\143\150\231\172\172\228\184\128\228\184\170\233\133\141\231\189\174\230\180\187\229\138\168\239\188\137")
  _SP.Logger.Log("[SkinBlindBox GM] ========================================")
  _SP.Logger.Log("[SkinBlindBox GM] === \230\159\165\232\175\162 ===")
  _SP.Logger.Log("[SkinBlindBox GM]  1. GM_SkinBlindBox_Dump                  {ActivityID}")
  _SP.Logger.Log("[SkinBlindBox GM]  2. GM_SkinBlindBox_DumpShow              {ActivityID}                 \226\134\144 C_BlindBoxTable \229\177\149\231\164\186\233\133\141\231\189\174")
  _SP.Logger.Log("[SkinBlindBox GM]  3. GM_SkinBlindBox_DropInfo              {ActivityID, BlindBoxDropID}         \226\134\144 BlindBoxDropID \231\156\129\231\149\165\229\143\150\230\156\128\232\191\145\228\184\128\230\157\161\232\174\176\229\189\149")
  _SP.Logger.Log("[SkinBlindBox GM]  4. GM_SkinBlindBox_CheckCoin             {ActivityID}                 \226\134\144 \231\155\178\231\155\146\229\184\129 / \229\133\145\230\141\162\230\150\185\230\161\136")
  _SP.Logger.Log("[SkinBlindBox GM] === \229\141\143\232\174\174 ===")
  _SP.Logger.Log("[SkinBlindBox GM]  5. GM_SkinBlindBox_RequestData           {ActivityID}")
  _SP.Logger.Log("[SkinBlindBox GM]  6. GM_SkinBlindBox_RequestDraw           {ActivityID}                 \226\134\144 \230\182\136\232\128\151\231\155\178\231\155\146\229\184\129")
  _SP.Logger.Log("[SkinBlindBox GM]  7. GM_SkinBlindBox_RequestCoinExchange   {ActivityID}                 \226\134\144 \230\182\136\232\128\151\228\184\128\231\186\167\232\180\167\229\184\129")
  _SP.Logger.Log("[SkinBlindBox GM] === \231\149\140\233\157\162 ===")
  _SP.Logger.Log("[SkinBlindBox GM]  8. GM_SkinBlindBox_ShowCoinExchangePopup {ActivityID}")
  _SP.Logger.Log("[SkinBlindBox GM]  9. GM_SkinBlindBox_ShowUI                {ActivityID, BlindBoxDropID, 1/0}")
  _SP.Logger.Log("[SkinBlindBox GM] === \232\190\133\229\138\169 ===")
  _SP.Logger.Log("[SkinBlindBox GM] 10. GM_SkinBlindBox_ListenDelegates       {1/0}")
  _SP.Logger.Log("[SkinBlindBox GM] 11. GM_SkinBlindBox_SetSkipAnimation      {1/0}")
  _SP.Logger.Log("[SkinBlindBox GM] 12. GM_SkinBlindBox_Help")
  _SP.Logger.Log("[SkinBlindBox GM] === \228\189\191\231\148\168\231\164\186\228\190\139 ===")
  _SP.Logger.Log("[SkinBlindBox GM] lua.do _SP.ModuleManager.CurrentModule.SubModules.SkinBlindBox.SubSystems.GMCommands:GM_SkinBlindBox_Dump({\"1020\"})")
  _SP.Logger.Log("[SkinBlindBox GM] ========================================")
end

return s_CSM_SSB_GMCommands
