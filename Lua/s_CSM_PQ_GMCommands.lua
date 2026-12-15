local s_CSM_PQ_GMCommands = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PQ_GMCommands:OnConstruct()
end

function s_CSM_PQ_GMCommands:OnInitialize()
end

function s_CSM_PQ_GMCommands:OnUnInitialize()
end

function s_CSM_PQ_GMCommands:_GetPopupQueue()
  return self.ParentSubModule
end

function s_CSM_PQ_GMCommands:_GetScheduler()
  return self:GetSubModuleOtherSystem("Scheduler")
end

function s_CSM_PQ_GMCommands:_GetMUPModule()
  return self.ParentSubModule:GetOtherSubModule("MiddleUpPopModule")
end

function s_CSM_PQ_GMCommands:_GetOIPModule()
  return self.ParentSubModule:GetOtherSubModule("ObtainItemsPopup")
end

function s_CSM_PQ_GMCommands:_GetItemsidePanel()
  return self.ParentSubModule:GetOtherSubModule("ItemsidePanel")
end

function s_CSM_PQ_GMCommands:_GetGuideModule()
  return self.ParentSubModule:GetOtherSubModule("Guide")
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_FullScreen_SystemUnlock(Param1)
  local featureID = tonumber(Param1[1]) or 1
  _SP.Logger.LogFormat("[PopupQueue GM] FullScreen_SystemUnlock - featureID=%d", featureID)
  local MUP = self:_GetMUPModule()
  if not MUP then
    _SP.Logger.LogError("[PopupQueue GM] FullScreen_SystemUnlock - MiddleUpPopModule not found")
    return
  end
  MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.SystemUnlock, {featureID})
end

function s_CSM_PQ_GMCommands:BuildPreciousAward(item_id, is_new, convert_items, extra_items)
  return {
    item_id = item_id,
    is_new = not not is_new,
    item_count = 1,
    repeat_convert = convert_items or {},
    extra_items = extra_items or {}
  }
end

function s_CSM_PQ_GMCommands:BuildDefaultItemAward()
  local items = {
    12031002,
    11740001,
    21100003,
    29900001,
    11740001,
    60100001,
    14020004,
    21308001,
    21100001,
    12055002,
    11041003
  }
  local msgTb = {}
  for _, item in pairs(items) do
    msgTb[#msgTb + 1] = self:BuildPreciousAward(item, false, {
      {item_id = 12031002, count = 3}
    }, {item_id = 60100001, count = 1})
  end
  return {
    result = 0,
    items = msgTb,
    type = _SP.MsgEnum.EnmAwardShowType.ENM_AST_SCREEN,
    source = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_SHOP
  }
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_FullScreen_ObtainItems(Param1)
  local PreciousAwardShowModule = self.ParentSubModule:GetOtherSubModule("PreciousAwardShow")
  if not PreciousAwardShowModule then
    return
  end
  local DefaultAwardDispatcherSystem = PreciousAwardShowModule:GetSubModuleSystem("DefaultAwardDispatcher")
  local Counter = tonumber(Param1[1]) or 5
  local Characters = {
    1001,
    1502,
    1004,
    1501,
    1003,
    1505,
    1006,
    1007,
    1503,
    1005,
    1504
  }
  if _SP.LuaCoreTicker and _SP.LuaCoreTicker.RegisterLuaCoreTick then
    local tickHandle
    tickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, function(_, dt)
      if Counter <= 0 then
        if tickHandle then
          _SP.LuaCoreTicker:UnRegisterLuaCoreTick(tickHandle)
          tickHandle = nil
        end
        return
      end
      local award_list = self:BuildDefaultItemAward()
      if DefaultAwardDispatcherSystem then
        DefaultAwardDispatcherSystem:_Notify_DefaultAwardShowData(award_list)
        DefaultAwardDispatcherSystem:_Notify_SidePanelShow(award_list)
      end
      _SP.ModuleManager.CurrentModule.SubModules.PreciousAwardShow.SubSystems.Dispatcher:GM_CharacterSingleGacha(Characters[Counter], true)
      Counter = Counter - 1
    end)
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_FullScreen_ObtainRare(Param1)
  local itemID = tonumber(Param1[1]) or 0
  _SP.Logger.LogFormat("[PopupQueue GM] FullScreen_ObtainRare - itemID=%d", itemID)
  local ActiveParams = {
    RareItemList = {
      {CharacterID = itemID, MotiveID = -1}
    },
    RareItemSource = 0,
    SystemFunctionGroup = "ObtainRareItemsPopup"
  }
  if _SP.SystemFunctionController then
    _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainRareItemsPopup", ActiveParams, "RareItemsPopup")
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_FullScreen_Guide(Param1)
  local guideID = tonumber(Param1[1]) or 1
  _SP.Logger.LogFormat("[PopupQueue GM] FullScreen_Guide - guideID=%d, StartGuide directly", guideID)
  local GuideModule = self:_GetGuideModule()
  if not GuideModule then
    _SP.Logger.LogError("[PopupQueue GM] FullScreen_Guide - GuideModule not found")
    return
  end
  GuideModule:StartGuide(guideID)
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_FullScreen_FailedFallback(Param1)
  local invalidID = tonumber(Param1[1]) or -1
  _SP.Logger.LogFormat("[PopupQueue GM] FullScreen_FailedFallback - invalidFeatureID=%d", invalidID)
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.SystemUnlock, {invalidID})
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_FullScreen_Burst(Param1)
  local count = tonumber(Param1[1]) or 3
  _SP.Logger.LogFormat("[PopupQueue GM] FullScreen_Burst - count=%d", count)
  local MUP = self:_GetMUPModule()
  if not MUP then
    return
  end
  for i = 1, count do
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.SystemUnlock, {i})
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelA_AdventureLevelUp(Param1)
  local prev = tonumber(Param1[1]) or 1
  local cur = tonumber(Param1[2]) or 2
  _SP.Logger.LogFormat("[PopupQueue GM] LevelA_AdventureLevelUp - prev=%d, cur=%d", prev, cur)
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.AdventureLevelUp, {prev, cur})
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelA_WorldLevelUp(Param1)
  local prev = tonumber(Param1[1]) or 1
  local cur = tonumber(Param1[2]) or 2
  _SP.Logger.LogFormat("[PopupQueue GM] LevelA_WorldLevelUp - prev=%d, cur=%d", prev, cur)
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.WorldLevelUp, {prev, cur})
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelA_TaskNormal(Param1)
  local taskID = tonumber(Param1[1]) or 1
  local state = tonumber(Param1[2]) or 1
  _SP.Logger.LogFormat("[PopupQueue GM] LevelA_TaskNormal - taskID=%d, state=%d", taskID, state)
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.TaskNormal, {taskID, state})
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelA_POI(Param1)
  local poiID = tonumber(Param1[1]) or 1
  local state = tonumber(Param1[2]) or 1
  _SP.Logger.LogFormat("[PopupQueue GM] LevelA_POI - poiID=%d, state=%d", poiID, state)
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.POI, {poiID, state})
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelA_RegionUnlock(Param1)
  local titleID = tonumber(Param1[1]) or 1010300249
  local descID = tonumber(Param1[2]) or 0
  _SP.Logger.LogFormat("[PopupQueue GM] LevelA_RegionUnlock - title=%d, desc=%d", titleID, descID)
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.RegionUnlock, {titleID, descID})
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelC_PreciousItem(Param1)
  local itemID = tonumber(Param1[1]) or 1
  local num = tonumber(Param1[2]) or 1
  _SP.Logger.LogFormat("[PopupQueue GM] LevelC_PreciousItem - itemID=%d, num=%d", itemID, num)
  local Panel = self:_GetItemsidePanel()
  if not Panel then
    return
  end
  local Item = {
    id = itemID,
    TipType = Panel.SubModuleConfig.PreciousItemType.Item,
    Num = num,
    bIsNew = false
  }
  Panel:PushNewSideTip({Item})
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelC_PreciousClue(Param1)
  local id = tonumber(Param1[1]) or 1006210
  local num = tonumber(Param1[2]) or 1
  _SP.Logger.LogFormat("[PopupQueue GM] LevelC_PreciousClue - id=%d, num=%d", id, num)
  local Panel = self:_GetItemsidePanel()
  if not Panel then
    return
  end
  local Item = {
    id = id,
    TipType = Panel.SubModuleConfig.PreciousItemType.Clue,
    Num = num,
    bIsNew = false
  }
  Panel:PushNewSideTip({Item})
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelC_PreciousCollection(Param1)
  local id = tonumber(Param1[1]) or 14030001
  local num = tonumber(Param1[2]) or 1
  local isNew = 1 == tonumber(Param1[3])
  _SP.Logger.LogFormat("[PopupQueue GM] LevelC_PreciousCollection - id=%d, num=%d, isNew=%s", id, num, tostring(isNew))
  local Panel = self:_GetItemsidePanel()
  if not Panel then
    return
  end
  local Item = {
    id = id,
    TipType = Panel.SubModuleConfig.PreciousItemType.Collection,
    Num = num,
    bIsNew = isNew
  }
  Panel:PushNewSideTip({Item})
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelC_PreciousHuntProgress(Param1)
  local huntID = tonumber(Param1[1]) or 1
  local nodeID = tonumber(Param1[2]) or 0
  _SP.Logger.LogFormat("[PopupQueue GM] LevelC_PreciousHuntProgress - hunt=%d, node=%d", huntID, nodeID)
  local Panel = self:_GetItemsidePanel()
  if not Panel then
    return
  end
  local Item = {
    HuntID = huntID,
    NodeID = nodeID,
    TipType = Panel.SubModuleConfig.PreciousItemType.HuntProgress
  }
  Panel:PushNewSideTip({Item})
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelC_PreciousHouseUnlock(Param1)
  local id = tonumber(Param1[1]) or 1
  _SP.Logger.LogFormat("[PopupQueue GM] LevelC_PreciousHouseUnlock - id=%d", id)
  local Panel = self:_GetItemsidePanel()
  if not Panel then
    return
  end
  local Item = {
    id = id,
    TipType = Panel.SubModuleConfig.PreciousItemType.HouseUnlock
  }
  Panel:PushNewSideTip({Item})
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelC_NormalItem(Param1)
  local itemID = tonumber(Param1[1]) or 1
  local num = tonumber(Param1[2]) or 1
  _SP.Logger.LogFormat("[PopupQueue GM] LevelC_NormalItem - id=%d, num=%d", itemID, num)
  local Panel = self:_GetItemsidePanel()
  if not Panel then
    return
  end
  Panel:PushNewNormalItem({
    {item_id = itemID, item_count = num}
  }, Panel.SubModuleConfig.NormalItemType.Item)
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelC_NormalAffinity(Param1)
  local charID = tonumber(Param1[1]) or 1
  local level = tonumber(Param1[2]) or 1
  _SP.Logger.LogFormat("[PopupQueue GM] LevelC_NormalAffinity - char=%d, level=%d", charID, level)
  local Panel = self:_GetItemsidePanel()
  if not Panel then
    return
  end
  Panel:PushNewNormalItem({
    {CharID = charID, Level = level}
  }, Panel.SubModuleConfig.NormalItemType.Affinity)
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_LevelC_Burst(Param1)
  local count = tonumber(Param1[1]) or 10
  _SP.Logger.LogFormat("[PopupQueue GM] LevelC_Burst - count=%d", count)
  local Panel = self:_GetItemsidePanel()
  if not Panel then
    return
  end
  local items = {
    12031002,
    11740001,
    21100003,
    29900001,
    11740001,
    60100001,
    14020004,
    21308001,
    21100001,
    12055002,
    11041003
  }
  for i = 1, count do
    local Item = {
      id = items[i],
      TipType = Panel.SubModuleConfig.PreciousItemType.Item,
      Num = 1,
      bIsNew = false
    }
    Panel:PushNewSideTip({Item})
  end
end

local function _DelayedCall(consumer, func, delay)
  local elapsed = 0
  local handle
  if _SP.LuaCoreTicker and _SP.LuaCoreTicker.RegisterLuaCoreTick then
    handle = _SP.LuaCoreTicker:RegisterLuaCoreTick(consumer, function(_, dt)
      elapsed = elapsed + dt
      if elapsed >= delay then
        _SP.LuaCoreTicker:UnRegisterLuaCoreTick(handle)
        func(consumer)
      end
    end)
  else
    func(consumer)
  end
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_SingleA(Param1)
  Param1 = Param1 or {}
  _SP.Logger.Log("[PopupQueue GM] Scene_SingleA - \230\156\159\230\156\155\239\188\154A \231\186\167\229\177\133\228\184\173\230\152\190\231\164\186\239\188\140\232\135\170\231\132\182\229\133\179\233\151\173\229\144\142 ActiveA=nil")
  self:_GetScheduler():ClearAll()
  local typeId = tonumber(Param1[1]) or 1
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(typeId, {1, 2})
  end
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_SingleFullScreen(Param1)
  Param1 = Param1 or {}
  _SP.Logger.Log("[PopupQueue GM] Scene_SingleFullScreen - \230\156\159\230\156\155\239\188\154FullScreen \230\152\190\231\164\186\239\188\140\229\133\179\233\151\173\229\144\142 bFullScreenActive=false")
  self:_GetScheduler():ClearAll()
  self:GM_PopupQueue_FullScreen_SystemUnlock({
    Param1[1] or "1"
  })
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_FullScreen_Preempt_A(Param1)
  Param1 = Param1 or {}
  _SP.Logger.Log("[PopupQueue GM] Scene_FullScreen_Preempt_A - \230\156\159\230\156\155\239\188\154A \231\186\167\230\152\190\231\164\186\229\144\142 N \231\167\146\232\162\171 FullScreen Pause\239\188\140\229\133\179\233\151\173\229\144\142 Resume")
  self:_GetScheduler():ClearAll()
  local typeId = tonumber(Param1[1]) or 1
  local feature = tonumber(Param1[2]) or 1
  local delay = tonumber(Param1[3]) or 2
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(typeId, {1, 2})
  end
  _DelayedCall(self, function(this)
    _SP.Logger.Log("[PopupQueue GM] delayed - now enqueue FullScreen")
    this:GM_PopupQueue_FullScreen_SystemUnlock({
      tostring(feature)
    })
    this:_GetScheduler():DumpQueues()
  end, delay)
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_AC_Parallel(Param1)
  Param1 = Param1 or {}
  _SP.Logger.Log("[PopupQueue GM] Scene_AC_Parallel - \230\156\159\230\156\155\239\188\154A \231\186\167\229\177\133\228\184\173\229\144\140\230\151\182 N \230\157\161 C \231\186\167\228\190\167\232\190\185\229\185\182\229\173\152")
  self:_GetScheduler():ClearAll()
  local cCount = tonumber(Param1[1]) or 6
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.AdventureLevelUp, {1, 2})
  end
  self:GM_PopupQueue_LevelC_Burst({
    tostring(cCount)
  })
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_LevelC_Burst(Param1)
  Param1 = Param1 or {}
  _SP.Logger.Log("[PopupQueue GM] Scene_LevelC_Burst - \230\156\159\230\156\155\239\188\154\228\190\167\232\190\185\230\156\128\229\164\154\229\144\140\230\151\182 6 \229\188\160\239\188\140\232\182\133\229\135\186\233\161\186\230\172\161\230\155\191\230\141\162")
  self:_GetScheduler():ClearAll()
  self:GM_PopupQueue_LevelC_Burst({
    Param1[1] or "10"
  })
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_OrderPriority(Param1)
  Param1 = Param1 or {}
  _SP.Logger.Log("[PopupQueue GM] Scene_OrderPriority - \230\156\159\230\156\155\239\188\154\233\171\152 Order(\230\149\176\229\128\188\229\176\143)\231\154\132 AdventureLevelUp \229\133\136\228\186\142 RegionUnlock \230\182\136\232\180\185")
  self:_GetScheduler():ClearAll()
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.RegionUnlock, {1010300249, 0})
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.AdventureLevelUp, {1, 2})
  end
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_FullScreenFailedFallback(Param1)
  Param1 = Param1 or {}
  _SP.Logger.Log("[PopupQueue GM] Scene_FullScreenFailedFallback - \230\156\159\230\156\155\239\188\154\233\166\150\230\157\161\229\164\177\232\180\165\230\187\154\229\136\176\233\152\159\229\176\190\239\188\140\231\172\172\228\186\140\230\157\161\230\173\163\229\184\184\230\182\136\232\180\185\239\188\155\230\149\180\233\152\159\229\133\168\229\164\177\232\180\165\228\184\128\229\184\167\229\144\142\232\162\171\228\184\162\229\188\131")
  self:_GetScheduler():ClearAll()
  local successID = tonumber(Param1[1]) or 1
  local invalidID = -1
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.SystemUnlock, {invalidID})
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.SystemUnlock, {successID})
  end
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_GuideForceFreeze(Param1)
  Param1 = Param1 or {}
  _SP.Logger.Log("[PopupQueue GM] Scene_GuideForceFreeze - \230\156\159\230\156\155\239\188\154Guide \229\144\175\229\138\168\229\144\142 ForcePause \232\174\161\230\149\176=1\239\188\140\230\137\128\230\156\137\230\182\136\232\180\185\229\134\187\231\187\147\239\188\155\229\188\149\229\175\188\231\187\147\230\157\159\229\144\142\233\135\138\230\148\190")
  self:_GetScheduler():ClearAll()
  local valid = tonumber(Param1[1]) or 1
  local MUP = self:_GetMUPModule()
  if MUP then
    MUP:ShowMiddlePopUp(MUP.SubModuleConfig.UMGType.AdventureLevelUp, {1, 2})
  end
  local Guide = self:_GetGuideModule()
  if Guide then
    Guide:StartGuide(valid)
  end
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_LevelCWhenInactive()
  _SP.Logger.Log("[PopupQueue GM] Scene_LevelCWhenInactive - \230\156\159\230\156\155\239\188\154\230\156\170\230\191\128\230\180\187\230\151\182 CanConsumeNow=false\239\188\140\233\152\159\229\136\151\228\191\157\231\149\153\239\188\155\230\191\128\230\180\187\229\144\142\228\184\139\228\184\128\229\184\167 drain")
  self:_GetScheduler():ClearAll()
  self:GM_PopupQueue_LevelC_PreciousItem({"1", "1"})
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Scene_DumpAndVerify()
  _SP.Logger.Log("[PopupQueue GM] Scene_DumpAndVerify - \232\167\166\229\143\145\228\184\128\230\172\161\230\183\183\229\144\136\229\133\165\233\152\159\229\144\142\232\190\147\229\135\186\229\191\171\231\133\167")
  self:_GetScheduler():ClearAll()
  self:GM_PopupQueue_LevelA_AdventureLevelUp({"1", "2"})
  self:GM_PopupQueue_LevelC_Burst({"3"})
  self:GM_PopupQueue_FullScreen_SystemUnlock({"1"})
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Dump()
  self:_GetScheduler():DumpQueues()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_ClearAll()
  self:_GetScheduler():ClearAll()
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_ForcePause(Param1)
  local reason = Param1 and Param1[1] or "TestForcePause"
  _SP.Logger.LogFormat("[PopupQueue GM] ForcePause - reason=%s", reason)
  self:_GetPopupQueue():ForcePause(reason)
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_ForceResume(Param1)
  local reason = Param1 and Param1[1] or "TestForcePause"
  _SP.Logger.LogFormat("[PopupQueue GM] ForceResume - reason=%s", reason)
  self:_GetPopupQueue():ForceResume(reason)
end

function s_CSM_PQ_GMCommands:GM_PopupQueue_Help()
  _SP.Logger.Log("[PopupQueue GM] ========================================")
  _SP.Logger.Log("[PopupQueue GM]      \229\188\185\231\170\151\232\176\131\229\186\166 GM \229\145\189\228\187\164\229\184\174\229\138\169")
  _SP.Logger.Log("[PopupQueue GM] ========================================")
  _SP.Logger.Log("")
  _SP.Logger.Log("[PopupQueue GM] === FullScreen \231\179\187\229\136\151 ===")
  _SP.Logger.Log("[PopupQueue GM]  1. GM_PopupQueue_FullScreen_SystemUnlock {featureID}")
  _SP.Logger.Log("[PopupQueue GM]  2. GM_PopupQueue_FullScreen_ObtainItems  {count, baseID}")
  _SP.Logger.Log("[PopupQueue GM]  3. GM_PopupQueue_FullScreen_ObtainRare   {itemID}")
  _SP.Logger.Log("[PopupQueue GM]  4. GM_PopupQueue_FullScreen_Guide        {guideID}  \226\134\144 \229\144\175\229\138\168\229\188\149\229\175\188\239\188\136\228\190\181\229\133\165\229\188\143 ForcePause\239\188\137")
  _SP.Logger.Log("[PopupQueue GM]  5. GM_PopupQueue_FullScreen_FailedFallback {invalidFeatureID}")
  _SP.Logger.Log("[PopupQueue GM]  6. GM_PopupQueue_FullScreen_Burst        {count}")
  _SP.Logger.Log("")
  _SP.Logger.Log("[PopupQueue GM] === LevelA \231\179\187\229\136\151 ===")
  _SP.Logger.Log("[PopupQueue GM]  7. GM_PopupQueue_LevelA_AdventureLevelUp {prev, cur}")
  _SP.Logger.Log("[PopupQueue GM]  8. GM_PopupQueue_LevelA_WorldLevelUp     {prev, cur}")
  _SP.Logger.Log("[PopupQueue GM]  9. GM_PopupQueue_LevelA_TaskNormal       {taskID, state}")
  _SP.Logger.Log("[PopupQueue GM] 10. GM_PopupQueue_LevelA_POI              {poiID, state}")
  _SP.Logger.Log("[PopupQueue GM] 11. GM_PopupQueue_LevelA_RegionUnlock     {titleID, descID}")
  _SP.Logger.Log("")
  _SP.Logger.Log("[PopupQueue GM] === LevelC \231\179\187\229\136\151 ===")
  _SP.Logger.Log("[PopupQueue GM] 12. GM_PopupQueue_LevelC_PreciousItem        {itemID, num}")
  _SP.Logger.Log("[PopupQueue GM] 13. GM_PopupQueue_LevelC_PreciousClue        {clueID, num}")
  _SP.Logger.Log("[PopupQueue GM] 14. GM_PopupQueue_LevelC_PreciousCollection  {colID, num, isNew}")
  _SP.Logger.Log("[PopupQueue GM] 15. GM_PopupQueue_LevelC_PreciousHuntProgress {huntID, nodeID}")
  _SP.Logger.Log("[PopupQueue GM] 16. GM_PopupQueue_LevelC_PreciousHouseUnlock {houseID}")
  _SP.Logger.Log("[PopupQueue GM] 17. GM_PopupQueue_LevelC_NormalItem          {itemID, num}")
  _SP.Logger.Log("[PopupQueue GM] 18. GM_PopupQueue_LevelC_NormalAffinity      {charID, level}")
  _SP.Logger.Log("[PopupQueue GM] 19. GM_PopupQueue_LevelC_Burst               {count}")
  _SP.Logger.Log("")
  _SP.Logger.Log("[PopupQueue GM] === \231\187\132\229\144\136\229\156\186\230\153\175\239\188\136\229\175\185\229\186\148\233\152\182\230\174\181 6 Checklist 6.1-6.10\239\188\137===")
  _SP.Logger.Log("[PopupQueue GM] 20. GM_PopupQueue_Scene_SingleA              {UMGType}            \226\134\144 6.1")
  _SP.Logger.Log("[PopupQueue GM] 21. GM_PopupQueue_Scene_SingleFullScreen     {featureID}          \226\134\144 6.2")
  _SP.Logger.Log("[PopupQueue GM] 22. GM_PopupQueue_Scene_FullScreen_Preempt_A {ALevelType, featureID, delaySec} \226\134\144 6.3")
  _SP.Logger.Log("[PopupQueue GM] 23. GM_PopupQueue_Scene_AC_Parallel          {cCount}             \226\134\144 6.4")
  _SP.Logger.Log("[PopupQueue GM] 24. GM_PopupQueue_Scene_LevelC_Burst         {count}              \226\134\144 6.5")
  _SP.Logger.Log("[PopupQueue GM] 25. GM_PopupQueue_Scene_OrderPriority        {Level}              \226\134\144 6.6")
  _SP.Logger.Log("[PopupQueue GM] 26. GM_PopupQueue_Scene_FullScreenFailedFallback {successFID}     \226\134\144 6.7")
  _SP.Logger.Log("[PopupQueue GM] 27. GM_PopupQueue_Scene_GuideForceFreeze     {guideID}            \226\134\144 6.8")
  _SP.Logger.Log("[PopupQueue GM] 28. GM_PopupQueue_Scene_LevelCWhenInactive                        \226\134\144 6.9")
  _SP.Logger.Log("[PopupQueue GM] 29. GM_PopupQueue_Scene_DumpAndVerify                             \226\134\144 6.10")
  _SP.Logger.Log("")
  _SP.Logger.Log("[PopupQueue GM] === \232\190\133\229\138\169 ===")
  _SP.Logger.Log("[PopupQueue GM] 30. GM_PopupQueue_Dump")
  _SP.Logger.Log("[PopupQueue GM] 31. GM_PopupQueue_ClearAll")
  _SP.Logger.Log("[PopupQueue GM] 32. GM_PopupQueue_ForcePause   {reason}")
  _SP.Logger.Log("[PopupQueue GM] 33. GM_PopupQueue_ForceResume  {reason}")
  _SP.Logger.Log("[PopupQueue GM] 34. GM_PopupQueue_Help")
  _SP.Logger.Log("")
  _SP.Logger.Log("[PopupQueue GM] === \228\189\191\231\148\168\231\164\186\228\190\139 ===")
  _SP.Logger.Log("[PopupQueue GM] lua.do _SP.ModuleManager.CurrentModule.SubModules.PopupQueue.SubSystems.GMCommands:GM_PopupQueue_Help()")
  _SP.Logger.Log("[PopupQueue GM] lua.do _SP.ModuleManager.CurrentModule.SubModules.PopupQueue.SubSystems.GMCommands:GM_PopupQueue_Scene_AC_Parallel({\"6\"})")
  _SP.Logger.Log("[PopupQueue GM] ========================================")
end

return s_CSM_PQ_GMCommands
