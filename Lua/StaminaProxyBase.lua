local PlayerDetailData = require("Module.CommonSubModule.SubModule_OutsideBuff.ModuleSystem.s_CSM_OB_MainData").PlayerDetailData
local StaminaProxyBase = {}

function StaminaProxyBase:OnConstruct(data_system, stamina_type)
  self._data_system = data_system
  self._stamina_type = stamina_type
  local stamina_type_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StaminaTypeTable, self._stamina_type)
  if nil ~= stamina_type_cfg then
    local show_item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, stamina_type_cfg.ShowItemID)
    if nil ~= show_item_cfg then
      self._show_item_id = stamina_type_cfg.ShowItemID
    else
      self._show_item_id = 0
      _SP.Logger.LogCfgError("C_StaminaTypeTable", self._stamina_type, "ShowItemID", "C_StaminaTypeTable column ShowItemID = %s at row %s not found in P_ItemTable", tostring(stamina_type_cfg.ShowItemID), tostring(self._stamina_type))
    end
    if nil ~= _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.UseEffectType, stamina_type_cfg.UseEffectType) then
      self._item_use_effect = stamina_type_cfg.UseEffectType
    else
      self._item_use_effect = nil ~= show_item_cfg and show_item_cfg.UseType or 0
      _SP.Logger.LogCfgError("C_StaminaTypeTable", self._stamina_type, "UseEffectType", "C_StaminaTypeTable column UseEffectType = %s at row %s is invalid", tostring(stamina_type_cfg.UseEffectType), tostring(self._stamina_type))
    end
    self._restore_item_show_type_map = {}
    local restore_item_id_list = {}
    local C_StaminaItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_StaminaItemTable)
    if nil ~= C_StaminaItemTable then
      for _, row in pairs(C_StaminaItemTable) do
        local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, row.ItemID)
        if nil ~= item_cfg then
          if item_cfg.UseType == self._item_use_effect then
            if nil ~= _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, row.ItemID) then
              restore_item_id_list[#restore_item_id_list + 1] = row
            else
              _SP.Logger.LogCfgError("C_StaminaItemTable", row.ID, "ItemID", "C_StaminaItemTable column ItemID = %s at row %s not found in C_ItemUITable", tostring(row.ItemID), tostring(row.ID))
            end
          end
        else
          _SP.Logger.LogCfgError("C_StaminaItemTable", row.ID, "ItemID", "C_StaminaItemTable column ItemID = %s at row %s not found in P_ItemTable", tostring(row.ItemID), tostring(row.ID))
        end
      end
      if #restore_item_id_list > 0 then
        table.sort(restore_item_id_list, function(left, right)
          if left.Order ~= right.Order then
            return left.Order < right.Order
          end
          return left.ID < right.ID
        end)
        for index, row in ipairs(restore_item_id_list) do
          self._restore_item_show_type_map[row.ItemID] = row.ShowType
          restore_item_id_list[index] = row.ItemID
        end
      end
    else
      _SP.Logger.LogCfgError("C_StaminaItemTable", nil, nil, "C_StaminaItemTable not found")
    end
    self._restore_item_id_list = _SP.SPUtil.MakeConst(restore_item_id_list)
  else
    self._show_item_id = 0
    self._item_use_effect = 0
    self._restore_item_id_list = _SP.SPUtil.MakeConst({})
    self._restore_item_show_type_map = {}
    _SP.Logger.LogCfgError("C_StaminaTypeTable", self._stamina_type, nil, "C_StaminaTypeTable row not found by ID = %s", tostring(self._stamina_type))
  end
  self._changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_SubscribeUnderlying()
end

function StaminaProxyBase:OnDestroy()
  self:_UnsubscribeUnderlying()
end

function StaminaProxyBase:_SubscribeUnderlying()
  _SP.Logger.LogError("StaminaProxyBase:_SubscribeUnderlying: not implemented by subclass, stamina_type=%s", tostring(self._stamina_type))
end

function StaminaProxyBase:_UnsubscribeUnderlying()
  _SP.Logger.LogError("StaminaProxyBase:_UnsubscribeUnderlying: not implemented by subclass, stamina_type=%s", tostring(self._stamina_type))
end

function StaminaProxyBase:_OnUnderlyingChanged(stamina_current, stamina_before)
  self._changed_delegate:Broadcast(stamina_current, stamina_before)
end

function StaminaProxyBase:GetType()
  return self._stamina_type
end

function StaminaProxyBase:GetItemID()
  return self._show_item_id
end

function StaminaProxyBase:GetItemInfo()
  if self._show_item_info ~= nil then
    return self._show_item_info
  end
  local item_id = self:GetItemID()
  if nil == item_id then
    return nil
  end
  local ItemTableReader = self._data_system:GetOtherSubModule("ItemTableReader")
  if nil == ItemTableReader then
    return nil
  end
  self._show_item_info = ItemTableReader:GetReadonlyItemInfoById(item_id)
  return self._show_item_info
end

function StaminaProxyBase:GetName()
  local item_info = self:GetItemInfo()
  if nil == item_info then
    return 0
  end
  return item_info.Name
end

function StaminaProxyBase:GetIcon()
  local item_info = self:GetItemInfo()
  if nil == item_info then
    return ""
  end
  return item_info.Icon
end

function StaminaProxyBase:GetCurrentCount()
  _SP.Logger.LogError("StaminaProxyBase:GetCurrentCount: not implemented by subclass, stamina_type=%s", tostring(self._stamina_type))
  return 0
end

function StaminaProxyBase:GetMaxCount()
  _SP.Logger.LogError("StaminaProxyBase:GetMaxCount: not implemented by subclass, stamina_type=%s", tostring(self._stamina_type))
  return 0
end

function StaminaProxyBase:GetRecoverCapacity()
  _SP.Logger.LogError("StaminaProxyBase:GetRecoverCapacity: not implemented by subclass, stamina_type=%s", tostring(self._stamina_type))
  return 0
end

function StaminaProxyBase:GetRecoverSeconds()
  _SP.Logger.LogError("StaminaProxyBase:GetRecoverSeconds: not implemented by subclass, stamina_type=%s", tostring(self._stamina_type))
  return math.huge
end

function StaminaProxyBase:GetRecoverFullTimestamp()
  _SP.Logger.LogError("StaminaProxyBase:GetRecoverFullTimestamp: not implemented by subclass, stamina_type=%s", tostring(self._stamina_type))
  return 0
end

function StaminaProxyBase:GetRestoreItemEffectType()
  return self._item_use_effect
end

function StaminaProxyBase:GetRestoreItemIDList()
  return self._restore_item_id_list
end

function StaminaProxyBase:GetDisplayableRestoreItemIDList(out_item_id_list)
  if type(out_item_id_list) ~= "table" then
    out_item_id_list = {}
  end
  local PlayerDetailDataModule = self._data_system:GetOtherSubModule("PlayerDetailDataModule")
  local StaminaRestoreShowType = _SP.DataManager.DataEnumTypeConfig.StaminaRestoreShowType
  for _, item_id in ipairs(self._restore_item_id_list) do
    local show_type = self._restore_item_show_type_map[item_id]
    if show_type == StaminaRestoreShowType.Always or show_type == StaminaRestoreShowType.Stock and nil ~= PlayerDetailDataModule and PlayerDetailDataModule:GetItemCount(item_id) > 0 then
      out_item_id_list[#out_item_id_list + 1] = item_id
    end
  end
  return out_item_id_list
end

function StaminaProxyBase:GetMoneyExchangeIDList()
  local list = self._data_system:GetExchangeIDsByStaminaType(self:GetType(), nil, true)
  return list or {}
end

function StaminaProxyBase:RegisterChangedDelegate(lua_object, callback, ...)
  return self._changed_delegate:Register(lua_object, callback, ...)
end

function StaminaProxyBase:UnRegisterChangedDelegate(bind_id)
  self._changed_delegate:UnRegister(bind_id)
end

return StaminaProxyBase
