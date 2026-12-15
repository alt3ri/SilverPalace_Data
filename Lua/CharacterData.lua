local CharacterData = {}
local EMPTY_TABLE = _SP.SPUtil.MakeConst({})
CharacterData.__metatable = false
CharacterData.__index = CharacterData

function CharacterData:__newindex(key, value)
  _SP.Logger.LogWarn("[CharacterData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function CharacterData:__tostring()
  local client_cfg = self:GetClientConfig()
  return string.format("TID: %d, UID: %d, Name: %s, Level: %d, Exp: %d, Break: %d, Motive: %d", self.character_id, self.inst_id, nil ~= client_cfg and _SP.MultiLanguageManager:GetLanguageTransData(client_cfg.Name) or "Unknown", self.level, self.exp, self.break_level, self.motive_uniq_id)
end

local CLIENT_ASSET_PATH_KEY_MAP = {
  HeadIcon = "HeadIconPathBase",
  CardIcon = "CardIconPathBase",
  CardLargeIcon = "CardLargeIconPathBase",
  SkinDisplayIcon = "SkinDisplayIconPathBase",
  TeamHeadIcon = "TeamHeadIconPathBase",
  CharacterImg = "CharacterImgPathBase",
  CharacterTrialImg = "CharacterTrialImgPathBase",
  CardIllustration = "CardIllustrationPathBase",
  PortraitImgPath = "PortraitPathBase"
}
CharacterData.MIN_EXP = 0
CharacterData.MIN_LEVEL = 1
CharacterData.MAX_LEVEL = 1
CharacterData.MIN_BREAK_LEVEL = 0
CharacterData.MAX_BREAK_LEVEL = 0
CharacterData.NONE_MOTIVE_UNIQUE_ID = 0
CharacterData.LEVEL_UP_COST_MONEY_TYPE = 1
CharacterData.LEVEL_UP_COST_ITEM_ID_1 = 0
CharacterData.LEVEL_UP_COST_ITEM_ID_2 = 0
CharacterData.LEVEL_UP_COST_ITEM_ID_3 = 0
CharacterData.LEVEL_UP_COST_ITEM_ID_4 = 0
CharacterData.MAX_CONSTELLATION = 6
CharacterData.MAIN_CHARACTER_ID_MALE = 0
CharacterData.MAIN_CHARACTER_ID_FEMALE = 0

function CharacterData.InitCharacterConst()
  local P_CharacterConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CharacterConstConfig)
  if nil == P_CharacterConstConfig then
    _SP.Logger.LogCfgError("P_CharacterConstConfig", nil, nil, "CharacterData.InitCharacterConst: P_CharacterConstConfig not found !")
    return
  end
  
  local function GetFiledValue(key)
    return _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_CharacterConstConfig, key) or 0
  end
  
  CharacterData.LEVEL_UP_COST_MONEY_TYPE = GetFiledValue("CurrencyID")
  CharacterData.LEVEL_UP_COST_ITEM_ID_1 = GetFiledValue("LevelUpItemID1")
  CharacterData.LEVEL_UP_COST_ITEM_ID_2 = GetFiledValue("LevelUpItemID2")
  CharacterData.LEVEL_UP_COST_ITEM_ID_3 = GetFiledValue("LevelUpItemID3")
  CharacterData.LEVEL_UP_COST_ITEM_ID_4 = GetFiledValue("LevelUpItemID4")
  CharacterData.MAX_CONSTELLATION = GetFiledValue("MaxConstellationLevel")
  CharacterData.MAIN_CHARACTER_ID_FEMALE = GetFiledValue("FemaleMainCharacterID")
  CharacterData.MAIN_CHARACTER_ID_MALE = GetFiledValue("MaleMainCharacterID")
end

CharacterData.InitCharacterConst()
local break_limit_cache

function CharacterData.BuildBreakLimitCache()
  if nil ~= break_limit_cache then
    return
  end
  local cache_map = {}
  local P_BreakLimitTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BreakLimitTable)
  if nil == P_BreakLimitTable then
    _SP.Logger.LogCfgError("P_BreakLimitTable", nil, nil, "CharacterData.BuildBreakLimitCache: P_BreakLimitTable not found !")
    return
  end
  for _, row in pairs(P_BreakLimitTable) do
    if nil ~= row.BreakLevel then
      if CharacterData.MAX_BREAK_LEVEL < row.BreakLevel then
        CharacterData.MAX_BREAK_LEVEL = row.BreakLevel
      end
      if nil == cache_map[row.BreakLevel] then
        cache_map[row.BreakLevel] = {
          MaxLevel = 0,
          NeedWorldLevel = row.NeedWorldLevel or 0
        }
      else
        _SP.Logger.LogWarn("CharacterData.BuildBreakLimitCache: Duplicated BreakLevel = %s found in P_BreakLimitTable !", tostring(row.BreakLevel))
      end
    end
  end
  break_limit_cache = cache_map
end

CharacterData.BuildBreakLimitCache()
local break_up_template_cache

function CharacterData.BuildBreakUpTemplateCache()
  if nil ~= break_up_template_cache then
    return
  end
  local cache_map = {}
  local P_BreakTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BreakTemplateTable)
  if nil == P_BreakTemplateTable then
    _SP.Logger.LogCfgError("P_BreakTemplateTable", nil, nil, "CharacterData.BuildBreakUpTemplateCache: P_BreakTemplateTable not found !")
    return
  end
  for _, row in pairs(P_BreakTemplateTable) do
    if nil == cache_map[row.Template_Id] then
      cache_map[row.Template_Id] = {}
    end
    local CostItemList
    if type(row.CostItemID) == "table" and "table" == type(row.CostItemCount) then
      CostItemList = {}
      for index, item_id in ipairs(row.CostItemID) do
        if nil ~= row.CostItemCount[index] then
          CostItemList[#CostItemList + 1] = {
            item_id = item_id,
            count = row.CostItemCount[index]
          }
        else
          _SP.Logger.LogWarn("CharacterData.BuildBreakUpTemplateCache: P_BreakTemplateTable row %s CostItemCount not match item id %s", tostring(row.ID), tostring(item_id))
        end
      end
    end
    local AwardItemList
    if "table" == type(row.AwardItemID) and "table" == type(row.AwardItemCount) then
      AwardItemList = {}
      for index, item_id in ipairs(row.AwardItemID) do
        if nil ~= row.AwardItemCount[index] then
          AwardItemList[#AwardItemList + 1] = {
            item_id = item_id,
            count = row.AwardItemCount[index]
          }
        else
          _SP.Logger.LogWarn("CharacterData.BuildBreakUpTemplateCache: P_BreakTemplateTable row %s AwardItemCount not match item id %s", tostring(row.ID), tostring(item_id))
        end
      end
    end
    cache_map[row.Template_Id][row.BreakLevel] = {
      CostItemList = CostItemList,
      CostCurrency = row.CostCurrency,
      AwardItemList = AwardItemList,
      AudioID = row.AudioID
    }
  end
  break_up_template_cache = _SP.SPUtil.MakeDeepConst(cache_map)
end

CharacterData.BuildBreakUpTemplateCache()
local level_up_template_cache

function CharacterData.BuildLevelUpTemplateCache()
  if nil ~= level_up_template_cache then
    return
  end
  local cache_map = {}
  local P_LevelUpTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_LevelUpTemplateTable)
  if nil ~= P_LevelUpTemplateTable then
    for _, row in pairs(P_LevelUpTemplateTable) do
      if CharacterData.MAX_LEVEL < row.Level then
        CharacterData.MAX_LEVEL = row.Level
      end
      local level_up_data = cache_map[row.Level]
      if nil == level_up_data then
        level_up_data = {}
        cache_map[row.Level] = level_up_data
      end
      local attribute_scale_map = level_up_data.attribute_scale_map
      if nil == attribute_scale_map then
        attribute_scale_map = {}
        level_up_data.attribute_scale_map = attribute_scale_map
      end
      if nil == attribute_scale_map[row.BreakLevel] then
        attribute_scale_map[row.BreakLevel] = {
          MAXHP = row.Scale_MAXHP,
          ATK = row.Scale_ATK,
          DEF = row.Scale_DEF
        }
      else
        _SP.Logger.LogWarn("CharacterData.BuildLevelUpTemplateCache: Duplicated BreakLevel = %s and Level = %s found in P_LevelUpTemplateTable !", tostring(row.BreakLevel), tostring(row.Level))
      end
      local limit_data = break_limit_cache[row.BreakLevel]
      if nil ~= limit_data and limit_data.MaxLevel < row.Level then
        limit_data.MaxLevel = row.Level
      end
    end
  else
    _SP.Logger.LogWarn("CharacterData.BuildLevelUpTemplateCache: P_LevelUpTemplateTable not found !")
  end
  local P_LevelUpCostTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_LevelUpCostTable)
  if nil ~= P_LevelUpCostTable then
    for _, row in pairs(P_LevelUpCostTable) do
      local level_up_data = cache_map[row.Level]
      if nil == level_up_data then
        level_up_data = {}
        cache_map[row.Level] = level_up_data
      end
      local cost_map = level_up_data.cost_map
      if nil == cost_map then
        cost_map = {}
        level_up_data.cost_map = cost_map
      end
      if nil == cost_map[row.Rare] then
        cost_map[row.Rare] = {
          MaxExp = row.MaxExp,
          Money = row.Money
        }
      else
        _SP.Logger.LogWarn("CharacterData.BuildLevelUpTemplateCache: Duplicated Rare = %s and Level = %s found in P_LevelUpCostTable !", tostring(row.Rare), tostring(row.Level))
      end
    end
  else
    _SP.Logger.LogWarn("CharacterData.BuildLevelUpTemplateCache: P_LevelUpCostTable not found !")
  end
  level_up_template_cache = _SP.SPUtil.MakeDeepConst(cache_map)
end

CharacterData.BuildLevelUpTemplateCache()

function CharacterData.GetLevelUpTemplateCache(level)
  return level_up_template_cache[level]
end

function CharacterData.GetLevelUpAttributeScaleMap(level, break_level)
  local level_up_data = level_up_template_cache[level]
  return level_up_data and level_up_data.attribute_scale_map and level_up_data.attribute_scale_map[break_level] or nil
end

function CharacterData.GetLevelUpCostCache(level, rare)
  local level_up_data = level_up_template_cache[level]
  return level_up_data and level_up_data.cost_map and level_up_data.cost_map[rare] or nil
end

function CharacterData.GetLevelMaxExp(level, rare)
  local cost_data = CharacterData.GetLevelUpCostCache(level, rare)
  return cost_data and cost_data.MaxExp or CharacterData.MIN_EXP
end

function CharacterData.GetBreakUpTemplateCacheMap(break_template_id)
  return break_up_template_cache[break_template_id]
end

function CharacterData.GetBreakUpTemplateCache(break_template_id, break_level)
  local break_cache_map = break_up_template_cache[break_template_id]
  return nil ~= break_cache_map and break_cache_map[break_level] or nil
end

function CharacterData.GetMaxLevelByBreakLevel(break_level)
  local limit_data = break_limit_cache[break_level]
  return nil ~= limit_data and limit_data.MaxLevel or CharacterData.MIN_LEVEL
end

function CharacterData.GetBreakNeedWorldLevel(break_level)
  local limit_data = break_limit_cache[break_level]
  return nil ~= limit_data and limit_data.NeedWorldLevel or 0
end

function CharacterData.GetBreakLevelByCharacterLevel(level)
  local result_break_level
  for break_level, cache_info in pairs(break_limit_cache) do
    if level <= cache_info.MaxLevel and (nil == result_break_level or break_level < result_break_level) then
      result_break_level = break_level
    end
  end
  return result_break_level or CharacterData.MAX_BREAK_LEVEL
end

function CharacterData.New(character_id, inst_id, data_source)
  local character_cfg = type(character_id) == "number" and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, character_id) or nil
  if nil == character_cfg then
    _SP.Logger.LogCfgError("P_CharacterTable", character_id, nil, "CharacterData.New: P_CharacterTable row not found by id = %s", tostring(character_id))
    return nil
  end
  local pawn_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable, character_id)
  local instance = setmetatable({
    character_id = character_id,
    pawn_id = nil ~= pawn_cfg and pawn_cfg.PawnID or character_id,
    inst_id = inst_id,
    data_source = data_source,
    Identity_Type = character_cfg.Identity_Type,
    Element_Type = character_cfg.Element_Type,
    Rare_Type = character_cfg.Rare_Type,
    Develop_Attribute_Id = character_cfg.Develop_Attribute_Id,
    Fixed_Attribute_Id = character_cfg.Fixed_Attribute_Id,
    Break_Up_TemplateID = character_cfg.Break_Up_TemplateID,
    Awaken_Item_Id = character_cfg.Awaken_Item_Id,
    level = CharacterData.MIN_LEVEL,
    exp = CharacterData.MIN_EXP,
    break_level = CharacterData.MIN_BREAK_LEVEL,
    claimed_break_lvs = EMPTY_TABLE,
    motive_uniq_id = CharacterData.NONE_MOTIVE_UNIQUE_ID,
    skin_id = 0,
    current_hp = -1,
    permanent_liquid = -1,
    attribute_data_map = EMPTY_TABLE,
    tmp_character_id = -1
  }, CharacterData)
  return instance
end

function CharacterData.NewFromInstance(instance)
  if nil == instance then
    return nil
  end
  local new_instance = CharacterData.New(instance.character_id, instance.inst_id, instance.data_source)
  if nil ~= new_instance then
    for key, value in pairs(instance) do
      if "_const_self" ~= key and "attribute_data_map" ~= key and "claimed_break_lvs" ~= key then
        if type(value) == "table" then
          new_instance[key] = _SP.DeepCopyTable(value, {})
        else
          new_instance[key] = value
        end
      end
    end
    new_instance.claimed_break_lvs = _SP.SPUtil.MakeConst(_SP.DeepCopyTable(instance.claimed_break_lvs, {}))
    new_instance:SetAttributeDataMap(instance.attribute_data_map)
  end
  return new_instance
end

function CharacterData:Reset(character_id, inst_id, data_source)
  if rawget(self, "__const_cast") ~= nil then
    _SP.Logger.LogWarn("CharacterData:Reset: Can't reset const instance")
    return false
  end
  local character_cfg = type(character_id) == "number" and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, character_id) or nil
  if nil == character_cfg then
    _SP.Logger.LogCfgError("P_CharacterTable", character_id, nil, "CharacterData:Reset: P_CharacterTable row not found by id = %s", tostring(character_id))
    return false
  end
  local pawn_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable, character_id)
  self.character_id = character_id
  self.pawn_id = nil ~= pawn_cfg and pawn_cfg.PawnID or character_id
  self.inst_id = inst_id
  self.data_source = data_source
  self.Identity_Type = character_cfg.Identity_Type
  self.Element_Type = character_cfg.Element_Type
  self.Rare_Type = character_cfg.Rare_Type
  self.Develop_Attribute_Id = character_cfg.Develop_Attribute_Id
  self.Fixed_Attribute_Id = character_cfg.Fixed_Attribute_Id
  self.Break_Up_TemplateID = character_cfg.Break_Up_TemplateID
  self.Awaken_Item_Id = character_cfg.Awaken_Item_Id
  self.level = CharacterData.MIN_LEVEL
  self.exp = CharacterData.MIN_EXP
  self.break_level = CharacterData.MIN_BREAK_LEVEL
  self.claimed_break_lvs = EMPTY_TABLE
  self.motive_uniq_id = CharacterData.NONE_MOTIVE_UNIQUE_ID
  self.skin_id = 0
  self.current_hp = -1
  self.permanent_liquid = -1
  self.tmp_character_id = -1
  self.attribute_data_map = EMPTY_TABLE
  self:_ClearConstSelf()
  return true
end

function CharacterData.IsValidCharacterID(character_id)
  return type(character_id) == "number" and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, character_id) ~= nil
end

function CharacterData.GetClientAssetPathKey(field_name)
  return CLIENT_ASSET_PATH_KEY_MAP[field_name]
end

function CharacterData._GetAcquireMoviePath(asset_name)
  local path_base = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterSkinConstConfig, "AcquireMoviePathBase")
  if type(path_base) ~= "string" or "" == path_base then
    _SP.Logger.LogCfgError("C_CharacterSkinConstConfig", "AcquireMoviePathBase", nil, "CharacterData._GetAcquireMoviePath: path base is missing")
    return nil
  end
  return _SP.PathUtil.GetMoviePath(path_base .. asset_name)
end

function CharacterData.GetClientAssetPathFromConfig(client_cfg, field_name)
  if nil == client_cfg then
    return nil
  end
  local asset_name = client_cfg[field_name]
  if type(asset_name) ~= "string" or "" == asset_name then
    return nil
  end
  local path_key = CharacterData.GetClientAssetPathKey(field_name)
  if nil == path_key then
    _SP.Logger.LogWarn("CharacterData.GetClientAssetPathFromConfig: unsupported asset field = %s", tostring(field_name))
    return nil
  end
  local path_base = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterSkinConstConfig, path_key)
  if type(path_base) ~= "string" or "" == path_base then
    _SP.Logger.LogCfgError("C_CharacterSkinConstConfig", path_key, nil, "CharacterData.GetClientAssetPathFromConfig: path base is missing for field = %s", tostring(field_name))
    return nil
  end
  return path_base .. asset_name .. "." .. asset_name
end

function CharacterData.GetSkinAssetPathFromConfig(skin_cfg, field_name)
  if nil == skin_cfg then
    return false, nil
  end
  local asset_name = skin_cfg[field_name]
  if type(asset_name) ~= "string" or "" == asset_name then
    return false, nil
  end
  local path_key = CharacterData.GetClientAssetPathKey(field_name)
  if nil == path_key then
    _SP.Logger.LogWarn("CharacterData.GetSkinAssetPathFromConfig: unsupported asset field = %s", tostring(field_name))
    return true, nil
  end
  local path_base = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CharacterSkinConstConfig, path_key)
  if type(path_base) ~= "string" or "" == path_base then
    _SP.Logger.LogCfgError("C_CharacterSkinConstConfig", path_key, nil, "CharacterData.GetSkinAssetPathFromConfig: path base is missing for field = %s", tostring(field_name))
    return true, nil
  end
  return true, path_base .. asset_name .. "." .. asset_name
end

function CharacterData.GetClientAcquireMoviePathFromConfig(client_cfg)
  if nil == client_cfg then
    return nil
  end
  local asset_name = client_cfg.AcquireMoviePath
  if type(asset_name) ~= "string" or "" == asset_name then
    return nil
  end
  return CharacterData._GetAcquireMoviePath(asset_name)
end

function CharacterData:ParseProtocolData(protocol_data)
  if nil == protocol_data then
    return false, false
  end
  local need_refresh_level_attribute = protocol_data.level ~= self.level or protocol_data.break_level ~= self.break_level
  _SP.DeepCopyTable(protocol_data, self)
  self.claimed_break_lvs = _SP.SPUtil.MakeConst(self.claimed_break_lvs)
  return true, need_refresh_level_attribute
end

function CharacterData:IsServerData()
  return self.data_source == _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server
end

function CharacterData:IsPreviewData()
  return self.data_source == _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Preview
end

function CharacterData:IsTempData()
  return self.data_source == _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Trial
end

function CharacterData:GetTempDataTag()
  if not self:IsTempData() then
    return nil
  end
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpCharacterTable, self.tmp_character_id)
  if nil == config then
    _SP.Logger.LogCfgError("P_TmpCharacterTable", self.tmp_character_id, nil, "CharacterData:GetTempDataTag: P_TmpCharacterTable row not found by ID = %s", tostring(self.tmp_character_id))
    return nil
  end
  if nil == config.ShowID then
    return nil
  end
  local show_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TmpCharacterShowTable, config.ShowID)
  if nil == show_cfg then
    _SP.Logger.LogCfgError("C_TmpCharacterShowTable", config.ShowID, nil, "CharacterData:GetTempDataTag: C_TmpCharacterShowTable row not found by ID = %s", tostring(config.ShowID))
    return nil
  end
  return show_cfg.Tag
end

function CharacterData:GetTempDataIcon()
  if not self:IsTempData() then
    return nil
  end
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpCharacterTable, self.tmp_character_id)
  if nil == config then
    _SP.Logger.LogCfgError("P_TmpCharacterTable", self.tmp_character_id, nil, "CharacterData:GetTempDataTag: P_TmpCharacterTable row not found by ID = %s", tostring(self.tmp_character_id))
    return nil
  end
  if nil == config.ShowID then
    return nil
  end
  local show_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TmpCharacterShowTable, config.ShowID)
  if nil == show_cfg then
    _SP.Logger.LogCfgError("C_TmpCharacterShowTable", config.ShowID, nil, "CharacterData:GetTempDataTag: C_TmpCharacterShowTable row not found by ID = %s", tostring(config.ShowID))
    return nil
  end
  return show_cfg.Icon
end

function CharacterData:IsOverrideData()
  return self.data_source == _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Override
end

function CharacterData:GetOverrideDataIcon()
  if not self:IsOverrideData() then
    return nil
  end
  return _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_TmpCharacterConstConfig, "OverrideCornerTagIcon")
end

function CharacterData:GetCornerTagIconPath()
  if self:IsTempData() then
    return self:GetTempDataIcon()
  end
  if self:IsOverrideData() then
    return self:GetOverrideDataIcon()
  end
  return nil
end

function CharacterData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function CharacterData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeConst(self))
  end
  return self._const_self
end

function CharacterData:GetPublicConfig()
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, self.character_id)
end

function CharacterData:GetClientConfig()
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, self.character_id)
end

function CharacterData:GetCharacterName()
  local client_cfg = self:GetClientConfig()
  return client_cfg and _SP.MultiLanguageManager:GetLanguageTransData(client_cfg.Name) or nil
end

function CharacterData:GetSkinConfig(skin_id)
  if nil == skin_id then
    skin_id = self.skin_id
  end
  if skin_id <= 0 then
    return nil
  end
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterSkinTable, skin_id)
end

function CharacterData:GetDefaultSkinID()
  local public_cfg = self:GetPublicConfig()
  return nil ~= public_cfg and nil ~= public_cfg.DefaultSkinID and public_cfg.DefaultSkinID > 0 and public_cfg.DefaultSkinID or tonumber("10" .. tostring(self.character_id) .. "000")
end

function CharacterData:GetSkinID()
  return self.skin_id ~= nil and 0 ~= self.skin_id and self.skin_id or self:GetDefaultSkinID()
end

function CharacterData:GetSkinName(skin_id)
  if nil == skin_id or 0 == skin_id then
    skin_id = self:GetDefaultSkinID()
  end
  local skin_cfg = self:GetSkinConfig(skin_id)
  return skin_cfg and skin_cfg.SkinName or nil
end

function CharacterData:GetSkinDesc(skin_id)
  if nil == skin_id or 0 == skin_id then
    skin_id = self:GetDefaultSkinID()
  end
  local skin_cfg = self:GetSkinConfig(skin_id)
  return skin_cfg and skin_cfg.SkinDesc or nil
end

function CharacterData:GetSkinUnlockItemID(skin_id)
  local skin_cfg = self:GetSkinConfig(skin_id)
  return skin_cfg and skin_cfg.UnlockItemID or nil
end

function CharacterData:GetClientAssetPath(field_name)
  return CharacterData.GetClientAssetPathFromConfig(self:GetClientConfig(), field_name)
end

function CharacterData:GetSkinAssetPath(field_name, skin_id)
  local skin_cfg = self:GetSkinConfig(skin_id)
  local has_skin_asset, skin_asset_path = CharacterData.GetSkinAssetPathFromConfig(skin_cfg, field_name)
  if has_skin_asset then
    return skin_asset_path
  end
  return self:GetClientAssetPath(field_name)
end

function CharacterData:GetHeadIcon(skin_id)
  return self:GetSkinAssetPath("HeadIcon", skin_id)
end

function CharacterData:GetCardIcon(skin_id)
  return self:GetSkinAssetPath("CardIcon", skin_id)
end

function CharacterData:GetCardLargeIcon(skin_id)
  return self:GetSkinAssetPath("CardLargeIcon", skin_id)
end

function CharacterData:GetTeamHeadIcon(skin_id)
  return self:GetSkinAssetPath("TeamHeadIcon", skin_id)
end

function CharacterData:GetCharacterImg(skin_id)
  return self:GetSkinAssetPath("CharacterImg", skin_id)
end

function CharacterData:GetCharacterTrialImg(skin_id)
  return self:GetSkinAssetPath("CharacterTrialImg", skin_id)
end

function CharacterData:GetAcquireMoviePath(skin_id)
  local skin_cfg = self:GetSkinConfig(skin_id)
  local asset_name = skin_cfg and skin_cfg.AcquireMoviePath or nil
  if type(asset_name) ~= "string" or "" == asset_name then
    return CharacterData.GetClientAcquireMoviePathFromConfig(self:GetClientConfig())
  end
  return CharacterData._GetAcquireMoviePath(asset_name)
end

function CharacterData:GetPortraitImgPath(skin_id)
  return self:GetSkinAssetPath("PortraitImgPath", skin_id)
end

function CharacterData:IsMainCharacter()
  return self.character_id == CharacterData.MAIN_CHARACTER_ID_MALE or self.character_id == CharacterData.MAIN_CHARACTER_ID_FEMALE
end

function CharacterData:SetAttributeDataMap(attribute_data_map)
  self.attribute_data_map = attribute_data_map or EMPTY_TABLE
  self:_ClearConstSelf()
end

function CharacterData:GetNameForLog()
  local client_cfg = self:GetClientConfig()
  return string.format("%s(%s)", nil ~= client_cfg and _SP.MultiLanguageManager:GetLanguageTransData(client_cfg.Name) or string.format("Character_%s", self.character_id), tostring(self.inst_id))
end

return CharacterData
