local s_UINT_FNW_BagData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_BagData:OnConstruct()
  self.P_ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  if self.P_ItemTable == nil then
    _SP.Logger.LogCfgError("P_ItemTable", nil, nil, "s_UINT_FNW_BagData:OnConstruct: P_ItemTable not found !")
  end
  self.P_ItemEffectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable)
  if nil == self.P_ItemEffectTable then
    _SP.Logger.LogCfgError("P_ItemEffectTable", nil, nil, "s_UINT_FNW_BagData:OnConstruct: P_ItemEffectTable not found !")
  end
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  if nil ~= UseEffectType then
    self.BuildFunctionMap = {
      [UseEffectType.AddMotive] = self._BuildCmdItem_Motive
    }
    for _, enum_value in pairs(UseEffectType) do
      if nil == self.BuildFunctionMap[enum_value] then
        self.BuildFunctionMap[enum_value] = self._BuildCmdItem_Default
      end
    end
    self.ProcessFunctionMap = {
      [UseEffectType.AddCharacter] = self._ProcessCmdItem_Character,
      [UseEffectType.AddMotive] = self._ProcessCmdItem_Motive,
      [UseEffectType.AddBuffEffect] = self._ProcessCmdItem_Buff
    }
    for _, enum_value in pairs(UseEffectType) do
      if nil == self.ProcessFunctionMap[enum_value] then
        self.ProcessFunctionMap[enum_value] = self._ProcessCmdItem_Default
      end
    end
  else
    _SP.Logger.LogError("s_UINT_FNW_BagData:OnConstruct: Enum \"UseEffectType\" not found !")
  end
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_USE_COUNT.cmd, self, self.FakeResponse_Item_Use)
end

function s_UINT_FNW_BagData:OnInitializeNetworkData(waiting_list)
  if self.P_ItemTable == nil then
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.BagDataSystem = PlayerDetailDataModule:GetSubModuleSystem("BagData")
  end
  if nil == self.BagDataSystem then
    return
  end
  local items = {}
  local msg = {
    result = 0,
    items = items,
    item_cds = {}
  }
  for _, item_cfg in pairs(self.P_ItemTable) do
    local cmd_item = self:BuildCmdItem(item_cfg.ID, 1000)
    if nil ~= cmd_item then
      items[#items + 1] = cmd_item
    end
  end
  self.BagDataSystem:OnItemListResponse(msg)
  self:FakeSCData()
end

function s_UINT_FNW_BagData:FakeSCData()
  local SilverCreatureSystem = self:GetOtherSubModule("SilverCreatureSystem")
  if not SilverCreatureSystem then
    return
  end
  local msgSCData = {
    result = 0,
    in_battle_uniq_id = 0,
    silver_creature_info_list = {
      {
        silver_creature_id = 81001,
        level = 5,
        uniq_id = 1
      }
    },
    institute_info = {
      level = 5,
      exp = 1200,
      claimed_level = 3
    }
  }
  SilverCreatureSystem.SubSystems.SCData:OnReceiveSCList(msgSCData)
end

function s_UINT_FNW_BagData:OnInitialize()
  self.CharacterTestSystem = self:GetSubModuleOtherSystem("CharacterData")
  self.PreciousAwardTestSystem = self:GetSubModuleOtherSystem("PreciousAward")
  self.BuffTestSystem = self:GetSubModuleOtherSystem("BuffData")
end

function s_UINT_FNW_BagData:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_USE_COUNT.cmd)
end

function s_UINT_FNW_BagData:_BuildCmdItem_Default(context)
  return {
    item_id = context.item_id,
    item_num = context.item_num,
    is_new = false,
    bind_id = context.item_id
  }
end

function s_UINT_FNW_BagData:_BuildCmdItem_Motive(context)
  return nil
end

local _ProcessSource = {Set = 1, Use = 2}
local _ProcessResult = {None = 1, Cost = 2}

function s_UINT_FNW_BagData:_ProcessCmdItems(cmd_item_list, source, params)
  if self.P_ItemTable == nil then
    return nil
  end
  for i = #cmd_item_list, 1, -1 do
    local cmd_item = cmd_item_list[i]
    local item_cfg = self.P_ItemTable[cmd_item.item_id]
    if nil ~= item_cfg then
      local process_func
      if nil ~= item_cfg.UseType then
        process_func = self.ProcessFunctionMap[item_cfg.UseType]
      end
      if nil == process_func then
        process_func = self._ProcessCmdItem_Default
      end
      local context = {
        cmd_item = cmd_item,
        item_cfg = item_cfg,
        source = source,
        params = params
      }
      local result = self.ParentSubModule:Call(self, process_func, context)
      if result == _ProcessResult.Cost then
        table.remove(cmd_item_list, i)
      end
    else
      _SP.Logger.LogWarn("s_UINT_FNW_BagData:_ProcessCmdItems: P_ItemTable row not found by id = %s", tostring(cmd_item.item_id))
      table.remove(cmd_item_list, i)
    end
  end
end

function s_UINT_FNW_BagData:_ProcessCmdItem_Default(context)
  if context.source == _ProcessSource.Use then
    return _ProcessResult.Cost
  end
  return _ProcessResult.None
end

function s_UINT_FNW_BagData:_ProcessCmdItem_Character(context)
  if type(context.item_cfg.Param) == "table" and #context.item_cfg.Param > 0 then
    local convert_items = self.CharacterTestSystem:AddCharacter(context.item_cfg.Param[1])
    context.params.precious_award_list[#context.params.precious_award_list + 1] = self.PreciousAwardTestSystem:BuildPreciousAward(context.cmd_item.item_id, #convert_items < 1, convert_items)
  end
  return _ProcessResult.Cost
end

function s_UINT_FNW_BagData:_ProcessCmdItem_Motive(context)
  context.params.precious_award_list[#context.params.precious_award_list + 1] = self.PreciousAwardTestSystem:BuildPreciousAward(context.cmd_item.item_id)
  return _ProcessResult.None
end

function s_UINT_FNW_BagData:_ProcessCmdItem_Buff(context)
  if (context.source == _ProcessSource.Use or context.item_cfg.AutoUse) and type(context.item_cfg.Param) == "table" and #context.item_cfg.Param > 0 then
    local item_effect_cfg = self.P_ItemEffectTable ~= nil and self.P_ItemEffectTable[context.item_cfg.Param[1]] or nil
    if nil ~= item_effect_cfg then
      if "table" == type(item_effect_cfg.BuffList) then
        for _, buff_id in ipairs(item_effect_cfg.BuffList) do
          self.BuffTestSystem:AddBuff(buff_id)
        end
      end
      return _ProcessResult.Cost
    else
      _SP.Logger.LogWarn("s_UINT_FNW_BagData:_ProcessCmdItem_Buff: P_ItemEffectTable row not found by id = %s !", tostring(context.item_cfg.Param[1]))
    end
  end
  return _ProcessResult.None
end

function s_UINT_FNW_BagData:BuildItemIdCount(item_id, count)
  local item_id_count = {item_id = item_id, count = count}
  return item_id_count
end

function s_UINT_FNW_BagData:BuildCmdItem(item_id, item_num)
  if self.P_ItemTable == nil then
    return nil
  end
  local item_cfg = self.P_ItemTable[item_id]
  if nil == item_cfg then
    _SP.Logger.LogWarn("s_UINT_FNW_BagData:BuildCmdItem: P_ItemTable row not found by id = %s", tostring(item_id))
    return nil
  end
  local build_func
  if nil ~= item_cfg.UseType then
    build_func = self.BuildFunctionMap[item_cfg.UseType]
  else
    build_func = self._BuildCmdItem_Default
  end
  if nil == build_func then
    _SP.Logger.LogWarn("s_UINT_FNW_BagData:BuildCmdItem: Build function not found by type = %s", tostring(item_cfg.UseType))
    return nil
  end
  return self.ParentSubModule:Call(self, build_func, {item_id = item_id, item_num = item_num})
end

function s_UINT_FNW_BagData:AddItem(item_id, item_num, reason)
  if self.BagDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_BagData:AddItem: System \"BagData\" not found !")
    return
  end
  self:SetItem(item_id, self.BagDataSystem:GetItemNumByID(item_id) + item_num, reason)
end

function s_UINT_FNW_BagData:RemoveItem(item_id, item_num, reason)
  if self.BagDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_BagData:RemoveItem: System \"BagData\" not found !")
    return
  end
  self:SetItem(item_id, math.max(self.BagDataSystem:GetItemNumByID(item_id) - item_num, 0), reason)
end

function s_UINT_FNW_BagData:SetItem(item_id, item_num, reason)
  self:SetItemRaw(self:BuildCmdItem(item_id, item_num), reason)
end

function s_UINT_FNW_BagData:SetItemRaw(cmd_item, reason)
  self:SetItemsRaw({cmd_item}, reason)
end

function s_UINT_FNW_BagData:SetItemsRaw(items, reason)
  if self.BagDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_BagData:SetItemsRaw: System \"BagData\" not found !")
    return
  end
  if type(items) ~= "table" or #items < 1 then
    return
  end
  if nil == reason then
    reason = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GM
  end
  local precious_award_list = {}
  self:_ProcessCmdItems(items, _ProcessSource.Set, {reason = reason, precious_award_list = precious_award_list})
  if #items > 0 then
    self.BagDataSystem:OnItemChangeResponse({
      items = items,
      reason = _SP.FindValueKeyInTbl(_SP.MsgEnum.EnmItemReason, reason)
    })
  end
  if #precious_award_list > 0 then
    self.PreciousAwardTestSystem:NotifyPreciousAward(precious_award_list, _SP.FindValueKeyInTbl(_SP.MsgEnum.EnmItemReason, reason))
  end
end

function s_UINT_FNW_BagData:FakeResponse_Item_Use(lua_obj, callback, body)
  if self.BagDataSystem == nil then
    _SP.Logger.LogWarn("s_UINT_FNW_BagData:SetItemsRaw: System \"BagData\" not found !")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local cmd_item_list = {
    self:BuildCmdItem(body.item_id, body.item_num)
  }
  local reason = _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_USE
  local precious_award_list = {}
  self:_ProcessCmdItems(cmd_item_list, _ProcessSource.Use, {reason = reason, precious_award_list = precious_award_list})
  if #cmd_item_list > 0 then
    self.BagDataSystem:OnItemChangeResponse({items = cmd_item_list, reason = reason})
  end
  if #precious_award_list > 0 then
    self.PreciousAwardTestSystem:NotifyPreciousAward(precious_award_list, reason)
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    item_id = body.item_id,
    success = body.item_num,
    total = body.item_num
  })
end

return s_UINT_FNW_BagData
