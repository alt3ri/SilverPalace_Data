local s_CSM_PAS_Dispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PAS_Dispatcher:OnConstruct()
  local ItemType = _SP.DataManager.DataEnumTypeConfig.ItemType
  self._award_process_func_map = {
    [ItemType.CharacterCard] = self._CharacterAwardProcess,
    [ItemType.Motive] = self._MotiveAwardProcess,
    [ItemType.CharacterSkin] = self._CharacterSkinAwardProcess
  }
  local ItemReason = _SP.MsgEnum.EnmItemReason
  self._source_process_func_map = {
    [ItemReason.ENM_ITEM_CHANGE_GACHA_REWARD] = self._GachaSourceProcess,
    [ItemReason.ENM_ITEM_CHANGE_BLINDBOX_DRAW_REWARD] = self._BlindBoxSourceProcess
  }
  for _, source in pairs(ItemReason) do
    if self._source_process_func_map[source] == nil then
      self._source_process_func_map[source] = self._DefaultSourceProcess
    end
  end
  self._show_data_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._notify_data_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PRECIOUS_AWARD_SHOW_NTF.cmd, self, self._Notify_PreciousAwardShowData)
end

function s_CSM_PAS_Dispatcher:OnInitialize()
  _SP.Logger.LogWithGFrameNumber("s_CSM_PAS_Dispatcher:OnInitialize")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
end

function s_CSM_PAS_Dispatcher:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._notify_data_event_id)
end

function s_CSM_PAS_Dispatcher:_Notify_PreciousAwardShowData(msg)
  _SP.Logger.LogFormat("s_CSM_PAS_Dispatcher:_Notify_PreciousAwardShowData: %q", msg.source)
  local source = msg.source
  local award_list = {}
  for _, precious_award in ipairs(msg.items) do
    local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, precious_award.item_id)
    if nil ~= item_cfg then
      local ItemType = nil ~= self.ItemTableReader and self.ItemTableReader:GetItemTypeByID(item_cfg.ID) or 0
      local process_func = self._award_process_func_map[ItemType]
      if nil ~= process_func then
        local data = process_func(self, item_cfg, precious_award, source)
        if nil ~= data then
          award_list[#award_list + 1] = data
        end
      else
        _SP.Logger.LogWarn("s_CSM_PAS_Dispatcher:_Notify_PreciousAwardShowData: Award process function not found by item type = %s !", tostring(ItemType))
      end
    else
      _SP.Logger.LogWarn("s_CSM_PAS_Dispatcher:_Notify_PreciousAwardShowData: P_ItemTable row not found by id = %q !", precious_award.item_id)
    end
  end
  local show_list
  if #award_list > 0 then
    if source ~= _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GACHA_REWARD then
      table.sort(award_list, function(a, b)
        if a.CharacterID > 0 and b.CharacterID <= 0 then
          return true
        elseif a.CharacterID <= 0 and b.CharacterID > 0 then
          return false
        else
          return false
        end
      end)
    end
    local process_func = self._source_process_func_map[source]
    if nil ~= process_func then
      show_list = process_func(self, award_list)
    else
      _SP.Logger.LogWarn("s_CSM_PAS_Dispatcher:_Notify_PreciousAwardShowData: Source process function not found by source = %q !", msg.source)
    end
  end
  if nil ~= show_list and #show_list > 0 then
    local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
    if nil ~= SystemFunctionController then
      local RareItemDataList = {}
      for _, show_data in ipairs(show_list) do
        if show_data.SystemFunctionGroup == "ItemsidePanel" then
          local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
          ItemsidePanelModule:PushNewSideTip(show_data.AwardList)
        elseif show_data.SystemFunctionGroup == "ObtainItemsPopup" then
        elseif show_data.SystemFunctionGroup == "ObtainRareItemsPopup" then
          for _, AwardData in ipairs(show_data.AwardList) do
            if AwardData.CharacterID > -1 or AwardData.MotiveID > -1 or AwardData.SkinID > -1 then
              RareItemDataList[#RareItemDataList + 1] = _SP.DeepCopyTable(AwardData, {})
            end
          end
        end
      end
      if source == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GACHA_REWARD then
        self:HandleGachaResult(show_list, source)
      else
        self:HandleObtainRareItems(RareItemDataList, source)
      end
    else
      _SP.Logger.LogWarn("Module \"SystemFunctionController\" not found !")
    end
    self._show_data_delegate:Broadcast(show_list, source)
  end
end

function s_CSM_PAS_Dispatcher:HandleGachaResult(ShowDataList, ItemSource)
  local ActiveParams = {GachaResultItemList = ShowDataList, GachaResultSource = ItemSource}
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController then
    SystemFunctionController:SwitchGroupBySystemLogic("GachaResult", ActiveParams, "GachaResult")
  end
end

function s_CSM_PAS_Dispatcher:HandleObtainRareItems(RareItemDataList, ItemSource)
  _SP.Logger.LogWithGFrameNumber("s_CSM_PAS_Dispatcher:HandleObtainRareItems count:%s source:%s", tostring(#RareItemDataList), tostring(ItemSource))
  if #RareItemDataList <= 0 then
    return
  end
  local ActiveParams = {
    RareItemList = RareItemDataList,
    RareItemSource = ItemSource,
    SystemFunctionGroup = "ObtainRareItemsPopup"
  }
  local ObtainRareItemsPopupModule = self:GetOtherSubModule("ObtainRareItemsPopup")
  if nil ~= ObtainRareItemsPopupModule then
    ObtainRareItemsPopupModule:StartPreloadSequences(RareItemDataList)
  end
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("[s_CSM_PAS_Dispatcher] EnqueueFromSFC - PopupQueue not found, fallback open directly")
    self:OnObtainRareItemsOnDuty({}, ActiveParams)
    return
  end
  PopupQueue:EnqueueFullScreen("ObtainRare", ActiveParams, self, "ObtainRare")
end

function s_CSM_PAS_Dispatcher:OnObtainRareItemsOnDuty(OutParams, ActiveParams)
  OutParams.SwitchGroupName = ActiveParams.SystemFunctionGroup
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController then
    return SystemFunctionController:SwitchGroupBySystemLogic(ActiveParams.SystemFunctionGroup, ActiveParams, "RareItemsPopup")
  end
  return nil
end

function s_CSM_PAS_Dispatcher:OnPopupConsume(Request)
  _SP.Logger.LogFormat("[s_CSM_PAS_Dispatcher] OnPopupConsume - SwitchGroup, group=%s", tostring(Request.ShowData.SystemFunctionGroup))
  local SwitcherHandle = self:OnObtainRareItemsOnDuty({}, Request.ShowData)
  if SwitcherHandle then
    return
  end
  _SP.Logger.LogWarn("[s_CSM_PAS_Dispatcher] OnPopupConsume - SwitchGroup failed, rollback PopupQueue")
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if PopupQueue then
    PopupQueue:NotifyFullScreenFailed(self, true)
  end
end

function s_CSM_PAS_Dispatcher:OnPopupPause(Request)
end

function s_CSM_PAS_Dispatcher:OnPopupResume(Request)
end

function s_CSM_PAS_Dispatcher:OnObtainItemsPopupOnDuty(OutParams, show_data)
  OutParams.SwitchGroupName = show_data.SystemFunctionGroup
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController then
    SystemFunctionController:SwitchGroupBySystemLogic(show_data.SystemFunctionGroup, show_data.AwardList, "ObtainItemsUI")
  end
end

function s_CSM_PAS_Dispatcher:_BuildPreciousAwardData(item_cfg, precious_award_source, is_new, convert_award_list, extra_award_list)
  return {
    ItemID = item_cfg.ID,
    ItemConfig = item_cfg,
    Source = precious_award_source,
    IsNew = not not is_new,
    ConvertAwardList = convert_award_list or {},
    ExtraAwardList = extra_award_list or {},
    CharacterID = -1,
    MotiveID = -1,
    SkinID = -1,
    Rare = item_cfg.Rare
  }
end

function s_CSM_PAS_Dispatcher:_BuildPreciousExtraAwardData(item_id, item_count)
  return {ItemID = item_id, Count = item_count}
end

function s_CSM_PAS_Dispatcher:_BuildPreciousAwardShowData(system_function_group, award_list)
  return {SystemFunctionGroup = system_function_group, AwardList = award_list}
end

function s_CSM_PAS_Dispatcher:_DefaultAwardProcess(item_cfg, bean, source)
  local convert_award_list = {}
  for _, item_id_count in ipairs(bean.repeat_convert) do
    convert_award_list[#convert_award_list + 1] = self:_BuildPreciousExtraAwardData(item_id_count.item_id, item_id_count.count)
  end
  local extra_award_list = {}
  for _, item_id_count in ipairs(bean.extra_items) do
    extra_award_list[#extra_award_list + 1] = self:_BuildPreciousExtraAwardData(item_id_count.item_id, item_id_count.count)
  end
  return self:_BuildPreciousAwardData(item_cfg, source, bean.is_new, convert_award_list, extra_award_list)
end

function s_CSM_PAS_Dispatcher:_CharacterAwardProcess(item_cfg, bean, source)
  local data = self:_DefaultAwardProcess(item_cfg, bean, source)
  data.CharacterID = math.tointeger(item_cfg.Param[1]) or -1
  data.Rare = math.tointeger(item_cfg.Rare) or 1
  return data
end

function s_CSM_PAS_Dispatcher:_MotiveAwardProcess(item_cfg, bean, source)
  local data = self:_DefaultAwardProcess(item_cfg, bean, source)
  data.MotiveID = math.tointeger(item_cfg.Param[1]) or -1
  data.Rare = math.tointeger(item_cfg.Rare) or 1
  return data
end

function s_CSM_PAS_Dispatcher:_CharacterSkinAwardProcess(item_cfg, bean, source)
  local player_detail_data_module = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == player_detail_data_module then
    _SP.Logger.LogError("s_CSM_PAS_Dispatcher:_CharacterSkinAwardProcess: PlayerDetailDataModule is nil")
    return nil
  end
  local skin_id = nil ~= item_cfg and nil ~= item_cfg.Param and math.tointeger(item_cfg.Param[1]) or nil
  if nil == skin_id or player_detail_data_module:GetCharacterSkinUnlockItemID(skin_id) ~= item_cfg.ID then
    _SP.Logger.LogCfgError("P_ItemTable", nil ~= item_cfg and item_cfg.ID or nil, "Param", "Invalid character skin unlock item (ID=%s, Param=%s, P_CharacterSkinTable.UnlockItemID=%s)", tostring(nil ~= item_cfg and item_cfg.ID or nil), tostring(skin_id), tostring(player_detail_data_module:GetCharacterSkinUnlockItemID(skin_id)))
    return nil
  end
  local skin_cfg = player_detail_data_module:GetCharacterSkinConfig(skin_id, true)
  if nil == skin_cfg or type(skin_cfg.UnlockIllustration) ~= "string" or skin_cfg.UnlockIllustration == "" then
    _SP.Logger.LogCfgError("P_CharacterSkinTable", skin_id, nil, "s_CSM_PAS_Dispatcher:_CharacterSkinAwardProcess: missing skin config or illustration, SkinID:%s", tostring(skin_id))
    return nil
  end
  if not skin_cfg.UnlockPerformance then
    return nil
  end
  local data = self:_DefaultAwardProcess(item_cfg, bean, source)
  data.SkinID = skin_id
  return data
end

function s_CSM_PAS_Dispatcher:_ParseObtainItemList(award_list)
  local item_data_list = {}
  for _, award in ipairs(award_list) do
    item_data_list[#item_data_list + 1] = {
      id = award.ItemID,
      num = 1
    }
    for _, convert_award in ipairs(award.ConvertAwardList) do
      item_data_list[#item_data_list + 1] = {
        id = convert_award.ItemID,
        num = convert_award.Count
      }
    end
    for _, extra_award in ipairs(award.ExtraAwardList) do
      item_data_list[#item_data_list + 1] = {
        id = extra_award.ItemID,
        num = extra_award.Count
      }
    end
  end
  return item_data_list
end

function s_CSM_PAS_Dispatcher:_ParseSideItemList(award_list)
  local item_data_list = {}
  for _, award in ipairs(award_list) do
    if award.CharacterID > -1 then
      item_data_list[#item_data_list + 1] = {
        id = award.ItemID,
        num = 1,
        bIsNew = award.IsNew
      }
    end
  end
  return item_data_list
end

function s_CSM_PAS_Dispatcher:_BlindBoxSourceProcess(award_list)
  _SP.Logger.LogFormat("s_CSM_PAS_Dispatcher:_BlindBoxSourceProcess skip, count:%s", tostring(#award_list))
  return {}
end

function s_CSM_PAS_Dispatcher:_DefaultSourceProcess(award_list)
  local show_list = {}
  for _, award in ipairs(award_list) do
    if award.CharacterID > -1 or award.MotiveID > -1 or award.SkinID > -1 then
      show_list[#show_list + 1] = self:_BuildPreciousAwardShowData("ObtainRareItemsPopup", {award})
    end
  end
  local side_item_list = self:_ParseSideItemList(award_list)
  if #side_item_list > 0 then
    show_list[#show_list + 1] = self:_BuildPreciousAwardShowData("ItemsidePanel", side_item_list)
  end
  return show_list
end

function s_CSM_PAS_Dispatcher:_GachaSourceProcess(award_list)
  return {
    [1] = self:_BuildPreciousAwardShowData("GachaResult", award_list)
  }
end

function s_CSM_PAS_Dispatcher:RegisterShowDataDelegate(lua_object, callback, ...)
  return self._show_data_delegate:Register(lua_object, callback, ...)
end

function s_CSM_PAS_Dispatcher:UnRegisterShowDataDelegate(bind_id)
  self._show_data_delegate:UnRegister(bind_id)
end

function s_CSM_PAS_Dispatcher:GM_CharacterSingleGacha(character_id, is_new)
  if type(character_id) ~= "number" then
    _SP.Logger.LogWarn("[GM_SimulateSingleGacha] Param 1 is CharacterID !")
    return
  end
  local P_ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  if nil == P_ItemTable then
    _SP.Logger.LogCfgError("P_ItemTable", nil, nil, "[GM_SimulateSingleGacha] P_ItemTable not found !")
    return
  end
  local item_type = _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard
  local item_id = -1
  for _, item_cfg in pairs(P_ItemTable) do
    if nil ~= self.ItemTableReader and self.ItemTableReader:GetItemTypeByID(item_cfg.ID) == item_type and math.tointeger(item_cfg.Param[1]) == character_id then
      item_id = item_cfg.ID
      break
    end
  end
  if item_id < 0 then
    _SP.Logger.LogWarn("[GM_SimulateSingleGacha] Character card item not found by character id = %q !", character_id)
    return
  end
  self:_Notify_PreciousAwardShowData({
    source = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GM,
    items = {
      {
        item_id = item_id,
        is_new = is_new,
        repeat_convert = is_new and {} or {
          {item_id = 1, count = 15}
        },
        extra_items = is_new and {} or {
          {item_id = 1, count = 10}
        }
      }
    }
  })
end

function s_CSM_PAS_Dispatcher:GM_CharacterBatchGacha(...)
  local character_id_list = {
    ...
  }
  local count = #character_id_list
  if count < 1 then
    _SP.Logger.LogWarn("[GM_SimulateBatchGacha] [GM_SimulateSingleGacha] Param 1 is CharacterID !")
  elseif count < 10 then
    for i = 1, 10 - count do
      local index = i % count
      if 0 == index then
        index = count
      end
      character_id_list[#character_id_list + 1] = character_id_list[index]
    end
  end
  local P_CharacterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterTable)
  if nil == P_CharacterTable then
    _SP.Logger.LogCfgError("P_CharacterTable", nil, nil, "[GM_SimulateBatchGacha] P_CharacterTable not found !")
    return
  end
  local P_ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  if nil == P_ItemTable then
    _SP.Logger.LogCfgError("P_ItemTable", nil, nil, "[GM_SimulateBatchGacha] P_ItemTable not found !")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local item_type = _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard
  local items = {}
  for _, character_id in ipairs(character_id_list) do
    if nil ~= P_CharacterTable[character_id] then
      local item_id = -1
      for _, item_cfg in pairs(P_ItemTable) do
        if nil ~= self.ItemTableReader and self.ItemTableReader:GetItemTypeByID(item_cfg.ID) == item_type and math.tointeger(item_cfg.Param[1]) == character_id then
          item_id = item_cfg.ID
          break
        end
      end
      if -1 ~= item_id then
        local is_new = nil == PlayerDetailDataModule or not PlayerDetailDataModule:IsCharacterUnlock(character_id)
        items[#items + 1] = {
          item_id = item_id,
          is_new = is_new,
          repeat_convert = is_new and {} or {
            {item_id = 1, count = 15}
          },
          extra_items = is_new and {} or {
            {item_id = 1, count = 10}
          }
        }
      else
        _SP.Logger.LogWarn("[GM_SimulateBatchGacha] Character card item not found by character id = %q !", character_id)
      end
    else
      _SP.Logger.LogWarn("[GM_SimulateBatchGacha] Param %q is invalid !")
    end
  end
  self:_Notify_PreciousAwardShowData({
    source = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GM,
    items = items
  })
end

return s_CSM_PAS_Dispatcher
