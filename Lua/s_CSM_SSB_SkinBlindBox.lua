local s_CSM_SSB_SkinBlindBox = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LocalCacheInfo = {
  VERSION = 1,
  SKIP_ANIMATION_KEY = "SkipAnimation"
}
local DRAW_PENDING_TIMEOUT = 10

function s_CSM_SSB_SkinBlindBox:OnConstruct()
  self.DataClass = self.ParentSubModule.SubModuleConfig.BlindBoxDataClass
  self.DataMap = {}
  self.PendingDataActivityID = 0
  self._ActivityQueryContext = nil
  self._PendingRefreshActivityID = nil
  self.OnActivityQueryFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PendingDrawActivityID = 0
  self._DrawRequestTimestamp = nil
  self.DataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DrawResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CoinExchangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._ItemExchangeBindID = nil
  self._SingleExchangePopupHandle = nil
  self._bSkipAnimation = nil
  self._InitWaitingHandle = nil
  self._InitRequestQueue = {}
  self._ShowUIFinishedBindID = nil
  self._PendingObtainItems = nil
  self._bPendingRareShown = false
  self._RareExitBindID = nil
  self._RareEndBindID = nil
  self._ExchangePopupBlockReason = "SkinBlindBox"
  self._bExchangePopupBlocked = false
  self._bDrawExchangePending = false
  self.DataResponseHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BLINDBOX_ACTIVITY_DATA_RSP.cmd, self, self.OnDataResponse)
  self.DrawResponseHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_BLINDBOX_DRAW_RSP.cmd, self, self.OnDrawResponse)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.EstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self._QueryDisconnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnActivityQueryDisconnected)
end

function s_CSM_SSB_SkinBlindBox:OnInitializeNetworkData(WaitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local Queue = self:_GetTableReader():GetConfiguredActivityIDs()
  if 0 == #Queue then
    return
  end
  self._InitRequestQueue = Queue
  self._InitWaitingHandle = WaitingList:RegisterWaitingList("InitNetData_" .. self.SubSystemName)
  self:_RequestNextInitData()
end

function s_CSM_SSB_SkinBlindBox:_RequestNextInitData()
  if self:IsActivityQueryPending() then
    return
  end
  local Queue = self._InitRequestQueue
  while #Queue > 0 do
    local ActivityID = table.remove(Queue, 1)
    if self:RequestData(ActivityID) then
      return
    end
  end
  self:_FinishInitWaiting()
end

function s_CSM_SSB_SkinBlindBox:_FinishInitWaiting()
  self._InitRequestQueue = {}
  if self._InitWaitingHandle then
    self._InitWaitingHandle:OnWaitingOver()
    self._InitWaitingHandle = nil
    _SP.Logger.Log("[SkinBlindBox] InitNetworkData finished")
  end
end

function s_CSM_SSB_SkinBlindBox:OnInitialize()
  local ItemExchangeModule = self:_GetItemExchangeModule()
  if ItemExchangeModule then
    self._ItemExchangeBindID = ItemExchangeModule:RegisterOnItemExchangeCompleteDelegate(self, self._OnItemExchangeComplete)
  else
    _SP.Logger.LogError("[SkinBlindBox] OnInitialize ItemExchange module not found")
  end
end

function s_CSM_SSB_SkinBlindBox:OnUnInitialize()
  self:OnActivityQueryDisconnected()
  _SP.NetWork:UnRegisterNetHandler(self._QueryDisconnectedHandle)
  self._QueryDisconnectedHandle = nil
  self._PendingRefreshActivityID = nil
  self.OnActivityQueryFinished:RemoveAll()
  self:_FinishInitWaiting()
  if self._ItemExchangeBindID then
    local ItemExchangeModule = self:_GetItemExchangeModule()
    if ItemExchangeModule then
      ItemExchangeModule:UnRegisterOnItemExchangeCompleteDelegate(self._ItemExchangeBindID)
    end
    self._ItemExchangeBindID = nil
  end
  self:_UnblockExchangePopup()
  self._bDrawExchangePending = false
  self:_UnRegisterShowUIFinished()
  self:_UnRegisterRareExit()
  self._PendingObtainItems = nil
  self._bPendingRareShown = false
  if self.DataResponseHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DataResponseHandle)
  end
  if self.DrawResponseHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DrawResponseHandle)
  end
  if self.EstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.EstablishHandle)
  end
  self.DataResponseHandle = nil
  self.DrawResponseHandle = nil
  self.EstablishHandle = nil
  self.DataMap = {}
  self.PendingDataActivityID = 0
  self.PendingDrawActivityID = 0
  self._DrawRequestTimestamp = nil
  self._bSkipAnimation = nil
  self.DataUpdateDelegate:RemoveAll()
  self.DrawResultDelegate:RemoveAll()
  self.CoinExchangeDelegate:RemoveAll()
end

function s_CSM_SSB_SkinBlindBox:OnEstablish()
  local DataActivityID = 0 ~= self.PendingDataActivityID and self.PendingDataActivityID or self._PendingRefreshActivityID or 0
  self:OnActivityQueryDisconnected()
  self._PendingRefreshActivityID = nil
  local DrawActivityID = self.PendingDrawActivityID
  self.PendingDataActivityID = 0
  self.PendingDrawActivityID = 0
  self._DrawRequestTimestamp = nil
  self:_UnblockExchangePopup()
  self._bDrawExchangePending = false
  if 0 ~= DrawActivityID then
    _SP.Logger.LogWarn("[SkinBlindBox] OnEstablish draw response lost ActivityID:%d", DrawActivityID)
    self.DrawResultDelegate:Broadcast(-1, nil)
  end
  local ResyncActivityID = 0 ~= DrawActivityID and DrawActivityID or DataActivityID
  local bResent = 0 ~= ResyncActivityID and self:RequestData(ResyncActivityID)
  if not bResent and self._InitWaitingHandle then
    self:_RequestNextInitData()
  end
end

function s_CSM_SSB_SkinBlindBox:RequestData(ActivityID, PrepareContext)
  ActivityID = tonumber(ActivityID) or 0
  if ActivityID <= 0 or not _SP.NetWork:IsNetMode() then
    return false
  end
  if self:IsActivityQueryPending() then
    if not PrepareContext then
      self._PendingRefreshActivityID = ActivityID
    end
    return false
  end
  self._ActivityQueryContext = PrepareContext
  self.PendingDataActivityID = ActivityID
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BLINDBOX_ACTIVITY_DATA_REQ, {activity_id = ActivityID}, false)
  _SP.Logger.LogFormat("[SkinBlindBox] RequestData C->S ActivityID:%d", ActivityID)
  return true
end

function s_CSM_SSB_SkinBlindBox:RequestDraw(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  if self:IsDrawPending() then
    _SP.Logger.LogWarn("[SkinBlindBox] RequestDraw rejected draw pending ActivityID:%d", ActivityID)
    return false
  end
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  if not self.DataMap[ActivityID] then
    _SP.Logger.LogWarn("[SkinBlindBox] RequestDraw rejected data not ready ActivityID:%d", ActivityID)
    self:_ShowToast(SubModuleConfig.DataNotReadyErrorCode)
    if 0 == self.PendingDataActivityID then
      self:RequestData(ActivityID)
    end
    return false
  end
  if self:IsFinished(ActivityID) then
    _SP.Logger.LogWarn("[SkinBlindBox] RequestDraw rejected pool finished ActivityID:%d", ActivityID)
    self:_ShowToast(SubModuleConfig.PoolFinishedErrorCode)
    return false
  end
  local bEnough, CoinItemID, NeedNum, OwnedNum = self:_GetDrawCoinInfo(ActivityID)
  if not bEnough then
    _SP.Logger.LogWarn("[SkinBlindBox] RequestDraw rejected coin not enough ActivityID:%d CoinItemID:%d Need:%s Owned:%d", ActivityID, CoinItemID, tostring(NeedNum), OwnedNum)
    self:_ShowToast(SubModuleConfig.CoinNotEnoughErrorCode)
    return false
  end
  self.PendingDrawActivityID = ActivityID
  self._DrawRequestTimestamp = os.time()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BLINDBOX_DRAW_REQ, {activity_id = ActivityID}, true)
  _SP.Logger.LogFormat("[SkinBlindBox] RequestDraw C->S ActivityID:%d", ActivityID)
  return true
end

function s_CSM_SSB_SkinBlindBox:IsDrawPending()
  if 0 == self.PendingDrawActivityID then
    return false
  end
  local Elapsed = os.time() - (self._DrawRequestTimestamp or 0)
  if Elapsed < DRAW_PENDING_TIMEOUT then
    return true
  end
  _SP.Logger.LogWarn("[SkinBlindBox] Draw pending timeout, unlock ActivityID:%d", self.PendingDrawActivityID)
  self.PendingDrawActivityID = 0
  self._DrawRequestTimestamp = nil
  return false
end

function s_CSM_SSB_SkinBlindBox:_ShowToast(ErrorCode)
  if not ErrorCode then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    PopupModule:ShowErrorCodeToast(ErrorCode)
  end
end

function s_CSM_SSB_SkinBlindBox:_ShowErrorMsg(Result)
  _SP.Logger.LogError("[SkinBlindBox] ShowErrorMsg Result:%s Msg:%q", tostring(Result), _SP.NetWork:GetErrorMessage(Result))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(Result)
  end
end

function s_CSM_SSB_SkinBlindBox:OnDataResponse(Message)
  local ActivityID, Context = self.PendingDataActivityID, self._ActivityQueryContext
  if Message and Message.info and (tonumber(Message.info.activity_id) or 0) > 0 and tonumber(Message.info.activity_id) ~= ActivityID then
    return
  end
  self.PendingDataActivityID = 0
  self._ActivityQueryContext = nil
  local bSuccess = nil ~= Message and 0 == Message.result and Message.info ~= nil and ActivityID > 0 and tonumber(Message.info.activity_id) == ActivityID
  if bSuccess then
    self:UpdateData(Message.info)
  else
    _SP.Logger.LogWarn("[SkinBlindBox] OnDataResponse failed Result:%s", tostring(Message and Message.result or -1))
  end
  self.OnActivityQueryFinished:Broadcast(ActivityID, bSuccess, Context)
  local RefreshActivityID = self._PendingRefreshActivityID
  self._PendingRefreshActivityID = nil
  if RefreshActivityID then
    self:RequestData(RefreshActivityID)
  end
  if self._InitWaitingHandle then
    self:_RequestNextInitData()
  end
end

function s_CSM_SSB_SkinBlindBox:IsActivityQueryPending()
  return 0 ~= self.PendingDataActivityID
end

function s_CSM_SSB_SkinBlindBox:PrepareActivityData(ActivityID, Context)
  return self:RequestData(ActivityID, Context)
end

function s_CSM_SSB_SkinBlindBox:OnActivityQueryDisconnected()
  local ActivityID, Context = self.PendingDataActivityID, self._ActivityQueryContext
  self.PendingDataActivityID = 0
  self._ActivityQueryContext = nil
  if 0 ~= ActivityID then
    self._PendingRefreshActivityID = ActivityID
    self.OnActivityQueryFinished:Broadcast(ActivityID, false, Context)
  end
end

function s_CSM_SSB_SkinBlindBox:OnDrawResponse(Message)
  local PendingActivityID = self.PendingDrawActivityID
  self.PendingDrawActivityID = 0
  self._DrawRequestTimestamp = nil
  if not Message or 0 ~= Message.result or not Message.info then
    _SP.Logger.LogWarn("[SkinBlindBox] OnDrawResponse failed Result:%s", tostring(Message and Message.result or -1))
    if Message and Message.result and 0 ~= Message.result then
      self:_ShowErrorMsg(Message.result)
    end
    self.DrawResultDelegate:Broadcast(Message and Message.result or -1, nil)
    return
  end
  local ActivityID = tonumber(Message.info.activity_id) or 0
  if 0 ~= PendingActivityID and ActivityID ~= PendingActivityID then
    _SP.Logger.LogWarn("[SkinBlindBox] OnDrawResponse activity mismatch Pending:%d Rsp:%d", PendingActivityID, ActivityID)
  end
  self:UpdateData(Message.info)
  local BlindBoxDropID = Message.draw_record and tonumber(Message.draw_record.drop_id)
  if not BlindBoxDropID then
    _SP.Logger.LogWarn("[SkinBlindBox] OnDrawResponse draw_record missing ActivityID:%d", ActivityID)
  end
  self.DrawResultDelegate:Broadcast(Message.result, BlindBoxDropID)
  self:_ShowDrawResult(ActivityID, BlindBoxDropID)
end

function s_CSM_SSB_SkinBlindBox:_ShowDrawResult(ActivityID, BlindBoxDropID)
  local RewardItem = BlindBoxDropID and self:GetDropInfo(ActivityID, BlindBoxDropID)
  if not RewardItem then
    _SP.Logger.LogWarn("[SkinBlindBox] _ShowDrawResult reward not found ActivityID:%d BlindBoxDropID:%s", ActivityID, tostring(BlindBoxDropID))
    return
  end
  self:_UnRegisterShowUIFinished()
  self:_UnRegisterRareExit()
  self:_ShowPendingObtainItems()
  self._PendingObtainItems = self:_BuildObtainItems(RewardItem.ItemID, RewardItem.ItemCount)
  self._bPendingRareShown = false
  local bSkipAnim = self:IsSkipAnimation()
  local bGrandPrize = self:GetDropShowConfig(RewardItem.BlindBoxDropID) ~= nil
  local bPlayAnim = not bSkipAnim or bGrandPrize
  if not bPlayAnim then
    self:_ShowPendingObtainItems(true)
    return
  end
  local BindID = _SP.SystemFunctionController:RegisterSwitchFinishDelegate(self, self._OnSystemGroupSwitchFinished)
  if BindID and BindID >= 0 then
    self._ShowUIFinishedBindID = BindID
  end
  local SwitcherHandle = _SP.SystemFunctionController:SwitchGroupBySystemLogic("SkinBlindBoxShowUI", {
    RewardItem = RewardItem,
    SkipAnim = bSkipAnim,
    bGrandPrize = bGrandPrize
  })
  if not self._ShowUIFinishedBindID or not SwitcherHandle then
    self:_UnRegisterShowUIFinished()
    self:_ShowPendingObtainItems(true)
  end
end

function s_CSM_SSB_SkinBlindBox:_OnSystemGroupSwitchFinished(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  local bShowUIClosed = "SkinBlindBoxShowUI" == SystemFunctionGroup_From
  local bShowUIOpenFailed = "SkinBlindBoxShowUI" == SystemFunctionGroup_To and Result ~= _SP.SystemFunctionController.Config.SwitchResult.Success
  if not bShowUIClosed and not bShowUIOpenFailed then
    return
  end
  self:_UnRegisterShowUIFinished()
  if self._bPendingRareShown and self:_IsRareItemsPopupAlive() then
    self:_RegisterRareExit()
    return
  end
  self:_ShowPendingObtainItems(true)
end

function s_CSM_SSB_SkinBlindBox:_IsRareItemsPopupAlive()
  local SwitchState = _SP.SystemFunctionController.Config.SwitchState
  local GroupState = _SP.SystemFunctionController:GetGroupState("ObtainRareItemsPopup")
  return GroupState ~= SwitchState.None and GroupState ~= SwitchState.Past
end

function s_CSM_SSB_SkinBlindBox:_IsShowUIAlive()
  return _SP.SystemFunctionController:GetGroupState("SkinBlindBoxShowUI") ~= _SP.SystemFunctionController.Config.SwitchState.None
end

function s_CSM_SSB_SkinBlindBox:_RegisterRareExit()
  self:_UnRegisterRareExit()
  local BindID = _SP.SystemFunctionController:RegisterSwitchFinishDelegate(self, self._OnRareExitSwitchFinished)
  if not BindID or BindID < 0 then
    _SP.Logger.LogWarn("[SkinBlindBox] _RegisterRareExit register failed, show obtain items directly")
    self:_ShowPendingObtainItems(true)
    return
  end
  self._RareExitBindID = BindID
  local RareItemsSystem = self:_GetRareItemsSystem()
  if RareItemsSystem then
    self._RareEndBindID = RareItemsSystem:RegisterOnEndShowRareItemsDelegate(self, self._OnRareItemsEnd)
  end
end

function s_CSM_SSB_SkinBlindBox:_UnRegisterRareExit()
  if self._RareExitBindID then
    _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self._RareExitBindID)
    self._RareExitBindID = nil
  end
  if self._RareEndBindID then
    local RareItemsSystem = self:_GetRareItemsSystem()
    if RareItemsSystem then
      RareItemsSystem:UnRegisterOnEndShowRareItemsDelegate(self._RareEndBindID)
    end
    self._RareEndBindID = nil
  end
end

function s_CSM_SSB_SkinBlindBox:_GetRareItemsSystem()
  local ObtainRareItemsPopupModule = self:GetOtherSubModule("ObtainRareItemsPopup")
  return ObtainRareItemsPopupModule and ObtainRareItemsPopupModule:GetRareItemsSystem() or nil
end

function s_CSM_SSB_SkinBlindBox:_OnRareItemsEnd(RareItemSource)
  if RareItemSource ~= _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_BLINDBOX_DRAW_REWARD then
    return
  end
  self:_OnRareEnd()
end

function s_CSM_SSB_SkinBlindBox:_OnRareEnd()
  self:_UnRegisterRareExit()
  if self:_IsShowUIAlive() then
    return
  end
  self:_ShowPendingObtainItems(true)
end

function s_CSM_SSB_SkinBlindBox:_OnRareExitSwitchFinished(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  local bRareExited = "ObtainRareItemsPopup" == SystemFunctionGroup_From and "ObtainRareItemsPopup" ~= SystemFunctionGroup_To
  local bRareOpenFailed = "ObtainRareItemsPopup" == SystemFunctionGroup_To and Result ~= _SP.SystemFunctionController.Config.SwitchResult.Success
  if not bRareExited and not bRareOpenFailed then
    return
  end
  self:_OnRareEnd()
end

function s_CSM_SSB_SkinBlindBox:_UnRegisterShowUIFinished()
  if not self._ShowUIFinishedBindID then
    return
  end
  _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self._ShowUIFinishedBindID)
  self._ShowUIFinishedBindID = nil
end

function s_CSM_SSB_SkinBlindBox:ShowPendingObtainItems()
  return self:_ShowPendingObtainItems(false)
end

function s_CSM_SSB_SkinBlindBox:_ShowPendingObtainItems(bWatchRareExit)
  local ObtainItems = self._PendingObtainItems
  local bRareShown = self._bPendingRareShown
  self._PendingObtainItems = nil
  self._bPendingRareShown = false
  if not ObtainItems or 0 == #ObtainItems then
    return nil
  end
  if not bRareShown and self:_ShowObtainRareItems(ObtainItems) then
    self._PendingObtainItems = ObtainItems
    self._bPendingRareShown = true
    if bWatchRareExit then
      self:_RegisterRareExit()
    end
    return "ObtainRareItemsPopup"
  end
  if not _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", ObtainItems, "ObtainItemsUI") then
    _SP.Logger.LogWarn("[SkinBlindBox] _ShowPendingObtainItems switch ObtainItemsPopup failed")
    return nil
  end
  return "ObtainItemsPopup"
end

function s_CSM_SSB_SkinBlindBox:_ShowObtainRareItems(ObtainItems)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    return false
  end
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  local RareItemList = {}
  local BundleExtraAwardList = self:_BuildBundleExtraAwardList(ObtainItems, ItemTableReader)
  for _, ObtainItem in ipairs(ObtainItems) do
    local ItemInfo = ItemTableReader:GetReadonlyItemInfoById(ObtainItem.id)
    local ParamID = ItemInfo and ItemInfo.Param and math.tointeger(ItemInfo.Param[1]) or nil
    if ParamID and ItemInfo.UseType == UseEffectType.AddCharacterSkin then
      RareItemList[#RareItemList + 1] = self:_BuildRareItemData(ItemInfo, ParamID, -1, self:_BuildSkinUnlockGainItems(ItemInfo.ItemID))
    elseif ParamID and ItemInfo.UseType == UseEffectType.AddVehicleSkin then
      RareItemList[#RareItemList + 1] = self:_BuildRareItemData(ItemInfo, -1, ParamID, BundleExtraAwardList)
      BundleExtraAwardList = {}
    end
  end
  if 0 == #RareItemList then
    return false
  end
  local ObtainRareItemsPopupModule = self:GetOtherSubModule("ObtainRareItemsPopup")
  if ObtainRareItemsPopupModule then
    ObtainRareItemsPopupModule:StartPreloadSequences(RareItemList)
  end
  local ActiveParams = {
    RareItemList = RareItemList,
    RareItemSource = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_BLINDBOX_DRAW_REWARD,
    SystemFunctionGroup = "ObtainRareItemsPopup"
  }
  _SP.Logger.LogFormat("[SkinBlindBox] _ShowObtainRareItems count:%d", #RareItemList)
  if not _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainRareItemsPopup", ActiveParams, "RareItemsPopup") then
    _SP.Logger.LogWarn("[SkinBlindBox] _ShowObtainRareItems switch ObtainRareItemsPopup failed")
    return false
  end
  return true
end

function s_CSM_SSB_SkinBlindBox:_BuildRareItemData(ItemInfo, SkinID, VehicleID, ExtraAwardList)
  return {
    ItemID = ItemInfo.ItemID,
    ItemConfig = ItemInfo,
    Source = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_BLINDBOX_DRAW_REWARD,
    IsNew = true,
    ConvertAwardList = {},
    ExtraAwardList = ExtraAwardList or {},
    CharacterID = -1,
    MotiveID = -1,
    SkinID = SkinID,
    VehicleID = VehicleID,
    Rare = math.tointeger(ItemInfo.Rare) or 1
  }
end

function s_CSM_SSB_SkinBlindBox:_BuildBundleExtraAwardList(ObtainItems, ItemTableReader)
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  local ExtraAwardList = {}
  for _, ObtainItem in ipairs(ObtainItems) do
    local ItemInfo = ItemTableReader:GetReadonlyItemInfoById(ObtainItem.id)
    local bSkinItem = nil ~= ItemInfo and (ItemInfo.UseType == UseEffectType.AddCharacterSkin or ItemInfo.UseType == UseEffectType.AddVehicleSkin)
    if not bSkinItem then
      ExtraAwardList[#ExtraAwardList + 1] = {
        ItemID = ObtainItem.id,
        Count = ObtainItem.num
      }
    end
  end
  return ExtraAwardList
end

function s_CSM_SSB_SkinBlindBox:_BuildSkinUnlockGainItems(ItemID)
  local ExtraAwardList = {}
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local GainItemIDList = PlayerDetailDataModule and PlayerDetailDataModule:GetCharacterUnlockGainItems(ItemID)
  for _, GainItemID in ipairs(GainItemIDList or {}) do
    ExtraAwardList[#ExtraAwardList + 1] = {ItemID = GainItemID, Count = 1}
  end
  return ExtraAwardList
end

function s_CSM_SSB_SkinBlindBox:_BuildObtainItems(ItemID, ItemCount)
  ItemCount = tonumber(ItemCount) or 1
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local ItemInfo = ItemTableReader and ItemTableReader:GetReadonlyItemInfoById(ItemID)
  local ObtainItems = {}
  local bAutoDrop = nil ~= ItemInfo and ItemTableReader:IsDropItem(ItemID) and ItemInfo.AutoUse and ItemInfo.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddDrop
  if not bAutoDrop then
    ObtainItems[#ObtainItems + 1] = {
      id = ItemID,
      num = ItemCount,
      Rare = ItemInfo and ItemInfo.Rare or 0
    }
    if ItemInfo and ItemInfo.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddCharacterSkin then
      for _, GainItem in ipairs(self:_BuildSkinUnlockGainItems(ItemID)) do
        local GainItemInfo = ItemTableReader:GetReadonlyItemInfoById(GainItem.ItemID)
        ObtainItems[#ObtainItems + 1] = {
          id = GainItem.ItemID,
          num = GainItem.Count,
          Rare = GainItemInfo and GainItemInfo.Rare or 0
        }
      end
    end
    self:_MarkSkinItemsFirst(ObtainItems, ItemTableReader)
    return ObtainItems
  end
  local DropIDSet = {}
  for _, DropID in ipairs(ItemInfo.Param or {}) do
    local DropIDNum = tonumber(DropID)
    if DropIDNum then
      DropIDSet[DropIDNum] = true
    end
  end
  local FixedDropTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FixedDropTable)
  for _, Row in pairs(FixedDropTable or {}) do
    if DropIDSet[Row.DropID] and Row.ItemID and Row.ItemCount then
      local DropItemInfo = ItemTableReader:GetReadonlyItemInfoById(Row.ItemID)
      ObtainItems[#ObtainItems + 1] = {
        id = Row.ItemID,
        num = Row.ItemCount * ItemCount,
        Rare = DropItemInfo and DropItemInfo.Rare or 0
      }
    end
  end
  if 0 == #ObtainItems then
    for DropID in pairs(DropIDSet) do
      self:_AppendDropRewardShowItems(ObtainItems, ItemTableReader, DropID, ItemCount)
    end
  end
  if 0 == #ObtainItems then
    _SP.Logger.LogWarn("[SkinBlindBox] _BuildObtainItems drop pack has no reward ItemID:%d", ItemID)
  end
  self:_MarkSkinItemsFirst(ObtainItems, ItemTableReader)
  return ObtainItems
end

function s_CSM_SSB_SkinBlindBox:_MarkSkinItemsFirst(ObtainItems, ItemTableReader)
  if not ItemTableReader then
    return
  end
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  for _, ObtainItem in ipairs(ObtainItems) do
    local ItemInfo = ItemTableReader:GetReadonlyItemInfoById(ObtainItem.id)
    if ItemInfo and (ItemInfo.UseType == UseEffectType.AddCharacterSkin or ItemInfo.UseType == UseEffectType.AddVehicleSkin) then
      ObtainItem.SortOrder = 1
    end
  end
end

function s_CSM_SSB_SkinBlindBox:_AppendDropRewardShowItems(ObtainItems, ItemTableReader, DropID, ItemCount)
  local DropRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DropID) or {}
  for _, RewardText in ipairs(DropRewardShow) do
    local RewardParams = _SP.SPUtil.split(RewardText, "=")
    local DropItemID = tonumber(RewardParams[1])
    local DropItemCount = tonumber(RewardParams[2]) or 1
    if DropItemID then
      local DropItemInfo = ItemTableReader:GetReadonlyItemInfoById(DropItemID)
      ObtainItems[#ObtainItems + 1] = {
        id = DropItemID,
        num = DropItemCount * ItemCount,
        Rare = DropItemInfo and DropItemInfo.Rare or 0
      }
    end
  end
end

function s_CSM_SSB_SkinBlindBox:UpdateData(Info)
  local ActivityID = tonumber(Info and Info.activity_id) or 0
  if ActivityID <= 0 then
    _SP.Logger.LogWarn("[SkinBlindBox] UpdateData ignored invalid ActivityID:%d", ActivityID)
    return false
  end
  local Data = self.DataMap[ActivityID]
  if not Data then
    Data = self.DataClass:New(ActivityID)
    self.DataMap[ActivityID] = Data
  end
  local BlindBoxID = self:_GetTableReader():GetBlindBoxID(ActivityID)
  if BlindBoxID <= 0 then
    _SP.Logger.LogWarn("[SkinBlindBox] UpdateData BlindBoxID not configured ActivityID:%d", ActivityID)
  end
  Data:UpdateByProto(Info, BlindBoxID)
  self.DataUpdateDelegate:Broadcast(ActivityID)
  _SP.Logger.LogFormat("[SkinBlindBox] UpdateData ActivityID:%d BlindBoxID:%d DrawnCount:%d RecordCount:%d", ActivityID, Data.BlindBoxID, Data.DrawnCount, #Data.DrawRecords)
  return true
end

function s_CSM_SSB_SkinBlindBox:_GetTableReader()
  return self.ParentSubModule:GetSubModuleSystem("BlindBoxTableReader")
end

function s_CSM_SSB_SkinBlindBox:GetBlindBoxConfig(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local Data = self.DataMap[ActivityID]
  if not Data then
    _SP.Logger.LogWarn("[SkinBlindBox] GetBlindBoxConfig data unavailable ActivityID:%d", ActivityID)
    return nil
  end
  local ConstMoneyID, ConstMoneyNum = self:GetDrawCost(ActivityID)
  return {
    ActivityID = ActivityID,
    PullCount = Data.DrawnCount,
    PityRemainCount = self:_GetTableReader():GetPityRemainCount(ActivityID),
    ConstMoneyID = ConstMoneyID,
    ConstMoneyNum = ConstMoneyNum
  }
end

function s_CSM_SSB_SkinBlindBox:GetDrawCost(ActivityID)
  local NextCost = self:GetNextCost(ActivityID)
  local ConstMoneyNum
  if NextCost >= 0 then
    ConstMoneyNum = NextCost
  end
  return self:_GetTableReader():GetCoinMoneyID(), ConstMoneyNum
end

function s_CSM_SSB_SkinBlindBox:GetPityRemainCount(ActivityID)
  return self:_GetTableReader():GetPityRemainCount(ActivityID)
end

function s_CSM_SSB_SkinBlindBox:GetCoinCosts(ActivityID)
  return self:_GetTableReader():GetCoinCosts(ActivityID)
end

function s_CSM_SSB_SkinBlindBox:_BuildDrawItem(Record)
  local DropConfig = Record and self:_GetTableReader():GetDropConfig(Record.drop_id)
  if not DropConfig then
    return nil
  end
  return {
    BlindBoxDropID = DropConfig.BlindBoxDropID,
    ItemID = DropConfig.ItemID,
    ItemCount = DropConfig.ItemCount,
    RemainCount = 0,
    Rare = DropConfig.Rare,
    TierType = DropConfig.TierType,
    DrawTime = tonumber(Record.draw_time) or 0
  }
end

function s_CSM_SSB_SkinBlindBox:GetDrawRecords(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local Data = self.DataMap[ActivityID]
  if not Data then
    _SP.Logger.LogWarn("[SkinBlindBox] GetDrawRecords data unavailable ActivityID:%d", ActivityID)
    return {}
  end
  local DrawRecords = {}
  for _, Record in ipairs(Data.DrawRecords) do
    local DrawItem = self:_BuildDrawItem(Record)
    if DrawItem then
      DrawRecords[#DrawRecords + 1] = DrawItem
    end
  end
  return DrawRecords
end

function s_CSM_SSB_SkinBlindBox:GetRewardPool(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local Data = self.DataMap[ActivityID]
  if not Data or Data.BlindBoxID <= 0 then
    _SP.Logger.LogWarn("[SkinBlindBox] GetRewardPool data unavailable ActivityID:%d", ActivityID)
    return {}
  end
  local TableReader = self:_GetTableReader()
  local GrandPrizeBlindBoxDropID = TableReader:GetShowCaseBlindBoxDropID(ActivityID)
  local RewardPool = {}
  for _, DropConfig in ipairs(TableReader:GetDropConfigList(Data.BlindBoxID)) do
    if DropConfig.BlindBoxDropID ~= GrandPrizeBlindBoxDropID then
      local bObtained = Data:IsDropObtained(DropConfig.BlindBoxDropID)
      RewardPool[#RewardPool + 1] = {
        BlindBoxDropID = DropConfig.BlindBoxDropID,
        ItemID = DropConfig.ItemID,
        ItemCount = DropConfig.ItemCount,
        Rare = DropConfig.Rare,
        TierType = DropConfig.TierType,
        bObtained = bObtained,
        RemainCount = bObtained and 0 or 1
      }
    end
  end
  return RewardPool
end

function s_CSM_SSB_SkinBlindBox:GetDropInfo(ActivityID, BlindBoxDropID)
  ActivityID = tonumber(ActivityID) or 0
  local Data = self.DataMap[ActivityID]
  if not Data or Data.BlindBoxID <= 0 then
    _SP.Logger.LogWarn("[SkinBlindBox] GetDropInfo data unavailable ActivityID:%d", ActivityID)
    return nil
  end
  local DropConfig = self:_GetTableReader():GetDropConfig(BlindBoxDropID)
  if not DropConfig or DropConfig.BlindBoxID ~= Data.BlindBoxID then
    _SP.Logger.LogWarn("[SkinBlindBox] GetDropInfo drop not in pool ActivityID:%d BlindBoxDropID:%s", ActivityID, tostring(BlindBoxDropID))
    return nil
  end
  local bObtained = Data:IsDropObtained(DropConfig.BlindBoxDropID)
  return {
    BlindBoxDropID = DropConfig.BlindBoxDropID,
    ItemID = DropConfig.ItemID,
    ItemCount = DropConfig.ItemCount,
    Rare = DropConfig.Rare,
    TierType = DropConfig.TierType,
    bObtained = bObtained,
    RemainCount = bObtained and 0 or 1
  }
end

function s_CSM_SSB_SkinBlindBox:GetGrandPrize(ActivityID)
  local BlindBoxDropID = self:_GetTableReader():GetShowCaseBlindBoxDropID(ActivityID)
  if not BlindBoxDropID then
    _SP.Logger.LogWarn("[SkinBlindBox] GetGrandPrize Show_Case not configured ActivityID:%s", tostring(ActivityID))
    return nil
  end
  return self:GetDropInfo(ActivityID, BlindBoxDropID)
end

function s_CSM_SSB_SkinBlindBox:GetDropShowConfig(BlindBoxDropID)
  return self:_GetTableReader():GetShowConfig(BlindBoxDropID)
end

function s_CSM_SSB_SkinBlindBox:GetRewardVideo(BlindBoxDropID)
  local ShowConfig = self:_GetTableReader():GetShowConfig(BlindBoxDropID)
  local RewardVideo = ShowConfig and ShowConfig.RewardVideo
  if not RewardVideo or "" == RewardVideo then
    return nil
  end
  return RewardVideo
end

function s_CSM_SSB_SkinBlindBox:GetRewardAudios(BlindBoxDropID)
  local ShowConfig = self:_GetTableReader():GetShowConfig(BlindBoxDropID)
  local RewardAudioIDs = ShowConfig and ShowConfig.RewardAudioIDs
  if not RewardAudioIDs or 0 == #RewardAudioIDs then
    return nil
  end
  return RewardAudioIDs
end

function s_CSM_SSB_SkinBlindBox:GetShowCaseVideo(ActivityID)
  return self:_GetTableReader():GetShowCaseVideo(ActivityID)
end

function s_CSM_SSB_SkinBlindBox:GetDrawProbability(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local Data = self.DataMap[ActivityID]
  if not Data or Data.BlindBoxID <= 0 then
    _SP.Logger.LogWarn("[SkinBlindBox] GetDrawProbability data unavailable ActivityID:%d", ActivityID)
    return {}
  end
  local TableReader = self:_GetTableReader()
  local ProbabilityMap = {}
  for _, DropConfig in ipairs(TableReader:GetDropConfigList(Data.BlindBoxID)) do
    local Probabilities = TableReader:GetPullWeights(DropConfig.BlindBoxDropID)
    for Index, Weight in ipairs(Probabilities) do
      Probabilities[Index] = Weight / 100
    end
    ProbabilityMap[DropConfig.ItemID] = Probabilities
  end
  return ProbabilityMap
end

function s_CSM_SSB_SkinBlindBox:IsDropObtained(ActivityID, BlindBoxDropID)
  local Data = self.DataMap[tonumber(ActivityID) or 0]
  return nil ~= Data and Data:IsDropObtained(BlindBoxDropID)
end

function s_CSM_SSB_SkinBlindBox:IsFirstFree(ActivityID)
  local Data = self.DataMap[tonumber(ActivityID) or 0]
  return nil ~= Data and 0 == Data.DrawnCount and 0 == self:GetNextCost(ActivityID)
end

function s_CSM_SSB_SkinBlindBox:IsFinished(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local Data = self.DataMap[ActivityID]
  if not Data then
    return false
  end
  local TableReader = self:_GetTableReader()
  local TotalCount = TableReader:GetPullCount(ActivityID)
  if TotalCount <= 0 then
    TotalCount = TableReader:GetDropCount(Data.BlindBoxID)
  end
  return TotalCount > 0 and TotalCount <= Data.DrawnCount
end

function s_CSM_SSB_SkinBlindBox:GetNextCost(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local Data = self.DataMap[ActivityID]
  if not Data or self:IsFinished(ActivityID) then
    return -1
  end
  local Cost = self:_GetTableReader():GetCoinCost(ActivityID, Data.DrawnCount + 1)
  if not Cost then
    _SP.Logger.LogWarn("[SkinBlindBox] GetNextCost not configured ActivityID:%d DrawnCount:%d", ActivityID, Data.DrawnCount)
    return -1
  end
  return Cost
end

function s_CSM_SSB_SkinBlindBox:_GetItemExchangeModule()
  return self:GetOtherSubModule("ItemExchange")
end

function s_CSM_SSB_SkinBlindBox:CheckDrawCoin(ActivityID)
  local bEnough = self:_GetDrawCoinInfo(ActivityID)
  return bEnough
end

function s_CSM_SSB_SkinBlindBox:_GetDrawCoinInfo(ActivityID)
  local CoinItemID, NeedNum = self:GetDrawCost(ActivityID)
  local OwnedNum = 0
  local PlayerDetailData = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailData and CoinItemID > 0 then
    OwnedNum = PlayerDetailData:GetItemCount(CoinItemID) or 0
  end
  if not NeedNum then
    return false, CoinItemID, nil, OwnedNum, 0
  end
  local ShortageNum = math.max(NeedNum - OwnedNum, 0)
  return 0 == ShortageNum, CoinItemID, NeedNum, OwnedNum, ShortageNum
end

function s_CSM_SSB_SkinBlindBox:GetCoinExchangeRemain(ActivityID)
  if not self.DataMap[tonumber(ActivityID) or 0] then
    return nil
  end
  local _, _, _, _, ShortageNum = self:_GetDrawCoinInfo(ActivityID)
  return ShortageNum
end

function s_CSM_SSB_SkinBlindBox:_GetRemainDrawCost(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local Data = self.DataMap[ActivityID]
  if not Data then
    return 0
  end
  local TableReader = self:_GetTableReader()
  local TotalCount = TableReader:GetPullCount(ActivityID)
  if TotalCount <= 0 then
    TotalCount = TableReader:GetDropCount(Data.BlindBoxID)
  end
  local RemainCost = 0
  for DrawIndex = Data.DrawnCount + 1, TotalCount do
    RemainCost = RemainCost + (TableReader:GetCoinCost(ActivityID, DrawIndex) or 0)
  end
  return RemainCost
end

function s_CSM_SSB_SkinBlindBox:GetCoinExchangePlan(ActivityID)
  local Plan = self:_BuildCoinExchangePlan(ActivityID)
  if not Plan then
    return nil
  end
  local PlayerDetailData = self:GetOtherSubModule("PlayerDetailDataModule")
  local _, _, _, CoinOwnedNum = self:_GetDrawCoinInfo(ActivityID)
  return {
    SourceItemID = Plan.SourceItemID,
    SourceOwnedCount = PlayerDetailData and PlayerDetailData:GetItemCount(Plan.SourceItemID) or 0,
    TargetItemID = Plan.TargetItemID,
    TargetOwnedCount = CoinOwnedNum,
    NeedSourceCount = Plan.SourceItemCount,
    ExchangeTargetCount = Plan.TargetItemCount
  }
end

function s_CSM_SSB_SkinBlindBox:_BuildCoinExchangePlan(ActivityID)
  local bEnough, CoinItemID, _, _, ShortageNum = self:_GetDrawCoinInfo(ActivityID)
  if bEnough or ShortageNum <= 0 then
    return nil
  end
  local ItemExchangeModule = self:_GetItemExchangeModule()
  if not ItemExchangeModule then
    _SP.Logger.LogWarn("[SkinBlindBox] GetCoinExchangePlan ItemExchange module not found")
    return nil
  end
  local bHasConfig, ExchangeData = ItemExchangeModule:GetExchangeItemCost(CoinItemID)
  local BatchTargetCount = ExchangeData and tonumber(ExchangeData.TargetItemCount) or 0
  local BatchCostCount = ExchangeData and tonumber(ExchangeData.CostItemCount) or 0
  if not bHasConfig or BatchTargetCount <= 0 or BatchCostCount <= 0 then
    _SP.Logger.LogWarn("[SkinBlindBox] GetCoinExchangePlan invalid exchange config CoinItemID:%d", CoinItemID)
    return nil
  end
  local ExchangeTimes = math.ceil(ShortageNum / BatchTargetCount)
  local MaxExchangeTimes
  local RemainNum = self:GetCoinExchangeRemain(ActivityID)
  if RemainNum then
    MaxExchangeTimes = math.ceil(RemainNum / BatchTargetCount)
    if ExchangeTimes > MaxExchangeTimes then
      _SP.Logger.LogWarn("[SkinBlindBox] GetCoinExchangePlan exchange limit not enough ActivityID:%d Shortage:%d Remain:%d", ActivityID, ShortageNum, RemainNum)
      return nil
    end
  end
  return {
    MaxExchangeTimes = MaxExchangeTimes,
    SourceItemID = ExchangeData.CostItemID,
    SourceItemCount = ExchangeTimes * BatchCostCount,
    TargetItemID = CoinItemID,
    TargetItemCount = ExchangeTimes * BatchTargetCount,
    ExchangeTimes = ExchangeTimes
  }
end

function s_CSM_SSB_SkinBlindBox:GetCoinExchangeMax(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local Data = self.DataMap[ActivityID]
  if not Data then
    _SP.Logger.LogWarn("[SkinBlindBox] GetCoinExchangeMax data unavailable ActivityID:%d", ActivityID)
    return nil
  end
  local ItemExchangeModule = self:_GetItemExchangeModule()
  if not ItemExchangeModule then
    _SP.Logger.LogWarn("[SkinBlindBox] GetCoinExchangeMax ItemExchange module not found")
    return nil
  end
  local CoinItemID = self:_GetTableReader():GetCoinMoneyID()
  local bHasConfig, ExchangeData = ItemExchangeModule:GetExchangeItemCost(CoinItemID)
  local BatchTargetCount = ExchangeData and tonumber(ExchangeData.TargetItemCount) or 0
  local BatchCostCount = ExchangeData and tonumber(ExchangeData.CostItemCount) or 0
  if not bHasConfig or BatchTargetCount <= 0 or BatchCostCount <= 0 then
    _SP.Logger.LogWarn("[SkinBlindBox] GetCoinExchangeMax invalid exchange config CoinItemID:%d", CoinItemID)
    return nil
  end
  local _, _, _, OwnedNum, ShortageNum = self:_GetDrawCoinInfo(ActivityID)
  local MaxCount = math.ceil(math.max(self:_GetRemainDrawCost(ActivityID) - OwnedNum, 0) / BatchTargetCount)
  return {
    SourceItemID = ExchangeData.CostItemID,
    TargetItemID = CoinItemID,
    MaxCount = MaxCount,
    DefaultCount = math.min(math.ceil(ShortageNum / BatchTargetCount), MaxCount),
    MaxSourceItemCount = MaxCount * BatchCostCount,
    MaxTargetItemCount = MaxCount * BatchTargetCount
  }
end

function s_CSM_SSB_SkinBlindBox:ShowCoinExchangePopup(ActivityID, LuaObject, OnExchangeFail)
  local Plan = self:GetCoinExchangePlan(ActivityID)
  if not Plan then
    return false
  end
  if not OnExchangeFail then
    local CurrencyName = self:_GetItemName(Plan.SourceItemID)
    
    function OnExchangeFail(lua_object)
      self:ShowCoinExchangeFailDialog(CurrencyName)
    end
  end
  self._SingleExchangePopupHandle = self:_GetItemExchangeModule():ShowSingleExchangePopup({
    Title = _SP.MultiLanguageManager:GetLanguageTransData(1040500102),
    Desc = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1040500071), Plan.NeedSourceCount, Plan.ExchangeTargetCount),
    SourceItemID = Plan.SourceItemID,
    TargetItemID = Plan.TargetItemID,
    SourceOwnedCount = Plan.SourceOwnedCount,
    NeedSourceCount = Plan.NeedSourceCount,
    TargetCount = Plan.ExchangeTargetCount,
    LuaObject = LuaObject or self,
    ConfirmCallback = function(lua_object, ConfirmParams)
      self:RequestCoinExchange(ConfirmParams)
    end,
    ConfirmParams = ActivityID,
    OnExchangeFail = OnExchangeFail,
    CancelCallback = function(lua_object)
      self:OnCoinExchangePopupCancel()
    end
  })
  _SP.Logger.LogFormat("[SkinBlindBox] ShowCoinExchangePopup ActivityID:%d Source:%d x%d Target:%d x%d", ActivityID, Plan.SourceItemID, Plan.NeedSourceCount, Plan.TargetItemID, Plan.ExchangeTargetCount)
  return self._SingleExchangePopupHandle ~= nil
end

function s_CSM_SSB_SkinBlindBox:OnCoinExchangePopupCancel()
  self._SingleExchangePopupHandle = nil
end

function s_CSM_SSB_SkinBlindBox:ShowCoinExchangeFailDialog(CurrencyName)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700230), CurrencyName)
  args.isNotShowClose = true
  
  function args.confirmCallBack()
    _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
      _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney,
      nil
    }, false)
  end
  
  function args.cancelCallBack()
  end
  
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
end

function s_CSM_SSB_SkinBlindBox:_GetItemName(ItemID)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    return ""
  end
  local ItemInfo = ItemTableReader:GetItemInfoById(ItemID)
  local NameID = ItemInfo and tonumber(ItemInfo.Name) or 0
  return _SP.MultiLanguageManager:GetLanguageTransData(NameID)
end

function s_CSM_SSB_SkinBlindBox:RequestCoinExchange(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  if not self.DataMap[ActivityID] then
    _SP.Logger.LogWarn("[SkinBlindBox] RequestCoinExchange rejected data not ready ActivityID:%d", ActivityID)
    self:_ShowToast(SubModuleConfig.DataNotReadyErrorCode)
    return false
  end
  if self:IsFinished(ActivityID) then
    _SP.Logger.LogWarn("[SkinBlindBox] RequestCoinExchange rejected pool finished ActivityID:%d", ActivityID)
    self:_ShowToast(SubModuleConfig.PoolFinishedErrorCode)
    return false
  end
  if self:_GetDrawCoinInfo(ActivityID) then
    _SP.Logger.LogWarn("[SkinBlindBox] RequestCoinExchange rejected coin enough ActivityID:%d", ActivityID)
    self:_ShowToast(SubModuleConfig.ExchangeNotNeededErrorCode)
    return false
  end
  local Plan = self:_BuildCoinExchangePlan(ActivityID)
  if not Plan then
    self:_ShowToast(SubModuleConfig.ExchangeConfigInvalidErrorCode)
    return false
  end
  self:_BlockExchangePopup()
  local bSent = self:_GetItemExchangeModule():TryExchangeItem(Plan.TargetItemID, Plan.TargetItemCount, Plan.SourceItemID, true)
  _SP.Logger.LogFormat("[SkinBlindBox] RequestCoinExchange ActivityID:%d Source:%d x%d Target:%d x%d bSent:%s", ActivityID, Plan.SourceItemID, Plan.SourceItemCount, Plan.TargetItemID, Plan.TargetItemCount, tostring(bSent))
  if bSent then
    self._bDrawExchangePending = true
  else
    self:_UnblockExchangePopup()
    self:_ShowToast(SubModuleConfig.ExchangeSourceNotEnoughErrorCode)
  end
  return bSent
end

function s_CSM_SSB_SkinBlindBox:_OnItemExchangeComplete(Result, SourceItemID, SourceItemCount, TargetItemID, TargetItemCount)
  if tonumber(TargetItemID) ~= self:_GetTableReader():GetCoinMoneyID() then
    return
  end
  _SP.Logger.LogFormat("[SkinBlindBox] CoinExchange Result:%s Source:%s x%s Target:%s x%s", tostring(Result), tostring(SourceItemID), tostring(SourceItemCount), tostring(TargetItemID), tostring(TargetItemCount))
  self:_UnblockExchangePopup()
  local bDrawExchange = self._bDrawExchangePending
  self._bDrawExchangePending = false
  self.CoinExchangeDelegate:Broadcast(Result, TargetItemCount, bDrawExchange)
  if 0 == Result and self._SingleExchangePopupHandle then
    self._SingleExchangePopupHandle:OnSystemExit()
    self._SingleExchangePopupHandle = nil
  end
end

function s_CSM_SSB_SkinBlindBox:_BlockExchangePopup()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("[SkinBlindBox] _BlockExchangePopup PopupQueue is nil")
    return
  end
  self._bExchangePopupBlocked = PopupQueue:BlockEnqueueSource(_SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_MINI_EXCHANGE, self._ExchangePopupBlockReason)
end

function s_CSM_SSB_SkinBlindBox:_UnblockExchangePopup()
  if not self._bExchangePopupBlocked then
    return
  end
  self._bExchangePopupBlocked = false
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if PopupQueue then
    PopupQueue:UnblockEnqueueSource(_SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_MINI_EXCHANGE, self._ExchangePopupBlockReason)
  end
end

function s_CSM_SSB_SkinBlindBox:IsSkipAnimation()
  if self._bSkipAnimation == nil then
    local LocalCacheManager = _SP.LocalCacheManager
    local CacheValue = LocalCacheManager and LocalCacheManager:GetLCUserSetting(LocalCacheInfo.VERSION, LocalCacheManager.SystemType.SkinBlindBox, LocalCacheInfo.SKIP_ANIMATION_KEY)
    self._bSkipAnimation = "true" == CacheValue
  end
  return self._bSkipAnimation
end

function s_CSM_SSB_SkinBlindBox:SetSkipAnimation(bSkip)
  bSkip = true == bSkip
  if self:IsSkipAnimation() == bSkip then
    return
  end
  local LocalCacheManager = _SP.LocalCacheManager
  if not LocalCacheManager then
    _SP.Logger.LogWarn("[SkinBlindBox] SetSkipAnimation LocalCacheManager is nil")
    return
  end
  self._bSkipAnimation = bSkip
  LocalCacheManager:SaveUserSetting(LocalCacheInfo.VERSION, LocalCacheManager.SystemType.SkinBlindBox, LocalCacheInfo.SKIP_ANIMATION_KEY, tostring(bSkip))
  _SP.Logger.LogFormat("[SkinBlindBox] SetSkipAnimation bSkip:%s", tostring(bSkip))
end

function s_CSM_SSB_SkinBlindBox:RegisterDataUpdateDelegate(LuaObject, Callback, ...)
  return self.DataUpdateDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SSB_SkinBlindBox:UnRegisterDataUpdateDelegate(BindID)
  return self.DataUpdateDelegate:UnRegister(BindID)
end

function s_CSM_SSB_SkinBlindBox:RegisterDrawResultDelegate(LuaObject, Callback, ...)
  return self.DrawResultDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SSB_SkinBlindBox:UnRegisterDrawResultDelegate(BindID)
  return self.DrawResultDelegate:UnRegister(BindID)
end

function s_CSM_SSB_SkinBlindBox:RegisterCoinExchangeDelegate(LuaObject, Callback, ...)
  return self.CoinExchangeDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SSB_SkinBlindBox:UnRegisterCoinExchangeDelegate(BindID)
  return self.CoinExchangeDelegate:UnRegister(BindID)
end

return s_CSM_SSB_SkinBlindBox
