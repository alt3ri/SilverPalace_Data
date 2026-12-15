local s_CSM_PAS_DefaultAwardDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PAS_DefaultAwardDispatcher:OnConstruct()
  self._award_process_func_map = {
    [_SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection] = self._BookCollectionAwardProcess
  }
  self._show_data_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ItemAwardShowCfg = {}
  self.ItemReasonAwardShowCfg = {}
  self._pending_award_show_messages = {}
  self._b_award_show_config_ready = false
  self._notify_data_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_AWARD_SHOW_NTF.cmd, self, self._Notify_DefaultAwardShowData)
  self._notify_data_sidepanel_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_AWARD_SHOW_NTF.cmd, self, self._Notify_SidePanelShow)
end

function s_CSM_PAS_DefaultAwardDispatcher:OnInitialize()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  end
  self:LoadCfg()
  self:LoadReasonCfg()
  self._b_award_show_config_ready = true
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController then
    self._switch_finish_bind_id = SystemFunctionController:RegisterSwitchFinishDelegate(self, self._OnSystemFunctionSwitchFinished)
  end
  local pendingMessages = self._pending_award_show_messages
  self._pending_award_show_messages = {}
  for _, msg in ipairs(pendingMessages) do
    self:_ProcessDefaultAwardShowData(msg)
  end
  self:_NotifyPopupQueueConsumerReady()
end

function s_CSM_PAS_DefaultAwardDispatcher:LoadCfg()
  local AwardShowCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemAwardShow)
  if nil == AwardShowCfg then
    _SP.Logger.LogCfgError("C_ItemAwardShow", nil, nil, "s_CSM_PAS_DefaultAwardDispatcher:InitConfig  C_ItemAwardShow not found !")
    return
  end
  for _, v in pairs(AwardShowCfg) do
    if not self.ItemAwardShowCfg[v.ShowType] then
      self.ItemAwardShowCfg[v.ShowType] = v
    else
      _SP.Logger.LogError("s_CSM_PAS_DefaultAwardDispatcher:InitConfig ShowType[%s] Is Replicated !", tostring(v.ShowTpe))
    end
  end
end

function s_CSM_PAS_DefaultAwardDispatcher:LoadReasonCfg()
  local ReasonAwardShowCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemReasonAwardShow)
  if nil == ReasonAwardShowCfg then
    _SP.Logger.LogCfgError("C_ItemReasonAwardShow", nil, nil, "s_CSM_PAS_DefaultAwardDispatcher:InitConfig  ReasonAwardShowCfg not found !")
    return
  end
  for _, v in pairs(ReasonAwardShowCfg) do
    if not self.ItemReasonAwardShowCfg[v.AwardReason] then
      self.ItemReasonAwardShowCfg[v.AwardReason] = v
    else
      _SP.Logger.LogError("s_CSM_PAS_DefaultAwardDispatcher:InitConfig ItemReasonAwardShowCfg[%s] Is Replicated !", tostring(v.AwardReason))
    end
  end
end

function s_CSM_PAS_DefaultAwardDispatcher:OnUnInitialize()
  self.ItemAwardShowCfg = {}
  self.ItemReasonAwardShowCfg = {}
  self._pending_award_show_messages = {}
  self._b_award_show_config_ready = false
  if self._switch_finish_bind_id ~= nil and nil ~= _SP.SystemFunctionController then
    _SP.SystemFunctionController:UnRegisterSwitchFinishDelegate(self._switch_finish_bind_id)
    self._switch_finish_bind_id = nil
  end
  if self._notify_data_event_id then
    _SP.NetWork:UnRegisterNetHandler(self._notify_data_event_id)
    self._notify_data_event_id = nil
  end
  if self._notify_data_sidepanel_event_id then
    _SP.NetWork:UnRegisterNetHandler(self._notify_data_sidepanel_event_id)
    self._notify_data_sidepanel_event_id = nil
  end
end

function s_CSM_PAS_DefaultAwardDispatcher:_CheckStackItems(items)
  local merged = {}
  local hash = {}
  for _, item in ipairs(items) do
    local id = item.item_id
    if self:_GetItemStack(id) then
      if hash[id] then
        hash[id].item_count = hash[id].item_count + item.item_count
        hash[id].is_new = hash[id].is_new or item.is_new
      else
        hash[id] = {
          item_id = id,
          item_count = item.item_count,
          is_new = item.is_new
        }
      end
    else
      for _ = 1, item.item_count do
        merged[#merged + 1] = {
          item_id = id,
          item_count = 1,
          is_new = item.is_new
        }
      end
    end
  end
  for _, entry in pairs(hash) do
    merged[#merged + 1] = entry
  end
  return merged
end

function s_CSM_PAS_DefaultAwardDispatcher:_CheckStoreItems(items)
  local new_items = {}
  if self.ItemTableReader == nil then
    return items
  end
  for _, item in ipairs(items) do
    local ItemType = self.ItemTableReader:GetItemTypeByItemID(item.item_id)
    if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.FixedDropAuto then
      local itemInfo = self.ItemTableReader:GetItemInfoById(item.item_id)
      if nil ~= itemInfo then
        if itemInfo.UseType ~= _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddDrop then
          new_items[#new_items + 1] = item
        elseif not itemInfo.AutoUse then
          new_items[#new_items + 1] = item
        end
      end
    else
      new_items[#new_items + 1] = item
    end
  end
  return new_items
end

function s_CSM_PAS_DefaultAwardDispatcher:_GetItemStack(itemid)
  if not itemid then
    return false
  end
  if self.ItemTableReader == nil then
    return false
  end
  return self.ItemTableReader:GetItemStackType(itemid)
end

function s_CSM_PAS_DefaultAwardDispatcher:_RemoveRepeatCharacterItems(items)
  local new_items = {}
  for _, item in ipairs(items) do
    if not item.is_new then
      local ItemType = self.ItemTableReader ~= nil and self.ItemTableReader:GetItemTypeByItemID(item.item_id) or 0
      if ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
        new_items[#new_items + 1] = item
      end
    else
      new_items[#new_items + 1] = item
    end
  end
  return new_items
end

function s_CSM_PAS_DefaultAwardDispatcher:_Notify_DefaultAwardShowData(msg)
  _SP.Logger.LogFormat("s_CSM_PAS_DefaultAwardDispatcher:_Notify_DefaultAwardShowData: %q", msg.source)
  if not self._b_award_show_config_ready then
    self._pending_award_show_messages[#self._pending_award_show_messages + 1] = _SP.DeepCopyTable(msg, {})
    return
  end
  self:_ProcessDefaultAwardShowData(msg)
end

function s_CSM_PAS_DefaultAwardDispatcher:OnPopupConsumePreCheck(Request)
  if not self._b_award_show_config_ready or nil == Request or nil == Request.ShowData then
    return false
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if not (nil ~= SystemFunctionController and SystemFunctionController.bInitializeOver) or not SystemFunctionController.bIsActive then
    return false
  end
  if not SystemFunctionController:IsGroupValid(Request.ShowData.SystemFunctionGroup) or SystemFunctionController:IsMutexOrBackgroundSwitching() then
    return false
  end
  local GroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[Request.ShowData.SystemFunctionGroup]
  if nil == GroupConfig then
    return false
  end
  local Category = _SP.SystemFunctionController.Config.GroupCategory
  if GroupConfig.Category ~= Category.Dependent then
    return true
  end
  for _, DependentGroup in ipairs(GroupConfig.DependentGroups or {}) do
    local GroupState = SystemFunctionController:GetGroupState(DependentGroup)
    if GroupState == _SP.SystemFunctionController.Config.SwitchState.Active and not SystemFunctionController:IsGroupPendingKill(DependentGroup) then
      return true
    end
  end
  return false
end

function s_CSM_PAS_DefaultAwardDispatcher:_OnSystemFunctionSwitchFinished()
  self:_NotifyPopupQueueConsumerReady()
end

function s_CSM_PAS_DefaultAwardDispatcher:_NotifyPopupQueueConsumerReady()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if nil ~= PopupQueue then
    PopupQueue:NotifyConsumerReady(self)
  end
end

function s_CSM_PAS_DefaultAwardDispatcher:_ProcessDefaultAwardShowData(msg)
  local source = msg.source
  local items = msg.items
  items = self:_RemoveRepeatCharacterItems(items)
  items = self:_CheckStackItems(items)
  if source == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_POI_TASK or source == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_NPC_INTERACT then
    local poiaward_list = {}
    poiaward_list = self:_ParsePOIItemList(items)
    if _SP.SPUtil.CountTableNum(poiaward_list) > 0 then
      self:OnPOIReward(poiaward_list)
    end
    return
  end
  if source == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_STORE_BUY then
    items = self:_CheckStoreItems(items)
  end
  local award_list = {}
  for _, precious_award in ipairs(items) do
    local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, precious_award.item_id)
    if nil ~= item_cfg then
      local ItemType = nil ~= self.ItemTableReader and self.ItemTableReader:GetItemTypeByID(item_cfg.ID) or 0
      local process_func = self._award_process_func_map[ItemType]
      if nil == process_func then
        process_func = self._DefaultAwardProcess
      end
      local data = process_func(self, item_cfg, precious_award, source)
      if nil ~= data then
        award_list[#award_list + 1] = data
      end
    else
      _SP.Logger.LogWarn("s_CSM_PAS_DefaultAwardDispatcher:_Notify_AwardShowData: P_ItemTable row not found by id = %q !", precious_award.item_id)
    end
  end
  if 0 == #award_list then
    return
  end
  local show_list = self:_DefaultSourceProcess(award_list)
  for _, show_data in ipairs(show_list) do
    self:EnqueueFromSFC(show_data, source)
  end
end

function s_CSM_PAS_DefaultAwardDispatcher:OnPOIReward(award_list)
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if BottomPopupModule then
    local Info = {
      TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.RegionProgressReward,
      Data = {AwardList = award_list}
    }
    BottomPopupModule:PushNewTip(Info)
  end
end

function s_CSM_PAS_DefaultAwardDispatcher:EnqueueFromSFC(ShowData, Source)
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("[s_CSM_PAS_DefaultAwardDispatcher] EnqueueFromSFC - PopupQueue not found, fallback open directly")
    if _SP.SystemFunctionController and ShowData.SystemFunctionGroup then
      _SP.SystemFunctionController:SwitchGroupBySystemLogic(ShowData.SystemFunctionGroup, ShowData.AwardList, "ObtainItemsUI")
    end
    return false
  end
  PopupQueue:EnqueueFullScreen("ObtainItems", ShowData, self, "ObtainItems", nil, Source)
end

function s_CSM_PAS_DefaultAwardDispatcher:OnPopupConsume(Request)
  _SP.Logger.LogFormat("[s_CSM_PAS_DefaultAwardDispatcher] OnPopupConsume - SwitchGroup, group=%s", tostring(Request.ShowData.SystemFunctionGroup))
  local SwitcherHandle
  if _SP.SystemFunctionController and Request.ShowData.SystemFunctionGroup then
    SwitcherHandle = _SP.SystemFunctionController:SwitchGroupBySystemLogic(Request.ShowData.SystemFunctionGroup, Request.ShowData.AwardList, "ObtainItemsUI")
  end
  if SwitcherHandle then
    return
  end
  _SP.Logger.LogWarn("[s_CSM_PAS_DefaultAwardDispatcher] OnPopupConsume - SwitchGroup failed, rollback PopupQueue")
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if PopupQueue then
    PopupQueue:NotifyFullScreenFailed(self, true)
  end
  return true
end

function s_CSM_PAS_DefaultAwardDispatcher:OnPopupPause(Request)
end

function s_CSM_PAS_DefaultAwardDispatcher:OnPopupResume(Request)
end

function s_CSM_PAS_DefaultAwardDispatcher:_Notify_SidePanelShow(msg)
  if msg.source == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GACHA_REWARD then
    return
  end
  if self.ItemTableReader == nil then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if nil ~= PlayerDetailDataModule then
      self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    end
  end
  local AwardList = {}
  local items = self:_RemoveRepeatCharacterItems(msg.items)
  local items = self:_CheckStackItems(items)
  for _, precious_award in ipairs(items) do
    local itemData = {}
    itemData = _SP.CopyTable(self.ItemTableReader:GetItemInfoById(precious_award.item_id), itemData)
    itemData.item_num = precious_award.item_count or 1
    AwardList[#AwardList + 1] = itemData
  end
  local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
  if ItemsidePanelModule then
    ItemsidePanelModule:PushNewNormalItem(AwardList, ItemsidePanelModule.SubModuleConfig.NormalItemType.Item)
  end
end

function s_CSM_PAS_DefaultAwardDispatcher:_BuildAwardShowData(system_function_group, award_list)
  return {SystemFunctionGroup = system_function_group, AwardList = award_list}
end

function s_CSM_PAS_DefaultAwardDispatcher:_DefaultAwardProcess(item_cfg, bean, source)
  local AwardShowCfg = self.ItemAwardShowCfg[item_cfg.ShowType]
  if not AwardShowCfg or not AwardShowCfg.ShowObtainPopup then
    return nil
  end
  local ReasonAwardShowCfg = self.ItemReasonAwardShowCfg[source]
  if not ReasonAwardShowCfg or not ReasonAwardShowCfg.ShowObtainPopup then
    _SP.Logger.LogFormat("s_CSM_PAS_DefaultAwardDispatcher:_DefaultAwardProcess: %s No Show Popup", tostring(item_cfg.ID))
    return nil
  end
  return {
    ItemID = item_cfg.ID,
    ItemConfig = item_cfg,
    ItemCount = bean.item_count,
    Source = source,
    IsNew = bean.is_new,
    ConvertAwardList = {},
    ExtraAwardList = {},
    CharacterID = -1,
    MotiveID = -1,
    Rare = item_cfg.Rare
  }
end

function s_CSM_PAS_DefaultAwardDispatcher:_BookCollectionAwardProcess(item_cfg, bean, source)
  _SP.Logger.Log("s_CSM_PAS_DefaultAwardDispatcher:_BookCollectionAwardProcess")
  if item_cfg.UseType and item_cfg.Param then
    local UseEffectType = item_cfg.UseType
    local OpenCollectionParam = item_cfg.Param[1]
    if UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.OpenBookUI and 2 == OpenCollectionParam then
      local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
      if UrbanMemoryModule then
        UrbanMemoryModule:OpenBookUIByItemID(item_cfg.ID)
      else
        _SP.Logger.Log("s_CSM_PAS_DefaultAwardDispatcher:_BookCollectionAwardProcess UrbanMemoryModule is nil")
      end
    end
  end
  return nil
end

function s_CSM_PAS_DefaultAwardDispatcher:_ParseObtainItemList(award_list)
  local item_data_list = {}
  for _, award in ipairs(award_list) do
    item_data_list[#item_data_list + 1] = {
      id = award.ItemID,
      num = award.ItemCount
    }
  end
  return item_data_list
end

function s_CSM_PAS_DefaultAwardDispatcher:_ParsePOIItemList(award_list)
  local item_data_list = {}
  for _, award in ipairs(award_list) do
    item_data_list[#item_data_list + 1] = {
      id = award.item_id,
      num = award.item_count
    }
  end
  return item_data_list
end

function s_CSM_PAS_DefaultAwardDispatcher:_DefaultSourceProcess(award_list)
  return {
    self:_BuildAwardShowData("ObtainItemsPopup", self:_ParseObtainItemList(award_list))
  }
end

function s_CSM_PAS_DefaultAwardDispatcher:RegisterShowDataDelegate(lua_object, callback, ...)
  return self._show_data_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PAS_DefaultAwardDispatcher:UnRegisterShowDataDelegate(bind_id)
  self._show_data_delegate:UnRegister(bind_id)
end

return s_CSM_PAS_DefaultAwardDispatcher
