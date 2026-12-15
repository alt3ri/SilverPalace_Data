local s_CSM_CE_CEData = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingSystemBase")
local ENCHANT_SLOT_COUNT = 4

function s_CSM_CE_CEData:OnConstruct()
end

function s_CSM_CE_CEData:OnInitialize()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  self.EquipADDEvent = self.PlayerDetailDataModule:RegisterEquipmentAddDelegate(self, self.OnUpdataEquip)
  self.EquipRemoveEvent = self.PlayerDetailDataModule:RegisterEquipmentRemoveDelegate(self, self.OnUpdataEquip)
  self.OnEquipWear = self.PlayerDetailDataModule:RegisterEquipmentWearDelegate(self, self.OnSetEquipSuit)
  self.OnEquipUnWear = self.PlayerDetailDataModule:RegisterEquipmentUnWearDelegate(self, self.OnSetEquipSuit)
  self.curEquipUID = nil
  self.curEquipSlot = nil
  self.EquipList = {}
  self.EquipSlot = {}
  self.EquipSuitList = {}
  self.CharacterEquipData = {}
  self.MaterialCostList = {}
  self.AllMaterialEquipList = nil
  self.EquipSortRule = {}
  self.EquipCurSortIDMap = {}
  self.EquipListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.EquipRefineListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.EquipCostListVisChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.EnchantResultChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:OnUpdataEquip()
  self:OnSetEquipSortRule()
  self.EquipmentAttributeInitTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_EquipmentAttributeInitTable)
  self.EquipmentSuitTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_EquipmentSuitTable)
  self.IdentityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable)
  self.DelegateSelectCharacter = _SP.DeclarationUtil.LuaDelegate()
  self.EquipmentUid = nil
  self.FilterRareIndex = 1
  self.NextGrowthState = false
  self.EquipmentFilterContext = nil
  self.bDirectEnchant = false
  self.SelectCharacterID = nil
  self.bOpenEnchantSelect = false
  self.EnchantResultState = nil
end

function s_CSM_CE_CEData:OnUnInitialize()
  if self.EquipADDEvent then
    self.PlayerDetailDataModule:UnRegisterEquipmentAddDelegate(self.EquipADDEvent)
    self.EquipADDEvent = nil
  end
  if self.EquipRemoveEvent then
    self.PlayerDetailDataModule:UnRegisterEquipmentRemoveDelegate(self.EquipRemoveEvent)
    self.EquipRemoveEvent = nil
  end
  if self.OnEquipWear then
    self.PlayerDetailDataModule:UnRegisterEquipmentWearDelegate(self.OnEquipWear)
    self.OnEquipWear = nil
  end
  if self.OnEquipUnWear then
    self.PlayerDetailDataModule:UnRegisterEquipmentUnWearDelegate(self.OnEquipUnWear)
    self.OnEquipUnWear = nil
  end
  self.EquipmentUid = nil
  self.FilterRareIndex = 1
  self.NextGrowthState = false
  self.EquipmentFilterContext = nil
  self.EquipSortRule = nil
  self.EquipCurSortIDMap = nil
end

function s_CSM_CE_CEData:RegisterEquipmentChangedDelegate(lua_object, callback, ...)
  return self.EquipListChanged:Register(lua_object, callback, ...)
end

function s_CSM_CE_CEData:UnRegisterEquipmentChangedDelegate(bind_id)
  self.EquipListChanged:UnRegister(bind_id)
end

function s_CSM_CE_CEData:RegisterEquipRefineListChangedDelegate(lua_object, callback, ...)
  return self.EquipRefineListChanged:Register(lua_object, callback, ...)
end

function s_CSM_CE_CEData:UnRegisterEquipRefineListChangedDelegate(bind_id)
  self.EquipRefineListChanged:UnRegister(bind_id)
end

function s_CSM_CE_CEData:RegisterEquipCostListVisChangedDelegate(lua_object, callback, ...)
  return self.EquipCostListVisChanged:Register(lua_object, callback, ...)
end

function s_CSM_CE_CEData:UnRegisterEquipCostListVisChangedDelegate(bind_id)
  self.EquipCostListVisChanged:UnRegister(bind_id)
end

function s_CSM_CE_CEData:RegisterEnchantResultChangedDelegate(lua_object, callback, ...)
  return self.EnchantResultChanged:Register(lua_object, callback, ...)
end

function s_CSM_CE_CEData:UnRegisterEnchantResultChangedDelegate(bind_id)
  self.EnchantResultChanged:UnRegister(bind_id)
end

function s_CSM_CE_CEData:BroadcastEnchantResult(msg, IsConfirm)
  self.EnchantResultChanged:Broadcast(msg, IsConfirm)
end

function s_CSM_CE_CEData:OnGetIdentityData(IdentityID)
  if not IdentityID or 0 == IdentityID then
    _SP.Logger.LogError("s_CSM_CM_Data:OnGetIdentityData(): IdentityID is nil")
    return
  end
  return self.IdentityTable[IdentityID]
end

function s_CSM_CE_CEData:OnGetEquipOwnerID(EquipUID)
  local EquipData = self.PlayerDetailDataModule:GetEquipmentData(EquipUID)
  if not (EquipData and EquipData.OwnerUID) or 0 == EquipData.OwnerUID then
    return false
  end
  return EquipData.OwnerUID
end

function s_CSM_CE_CEData:OnSetEquipSortRule()
  local SortRuleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemSortRuleTable)
  if not SortRuleTable then
    return
  end
  self.EquipSortRule[1] = self:BuildSortRule(_SP.DataManager.DataEnumTypeConfig.FilterType.Equip, SortRuleTable)
  self.EquipSortRule[2] = self:BuildSortRule(_SP.DataManager.DataEnumTypeConfig.FilterType.MainEquip, SortRuleTable)
end

function s_CSM_CE_CEData:BuildSortRule(FilterType, SortRuleTable)
  local Result = {}
  local FilterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable, FilterType)
  if not FilterConfig or not FilterConfig.SortRule then
    return Result
  end
  for _, SortEnum in ipairs(FilterConfig.SortRule) do
    local Config = SortRuleTable[SortEnum]
    if Config then
      Result[#Result + 1] = {
        ID = Config.ID,
        Name = Config.SortName,
        ItemFilterSortType = Config.ItemFilterSortType
      }
    end
  end
  table.sort(Result, function(a, b)
    return a.ItemFilterSortType < b.ItemFilterSortType
  end)
  return Result
end

function s_CSM_CE_CEData:OnGetEquipSortRule(IsCore)
  return self.EquipSortRule[IsCore and 2 or 1]
end

function s_CSM_CE_CEData:OnGetEquipSortID(IsCore)
  local Index = IsCore and 2 or 1
  return self.EquipCurSortIDMap[Index] or self.EquipSortRule[Index][1].ID
end

function s_CSM_CE_CEData:OnSetEquipSortID(IsCore, SortID)
  self.EquipCurSortIDMap[IsCore and 2 or 1] = SortID
end

function s_CSM_CE_CEData:OnUpdataEquip()
  self.EquipList = self.PlayerDetailDataModule:GetEquipmentDataList()
  self:_SetSlotEquip()
  self.EquipListChanged:Broadcast()
end

function s_CSM_CE_CEData:OnGetEquipList()
  return self.EquipList
end

function s_CSM_CE_CEData:_SetSlotEquip()
end

function s_CSM_CE_CEData:OnGetEquipListBySlot(slot)
  if not slot then
    return nil
  end
  local EquipSlot = {}
  if _SP.SPUtil.CountTableNum(self.EquipList) > 0 then
    for _, v in pairs(self.EquipList) do
      if v.Slot == slot then
        table.insert(EquipSlot, v)
      end
    end
  end
  return EquipSlot
end

function s_CSM_CE_CEData:OnSetCurEquipUID(CurEquipUID)
  if not CurEquipUID then
    return
  end
  if self.curEquipSlot == CurEquipUID then
    return
  end
  self.curEquipUID = CurEquipUID
end

function s_CSM_CE_CEData:OnGetCurEquipUID()
  return self.curEquipUID
end

function s_CSM_CE_CEData:OnSetCurEquipSlot(CurEquipSlot)
  if not CurEquipSlot then
    _SP.Logger.LogError("[s_CSM_CE_CEData:OnSetCurEquipSlot] CurEquipSlot is nil")
    return
  end
  if self.curEquipSlot == CurEquipSlot then
    return
  end
  self.curEquipSlot = CurEquipSlot
  self.EquipListChanged:Broadcast(CurEquipSlot)
end

function s_CSM_CE_CEData:OnGetCurEquipSlot()
  return self.curEquipSlot
end

function s_CSM_CE_CEData:OnBuildAttributeData(OutAttributeBriefData)
  local AttributeData = {}
  local AttrConfig = self.OutsideAttributeModule:GetAttributeDisplayConfigByName(OutAttributeBriefData.Type)
  AttributeData.ID = AttrConfig.ID
  AttributeData.Icon = AttrConfig.Icon
  AttributeData.ShowName = _SP.MultiLanguageManager:GetLanguageTransData(AttrConfig.Name)
  local attrEnum = self.OutsideAttributeModule:GetAttributeEnum(OutAttributeBriefData.Type)
  local isNegative = false
  if attrEnum < 0 then
    attrEnum = attrEnum * -1
    isNegative = true
  end
  AttributeData.Attr_Enum = attrEnum
  local AttributeConfig = self.OutsideAttributeModule:GetOutsideAttributeConfig(attrEnum)
  local isIncrease = AttributeConfig.Allow_Permyriad
  if isIncrease or isNegative then
    AttributeData.Value = string.format("%.2f%%", OutAttributeBriefData.Value / 100)
  else
    AttributeData.Value = tostring(math.floor(OutAttributeBriefData.Value / 10000))
  end
  return AttributeData
end

function s_CSM_CE_CEData:OnSetEquipSuit()
  self.EquipSuitList = {}
  self.CharacterEquipData = {}
  local curInstID = self:GetCurrentCharacterInstID()
  if not curInstID or 0 == curInstID then
    _SP.Logger.LogError("[s_CSM_CE_CEData:OnSetEquipSuit] curInstID is nil")
    return
  end
  local CharacterEquipData = self.PlayerDetailDataModule:GetCharacterEquipmentData(curInstID)
  if not CharacterEquipData then
    _SP.Logger.LogError("[s_CSM_CE_CEData:OnSetEquipSuit] CharacterEquipData is nil")
    return
  end
  self.CharacterEquipData = CharacterEquipData.EquipmentDataMap
  local SuitList = {}
  if not CharacterEquipData.SuitList or 0 == #CharacterEquipData.SuitList then
    _SP.Logger.Log("[s_CSM_CE_CEData:OnSetEquipSuit] self.CharacterEquipData.SuitList is nil  curInstID: " .. curInstID)
    return
  end
  for _, v in pairs(CharacterEquipData.SuitList) do
    SuitList[v.TID] = {
      EquipNum = _SP.SPUtil.CountTableNum(v.EquipmentDataList),
      TID = v.TID
    }
  end
  local SuitDataList = self.PlayerDetailDataModule:GetCharacterEquipmentSuitDisplayDataList(curInstID)
  if not SuitDataList or 0 == #SuitDataList then
    return
  end
  for _, v in pairs(SuitDataList) do
    for _, v2 in pairs(v.effect_list) do
      self.EquipSuitList[#self.EquipSuitList + 1] = {
        desc = v2.desc,
        pieceCount = v2.piece_count,
        TID = v.id,
        EquipNum = SuitList[v.id].EquipNum or 0,
        name = v.name,
        is_active = v2.is_active
      }
    end
  end
  self:OnUpdataEquip(self.PlayerDetailDataModule:GetEquipmentDataList())
end

function s_CSM_CE_CEData:OnGetCharacterEquipmentData()
  return self.CharacterEquipData
end

function s_CSM_CE_CEData:OnGetSuitList()
  return self.EquipSuitList
end

function s_CSM_CE_CEData:OnGetEquipSuitListByEquipUID(EquipUID)
  if not EquipUID then
    _SP.Logger.LogError("[s_CSM_CE_CEData:OnGetEquipSuitListByEquipUID] EquipUID is nil")
    return
  end
  local EquipData = self.PlayerDetailDataModule:GetEquipmentData(EquipUID)
  if not EquipData or not EquipData.SuitTID then
    _SP.Logger.LogError("[s_CSM_CE_CEData:OnGetEquipSuitListByEquipUID] EquipData or EquipData.SuitTID is nil EquipUID: " .. EquipUID)
    return
  end
  self:OnGetEquipSuitListBySuitTID(EquipData.SuitTID)
end

function s_CSM_CE_CEData:OnGetEquipSuitListBySuitTID(SuitTID)
  if not SuitTID then
    _SP.Logger.LogError("[s_CSM_CE_CEData:OnGetEquipSuitListBySuitTID] SuitTID is nil")
    return
  end
  local SuitList = self:OnGetSuitList()
  local SuitData = {}
  for _, v in ipairs(SuitList) do
    if v.TID == SuitTID then
      SuitData[#SuitData + 1] = v
    end
  end
  return SuitData
end

function s_CSM_CE_CEData:SetAutoInsertItemList(itemList)
  self.MaterialCostList = itemList
end

function s_CSM_CE_CEData:GetMaterialCostList()
  return self.MaterialCostList
end

function s_CSM_CE_CEData:SetChooseItemList(itemList)
  self.MaterialCostList = itemList
  self.EquipRefineListChanged:Broadcast(itemList)
end

function s_CSM_CE_CEData:OnShowEquipRefineCostList(isShow, bHideExhibit)
  self.EquipCostListVisChanged:Broadcast(isShow, bHideExhibit)
end

function s_CSM_CE_CEData:OnGetEquipEnhanceMatItemList()
  local CurEquipUID = self:GetSelectEquipmentUid()
  if not CurEquipUID then
    _SP.Logger.LogWarn("[s_CSM_CE_CEData:OnGetEquipEnhanceMatItemList] CurEquipUID is nil")
    return {}
  end
  local CurEquipData = self.PlayerDetailDataModule:GetEquipmentData(CurEquipUID)
  if not CurEquipData then
    _SP.Logger.LogWarn("[s_CSM_CE_CEData:OnGetEquipEnhanceMatItemList] CurEquipData is nil")
    return {}
  end
  local EquipmentDataList = self.PlayerDetailDataModule:GetEquipmentDataList() or {}
  local filteredList = {}
  for _, equip in ipairs(EquipmentDataList) do
    if self:CanShowRefineMaterial(equip, CurEquipData) then
      table.insert(filteredList, equip)
    end
  end
  return filteredList
end

function s_CSM_CE_CEData:CanShowRefineMaterial(MaterialEquipData, CurEquipData, auto_match_only)
  if nil == CurEquipData or nil == MaterialEquipData then
    return false
  end
  if MaterialEquipData.UID == CurEquipData.UID then
    return false
  end
  if MaterialEquipData.IsMainEquipment ~= CurEquipData.IsMainEquipment then
    return false
  end
  if MaterialEquipData.IsMainEquipment and MaterialEquipData.TID ~= CurEquipData.TID then
    return false
  end
  if not MaterialEquipData.IsMainEquipment and (MaterialEquipData.Level ~= CurEquipData.Level or MaterialEquipData.Rare ~= CurEquipData.Rare or MaterialEquipData.SuitTID ~= CurEquipData.SuitTID) then
    return false
  end
  if 0 ~= MaterialEquipData.OwnerUID then
    return false
  end
  if MaterialEquipData.LockState then
    return true
  end
  if not auto_match_only then
    return true
  end
  if MaterialEquipData:HasAnyEnchant() then
    return false
  end
  if nil ~= MaterialEquipData.RefineLevels then
    for _, level in ipairs(MaterialEquipData.RefineLevels) do
      if level > 0 then
        return false
      end
    end
  end
  return true
end

function s_CSM_CE_CEData:OnCanAddEquipEnhanceMat()
  local CostNum = self:OnGetEquipCostListNum()
  local EquipData = self:GetSelectEquipmentData()
  if not EquipData then
    _SP.Logger.LogError("[s_CSM_CE_CEData:OnCanAddEquipEnhanceMat] EquipData is nil")
    return false
  end
  local EquipSubAttr = EquipData.SubAttributes or {}
  local RefineCostCountMax = EquipData.IsMainEquipment and self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax() or self.PlayerDetailDataModule:GetSubEquipmentRefineLevelMax()
  local EquipRefineLvs = #EquipSubAttr * RefineCostCountMax
  local CurEquipRefineNum = self:OnGetCurEquipRefineNum()
  if EquipRefineLvs <= CostNum + CurEquipRefineNum then
    return false
  end
  return true
end

function s_CSM_CE_CEData:OnGetCurEquipRefineNum()
  local EquipData = self:GetSelectEquipmentData()
  if not EquipData then
    return 0
  end
  local refineLvs = 0
  local EquipSubAttr = EquipData.SubAttributes or {}
  for i, _ in ipairs(EquipSubAttr) do
    refineLvs = refineLvs + EquipData:GetRefineLevel(i)
  end
  return refineLvs
end

function s_CSM_CE_CEData:OnGetEquipCostListNum()
  local index = 0
  for _, v in ipairs(self.MaterialCostList) do
    if v.UID then
      index = index + 1
    else
      index = index + v.count
    end
  end
  return index
end

function s_CSM_CE_CEData:OnGetCharacterNameIdentity()
  local trainingModule = self:GetTrainingModule()
  local title = trainingModule:GetCurrentCharacterNameWithJob()
  return title
end

function s_CSM_CE_CEData:SetSelectEquipmentUid(EquipmentUid)
  self.EquipmentUid = EquipmentUid
end

function s_CSM_CE_CEData:GetSelectEquipmentUid()
  return self.EquipmentUid
end

function s_CSM_CE_CEData:SetFilterRareIndex(FilterRareIndex)
  self.FilterRareIndex = FilterRareIndex
end

function s_CSM_CE_CEData:GetFilterRareIndex()
  return self.FilterRareIndex
end

function s_CSM_CE_CEData:SetNextGrowthState(NextGrowthState)
  self.NextGrowthState = NextGrowthState
end

function s_CSM_CE_CEData:GetNextGrowthState()
  return self.NextGrowthState
end

function s_CSM_CE_CEData:SetEquipmentFilterContext(EquipmentFilterContext)
  self.EquipmentFilterContext = EquipmentFilterContext
end

function s_CSM_CE_CEData:GetEquipmentFilterContext()
  return self.EquipmentFilterContext
end

function s_CSM_CE_CEData:SetDirectEnchant(bDirectEnchant)
  self.bDirectEnchant = bDirectEnchant
end

function s_CSM_CE_CEData:GetDirectEnchant()
  return self.bDirectEnchant
end

function s_CSM_CE_CEData:GetSelectEquipmentData()
  return self.PlayerDetailDataModule:GetEquipmentData(self.EquipmentUid)
end

function s_CSM_CE_CEData:SetSelectCharacterID(inst_id)
  self.SelectCharacterID = inst_id
end

function s_CSM_CE_CEData:GetSelectCharacterID()
  return self.SelectCharacterID
end

function s_CSM_CE_CEData:SetOpenEnchantSelect(bOpen)
  self.bOpenEnchantSelect = bOpen
end

function s_CSM_CE_CEData:GetOpenEnchantSelect()
  return self.bOpenEnchantSelect
end

function s_CSM_CE_CEData:GetEquipSlotUIData()
  local EquipmentData = self.PlayerDetailDataModule:GetEquipmentData(self.EquipmentUid)
  if nil == EquipmentData then
    return
  end
  local IconPath, EquipLevel, EquipRare, SlotIcon
  local SlotConfig = EquipmentData:GetClientSlotConfig()
  if SlotConfig then
    SlotIcon = SlotConfig.Icon
  end
  EquipRare = EquipmentData.Rare
  IconPath = EquipmentData:GetIconPath()
  EquipLevel = EquipmentData.Level
  return IconPath, EquipLevel, EquipRare, SlotIcon
end

function s_CSM_CE_CEData:GetSelectEquipSlotUMG()
  local LoadEquipWidgetName
  local EquipmentData = self.PlayerDetailDataModule:GetEquipmentData(self.EquipmentUid)
  if nil == EquipmentData then
    return LoadEquipWidgetName
  end
  local SlotConfig = EquipmentData:GetClientSlotConfig()
  if nil == SlotConfig then
    return LoadEquipWidgetName
  end
  local DisplayGroup = SlotConfig.DisplayGroup
  if DisplayGroup == _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA then
    LoadEquipWidgetName = "UMG_CharacterEquipment_Exhibit_1"
  elseif DisplayGroup == _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupB then
    LoadEquipWidgetName = "UMG_CharacterEquipment_Exhibit_2"
  end
  return LoadEquipWidgetName
end

function s_CSM_CE_CEData:GetEquipEnhanceMatItemList()
  local EquipmentDataList = self.PlayerDetailDataModule:GetEquipmentDataList() or {}
  local filteredList = {}
  for _, equip in ipairs(EquipmentDataList) do
    if equip and equip.UID ~= self.EquipmentUid and 0 == (equip.OwnerUID or 0) then
      table.insert(filteredList, equip)
    end
  end
  table.sort(filteredList, function(a, b)
    if not (a and b and a.Rare) or not b.Rare then
      return false
    end
    local aIsLocked = a.LockState or false
    local bIsLocked = b.LockState or false
    if aIsLocked ~= bIsLocked then
      return false == aIsLocked
    elseif a.Rare ~= b.Rare then
      return a.Rare < b.Rare
    else
      return (a.Level or 0) < (b.Level or 0)
    end
  end)
  return filteredList
end

function s_CSM_CE_CEData:SwitchToEquipmentWear()
  local CurSlot = self:OnGetCurEquipSlot() or 1
  self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.EquipmentWear, {CurSlot = CurSlot})
end

function s_CSM_CE_CEData:PlayEnchantIconAnimation(LuaObject, CallbackFunc, msg)
  local UMG_CharacterEquipment_CraftMain = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_CraftMain")
  if UMG_CharacterEquipment_CraftMain then
    UMG_CharacterEquipment_CraftMain:PlayEnchantIconAnimation(LuaObject, CallbackFunc, msg)
  end
end

function s_CSM_CE_CEData:OpenEnchantResult(msg)
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_AcquireEntry")
  if Controller then
    Controller:InitEnchantResult(msg)
    self.ViewModel:OpenWidget("UMG_CharacterEquipment_AcquireEntry")
  end
end

function s_CSM_CE_CEData:GetEquipRefineState(EquipData)
  local EquipSubAttr = EquipData.SubAttributes or {}
  local IsCore = EquipData.IsMainEquipment
  local RefineMax = IsCore and self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax() or self.PlayerDetailDataModule:GetSubEquipmentRefineLevelMax()
  local AttrNum = _SP.SPUtil.CountTableNum(EquipSubAttr)
  local RefineLv = 0
  RefineMax = RefineMax * AttrNum
  for i = 1, AttrNum do
    RefineLv = RefineLv + EquipData:GetRefineLevel(i)
  end
  if 0 == RefineLv then
    return self.SubModuleConfig.RefineState.UnRefine
  elseif RefineLv == RefineMax then
    return self.SubModuleConfig.RefineState.RefineMax
  else
    return self.SubModuleConfig.RefineState.Refineing
  end
end

function s_CSM_CE_CEData:GetEnchantDataList(EquipmentData)
  if not EquipmentData or not self.PlayerDetailDataModule then
    return {}
  end
  local EnchantDataList = {}
  for Index = 1, ENCHANT_SLOT_COUNT do
    local EnchantID = EquipmentData:GetEnchantID(Index)
    local EnchantData = self:GetEnchantDataByID(EnchantID, EquipmentData:GetEnchantLevel(Index))
    table.insert(EnchantDataList, EnchantData)
  end
  return EnchantDataList
end

function s_CSM_CE_CEData:GetEnchantDataByID(EnchantID, CurLevel)
  if not EnchantID or not self.PlayerDetailDataModule then
    return nil
  end
  local EnchantData = {}
  if 0 ~= EnchantID then
    EnchantData.CurLevel = (CurLevel or 0) + 1
    EnchantData.MaxLevel = self.PlayerDetailDataModule:GetMainEquipmentEnchantLevelMaxByEnchantID(EnchantID) + 1
    EnchantData.desc = self.PlayerDetailDataModule:GetMainEquipmentEnchantEffectDesc(EnchantID, CurLevel or 0)
  end
  EnchantData.EnchantID = EnchantID
  return EnchantData
end

function s_CSM_CE_CEData:GetEnchantResultStateByMsg(msg, EquipData)
  local upgrade = msg.upgrade
  local candidate_id = msg.candidate
  _SP.Logger.Log("s_CSM_CE_CEData:GetEnchantResultStateByMsg candidate_id:" .. tostring(candidate_id) .. " upgrade:" .. tostring(upgrade and upgrade.enchant_level))
  if nil == candidate_id then
    if nil ~= upgrade then
      return 1
    end
    _SP.Logger.LogWarn("s_CSM_CE_CEData:GetEnchantResultStateByMsg: msg.candidate and msg.upgrade are both nil !")
    return 0
  end
  local enchant_index = EquipData:GetEnchantSlotIndex(candidate_id)
  if enchant_index then
    if nil == upgrade then
      local enchant_level = EquipData:GetEnchantLevel(enchant_index)
      local enchant_max_level = self.PlayerDetailDataModule:GetMainEquipmentEnchantLevelMaxByEnchantID(candidate_id)
      if enchant_level >= enchant_max_level then
        return 2
      end
    end
    _SP.Logger.LogWarn("s_CSM_CE_CEData:GetEnchantResultStateByMsg: candidate enchant already exists !")
    return 1
  end
  for i = 1, ENCHANT_SLOT_COUNT do
    if 0 == EquipData:GetEnchantID(i) then
      return 0
    end
  end
  return 3
end

function s_CSM_CE_CEData:SetEnchantResultState(EnchantResultState)
  self.EnchantResultState = EnchantResultState
end

function s_CSM_CE_CEData:GetEnchantResultState()
  return self.EnchantResultState
end

function s_CSM_CE_CEData:GetStoryText(EquipData)
  if not EquipData or not self.PlayerDetailDataModule then
    return nil
  end
  local EnchantDataList = self:GetEnchantDataList(EquipData)
  if not EnchantDataList or 0 == #EnchantDataList then
    return nil
  end
  local TargetEnchantID = EnchantDataList[1].EnchantID
  local MaxLevel = -1
  for _, EnchantData in ipairs(EnchantDataList) do
    if 0 ~= EnchantData.EnchantID then
      if EnchantData.CurLevel >= EnchantData.MaxLevel then
        TargetEnchantID = EnchantData.EnchantID
        break
      end
      if MaxLevel < EnchantData.CurLevel then
        MaxLevel = EnchantData.CurLevel
        TargetEnchantID = EnchantData.EnchantID
      end
    end
  end
  return self.PlayerDetailDataModule:GetMainEquipmentEnchantBackstory(TargetEnchantID, EquipData.ItemTID)
end

return s_CSM_CE_CEData
