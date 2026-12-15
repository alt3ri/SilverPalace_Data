local lt_HD_HomeDecorationConfigData = {}
lt_HD_HomeDecorationConfigData.__index = lt_HD_HomeDecorationConfigData

function lt_HD_HomeDecorationConfigData:New(DataManager, Config, ActorManager)
  return setmetatable({
    DataManager = DataManager,
    Config = Config,
    TableType = DataManager.DBConfig.TableType,
    ActorManager = ActorManager
  }, lt_HD_HomeDecorationConfigData)
end

function lt_HD_HomeDecorationConfigData:GetHomeDecorationMapConfigByID(ConfigID)
  ConfigID = tonumber(ConfigID)
  if nil == ConfigID or ConfigID <= 0 then
    return nil
  end
  local MapConfigTable = self.DataManager:GetTable(self.TableType.P_HomeDecorationMapTable)
  if nil == MapConfigTable then
    return nil
  end
  return self:GetTableRow(self.TableType.P_HomeDecorationMapTable, ConfigID)
end

function lt_HD_HomeDecorationConfigData:GetHomeDecorationMapConfigsByMapID(MapID)
  MapID = tonumber(MapID)
  if nil == MapID or MapID <= 0 then
    return {}
  end
  local MapConfigTable = self.DataManager:GetTable(self.TableType.P_HomeDecorationMapTable)
  if nil == MapConfigTable then
    return {}
  end
  local MapConfigs = {}
  for Key, Row in pairs(MapConfigTable) do
    if nil ~= Row and tonumber(Row.MapId) == MapID then
      local ConfigID = tonumber(Row.ID) or tonumber(Key)
      if nil ~= ConfigID then
        MapConfigs[#MapConfigs + 1] = Row
      end
    end
  end
  table.sort(MapConfigs, function(A, B)
    return (tonumber(A.ID) or 0) < (tonumber(B.ID) or 0)
  end)
  return MapConfigs
end

function lt_HD_HomeDecorationConfigData:GetDefaultHomeDecorationMapConfig(MapID)
  local MapConfigs = self:GetHomeDecorationMapConfigsByMapID(MapID)
  return MapConfigs[1]
end

function lt_HD_HomeDecorationConfigData:GetHomeDecorationMapConfig(MapID, ConfigID)
  MapID = tonumber(MapID)
  ConfigID = tonumber(ConfigID)
  if nil ~= ConfigID then
    local MapConfig = self:GetHomeDecorationMapConfigByID(ConfigID)
    if nil ~= MapConfig and tonumber(MapConfig.MapId) == MapID then
      return MapConfig
    end
    return nil
  end
  return self:GetDefaultHomeDecorationMapConfig(MapID)
end

function lt_HD_HomeDecorationConfigData:GetHomeDecorationSlotConfig(SlotID)
  return self:GetTableRow(self.TableType.P_HomeDecorationSlotTable, SlotID)
end

function lt_HD_HomeDecorationConfigData:GetHomeDecorationItemConfig(DecorationItemID)
  local ItemConfig = self:GetTableRow(self.TableType.P_HomeDecorationItemTable, DecorationItemID)
  if nil == ItemConfig then
    return nil
  end
  return ItemConfig
end

function lt_HD_HomeDecorationConfigData:ResolveAttachmentActorClassPath(DecorationItemID)
  local ItemConfig = self:GetHomeDecorationItemConfig(DecorationItemID)
  if nil == ItemConfig or self:IsHardDecorationItem(ItemConfig) then
    return nil
  end
  local SoftConfigID = tonumber(ItemConfig.SourceConfigID)
  if nil == SoftConfigID or SoftConfigID <= 0 then
    return nil
  end
  local SoftConfig = self:GetHomeDecorationSoftConfig(SoftConfigID)
  local EntryID = SoftConfig and tonumber(SoftConfig.EntryID)
  if nil == EntryID or EntryID <= 0 then
    return nil
  end
  local EntryConfig = self:GetTableRow(self.TableType.C_InteractingObjectEntryTable, EntryID)
  local ActorConfig = EntryConfig and self:GetTableRow(self.TableType.C_InteractingActorTypeTable, EntryConfig.InteractingActorTypeID)
  return ActorConfig and type(ActorConfig.TargetActorPath) == "string" and ActorConfig.TargetActorPath ~= "" and ActorConfig.TargetActorPath or nil
end

function lt_HD_HomeDecorationConfigData:ResolveContainerSlotIndex(ContainerSlotID)
  local ContainerSlot = self:GetTableRow(self.TableType.P_HomeDecorationContainerSlot, ContainerSlotID)
  return ContainerSlot and tonumber(ContainerSlot.SlotIndex) or nil
end

function lt_HD_HomeDecorationConfigData:GetHomeDecorationSoftConfig(SoftConfigID)
  SoftConfigID = tonumber(SoftConfigID)
  if nil == SoftConfigID or SoftConfigID <= 0 then
    return nil
  end
  return self:GetTableRow(self.TableType.C_HomeDecorationSoftTable, SoftConfigID)
end

function lt_HD_HomeDecorationConfigData:ResolveSoftConfigByDecorationItem(DecorationItemID)
  local ItemConfig = self:GetHomeDecorationItemConfig(DecorationItemID)
  if nil == ItemConfig or nil == ItemConfig.SourceConfigID or ItemConfig.SourceConfigID <= 0 then
    return nil
  end
  if self:IsHardDecorationItem(ItemConfig) then
    return nil
  end
  return self:GetHomeDecorationSoftConfig(ItemConfig.SourceConfigID)
end

function lt_HD_HomeDecorationConfigData:ResolveAffinityActorBySkinID(SkinID)
  SkinID = tonumber(SkinID)
  if nil == SkinID or SkinID <= 0 then
    return nil, nil
  end
  local CharacterSkinDataRow = self:GetTableRow(self.TableType.P_CharacterSkinTable, SkinID)
  local CharacterID = CharacterSkinDataRow and tonumber(CharacterSkinDataRow.CharacterID) or nil
  local PlotActorID = CharacterSkinDataRow and tonumber(CharacterSkinDataRow.AffinityPlotID) or nil
  if nil == CharacterID or nil == PlotActorID or PlotActorID <= 0 then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveAffinityActorBySkinID  skin row is invalid, SkinID=%s, CharacterID=%s, PlotActorID=%s", tostring(SkinID), tostring(CharacterID), tostring(PlotActorID)))
    return nil, nil
  end
  local AffinityCharacterDataRow = self:GetTableRow(self.TableType.C_AffinityCharacterBaseInfo, CharacterID)
  local InteractID = AffinityCharacterDataRow and tonumber(AffinityCharacterDataRow.InteractID) or nil
  if nil == InteractID or InteractID <= 0 then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveAffinityActorBySkinID  affinity InteractID is invalid, SkinID=%s, CharacterID=%s, InteractID=%s", tostring(SkinID), tostring(CharacterID), tostring(InteractID)))
    return nil, nil
  end
  return InteractID, PlotActorID
end

function lt_HD_HomeDecorationConfigData:BuildIDSet(RawIDs)
  local IDSet = {}
  if type(RawIDs) == "string" then
    for ID in string.gmatch(RawIDs, "[^#,%s]+") do
      local CharacterID = tonumber(ID)
      if nil ~= CharacterID and CharacterID > 0 then
        IDSet[CharacterID] = true
      end
    end
  elseif type(RawIDs) == "table" then
    for _, ID in pairs(RawIDs) do
      local CharacterID = tonumber(ID)
      if nil ~= CharacterID and CharacterID > 0 then
        IDSet[CharacterID] = true
      end
    end
  end
  return IDSet
end

function lt_HD_HomeDecorationConfigData:ResolveDecorationItemSpawnData(DecorationItemID)
  local ItemConfig = self:GetHomeDecorationItemConfig(DecorationItemID)
  if nil == ItemConfig or ItemConfig.ID ~= DecorationItemID then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveDecorationItemSpawnData, P_HomeDecorationItemTable row is missing, DecorationItemID=%s", tostring(DecorationItemID)))
    return nil
  end
  local SpawnRoute = self.Config:ResolveSpawnRoute(ItemConfig.MountType)
  if SpawnRoute == self.Config.SpawnRoute.Invalid then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveDecorationItemSpawnData, invalid MountType=%s, DecorationItemID=%s", tostring(ItemConfig.MountType), tostring(DecorationItemID)))
    return nil
  end
  local bHard = SpawnRoute == self.Config.SpawnRoute.Hard
  if not bHard and (nil == ItemConfig.SourceConfigID or ItemConfig.SourceConfigID <= 0) then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveDecorationItemSpawnData, invalid SourceConfigID, DecorationItemID=%s, SourceConfigID=%s", tostring(DecorationItemID), tostring(ItemConfig.SourceConfigID)))
    return nil
  end
  local SpawnSpec = {
    DecorationItemID = DecorationItemID,
    SourceConfigID = ItemConfig.SourceConfigID,
    SpawnRoute = SpawnRoute,
    SizeType = ItemConfig.SizeType,
    MountType = ItemConfig.MountType,
    EntryID = nil
  }
  if SpawnRoute == self.Config.SpawnRoute.Hard then
    local Actor = self.ActorManager and self.ActorManager:GetHardDecorationActor(tonumber(ItemConfig.MountType)) or nil
    if nil == Actor or nil == Actor.ID or nil == tonumber(Actor.ID) or tonumber(Actor.ID) <= 0 then
      _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveDecorationItemSpawnData, preplaced hard actor is missing, DecorationItemID=%s, MountType=%s", tostring(DecorationItemID), tostring(ItemConfig.MountType)))
      return nil
    end
    SpawnSpec.SourceConfigID = tonumber(Actor.ID)
  elseif SpawnRoute == self.Config.SpawnRoute.Soft then
    local SourceConfig = self:GetTableRow(self.TableType.C_HomeDecorationSoftTable, ItemConfig.SourceConfigID)
    if nil == SourceConfig or nil == SourceConfig.EntryID or SourceConfig.EntryID <= 0 then
      _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveDecorationItemSpawnData, C_HomeDecorationSoftTable row/EntryID is missing, DecorationItemID=%s, SourceConfigID=%s", tostring(DecorationItemID), tostring(ItemConfig.SourceConfigID)))
      return nil
    end
    SpawnSpec.EntryID = SourceConfig.EntryID
  else
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveDecorationItemSpawnData, unsupported SpawnRoute=%s, DecorationItemID=%s", tostring(SpawnRoute), tostring(DecorationItemID)))
    return nil
  end
  return SpawnSpec
end

function lt_HD_HomeDecorationConfigData:IsHardDecorationItem(ItemConfig)
  return self.Config:ResolveSpawnRoute(ItemConfig.MountType) == self.Config.SpawnRoute.Hard
end

function lt_HD_HomeDecorationConfigData:ResolveItemTextureData(DecorationItemID)
  local ItemConfig = self:GetHomeDecorationItemConfig(DecorationItemID)
  if nil == ItemConfig then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveItemTextureData, item config missing, DecorationItemID=%s", tostring(DecorationItemID)))
    return nil, {}, {}
  end
  local SlotNames = ItemConfig.MaterialSlotNames or {}
  if 0 == #SlotNames then
    return ItemConfig, {}, {}
  end
  if not self:IsHardDecorationItem(ItemConfig) then
    return ItemConfig, {}, {}
  end
  local TextureConfigIDs = ItemConfig.TextureConfigIDs or {}
  if #TextureConfigIDs > #SlotNames then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveItemTextureData, slot/config count mismatch, DecorationItemID=%s, SlotCount=%s, ConfigCount=%s", tostring(DecorationItemID), tostring(#SlotNames), tostring(#TextureConfigIDs)))
    return nil, {}, {}
  end
  local ConfigTable = self.TableType.C_HDTextureConfigTable
  local TextureConfigs = {}
  local TexturePaths = {}
  local TexturePathSet = {}
  for Index, TextureConfigID in ipairs(TextureConfigIDs) do
    local TextureConfigIDNumber = tonumber(TextureConfigID)
    if nil ~= TextureConfigIDNumber and TextureConfigIDNumber > 0 then
      local TextureConfig = self:GetTableRow(ConfigTable, TextureConfigIDNumber)
      if nil == TextureConfig then
        _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveItemTextureData, texture config missing, DecorationItemID=%s, TextureConfigID=%s", tostring(DecorationItemID), tostring(TextureConfigIDNumber)))
        return nil, {}, {}
      end
      local Resolved = {}
      for Key, Value in pairs(TextureConfig) do
        Resolved[Key] = Value
      end
      Resolved.MaterialSlotName = SlotNames[Index]
      if nil == TextureConfig.BaseMap or TextureConfig.BaseMap == "" or nil == TextureConfig.NRM or "" == TextureConfig.NRM then
        _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveItemTextureData, hard texture paths invalid, DecorationItemID=%s, TextureConfigID=%s", tostring(DecorationItemID), tostring(TextureConfigIDNumber)))
        return nil, {}, {}
      end
      self:AddUniquePath(TextureConfig.BaseMap, TexturePaths, TexturePathSet)
      self:AddUniquePath(TextureConfig.NRM, TexturePaths, TexturePathSet)
      table.insert(TextureConfigs, Resolved)
    end
  end
  return ItemConfig, TextureConfigs, TexturePaths
end

function lt_HD_HomeDecorationConfigData:ResolveItemColorData(DecorationItemID)
  local ItemConfig = self:GetHomeDecorationItemConfig(DecorationItemID)
  if nil == ItemConfig then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveItemColorData, item config missing, DecorationItemID=%s", tostring(DecorationItemID)))
    return nil, {}
  end
  local SlotNames = ItemConfig.MaterialSlotNames or {}
  local ColorConfigIDs = ItemConfig.ColorConfigIDs or {}
  if 0 == #SlotNames then
    return ItemConfig, {}
  end
  if #ColorConfigIDs > #SlotNames then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveItemColorData, slot/config count mismatch, DecorationItemID=%s, SlotCount=%s, ConfigCount=%s", tostring(DecorationItemID), tostring(#SlotNames), tostring(#ColorConfigIDs)))
    return nil, {}
  end
  local bHard = self:IsHardDecorationItem(ItemConfig)
  local ConfigTable = bHard and self.TableType.C_HDColorConfigTable or self.TableType.C_SDColorConfigTable
  local ColorConfigs = {}
  for Index, ColorConfigID in ipairs(ColorConfigIDs) do
    local ColorConfigIDNumber = tonumber(ColorConfigID)
    if nil ~= ColorConfigIDNumber and ColorConfigIDNumber > 0 then
      local ColorConfig = self:GetTableRow(ConfigTable, ColorConfigIDNumber)
      if nil == ColorConfig then
        _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveItemColorData, color config missing, DecorationItemID=%s, ColorConfigID=%s", tostring(DecorationItemID), tostring(ColorConfigIDNumber)))
        return nil, {}
      end
      if bHard then
        if nil == ColorConfig.ColorA or nil == ColorConfig.ColorB or type(ColorConfig.ChangeColorType) ~= "number" then
          _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveItemColorData, hard color config invalid, DecorationItemID=%s, ColorConfigID=%s", tostring(DecorationItemID), tostring(ColorConfigIDNumber)))
          return nil, {}
        end
      elseif nil == ColorConfig.ColorR or nil == ColorConfig.ColorG or nil == ColorConfig.ColorB or nil == ColorConfig.ColorA then
        _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_HomeDecorationConfigData=>ResolveItemColorData, soft color config invalid, DecorationItemID=%s, ColorConfigID=%s", tostring(DecorationItemID), tostring(ColorConfigIDNumber)))
        return nil, {}
      end
      local Resolved = {}
      for Key, Value in pairs(ColorConfig) do
        Resolved[Key] = Value
      end
      Resolved.MaterialSlotName = SlotNames[Index]
      Resolved.ConfigID = ColorConfigIDNumber
      table.insert(ColorConfigs, Resolved)
    end
  end
  return ItemConfig, ColorConfigs
end

function lt_HD_HomeDecorationConfigData:BuildSoftDecorationSnapshot(DecorationItemID)
  local SpawnSpec = self:ResolveDecorationItemSpawnData(DecorationItemID)
  if nil == SpawnSpec then
    return nil
  end
  if SpawnSpec.SpawnRoute ~= self.Config.SpawnRoute.Soft then
    return nil
  end
  local SourceConfig = self:GetHomeDecorationSoftConfig(SpawnSpec.SourceConfigID)
  if nil == SourceConfig then
    return nil
  end
  local TextureItemConfig, TextureConfigs, TexturePaths = self:ResolveItemTextureData(DecorationItemID)
  if nil == TextureItemConfig then
    return nil
  end
  local ColorItemConfig, ColorConfigs = self:ResolveItemColorData(DecorationItemID)
  if nil == ColorItemConfig then
    return nil
  end
  return {
    DecorationItemID = SpawnSpec.DecorationItemID,
    SourceConfigID = SpawnSpec.SourceConfigID,
    SpawnRoute = SpawnSpec.SpawnRoute,
    SizeType = SpawnSpec.SizeType,
    MountType = SpawnSpec.MountType,
    EntryID = SpawnSpec.EntryID,
    InteractionTriggerState = tonumber(SourceConfig.InteractionTriggerState) or -1,
    InteractionActionType = SourceConfig.InteractionActionType,
    InteractionActionParam1 = SourceConfig.InteractionActionParam1,
    TextureConfigs = TextureConfigs,
    TexturePaths = TexturePaths,
    ColorConfigs = ColorConfigs,
    InteractionAllowCharacterIDSet = self:BuildIDSet(SourceConfig.InteractionAllowCharacterIDs),
    InteractionForbiddenCharacterIDSet = self:BuildIDSet(SourceConfig.InteractionForbiddenCharacterIDs)
  }
end

function lt_HD_HomeDecorationConfigData:BuildHardDecorationSnapshot(DecorationItemID)
  local SpawnSpec = self:ResolveDecorationItemSpawnData(DecorationItemID)
  if nil == SpawnSpec or SpawnSpec.SpawnRoute ~= self.Config.SpawnRoute.Hard then
    return nil
  end
  local MaterialConfig = self:GetHardMaterialConfig(DecorationItemID, SpawnSpec.SourceConfigID)
  if nil == MaterialConfig then
    _SP.Logger.LogError(string.format("[HomeDecoration] missing hard material config, GroupID=%s, SourceConfigID=%s", tostring(DecorationItemID), tostring(SpawnSpec.SourceConfigID)))
    return nil
  end
  local SlotNames = MaterialConfig.MaterialSlotNames or {}
  local TextureIDs = MaterialConfig.TextureConfigIDs or {}
  local ColorIDs = MaterialConfig.ColorConfigIDs or {}
  if #SlotNames ~= #TextureIDs or #SlotNames ~= #ColorIDs then
    _SP.Logger.LogError(string.format("[HomeDecoration] hard material array mismatch, GroupID=%s, SourceConfigID=%s", tostring(DecorationItemID), tostring(SpawnSpec.SourceConfigID)))
    return nil
  end
  local TextureConfigs, ColorConfigs, TexturePaths, TexturePathSet = {}, {}, {}, {}
  local SlotNameSet = {}
  for Index, SlotName in ipairs(SlotNames) do
    if "string" ~= type(SlotName) or "" == SlotName or SlotNameSet[SlotName] then
      _SP.Logger.LogError(string.format("[HomeDecoration] invalid hard material slot, GroupID=%s, SourceConfigID=%s, Slot=%s", tostring(DecorationItemID), tostring(SpawnSpec.SourceConfigID), tostring(SlotName)))
      return nil
    end
    SlotNameSet[SlotName] = true
    local TextureID = tonumber(TextureIDs[Index]) or 0
    local ColorID = tonumber(ColorIDs[Index]) or 0
    if TextureID > 0 then
      local Config = self:GetTableRow(self.TableType.C_HDTextureConfigTable, TextureID)
      if nil == Config or "string" ~= type(Config.BaseMap) or "string" ~= type(Config.NRM) or "" == Config.BaseMap or "" == Config.NRM then
        _SP.Logger.LogError(string.format("[HomeDecoration] invalid hard texture config, GroupID=%s, SourceConfigID=%s, Slot=%s, TextureConfigID=%s", tostring(DecorationItemID), tostring(SpawnSpec.SourceConfigID), tostring(SlotName), tostring(TextureID)))
        return nil
      end
      local Resolved = {}
      for Key, Value in pairs(Config) do
        Resolved[Key] = Value
      end
      Resolved.MaterialSlotName = SlotName
      table.insert(TextureConfigs, Resolved)
      if not TexturePathSet[Config.BaseMap] then
        TexturePathSet[Config.BaseMap] = true
        table.insert(TexturePaths, Config.BaseMap)
      end
      if not TexturePathSet[Config.NRM] then
        TexturePathSet[Config.NRM] = true
        table.insert(TexturePaths, Config.NRM)
      end
    end
    if ColorID > 0 then
      local Config = self:GetTableRow(self.TableType.C_HDColorConfigTable, ColorID)
      if nil == Config or nil == Config.ColorA or nil == Config.ColorB or type(Config.ChangeColorType) ~= "number" then
        _SP.Logger.LogError(string.format("[HomeDecoration] invalid hard color config, GroupID=%s, SourceConfigID=%s, Slot=%s, ColorConfigID=%s", tostring(DecorationItemID), tostring(SpawnSpec.SourceConfigID), tostring(SlotName), tostring(ColorID)))
        return nil
      end
      local Resolved = {}
      for Key, Value in pairs(Config) do
        Resolved[Key] = Value
      end
      Resolved.MaterialSlotName = SlotName
      Resolved.ConfigID = ColorID
      table.insert(ColorConfigs, Resolved)
    end
  end
  return {
    DecorationItemID = SpawnSpec.DecorationItemID,
    SourceConfigID = SpawnSpec.SourceConfigID,
    SpawnRoute = SpawnSpec.SpawnRoute,
    SizeType = SpawnSpec.SizeType,
    MountType = SpawnSpec.MountType,
    TextureConfigs = TextureConfigs,
    TexturePaths = TexturePaths,
    ColorConfigs = ColorConfigs
  }
end

function lt_HD_HomeDecorationConfigData:GetTableRow(TableType, ID)
  if nil == TableType or nil == ID then
    return nil
  end
  self.TableIndexByID = self.TableIndexByID or {}
  local IndexByID = self.TableIndexByID[TableType]
  if nil == IndexByID then
    local ConfigTable = self.DataManager:GetTable(TableType)
    if nil == ConfigTable then
      return nil
    end
    IndexByID = {}
    for Index, Row in pairs(ConfigTable) do
      IndexByID[Row.ID] = Index
    end
    self.TableIndexByID[TableType] = IndexByID
  end
  local Index = IndexByID[ID]
  if nil == Index then
    return nil
  end
  return self.DataManager:GetTableRowByID(TableType, Index)
end

function lt_HD_HomeDecorationConfigData:GetHardMaterialConfig(GroupID, SourceConfigID)
  local Table = self.DataManager:GetTable(self.TableType.C_HDHomeDecorationMaterial)
  if nil == Table then
    return nil
  end
  local MatchedRow
  for _, Row in pairs(Table) do
    if tonumber(Row.GroupID) == tonumber(GroupID) and tonumber(Row.SourceConfigID) == tonumber(SourceConfigID) then
      if nil ~= MatchedRow then
        _SP.Logger.LogError(string.format("[HomeDecoration] duplicate hard material config, GroupID=%s, SourceConfigID=%s", tostring(GroupID), tostring(SourceConfigID)))
        return nil
      end
      MatchedRow = Row
    end
  end
  return MatchedRow
end

function lt_HD_HomeDecorationConfigData:AddUniquePath(Path, Paths, PathSet)
  if PathSet[Path] then
    return
  end
  PathSet[Path] = true
  table.insert(Paths, Path)
end

return lt_HD_HomeDecorationConfigData
