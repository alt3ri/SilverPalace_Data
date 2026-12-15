local UIIconManager = {}
local CHARACTER_CLIENT_ASSET_GETTER_MAP = {
  HeadIcon = "GetCharacterHeadIconFromTable",
  TeamHeadIcon = "GetCharacterTeamHeadIconFromTable",
  CardIcon = "GetCharacterCardIconFromTable",
  CharacterTrialImg = "GetCharacterTrialImgFromTable",
  CardLargeIcon = "GetCharacterCardLargeIconFromTable"
}

function UIIconManager:Initialize()
  self.itemBgData = {}
  local itemBGTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemBgIconTable)
  for k, v in pairs(itemBGTable) do
    self.itemBgData[v.ItemBgType] = {
      IconPath = v.IconPath,
      IconName = v.IconName
    }
  end
  self.DelegateID = 1
  self.InfoList = {}
  self.RequestTable = {}
  self.RequestID2ImagePath = {}
  self.RequestPool = _SP.BaseType.SimpleObjectPool:new({})
  self.RequestPool:Prepare(20)
  self.ImageInfoMap = {}
end

function UIIconManager:OnGetItemBgPath(sizeType, Rare)
  if self.itemBgData == nil or 0 == _SP.SPUtil.CountTableNum(self.itemBgData) then
    _SP.Logger.LogWarn(string.format("UIManager:OnGetItemBgPath self.itemBgData is nil "))
    return nil
  end
  local iconPath = self.itemBgData[sizeType].IconPath .. self.itemBgData[sizeType].IconName .. tostring(Rare) .. "." .. self.itemBgData[sizeType].IconName .. tostring(Rare)
  return iconPath
end

function UIIconManager:GetCharacterHeadIcon(roleId)
  return self:_GetCharacterClientAssetPath(roleId, "HeadIcon")
end

function UIIconManager:GetCharacterTeamHeadIcon(roleId)
  return self:_GetCharacterClientAssetPath(roleId, "TeamHeadIcon")
end

function UIIconManager:GetCharacterCardIcon(roleId)
  return self:_GetCharacterClientAssetPath(roleId, "CardIcon")
end

function UIIconManager:GetCharacterTrialImg(roleId)
  return self:_GetCharacterClientAssetPath(roleId, "CharacterTrialImg")
end

function UIIconManager:GetCharacterCardLargeIcon(roleId)
  return self:_GetCharacterClientAssetPath(roleId, "CardLargeIcon")
end

function UIIconManager:GetWantedPosterGemImagePath(GemID)
  if not GemID then
    _SP.Logger.LogWarn("UIIconManager:GetWantedPosterGemImagePath GemID is nil")
    return
  end
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
  if not Config then
    _SP.Logger.LogCfgError("P_WPGem", GemID, nil, "UIIconManager:GetWantedPosterGemImagePath P_WPGem Config is nil, GemID=%s", tostring(GemID))
    return
  end
  return Config.GemIcon
end

function UIIconManager:LoadSilverCreatureIcon(RaceId, LuaObject, Callback, ...)
  local TableType = _SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable
  if not TableType then
    return
  end
  local TableData = _SP.DataManager:GetTable(TableType)
  if TableData and TableData[RaceId] then
    return self:AsyncLoadImageFromPath(TableData[RaceId].IconPath, LuaObject, Callback, ...)
  end
end

function UIIconManager:LoadSilverCreatureModel(RaceId, LuaObject, Callback, ...)
  local TableType = _SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable
  if not TableType then
    return
  end
  local TableData = _SP.DataManager:GetTable(TableType)
  if TableData and TableData[RaceId] then
    return self:AsyncLoadImageFromPath(TableData[RaceId].ModelPath, LuaObject, Callback, ...)
  end
end

function UIIconManager:LoadItemIcon(RaceId, LuaObject, Callback, ...)
  local ItemTableReader = _SP.ModuleManager.CurrentModule ~= nil and _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader or nil
  local ItemInfo_C = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(RaceId) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, RaceId)
  local IconPath = ItemInfo_C.Icon
  self:AsyncLoadImageFromPath(IconPath, LuaObject, Callback, ...)
end

function UIIconManager:LoadCharacterHeadIcon(RaceId, LuaObject, Callback, ...)
  local HeadIcon = self:GetCharacterHeadIcon(RaceId)
  self:AsyncLoadImageFromPath(HeadIcon, LuaObject, Callback, ...)
end

function UIIconManager:LoadCharacterTeamHeadIcon(RaceId, LuaObject, Callback, ...)
  local HeadIcon = self:GetCharacterTeamHeadIcon(RaceId)
  self:AsyncLoadImageFromPath(HeadIcon, LuaObject, Callback, ...)
end

function UIIconManager:LoadCharacterCardIcon(RaceId, LuaObject, Callback, ...)
  local CardIcon = self:GetCharacterCardIcon(RaceId)
  if CardIcon then
    self:AsyncLoadImageFromPath(CardIcon, LuaObject, Callback, ...)
  end
end

function UIIconManager:LoadCharacterTrialImg(RaceId, LuaObject, Callback, ...)
  local TrialImg = self:GetCharacterTrialImg(RaceId)
  if TrialImg then
    self:AsyncLoadImageFromPath(TrialImg, LuaObject, Callback, ...)
  end
end

function UIIconManager:SetPortraitSlotPosition(BasePositionCache, ShadowWidget, RoleWidget, PortraitOffset)
  local OffsetVector = UE.FVector2D(tonumber(PortraitOffset and PortraitOffset.X) or 0, tonumber(PortraitOffset and PortraitOffset.Y) or 0)
  local bApplied = false
  local ShadowSlot = ShadowWidget and ShadowWidget.Slot
  if ShadowSlot then
    if not BasePositionCache.Shadow then
      BasePositionCache.Shadow = ShadowSlot:GetPosition()
    end
    ShadowSlot:SetPosition(BasePositionCache.Shadow + OffsetVector)
    bApplied = true
  end
  local RoleSlot = RoleWidget and RoleWidget.Slot
  if RoleSlot then
    if not BasePositionCache.Role then
      BasePositionCache.Role = RoleSlot:GetPosition()
    end
    RoleSlot:SetPosition(BasePositionCache.Role + OffsetVector)
    bApplied = true
  end
  if not bApplied then
    _SP.Logger.LogWarn("UIIconManager:SetPortraitSlotPosition() portrait slot is nil")
  end
end

function UIIconManager:LoadCharacterCardLargeIcon(RaceId, LuaObject, Callback, ...)
  local CardLargeIcon = self:GetCharacterCardLargeIcon(RaceId)
  if CardLargeIcon then
    self:AsyncLoadImageFromPath(CardLargeIcon, LuaObject, Callback, ...)
  end
end

function UIIconManager:LoadAttributeIcon(AttributeId, LuaObject, Callback, ...)
  local C_OutsideAttributeDisplayTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OutsideAttributeDisplayTable)
  if nil == C_OutsideAttributeDisplayTable then
    _SP.Logger.LogCfgError("C_OutsideAttributeDisplayTable", nil, nil, "UIIconManager:LoadAttributeIcon: C_OutsideAttributeDisplayTable row not found !")
    return
  end
  local AttributeIconPathBase = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_OutsideAttributeConstConfig, "AttributeIconPathBase")
  if type(AttributeIconPathBase) ~= "string" then
    _SP.Logger.LogCfgError("C_OutsideAttributeConstConfig", "AttributeIconPathBase", nil, "UIIconManager:LoadAttributeIcon: C_OutsideAttributeConstConfig key AttributeIconPathBase not found !")
    return
  end
  local attr_name = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.Attr_Enum, AttributeId)
  for _, row in pairs(C_OutsideAttributeDisplayTable) do
    if row.Attribute == attr_name then
      if "string" == type(row.Icon) then
        self:AsyncLoadImageFromPath(AttributeIconPathBase .. row.Icon .. "." .. row.Icon, LuaObject, Callback, ...)
      end
      break
    end
  end
end

function UIIconManager:LoadTaskTypeNavIcon(IconPath, LuaObject, Callback, ...)
  self:AsyncLoadImageFromPath(IconPath, LuaObject, Callback, ...)
end

function UIIconManager:LoadMonsterHeadIcon(MonsterArcheTypeID, LuaObject, Callback, ...)
  local MonsterInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable, MonsterArcheTypeID)
  if MonsterInfo and MonsterInfo.IconID then
    local HeadIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterIconTable, MonsterInfo.IconID)
    if HeadIconConfig and HeadIconConfig.IconPath then
      return self:AsyncLoadImageFromPath(HeadIconConfig.IconPath, LuaObject, Callback, ...)
    end
  end
end

function UIIconManager:LoadElementIcon(ElementType, LuaObject, Callback, ...)
  local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementType)
  if ElementInfo and ElementInfo.ElementIconColor then
    return self:AsyncLoadImageFromPath(ElementInfo.ElementIconColor, LuaObject, Callback, ...)
  end
end

function UIIconManager:SetImageByBlessMainIconID(UImage, BlessMainIconID, bMatchSize)
  if not UImage or not UImage.SetBrushFromTexture then
    return -1
  end
  local IconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessMainIconTable, BlessMainIconID)
  if IconConfig and IconConfig.IconPath then
    return self:SetImageTextureByIconPath(UImage, IconConfig.IconPath, bMatchSize)
  end
  return -1
end

function UIIconManager:SetImageByBlessSubIconID(UImage, BlessSubIconID, bMatchSize)
  if not UImage or not UImage.SetBrushFromTexture then
    return -1
  end
  local IconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessSubIconTable, BlessSubIconID)
  if IconConfig and IconConfig.IconPath then
    return self:SetImageTextureByIconPath(UImage, IconConfig.IconPath, bMatchSize)
  end
  return -1
end

function UIIconManager:SetImageByBondID(UImage, BondID, bMatchSize)
  if not UImage or not UImage.SetBrushFromTexture then
    return -1
  end
  local IconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BondIconTable, BondID)
  if IconConfig and IconConfig.IconPath then
    return self:SetImageTextureByIconPath(UImage, IconConfig.IconPath, bMatchSize)
  end
  return -1
end

function UIIconManager:SetSilverCreatureIconByeRaceID(UImage, RaceID, bMatchSize)
  local CreatureUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable, RaceID)
  if CreatureUIConfig and CreatureUIConfig.IconPath then
    return self:SetImageTextureByIconPath(UImage, CreatureUIConfig.IconPath, bMatchSize)
  end
  return -1
end

function UIIconManager:SetSilverCreatureModelByRaceID(UImage, RaceID, bMatchSize)
  local CreatureUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable, RaceID)
  if CreatureUIConfig and CreatureUIConfig.ModelPath then
    return self:SetImageTextureByIconPath(UImage, CreatureUIConfig.ModelPath, bMatchSize)
  end
  return -1
end

function UIIconManager:SetAttributeIconByAttributeID(UImage, AttributeID, bMatchSize)
  local C_OutsideAttributeDisplayTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OutsideAttributeDisplayTable)
  if nil == C_OutsideAttributeDisplayTable then
    _SP.Logger.LogCfgError("C_OutsideAttributeDisplayTable", nil, nil, "UIIconManager:LoadAttributeIcon: C_OutsideAttributeDisplayTable row not found !")
    return
  end
  local AttributeIconPathBase = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_OutsideAttributeConstConfig, "AttributeIconPathBase")
  if type(AttributeIconPathBase) ~= "string" then
    _SP.Logger.LogCfgError("C_OutsideAttributeConstConfig", "AttributeIconPathBase", nil, "UIIconManager:LoadAttributeIcon: C_OutsideAttributeConstConfig key AttributeIconPathBase not found !")
    return
  end
  local Config = C_OutsideAttributeDisplayTable[AttributeID]
  if Config and Config.Icon then
    local Path = AttributeIconPathBase .. Config.Icon .. "." .. Config.Icon
    return self:SetImageTextureByIconPath(UImage, Path, bMatchSize)
  end
end

function UIIconManager:SetItemRareBg(UImage, sizeType, Rare, bMatchSize)
  local IconPath = self:OnGetItemBgPath(sizeType, Rare)
  return self:SetImageTextureByIconPath(UImage, IconPath, bMatchSize)
end

function UIIconManager:SetRelicImageByRelicID(UImage, RelicID, bMatchSize)
  local RelicUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, RelicID)
  if RelicUIConfig and RelicUIConfig.IconPath then
    return self:SetImageTextureByIconPath(UImage, RelicUIConfig.IconPath, bMatchSize)
  end
  return -1
end

function UIIconManager:SetCreatureImageByCreatureID(UImage, CreatureID, bMatchSize)
  local CreatureConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable, CreatureID)
  if CreatureConfig and CreatureConfig.IconPath then
    return self:SetImageTextureByIconPath(UImage, CreatureConfig.IconPath, bMatchSize)
  end
  return -1
end

function UIIconManager:RecycleLoadInfo(Info)
  if not Info then
    return
  end
  local CallBackArgs = Info.CallBackArgs
  Info.LuaObject = nil
  Info.Callback = nil
  Info.ImagePath = nil
  Info.CallBackArgs = nil
  Info.AsyncLoadHandle = nil
  if CallBackArgs then
    self.RequestPool:PushObject(CallBackArgs)
  end
  self.RequestPool:PushObject(Info)
end

function UIIconManager:RecycleRequestInfo(Request)
  if not Request then
    return
  end
  local Args = Request.Args
  Request.LuaObject = nil
  Request.Callback = nil
  Request.ImagePath = nil
  Request.Args = nil
  if Args then
    self.RequestPool:PushObject(Args)
  end
  self.RequestPool:PushObject(Request)
end

function UIIconManager:ReleaseLoadHandle(DelegateID)
  if not DelegateID then
    return
  end
  local Info = self.InfoList[DelegateID]
  if Info then
    self.InfoList[DelegateID] = nil
    local AsyncLoadHandle = Info.AsyncLoadHandle
    if AsyncLoadHandle then
      _SP.LoadManager:ReleaseLoadHandle(AsyncLoadHandle)
    end
    self:RecycleLoadInfo(Info)
  end
  if self.ImageInfoMap[DelegateID] then
    self.ImageInfoMap[DelegateID] = nil
  end
end

function UIIconManager:RequestLoadImage(Widget, ImagePath, LuaObject, Callback, ...)
  local ImageRequestTable = self.RequestTable[ImagePath]
  if ImageRequestTable and ImageRequestTable[Widget] then
    return false
  else
    local bNoReq = not ImageRequestTable
    if bNoReq then
      ImageRequestTable = self.RequestPool:PopObject()
      self.RequestTable[ImagePath] = ImageRequestTable
    end
    local WidgetInfo = self.RequestPool:PopObject()
    WidgetInfo.LuaObject = LuaObject
    WidgetInfo.Callback = Callback
    WidgetInfo.ImagePath = ImagePath
    for i = 1, select("#", ...) do
      if not WidgetInfo.Args then
        WidgetInfo.Args = self.RequestPool:PopObject()
      end
      WidgetInfo.Args[i] = select(i, ...)
    end
    ImageRequestTable[Widget] = WidgetInfo
    if bNoReq then
      local AsyncLoadHandle = _SP.LoadManager:AsyncLoadAsset(ImagePath, self, self.OnRequestLoadedImage, {ImagePath}, "UIManager_RequestLoad")
      if nil == AsyncLoadHandle or AsyncLoadHandle <= 0 then
        ImageRequestTable[Widget] = nil
        self.RequestTable[ImagePath] = nil
        self:RecycleRequestInfo(WidgetInfo)
        self.RequestPool:PushObject(ImageRequestTable)
        return false
      end
      self.RequestID2ImagePath[AsyncLoadHandle] = ImagePath
      return true
    end
    return false
  end
end

function UIIconManager:_GetCharacterClientRow(roleId)
  local dbConfig = _SP.DataManager.DBConfig
  if not dbConfig then
    return nil
  end
  local tableType = dbConfig.TableType and dbConfig.TableType.C_CharacterClientTable
  if not tableType then
    return nil
  end
  local t = _SP.DataManager:GetTable(tableType)
  if not t then
    return nil
  end
  if t[roleId] then
    return t[roleId], roleId
  end
  return nil
end

function UIIconManager:_GetCharacterClientAssetPath(roleId, field_name)
  local row, character_id = self:_GetCharacterClientRow(roleId)
  if not row then
    return nil
  end
  local current_module = _SP.ModuleManager.CurrentModule
  local player_detail_data = nil ~= current_module and current_module:GetSubModule("PlayerDetailDataModule") or nil
  if nil == player_detail_data then
    return nil
  end
  local getter_name = CHARACTER_CLIENT_ASSET_GETTER_MAP[field_name]
  local getter = nil ~= getter_name and player_detail_data[getter_name] or nil
  return nil ~= getter and getter(player_detail_data, character_id) or nil
end

function UIIconManager:AsyncLoadImageFromPath(ImagePath, LuaObject, Callback, ...)
  local DelegateID = self.DelegateID
  self.DelegateID = self.DelegateID + 1
  local Info = self.RequestPool:PopObject()
  Info.LuaObject = LuaObject
  Info.Callback = Callback
  Info.ImagePath = ImagePath
  for i = 1, select("#", ...) do
    if not Info.CallBackArgs then
      Info.CallBackArgs = self.RequestPool:PopObject()
    end
    Info.CallBackArgs[i] = select(i, ...)
  end
  self.InfoList[DelegateID] = Info
  local TextureAsset = _SP.LoadManager:ResolveObject(ImagePath)
  if TextureAsset then
    self:OnLoadedImageFinish(1, TextureAsset, DelegateID, _SP.LoadManager.LoadError.Success, true)
  else
    local AsyncLoadHandle = _SP.LoadManager:AsyncLoadAsset(ImagePath, self, self.OnLoadedImageFinish, {DelegateID}, "UIManager")
    if nil == AsyncLoadHandle or AsyncLoadHandle <= 0 then
      _SP.Logger.LogWarn("UIIconManager:AsyncLoadImageFromPath load request failed, DelegateID=%s, ImagePath=%s", tostring(DelegateID), tostring(ImagePath))
      self.InfoList[DelegateID] = nil
      self.ImageInfoMap[DelegateID] = nil
      self:RecycleLoadInfo(Info)
      return -1
    end
    Info.AsyncLoadHandle = AsyncLoadHandle
  end
  return DelegateID
end

function UIIconManager:OnLoadedImageFinish(AsyncDelegateID, Image, DelegateID, ErrorCode, bSync)
  local Info = self.InfoList[DelegateID]
  if not Info then
    _SP.Logger.LogWarn("UIIconManager:OnLoadedImageFinish Info is nil, AsyncDelegateID=%s, DelegateID=%s", tostring(AsyncDelegateID), tostring(DelegateID))
    return
  end
  local AsyncLoadHandle = Info.AsyncLoadHandle
  self.InfoList[DelegateID] = nil
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIIconManager:OnLoadedImageFinish load failed, AsyncDelegateID=%s, DelegateID=%s, ImagePath=%s, ErrorCode=%s", tostring(AsyncDelegateID), tostring(DelegateID), tostring(Info and Info.ImagePath), tostring(ErrorCode))
  elseif nil == Image then
    _SP.Logger.LogError("UIIconManager:OnLoadedImageFinish Image is nil, AsyncDelegateID=%s, DelegateID=%s, ImagePath=%s", tostring(AsyncDelegateID), tostring(DelegateID), tostring(Info and Info.ImagePath))
  end
  if Info and Info.LuaObject and Info.Callback then
    if not Info.CallBackArgs then
      Info.Callback(Info.LuaObject, Image)
    else
      Info.Callback(Info.LuaObject, Image, table.unpack(Info.CallBackArgs))
    end
  end
  if AsyncLoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(AsyncLoadHandle)
  end
  self:RecycleLoadInfo(Info)
end

function UIIconManager:OnRequestLoadedImage(AsyncDelegateID, Image, ImagePath, ErrorCode)
  local ImageRequestTable = self.RequestTable[ImagePath]
  local bNeedReleaseHandle = self.RequestID2ImagePath[AsyncDelegateID] ~= nil
  if bNeedReleaseHandle then
    self.RequestID2ImagePath[AsyncDelegateID] = nil
  end
  if not ImageRequestTable then
    if bNeedReleaseHandle then
      _SP.LoadManager:ReleaseLoadHandle(AsyncDelegateID)
    end
    return
  end
  self.RequestTable[ImagePath] = nil
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("UIIconManager:OnRequestLoadedImage load failed, AsyncDelegateID=%s, ImagePath=%s, ErrorCode=%s", tostring(AsyncDelegateID), tostring(ImagePath), tostring(ErrorCode))
  elseif nil == Image then
    _SP.Logger.LogError("UIIconManager:OnRequestLoadedImage Image is nil, AsyncDelegateID=%s, ImagePath=%s", tostring(AsyncDelegateID), tostring(ImagePath))
  end
  for _, Request in pairs(ImageRequestTable) do
    if Request.LuaObject and Request.Callback then
      if Request.Args then
        Request.Callback(Request.LuaObject, Image, table.unpack(Request.Args))
      else
        Request.Callback(Request.LuaObject, Image)
      end
    end
    self:RecycleRequestInfo(Request)
  end
  self.RequestPool:PushObject(ImageRequestTable)
  if bNeedReleaseHandle then
    _SP.LoadManager:ReleaseLoadHandle(AsyncDelegateID)
  end
end

function UIIconManager:OnImageTextureLoaded(Texture, DelegateID)
  local ImageInfo = self.ImageInfoMap[DelegateID]
  if not ImageInfo then
    return
  end
  if ImageInfo.Image and ImageInfo.Image:IsValid() then
    ImageInfo.Image:SetBrushFromTexture(Texture, ImageInfo.bMatchSize)
  end
  self.ImageInfoMap[DelegateID] = nil
end

function UIIconManager:SetImageTextureByIconPath(UImage, ImagePath, bMatchSize)
  if not (UImage and UImage.SetBrushFromTexture) or not ImagePath then
    return -1
  end
  local CurDelegateID = self.DelegateID
  local ImageInfo = {
    Image = UImage,
    bMatchSize = bMatchSize or false
  }
  self.ImageInfoMap[CurDelegateID] = ImageInfo
  return self:AsyncLoadImageFromPath(ImagePath, self, self.OnImageTextureLoaded, CurDelegateID)
end

return UIIconManager
