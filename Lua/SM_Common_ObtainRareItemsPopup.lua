local SM_Common_ObtainRareItemsPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
local ObtainRareItemType = {
  Character = 1,
  Motive = 2,
  Skin = 3
}
SM_Common_ObtainRareItemsPopup.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ObtainRareItemsPopup/SMC_Common_ObtainRareItemsPopup"):New()
SM_Common_ObtainRareItemsPopup.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ObtainRareItemsPopup/SL_Common_ObtainRareItemsPopup"):New()

function SM_Common_ObtainRareItemsPopup:OnConstruct(MainModuleConfig)
  _SP.Logger.Log("[ObtainRareItems] SM_Common_ObtainRareItemsPopup:OnConstruct ")
  self.RareItemsSystem = self:GetRareItemsSystem()
  self.SequencePlayer = self:GetSequencePlayer()
  self._ObtainRareItemConfigMap = {}
end

function SM_Common_ObtainRareItemsPopup:OnInitialize(MainModuleConfig)
  self:_InitObtainRareItemConfigs()
end

function SM_Common_ObtainRareItemsPopup:OnUnInitialize()
  self._ObtainRareItemConfigMap = nil
end

function SM_Common_ObtainRareItemsPopup:_InitObtainRareItemConfigs()
  self._ObtainRareItemConfigMap = {}
  local ObtainRareItemConfigs = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ObtainRareItem)
  if not ObtainRareItemConfigs then
    _SP.Logger.LogCfgError("C_ObtainRareItem", nil, nil, "SM_Common_ObtainRareItemsPopup:_InitObtainRareItemConfigs C_ObtainRareItem is nil")
    return
  end
  for _, Config in pairs(ObtainRareItemConfigs) do
    local ItemType = tonumber(Config.Type)
    local Rare = tonumber(Config.Rare)
    local ItemReason = tonumber(Config.ItemReason)
    if ItemType and Rare and ItemReason then
      self._ObtainRareItemConfigMap[ItemType] = self._ObtainRareItemConfigMap[ItemType] or {}
      local TypeConfigMap = self._ObtainRareItemConfigMap[ItemType]
      TypeConfigMap[Rare] = TypeConfigMap[Rare] or {}
      local RareConfigMap = TypeConfigMap[Rare]
      local ExistingConfig = RareConfigMap[ItemReason]
      if ExistingConfig then
        _SP.Logger.LogCfgError("C_ObtainRareItem", Config.ID, nil, "SM_Common_ObtainRareItemsPopup:_InitObtainRareItemConfigs duplicate config Type:%s Rare:%s ItemReason:%s", tostring(ItemType), tostring(Rare), tostring(ItemReason))
        local ConfigID = tonumber(Config.ID) or math.huge
        local ExistingConfigID = tonumber(ExistingConfig.ID) or math.huge
        if ConfigID < ExistingConfigID then
          RareConfigMap[ItemReason] = Config
        end
      else
        RareConfigMap[ItemReason] = Config
      end
    else
      _SP.Logger.LogCfgError("C_ObtainRareItem", Config.ID, nil, "SM_Common_ObtainRareItemsPopup:_InitObtainRareItemConfigs invalid key Type:%s Rare:%s ItemReason:%s", tostring(Config.Type), tostring(Config.Rare), tostring(Config.ItemReason))
    end
  end
end

function SM_Common_ObtainRareItemsPopup:_GetObtainRareItemConfig(ItemType, Rare, ItemReason)
  local TypeConfigMap = self._ObtainRareItemConfigMap and self._ObtainRareItemConfigMap[ItemType]
  local RareConfigMap = TypeConfigMap and TypeConfigMap[Rare]
  if not RareConfigMap then
    return nil
  end
  return RareConfigMap[ItemReason] or RareConfigMap[0]
end

function SM_Common_ObtainRareItemsPopup:GetRareItemsSystem()
  return self:GetSubModuleSystem("RareItemsSystem")
end

function SM_Common_ObtainRareItemsPopup:GetSequencePlayer()
  return self:GetSubModuleSystem("SequencePlayer")
end

function SM_Common_ObtainRareItemsPopup:StartPreloadSequences(RareItemList)
  self.RareItemsSystem:StartPreloadSequences(RareItemList)
end

function SM_Common_ObtainRareItemsPopup:TryPlaySequence(character_id)
  return self.SequencePlayer:TryPlaySequence(character_id)
end

function SM_Common_ObtainRareItemsPopup:TryStopSequence()
  self.SequencePlayer:TryStopSequence()
end

function SM_Common_ObtainRareItemsPopup:ResetSequencePlayer()
  self.SequencePlayer:ResetSequencePlayer()
end

function SM_Common_ObtainRareItemsPopup:GetObtainRareItemPerformPolicy(PreciousAwardData)
  if not PreciousAwardData then
    _SP.Logger.LogError("SM_Common_ObtainRareItemsPopup:GetObtainRareItemPerformPolicy PreciousAwardData is nil")
    return false, false, false
  end
  local ItemType
  if PreciousAwardData.CharacterID and PreciousAwardData.CharacterID > 0 then
    ItemType = ObtainRareItemType.Character
  elseif PreciousAwardData.MotiveID and PreciousAwardData.MotiveID > 0 then
    ItemType = ObtainRareItemType.Motive
  elseif PreciousAwardData.SkinID and PreciousAwardData.SkinID > 0 then
    ItemType = ObtainRareItemType.Skin
  end
  local Rare = tonumber(PreciousAwardData.Rare)
  local ItemReason = tonumber(PreciousAwardData.Source) or 0
  if not ItemType or not Rare then
    _SP.Logger.LogError("SM_Common_ObtainRareItemsPopup:GetObtainRareItemPerformPolicy invalid item Type:%s Rare:%s ItemReason:%s", tostring(ItemType), tostring(Rare), tostring(ItemReason))
    return false, false, false
  end
  local Config = self:_GetObtainRareItemConfig(ItemType, Rare, ItemReason)
  if not Config then
    _SP.Logger.LogCfgError("C_ObtainRareItem", nil, nil, "SM_Common_ObtainRareItemsPopup:GetObtainRareItemPerformPolicy config not found Type:%s Rare:%s ItemReason:%s", tostring(ItemType), tostring(Rare), tostring(ItemReason))
    return false, false, false
  end
  if PreciousAwardData.IsNew == true then
    return 1 == tonumber(Config.PlayAcquireIfNew), 1 == tonumber(Config.CanSkipIfNew), true
  end
  return 1 == tonumber(Config.PlayAcquire), 1 == tonumber(Config.CanSkip), true
end

function SM_Common_ObtainRareItemsPopup:NotifyConsumeFinished()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    return
  end
  local activeType = PopupQueue:GetActiveFullScreenPopupType()
  if "ObtainRare" ~= activeType then
    _SP.Logger.LogFormat("[SM_Common_ObtainRareItemsPopup] NotifyConsumeFinished - active=%s not ObtainRareItems, skip", tostring(activeType))
    return
  end
  _SP.Logger.Log("[SM_Common_ObtainRareItemsPopup] NotifyConsumeFinished - notify PopupQueue ObtainRareItems closed")
  PopupQueue:NotifyFullScreenFinished(self)
end

return SM_Common_ObtainRareItemsPopup
