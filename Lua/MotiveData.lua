local MotiveData = {}
MotiveData.__metatable = false
MotiveData.__index = MotiveData

function MotiveData:__newindex(key, value)
  _SP.Logger.LogWarn("[MotiveData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function MotiveData:__tostring()
  return string.format("ID: %s, UniqueID: %s, Level: %s, Break: %s, SkinID: %s, Refine: %s", tostring(self.ID), tostring(self.UniqueID), tostring(self.Level), tostring(self.Break), tostring(self.SkinID), tostring(self.Refine))
end

function MotiveData.New(motive_id, item_id, opts)
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, motive_id)
  if nil == motive_cfg then
    _SP.Logger.LogCfgError("P_MotiveTable", motive_id, nil, "MotiveData.New: P_MotiveTable row not found by ID = %s", tostring(motive_id))
    return nil
  end
  local refine = nil ~= opts and opts.refine or 1
  local motive_effect_id = motive_id * 10 + refine
  if nil == _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveEffectTable, motive_effect_id) then
    _SP.Logger.LogCfgError("P_MotiveEffectTable", motive_effect_id, nil, "MotiveData.New: P_MotiveEffectTable row not found by id = %s (%s * 10 + %s)", tostring(motive_effect_id), tostring(motive_id), tostring(refine))
    motive_effect_id = 0
  end
  local instance = setmetatable({
    ID = motive_id,
    ItemID = item_id or 0,
    EffectID = motive_effect_id,
    UniqueID = nil ~= opts and opts.unique_id or 0,
    OwnerInstID = nil ~= opts and opts.owner_inst_id or 0,
    AttributeMap = {},
    Rare = motive_cfg.Rare,
    Identity = motive_cfg.Identity,
    MotiveType = type(motive_cfg.MotiveType) == "number" and motive_cfg.MotiveType or _SP.DataManager.DataEnumTypeConfig.MotiveType.Normal,
    MainAttribute = _SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP,
    BreakTemplateID = motive_cfg.BreakTemplateID,
    GainTimestamp = nil ~= opts and opts.gain_timestamp or 0,
    Exp = nil ~= opts and opts.exp or 0,
    Level = nil ~= opts and opts.level or 1,
    Break = nil ~= opts and opts.break_level or 0,
    SkinID = nil ~= opts and opts.skin_id or 0,
    Refine = refine,
    LockState = nil ~= opts and opts.lock_state or 0,
    IsTemp = nil ~= opts and opts.is_temp or false
  }, MotiveData)
  return instance
end

function MotiveData.NewFromProtocol(protocol_data, item_id)
  if nil == protocol_data then
    return nil
  end
  local motive_id = math.tointeger(protocol_data.motive_id)
  if nil == motive_id then
    _SP.Logger.LogWarn("MotiveData.NewFromProtocol: Invalid motive_id = %s", tostring(protocol_data.motive_id))
    return nil
  end
  local instance = MotiveData.New(motive_id, item_id)
  if nil ~= instance then
    instance:ParseFromProtocol(protocol_data)
  end
  return instance
end

function MotiveData.NewFromInstance(instance)
  if nil == instance then
    return nil
  end
  local new_instance = MotiveData.New(instance.ID, instance.ItemID)
  if nil == new_instance then
    return nil
  end
  new_instance.EffectID = instance.EffectID
  new_instance.UniqueID = instance.UniqueID
  new_instance.OwnerInstID = instance.OwnerInstID
  new_instance.GainTimestamp = instance.GainTimestamp
  new_instance.Exp = instance.Exp
  new_instance.Level = instance.Level
  new_instance.Break = instance.Break
  new_instance.SkinID = instance.SkinID
  new_instance.Refine = instance.Refine
  new_instance.LockState = instance.LockState
  new_instance.IsTemp = instance.IsTemp
  new_instance.MotiveType = instance.MotiveType
  new_instance:SetAttributeMap(_SP.DeepCopyTable(instance.AttributeMap, {}))
  return new_instance
end

function MotiveData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function MotiveData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function MotiveData:_GetItemTableReader()
  local current_module = _SP.ModuleManager ~= nil and _SP.ModuleManager.CurrentModule or nil
  local sub_modules = nil ~= current_module and current_module.SubModules or nil
  return nil ~= sub_modules and sub_modules.ItemTableReader or nil
end

function MotiveData:_GetItemUIConfig()
  if self.ItemID == nil or self.ItemID <= 0 then
    return nil
  end
  local item_table_reader = self:_GetItemTableReader()
  if nil ~= item_table_reader then
    return item_table_reader:GetItemUIConfig(self.ItemID)
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, self.ItemID)
end

function MotiveData:_GetMotiveUIConfig()
  local item_table_reader = self:_GetItemTableReader()
  if nil ~= item_table_reader then
    return item_table_reader:GetMotiveUIConfig(self.ID)
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MotiveTable, self.ID)
end

function MotiveData:_GetSkinConfig(skin_id)
  skin_id = nil == skin_id and self.SkinID or skin_id
  if type(skin_id) ~= "number" or skin_id <= 0 then
    return nil
  end
  local skin_table_type = _SP.DataManager.DBConfig.TableType.P_MotiveSkinTable
  if nil == skin_table_type then
    return nil
  end
  local skin_cfg
  local item_table_reader = self:_GetItemTableReader()
  if nil ~= item_table_reader then
    skin_cfg = item_table_reader:GetMotiveSkinConfig(skin_id)
  else
    skin_cfg = _SP.DataManager:GetTableRowByID(skin_table_type, skin_id)
  end
  if nil == skin_cfg then
    return nil
  end
  if skin_cfg.MotiveID ~= self.ID then
    return nil
  end
  return skin_cfg
end

function MotiveData:_GetAssetPathBase(key)
  local table_type = _SP.DataManager.DBConfig.TableType.C_MotiveConstConfig
  if nil == table_type then
    return ""
  end
  local base = _SP.DataManager:GetTablePairValue(table_type, key)
  return type(base) == "string" and base or ""
end

function MotiveData:_ComposeAssetPath(path_base_key, asset_name)
  if type(asset_name) ~= "string" or "" == asset_name then
    return ""
  end
  local path_base = self:_GetAssetPathBase(path_base_key)
  if "" == path_base then
    return asset_name
  end
  return path_base .. asset_name .. "." .. asset_name
end

function MotiveData:GetMotiveName()
  local item_cfg = self:_GetItemUIConfig()
  return nil ~= item_cfg and item_cfg.Name or -1
end

function MotiveData:GetMotiveDesc()
  local skin_cfg = self:_GetSkinConfig()
  if nil ~= skin_cfg and type(skin_cfg.BackgroundDesc) == "number" and skin_cfg.BackgroundDesc > 0 then
    return skin_cfg.BackgroundDesc
  end
  local item_cfg = self:_GetItemUIConfig()
  return nil ~= item_cfg and item_cfg.BackgroundDesc or -1
end

function MotiveData:GetMotiveIconPath()
  local skin_cfg = self:_GetSkinConfig()
  if nil ~= skin_cfg and type(skin_cfg.Icon) == "string" and skin_cfg.Icon ~= "" then
    return self:_ComposeAssetPath("IconPathBase", skin_cfg.Icon)
  end
  local item_cfg = self:_GetItemUIConfig()
  return nil ~= item_cfg and item_cfg.Icon or ""
end

function MotiveData:GetMotiveSurfacePath()
  local skin_cfg = self:_GetSkinConfig()
  if nil ~= skin_cfg and type(skin_cfg.Surface) == "string" and skin_cfg.Surface ~= "" then
    return self:_ComposeAssetPath("SurfacePathBase", skin_cfg.Surface)
  end
  local motive_cfg = self:_GetMotiveUIConfig()
  return nil ~= motive_cfg and nil ~= motive_cfg.Surface and self:_ComposeAssetPath("SurfacePathBase", motive_cfg.Surface) or ""
end

function MotiveData:GetMotiveArtworkPath()
  local skin_cfg = self:_GetSkinConfig()
  if nil ~= skin_cfg and type(skin_cfg.Artwork) == "string" and skin_cfg.Artwork ~= "" then
    return self:_ComposeAssetPath("ArtworkPathBase", skin_cfg.Artwork)
  end
  local motive_cfg = self:_GetMotiveUIConfig()
  return nil ~= motive_cfg and nil ~= motive_cfg.Artwork and self:_ComposeAssetPath("ArtworkPathBase", motive_cfg.Artwork) or ""
end

function MotiveData:GetMotiveAcquireMoviePath()
  local motive_cfg = self:_GetMotiveUIConfig()
  local relative_path = nil ~= motive_cfg and nil ~= motive_cfg.AcquireMovie and self:_GetAssetPathBase("AcquireMoviePathBase") .. motive_cfg.AcquireMovie or ""
  return "" ~= relative_path and _SP.PathUtil.GetMoviePath(relative_path) or ""
end

function MotiveData:GetMotivePortraitPath()
  local skin_cfg = self:_GetSkinConfig()
  if nil ~= skin_cfg and type(skin_cfg.Portrait) == "string" and skin_cfg.Portrait ~= "" then
    return self:_ComposeAssetPath("PortraitPathBase", skin_cfg.Portrait)
  end
  local motive_cfg = self:_GetMotiveUIConfig()
  return nil ~= motive_cfg and nil ~= motive_cfg.Portrait and self:_ComposeAssetPath("PortraitPathBase", motive_cfg.Portrait) or ""
end

function MotiveData:GetMotiveType()
  local motive_type = self.MotiveType
  if type(motive_type) ~= "number" then
    return _SP.DataManager.DataEnumTypeConfig.MotiveType.Normal
  end
  return motive_type
end

function MotiveData:IsSouvenir()
  return self:GetMotiveType() == _SP.DataManager.DataEnumTypeConfig.MotiveType.Souvenir
end

function MotiveData:SetAttributeMap(attribute_map)
  self.AttributeMap = attribute_map
  self:_ClearConstSelf()
end

function MotiveData:IsSkinApplying(skin_id)
  if type(skin_id) == "number" then
    return self.SkinID == skin_id
  else
    return 0 ~= self.SkinID
  end
end

function MotiveData:IsSkinHasBackgroundDesc(skin_id)
  skin_id = nil == skin_id and self.SkinID or skin_id
  if 0 == skin_id then
    return true
  end
  local skin_cfg = self:_GetSkinConfig(skin_id)
  return nil ~= skin_cfg and type(skin_cfg.BackgroundDesc) == "number" and skin_cfg.BackgroundDesc > 0
end

function MotiveData:GetSkinBackgroundDesc(skin_id)
  local skin_cfg = self:_GetSkinConfig(skin_id)
  return nil ~= skin_cfg and type(skin_cfg.BackgroundDesc) == "number" and skin_cfg.BackgroundDesc > 0 and skin_cfg.BackgroundDesc or -1
end

function MotiveData:IsSkinHasIcon(skin_id)
  skin_id = nil == skin_id and self.SkinID or skin_id
  if 0 == skin_id then
    return true
  end
  local skin_cfg = self:_GetSkinConfig(skin_id)
  return nil ~= skin_cfg and type(skin_cfg.Icon) == "string" and skin_cfg.Icon ~= ""
end

function MotiveData:GetSkinIcon(skin_id)
  local skin_cfg = self:_GetSkinConfig(skin_id)
  return nil ~= skin_cfg and self:_ComposeAssetPath("IconPathBase", skin_cfg.Icon) or ""
end

function MotiveData:IsSkinHasSurface(skin_id)
  skin_id = nil == skin_id and self.SkinID or skin_id
  if 0 == skin_id then
    return true
  end
  local skin_cfg = self:_GetSkinConfig(skin_id)
  return nil ~= skin_cfg and type(skin_cfg.Surface) == "string" and skin_cfg.Surface ~= ""
end

function MotiveData:GetSkinSurface(skin_id)
  local skin_cfg = self:_GetSkinConfig(skin_id)
  return nil ~= skin_cfg and self:_ComposeAssetPath("SurfacePathBase", skin_cfg.Surface) or ""
end

function MotiveData:IsSkinHasArtwork(skin_id)
  skin_id = nil == skin_id and self.SkinID or skin_id
  if 0 == skin_id then
    return true
  end
  local skin_cfg = self:_GetSkinConfig(skin_id)
  return nil ~= skin_cfg and type(skin_cfg.Artwork) == "string" and skin_cfg.Artwork ~= ""
end

function MotiveData:GetSkinArtwork(skin_id)
  local skin_cfg = self:_GetSkinConfig(skin_id)
  return nil ~= skin_cfg and self:_ComposeAssetPath("ArtworkPathBase", skin_cfg.Artwork) or ""
end

function MotiveData:IsBreakSkinClaimed()
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, self.ID)
  if nil == motive_cfg or type(motive_cfg.BreakSkinID) ~= "number" or motive_cfg.BreakSkinID <= 0 then
    return false
  end
  local const_table_type = _SP.DataManager.DBConfig.TableType.P_MotiveConstConfig
  local reward_break_level = nil ~= const_table_type and tonumber(_SP.DataManager:GetTablePairValue(const_table_type, "SkinRewardBreakLevel")) or nil
  return nil ~= reward_break_level and reward_break_level > 0 and reward_break_level <= self.Break
end

function MotiveData:ParseFromProtocol(protocol_data)
  if nil == protocol_data then
    return
  end
  self.UniqueID = protocol_data.motive_uniq_id or self.UniqueID
  self.GainTimestamp = protocol_data.claim_time or 0
  self.Level = protocol_data.level or self.Level
  self.Refine = protocol_data.refine or self.Refine
  self.LockState = protocol_data.lock_state or 0
  self.Exp = protocol_data.exp or 0
  self.Break = protocol_data.break_level or 0
  self.SkinID = protocol_data.skin_id or 0
  self.EffectID = math.tointeger(self.ID * 10 + self.Refine) or 0
  self:_ClearConstSelf()
end

return MotiveData
