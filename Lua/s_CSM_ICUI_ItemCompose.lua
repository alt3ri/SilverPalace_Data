local s_CSM_ICUI_ItemCompose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ICUI_ItemCompose:OnConstruct(waitingList)
end

function s_CSM_ICUI_ItemCompose:OnInitialize(waitingList)
  self:LoadConfigData()
  self.OnConsumableMaterialUpdate = _SP.DeclarationUtil.LuaDelegate()
  self.OnComposeResultNotify = _SP.DeclarationUtil.LuaDelegate()
  self.OnUpdateNowDisplay = _SP.DeclarationUtil.LuaDelegate()
  self.ItemComposeModule = self:GetOtherSubModule("ItemCompose")
  if self.ItemComposeModule then
    self.ResultHandle = self.ItemComposeModule:RegisterComposeResultDelegate(self, self.OnComposeResult)
  else
    _SP.Logger.LogError("s_CSM_ICUI_DisplayData:OnInitialize: ItemCompose sub module not found !")
  end
  self.PeriodicCountLimitModule = self:GetOtherSubModule("PeriodicCountLimit")
  if self.PeriodicCountLimitModule ~= nil then
    self.LimitHandle = self.PeriodicCountLimitModule:RegisterCountChangedDelegate(self, self.OnLimitCountChanged)
  else
    _SP.Logger.LogError("s_CSM_ICUI_DisplayData:OnInitialize: PeriodicCountLimit sub module not found !")
  end
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_ICUI_ItemCompose:OnInitializeNetworkData(waitingList)
end

function s_CSM_ICUI_ItemCompose:OnActive()
end

function s_CSM_ICUI_ItemCompose:OnClear(waitingList)
end

function s_CSM_ICUI_ItemCompose:OnEstablish()
  self.IsRequestCompose = false
  _SP.UIManager:EnableInput("s_CSM_ICUI_ItemCompose")
end

function s_CSM_ICUI_ItemCompose:OnUnInitialize()
  self:UnBindOnConsumableMaterialUpdate()
  self.ItemComposeModule:UnRegisterComposeResultDelegate(self.ResultHandle)
  self.PeriodicCountLimitModule:UnRegisterCountChangedDelegate(self.LimitHandle)
  self.OnConsumableMaterialUpdate = nil
  if self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
end

function s_CSM_ICUI_ItemCompose:BindOnConsumableMaterialUpdate(LuaObject, CallBack)
  self.OnConsumableMaterialUpdate:Bind(LuaObject, CallBack)
end

function s_CSM_ICUI_ItemCompose:UnBindOnConsumableMaterialUpdate()
  self.OnConsumableMaterialUpdate:UnBind()
end

function s_CSM_ICUI_ItemCompose:BindOnComposeResultNotify(LuaObject, CallBack)
  self.OnComposeResultNotify:Bind(LuaObject, CallBack)
end

function s_CSM_ICUI_ItemCompose:UnBindOnComposeResultNotify()
  self.OnComposeResultNotify:UnBind()
end

function s_CSM_ICUI_ItemCompose:BindOnUpdateNowDisplay(LuaObject, CallBack)
  self.OnUpdateNowDisplay:Bind(LuaObject, CallBack)
end

function s_CSM_ICUI_ItemCompose:UnBindOnUpdateNowDisplay()
  self.OnUpdateNowDisplay:UnBind()
end

function s_CSM_ICUI_ItemCompose:OpenItemComposeWidget(RecipeID)
  local Type, RecipeList, BaseIndex, GroupIndex = self:QueryFormulaLabelDataByRecipeID(RecipeID)
  local UMG_ItemCompose = self.ViewModel:GetWidgetLuaObject("UMG_ItemCompose")
  UMG_ItemCompose:JumpToSpecifyTabOrItem(Type, RecipeList, BaseIndex, GroupIndex)
  self.ViewModel:OpenWidget("UMG_ItemCompose")
end

function s_CSM_ICUI_ItemCompose:QueryFormulaLabelDataByRecipeID(RecipeID)
  local BaseIndex = 1
  local GroupIndex = _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupA
  local Type = _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Materials_Fixed
  local RecipeList = {}
  if RecipeID then
    local Recipe_Data = self:GetItemComposeRecipeDataByID(RecipeID)
    Type = Recipe_Data.ItemComposeType
    RecipeList = self:GetRecipeListByIndex(Type)
    if Type == _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
      local EquipmentData = self:GetEquipmentDataByID(RecipeID)
      local SuitID
      if EquipmentData then
        SuitID = EquipmentData.SuitID
      end
      BaseIndex = self:GetEquipRecipeIndex(RecipeList, SuitID)
      if not BaseIndex then
        GroupIndex = _SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup.GroupB
        RecipeList = self:GetRecipeListByIndex(Type, GroupIndex)
        BaseIndex = self:GetEquipRecipeIndex(RecipeList, SuitID)
      end
    else
      for index, value in pairs(RecipeList) do
        if value.ID == RecipeID then
          BaseIndex = index
          break
        end
      end
    end
  else
    RecipeList = self:GetRecipeListByIndex(Type, GroupIndex)
  end
  return Type, RecipeList, BaseIndex, GroupIndex
end

function s_CSM_ICUI_ItemCompose:GetEquipRecipeIndex(InRecipeList, InSuitID)
  for index, value in pairs(InRecipeList) do
    if value.ID == InSuitID then
      return index
    end
  end
  return nil
end

function s_CSM_ICUI_ItemCompose:LoadConfigData()
  self.ItemComposeTypes = {}
  local C_ItemComposeTypesTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemComposeTypeTable)
  for key, value in pairs(C_ItemComposeTypesTable) do
    local NewTable = {}
    _SP.CopyTable(value, NewTable)
    self.ItemComposeTypes[key] = NewTable
    self.ItemComposeTypes[key].List = {}
  end
  local P_ItemComposeRecipeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemComposeRecipeTable)
  for key, value in pairs(P_ItemComposeRecipeTable) do
    table.insert(self.ItemComposeTypes[value.ItemComposeType].List, value)
    if value.ShortcutGroup then
      if self.ItemComposeTypes[value.ItemComposeType].MaterialGroup == nil then
        self.ItemComposeTypes[value.ItemComposeType].MaterialGroup = {}
      end
      if self.ItemComposeTypes[value.ItemComposeType].MaterialGroup[value.ShortcutGroup] == nil then
        self.ItemComposeTypes[value.ItemComposeType].MaterialGroup[value.ShortcutGroup] = {}
      end
      table.insert(self.ItemComposeTypes[value.ItemComposeType].MaterialGroup[value.ShortcutGroup], value.ID)
    end
  end
  for key, value in pairs(self.ItemComposeTypes) do
    if key ~= _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
      for key2, value2 in pairs(self.ItemComposeTypes[key].MaterialGroup) do
        table.sort(self.ItemComposeTypes[key].MaterialGroup[key2], function(a, b)
          local a_ItemID = self:GetItemComposeRecipeDataByID(a).ResultItemID
          local b_ItemID = self:GetItemComposeRecipeDataByID(b).ResultItemID
          return self:RecipeItemSortByQuality(a_ItemID, b_ItemID)
        end)
      end
    else
      self.ItemComposeTypes[key] = nil
    end
  end
end

function s_CSM_ICUI_ItemCompose:RecipeItemSortByQuality(left, right)
  local left_Data = self:GetItemDataByID(left)
  local right_Data = self:GetItemDataByID(right)
  if not left_Data or not left_Data then
    return left_Data
  end
  local left_Rare = left_Data.Rare or _SP.DataManager.DataEnumTypeConfig.ItemRare.White
  local right_Rare = right_Data.Rare or _SP.DataManager.DataEnumTypeConfig.ItemRare.White
  if left_Rare ~= right_Rare then
    return left_Rare > right_Rare
  end
  return right < left
end

function s_CSM_ICUI_ItemCompose:ProcessEquipConfigData(Recipe_list)
  self.EquipDisplayGroupList = {}
  self.SuitRecipe = {}
  for key, value in pairs(_SP.DataManager.DataEnumTypeConfig.EquipmentDisplayGroup) do
    self.EquipDisplayGroupList[value] = {}
  end
  for key2, value2 in pairs(Recipe_list.List) do
    local EquipmentData = self:GetEquipmentDataByID(value2.ResultItemID)
    if EquipmentData then
      local SuitData = self:GetEquipmentSuitDataByID(EquipmentData.SuitID)
      if SuitData then
        local NeedAdd = true
        for key, value in pairs(self.EquipDisplayGroupList[SuitData.DisplayGroup]) do
          if value.SuitID == EquipmentData.SuitID then
            NeedAdd = false
            break
          end
        end
        if NeedAdd then
          table.insert(self.EquipDisplayGroupList[SuitData.DisplayGroup], {
            SuitID = EquipmentData.SuitID,
            Rare = EquipmentData.Rare,
            LimitGroupID = value2.ShortcutGroup
          })
        end
        if not self.SuitRecipe[EquipmentData.SuitID] then
          self.SuitRecipe[EquipmentData.SuitID] = {
            List = {}
          }
        end
        table.insert(self.SuitRecipe[EquipmentData.SuitID].List, value2)
      end
    end
  end
  for key3, value3 in pairs(self.SuitRecipe) do
    table.sort(self.SuitRecipe[key3].List, function(a, b)
      return self:SuitPartsSort(a, b)
    end)
  end
end

function s_CSM_ICUI_ItemCompose:GetEquipmentDataByID(EquipID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_EquipmentTable, EquipID)
end

function s_CSM_ICUI_ItemCompose:GetEquipmentSlotDataByID(SlotID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSlotTable, SlotID)
end

function s_CSM_ICUI_ItemCompose:GetEquipmentSuitDataByID(SuitID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSuitTable, SuitID)
end

function s_CSM_ICUI_ItemCompose:GetSuitPartsById(PartsID)
  local SuitPartsData = self:GetEquipmentDataByID(PartsID)
  if SuitPartsData then
    local SuitData = self:GetEquipmentSlotDataByID(SuitPartsData.Slot)
    if SuitData then
      return SuitData.Order or 0
    end
  end
  return 0
end

function s_CSM_ICUI_ItemCompose:SuitPartsSort(left, right)
  local left_Order = self:GetSuitPartsById(left.ResultItemID)
  local right_Order = self:GetSuitPartsById(right.ResultItemID)
  if left_Order ~= right_Order then
    return left_Order > right_Order
  end
  return left.ResultItemID > right.ResultItemID
end

function s_CSM_ICUI_ItemCompose:GetItemComposeTabs()
  local ItemComposeTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemComposeTypeTable)
  local TypeList = {}
  for key, value in pairs(ItemComposeTypeTable) do
    if value.ID ~= _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
      table.insert(TypeList, value)
    end
  end
  table.sort(TypeList, function(a, b)
    return a.Order < b.Order
  end)
  return TypeList
end

function s_CSM_ICUI_ItemCompose:GetRecipeListByIndex(InItemComposeType, InGroup)
  local RecipeList = {}
  self.NowRecipeMap = {}
  self.LimitIdMap = {}
  if InItemComposeType ~= _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment then
    if self.ItemComposeTypes[InItemComposeType] then
      for _, value in pairs(self.ItemComposeTypes[InItemComposeType].List) do
        value.CompositeState, _ = self:JudgeComposeStatus(value.ID)
        if value.CompositeState ~= self.SubModuleConfig.ECompositeState.UnLocked or not value.LockHidden then
          table.insert(RecipeList, value)
          self.NowRecipeMap[value.ID] = true
          if value.LimitGroupID then
            self.LimitIdMap[value.LimitGroupID] = true
          end
        end
      end
    end
    table.sort(RecipeList, function(a, b)
      return self:RecipeDataSorter(a, b)
    end)
  else
    InGroup = InGroup or 1
    local SuitList = {}
    local RecipeListLength = 0
    for _, SuitData in pairs(self.EquipDisplayGroupList[InGroup]) do
      for key1, SuitPartRecipe in pairs(self.SuitRecipe[SuitData.SuitID].List) do
        if self:IsRecipeUnlock(SuitPartRecipe.ID) or not SuitPartRecipe.LockHidden then
          SuitPartRecipe.CompositeState, _ = self:JudgeComposeStatus(SuitPartRecipe.ID)
          if SuitList[SuitData.SuitID] == nil then
            local SuitInfoData = {
              ID = SuitData.SuitID,
              Rare = SuitData.Rare,
              CompositeState = self.SubModuleConfig.ECompositeState.InsufficientCurrency,
              List = {}
            }
            RecipeListLength = RecipeListLength + 1
            table.insert(RecipeList, SuitInfoData)
            SuitList[SuitInfoData.ID] = RecipeListLength
          end
          if SuitPartRecipe.LimitGroupID then
            RecipeList[SuitList[SuitData.SuitID]].LimitGroupID = SuitPartRecipe.LimitGroupID
          end
          if RecipeList[SuitList[SuitData.SuitID]].CompositeState > SuitPartRecipe.CompositeState then
            RecipeList[SuitList[SuitData.SuitID]].CompositeState = SuitPartRecipe.CompositeState
          end
          table.insert(RecipeList[SuitList[SuitData.SuitID]].List, SuitPartRecipe)
        end
      end
    end
    table.sort(RecipeList, function(a, b)
      if a.Rare ~= b.Rare then
        return a.Rare > b.Rare
      end
      return a.ID > b.ID
    end)
  end
  return RecipeList
end

function s_CSM_ICUI_ItemCompose:GetMaterialGroupByComposeTypeAndGroupKey(InGroupKey)
  local OutRecipeIdList = {}
  if InGroupKey and self.ItemComposeTypes[self.NowShowingType] and self.ItemComposeTypes[self.NowShowingType].MaterialGroup then
    for _, value in pairs(self.ItemComposeTypes[self.NowShowingType].MaterialGroup[InGroupKey]) do
      if self.NowRecipeMap[value] then
        table.insert(OutRecipeIdList, value)
      end
    end
  end
  return OutRecipeIdList
end

function s_CSM_ICUI_ItemCompose:JudgeComposeStatus(RecipeID, UseConsumptionList)
  if self:IsRecipeUnlock(RecipeID) then
    return self.SubModuleConfig.ECompositeState.UnLocked, 0
  end
  local Recipe_Data = self:GetItemComposeRecipeDataByID(RecipeID)
  if Recipe_Data then
    if UseConsumptionList then
      return self:DetermineFormulaStatusAndCount(Recipe_Data)
    else
      return self:DetermineFormulaStatus(Recipe_Data), 0
    end
  end
  return self.SubModuleConfig.ECompositeState.None, 0
end

function s_CSM_ICUI_ItemCompose:GetRecipeLockTip(ItemID, IsSuitID)
  return _SP.MultiLanguageManager:GetLanguageTransData(1880000100)
end

function s_CSM_ICUI_ItemCompose:GetRecipeMaterialByID(CostID)
  local OutData = {}
  local ItemComposeCostData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemComposeCostTable, CostID)
  if ItemComposeCostData then
    _SP.CopyTable(ItemComposeCostData, OutData)
  end
  return OutData
end

function s_CSM_ICUI_ItemCompose:GetItemComposeRecipeDataByID(RecipeID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemComposeRecipeTable, RecipeID)
end

function s_CSM_ICUI_ItemCompose:GetItemEffectByID(TypeID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable, TypeID)
end

function s_CSM_ICUI_ItemCompose:GetItemEffectTypeDataByID(TypeID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemEffectTypeTable, TypeID)
end

function s_CSM_ICUI_ItemCompose:GetItemComposeIsWeekByID(LimitID)
  local LimitData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_LimitGroupTable, LimitID)
  if LimitData then
    local LimitRefreshData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RefreshTable, LimitData.RewardLimitRefreshConfigID)
    if LimitRefreshData then
      return 4 == LimitRefreshData.RefreshType
    end
  end
  return true
end

function s_CSM_ICUI_ItemCompose:RecipeDataSorter(left, right)
  local CompositeState_left = self:CompositeStateConvert(left.CompositeState)
  local CompositeState_right = self:CompositeStateConvert(right.CompositeState)
  if CompositeState_left ~= CompositeState_right then
    return CompositeState_left < CompositeState_right
  end
  if left.ShortcutGroup ~= right.ShortcutGroup then
    return left.ShortcutGroup < right.ShortcutGroup
  end
  return self:RecipeItemSortByQuality(left.ResultItemID, right.ResultItemID)
end

function s_CSM_ICUI_ItemCompose:GetItemTableReader()
  if not self.itemTableReader then
    self.itemTableReader = self:GetOtherSubModule("ItemTableReader")
  end
  return self.itemTableReader
end

function s_CSM_ICUI_ItemCompose:GetItemDataByID(ItemID)
  return self:GetItemTableReader():GetReadonlyItemInfoById(ItemID)
end

function s_CSM_ICUI_ItemCompose:GetItemRareByID(ItemID)
  local ItemData = self:GetItemDataByID(ItemID)
  return ItemData and ItemData.Rare and ItemData.Rare or _SP.DataManager.DataEnumTypeConfig.ItemRare.Normal
end

function s_CSM_ICUI_ItemCompose:GetItemCountByID(ItemID)
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  end
  return self.PlayerDetailDataModule:GetItemCount(ItemID) or 0
end

function s_CSM_ICUI_ItemCompose:GetPlayerMoneyCount()
  return _SP.NetWork:GetMoneyAmount(_SP.DataManager.DataEnumTypeConfig.MoneyType.Coins) or 0
end

function s_CSM_ICUI_ItemCompose:GetLimitCount(limit_group_id)
  if nil == limit_group_id then
    return 0, 0
  end
  if nil == self.PeriodicCountLimitModule then
    self.PeriodicCountLimitModule = self:GetOtherSubModule("PeriodicCountLimit")
  end
  local Max_Count = self.PeriodicCountLimitModule:GetMaxCount(limit_group_id) or 0
  local Now_Count = math.max(Max_Count - (self.PeriodicCountLimitModule:GetCurrentCount(limit_group_id) or 0), 0)
  return Max_Count, Now_Count
end

function s_CSM_ICUI_ItemCompose:SetNowShowingTypeAndID(InItemComposeType, InRecipeID)
  self.NowShowingType = InItemComposeType or 1
  if self.NowShowingRecipeID == InRecipeID then
    local NotClear = self:JudgeComposeStatus(InRecipeID, true) ~= self.SubModuleConfig.ECompositeState.InsufficientMaterials
    self.SelectConsumables = NotClear and self.SelectConsumables or {}
  else
    self.SelectConsumables = {}
  end
  self.NowShowingRecipeID = InRecipeID
  self.CostDataList, self.CanSelect = self:GetConsumptionListByRecipeID(self.NowShowingRecipeID)
end

function s_CSM_ICUI_ItemCompose:GetNowShowType()
  return self.NowShowingType
end

function s_CSM_ICUI_ItemCompose:GetNowShowRecipeID()
  return self.NowShowingRecipeID
end

function s_CSM_ICUI_ItemCompose:GetNowConsumptionList()
  if not self.CostDataList then
    self.CostDataList, _ = self:GetConsumptionListByRecipeID(self.NowShowingRecipeID)
  end
  return self.CostDataList
end

function s_CSM_ICUI_ItemCompose:GetNowRecipeCanSelect()
  return self.CanSelect
end

function s_CSM_ICUI_ItemCompose:GetConsumptionListByRecipeID(RecipeID)
  if not RecipeID then
    return {}, false
  end
  local OutCostDataList = {}
  local CanSelect = false
  local InComposeCostIDList = self:GetItemComposeRecipeDataByID(RecipeID).ComposeCostID
  for _, CostID in pairs(InComposeCostIDList) do
    local Material_Data = self:GetRecipeMaterialByID(CostID)
    local CostData = {}
    CostData.CostID = CostID
    CostData.Count = Material_Data.CostItemCount
    if 1 ~= #Material_Data.CostItemID then
      if self.SelectConsumables and self.SelectConsumables[CostID] and _SP.SPUtil.CountTableNum(self.SelectConsumables[CostID]) > 0 then
        for key, value in pairs(self.SelectConsumables[CostID]) do
          table.insert(OutCostDataList, value)
        end
      else
        CostData.ChoiceListID = CostID
        CostData.ItemID = -1
        table.insert(OutCostDataList, CostData)
      end
      CanSelect = true
    else
      CostData.ChoiceListID = nil
      CostData.ItemID = Material_Data.CostItemID[1]
      table.insert(OutCostDataList, CostData)
    end
  end
  return OutCostDataList, CanSelect
end

function s_CSM_ICUI_ItemCompose:GetSelectConsumablesByCostID(InCostID)
  if not InCostID or not self.SelectConsumables then
    return {}
  end
  return self.SelectConsumables[InCostID] or {}
end

function s_CSM_ICUI_ItemCompose:DetermineWhetherToChoose(InRecipeID)
  InRecipeID = InRecipeID or self.NowShowingRecipeID
  if not InRecipeID then
    return false
  end
  local Recipe_Data = self:GetItemComposeRecipeDataByID(InRecipeID)
  if not Recipe_Data then
    return false
  end
  for _, CostID in ipairs(Recipe_Data.ComposeCostID or {}) do
    if next(self:GetSelectConsumablesByCostID(CostID)) ~= nil then
      return true
    end
  end
  return false
end

function s_CSM_ICUI_ItemCompose:GetSelectableCostIDByRecipeID(InRecipeID)
  InRecipeID = InRecipeID or self.NowShowingRecipeID
  if not InRecipeID then
    return nil
  end
  local Recipe_Data = self:GetItemComposeRecipeDataByID(InRecipeID)
  if not Recipe_Data then
    return nil
  end
  for _, CostID in ipairs(Recipe_Data.ComposeCostID or {}) do
    local Material_Data = self:GetRecipeMaterialByID(CostID)
    if Material_Data.CostItemID and #Material_Data.CostItemID > 1 then
      return CostID
    end
  end
  return nil
end

function s_CSM_ICUI_ItemCompose:CanOpenMaterialSelection(InRecipeID)
  return self:GetSelectableCostIDByRecipeID(InRecipeID) ~= nil
end

function s_CSM_ICUI_ItemCompose:OpenMaterialSelection(InRecipeID)
  local CostID = self:GetSelectableCostIDByRecipeID(InRecipeID)
  if not CostID then
    _SP.Logger.LogWarn("s_CSM_ICUI_ItemCompose:OpenMaterialSelection no selectable cost, RecipeID = %s", tostring(InRecipeID))
    return false
  end
  local UMG_MaterialChoice = self.ViewModel:GetWidgetLuaObject("UMG_MaterialChoice")
  if not UMG_MaterialChoice then
    _SP.Logger.LogWarn("s_CSM_ICUI_ItemCompose:OpenMaterialSelection UMG_MaterialChoice is nil")
    return false
  end
  UMG_MaterialChoice:SetComposeCostID(CostID, self:GetSelectConsumablesByCostID(CostID))
  self.ViewModel:OpenWidget("UMG_MaterialChoice")
  return true
end

function s_CSM_ICUI_ItemCompose:SetSelectConsumables(InItemList, InCostID)
  local ItemCounts = {}
  for _, ItemID in pairs(InItemList) do
    ItemCounts[ItemID] = (ItemCounts[ItemID] or 0) + 1
  end
  self.SelectConsumables[InCostID] = {}
  local idx = 1
  for ItemID, Count in pairs(ItemCounts) do
    if -1 ~= ItemID then
      self.SelectConsumables[InCostID][idx] = {
        ItemID = ItemID,
        CostID = InCostID,
        ChoiceListID = InCostID,
        Count = Count
      }
      idx = idx + 1
    end
  end
  table.sort(self.SelectConsumables[InCostID], function(a, b)
    return self:SelectConsumablesSort(a, b)
  end)
  self.CostDataList, _ = self:GetConsumptionListByRecipeID(self.NowShowingRecipeID)
  self.OnConsumableMaterialUpdate:ExecuteIfBind(self.CostDataList, true)
end

function s_CSM_ICUI_ItemCompose:AutomaticallySelectConsumables()
  self.SelectConsumables = {}
  for key, value in pairs(self.CostDataList) do
    if value.ChoiceListID then
      self.SelectConsumables[value.ChoiceListID] = self:AutomaticallySelectConsumablesByCostID(value.ChoiceListID)
      table.sort(self.SelectConsumables[value.ChoiceListID], function(a, b)
        return self:SelectConsumablesSort(a, b)
      end)
    end
  end
  self.CostDataList, _ = self:GetConsumptionListByRecipeID(self.NowShowingRecipeID)
  self.OnConsumableMaterialUpdate:ExecuteIfBind(self.CostDataList, true)
end

function s_CSM_ICUI_ItemCompose:AutomaticallySelectConsumablesByCostID(InCostID)
  local Cost_Data = self:GetRecipeMaterialByID(InCostID)
  if not Cost_Data then
    return {}
  end
  local SelectConsumables = {}
  local ItemDatas = {}
  for key, ItemID in pairs(Cost_Data.CostItemID) do
    local ItemData = {
      ItemID = ItemID,
      Count = self:GetItemCountByID(ItemID),
      Rare = self:GetItemRareByID(ItemID)
    }
    table.insert(ItemDatas, ItemData)
  end
  table.sort(ItemDatas, self.AutomaticallySelectSort)
  local Count = 0
  for key, value in pairs(ItemDatas) do
    table.insert(SelectConsumables, {
      CostID = InCostID,
      ItemID = value.ItemID,
      ChoiceListID = InCostID,
      Count = math.min(value.Count, Cost_Data.CostItemCount - Count)
    })
    Count = Count + value.Count
    if Count >= Cost_Data.CostItemCount then
      break
    end
  end
  return SelectConsumables
end

function s_CSM_ICUI_ItemCompose:ResetSelectConsumables()
  self.SelectConsumables = {}
  local CostDataList, _ = self:GetConsumptionListByRecipeID(self.NowShowingRecipeID)
  self.OnConsumableMaterialUpdate:ExecuteIfBind(CostDataList, false)
end

function s_CSM_ICUI_ItemCompose.AutomaticallySelectSort(lift, right)
  if lift.Rare ~= right.Rare then
    return lift.Rare < right.Rare
  end
  if lift.Count ~= right.Count then
    return lift.Count > right.Count
  end
  return lift.ItemID < right.ItemID
end

function s_CSM_ICUI_ItemCompose:SelectConsumablesSort(left, right)
  local leftRare = self:GetItemRareByID(left.ItemID)
  local rightRare = self:GetItemRareByID(right.ItemID)
  if leftRare ~= rightRare then
    return leftRare < rightRare
  end
  return left.ItemID < right.ItemID
end

function s_CSM_ICUI_ItemCompose:IsRecipeUnlock(RecipeID)
  if self.ItemComposeModule then
    return not self.ItemComposeModule:IsRecipeUnlock(RecipeID)
  end
  return false
end

function s_CSM_ICUI_ItemCompose:RequestCompose(InComposeCount)
  _SP.UIManager:DisableInput("s_CSM_ICUI_ItemCompose")
  self.IsRequestCompose = true
  local CostList = self:GetNowConsumptionList()
  local cost_list = self:ConvertSelectConsumablesToRequestData(CostList)
  self.ItemComposeModule:Request_Compose(self.NowShowingRecipeID, InComposeCount, cost_list)
end

function s_CSM_ICUI_ItemCompose:ConvertSelectConsumablesToRequestData(SelectConsumables)
  local groupMap = {}
  for _, v in ipairs(SelectConsumables) do
    local id = v.CostID
    local group = groupMap[id]
    if not group then
      group = {
        consume_id = id,
        items = {}
      }
      groupMap[id] = group
    end
    table.insert(group.items, {
      item_id = v.ItemID,
      count = v.Count
    })
  end
  local result = {}
  for _, group in pairs(groupMap) do
    table.insert(result, group)
  end
  return result
end

function s_CSM_ICUI_ItemCompose:OnComposeResult(result, recipe_id, result_item_list)
  if 0 ~= result then
    _SP.UIManager:EnableInput("s_CSM_ICUI_ItemCompose")
    self.IsRequestCompose = false
    return
  end
  self.RewardList = {}
  for k, v in pairs(result_item_list) do
    table.insert(self.RewardList, {
      id = v.item_id,
      num = v.count
    })
  end
  self.OnComposeResultNotify:ExecuteIfBind()
end

function s_CSM_ICUI_ItemCompose:OnComposeComplete()
  self.IsRequestCompose = false
  _SP.UIManager:EnableInput("s_CSM_ICUI_ItemCompose")
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController then
    SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", self.RewardList, "ObtainItemsUI")
  end
  self.RewardList = {}
end

function s_CSM_ICUI_ItemCompose:OnLimitCountChanged(changed_map)
  if self.IsRequestCompose then
    return
  end
  local _, RecipeList, BaseIndex, _ = self:QueryFormulaLabelDataByRecipeID(self.NowShowingRecipeID)
  self.OnUpdateNowDisplay:ExecuteIfBind(RecipeList, BaseIndex)
end

function s_CSM_ICUI_ItemCompose:DetermineFormulaStatus(Recipe_Data)
  local Max_Count, Now_Count = self:GetLimitCount(Recipe_Data.LimitGroupID)
  if 0 ~= Max_Count and Now_Count < 1 then
    return self.SubModuleConfig.ECompositeState.LimitReached
  end
  if (Recipe_Data.MoneyCostCount or 0) > self:GetPlayerMoneyCount() then
    return self.SubModuleConfig.ECompositeState.InsufficientCurrency
  end
  for _, CostID in pairs(Recipe_Data.ComposeCostID) do
    local Material_Data = self:GetRecipeMaterialByID(CostID)
    local IsHaveCanUseMaterial = false
    local Count = Material_Data.CostItemCount
    for _, CostItemID in pairs(Material_Data.CostItemID) do
      local ItemCount = self:GetItemCountByID(CostItemID)
      Count = Count - ItemCount
      if Count <= 0 then
        IsHaveCanUseMaterial = true
        break
      end
    end
    if not IsHaveCanUseMaterial then
      return self.SubModuleConfig.ECompositeState.InsufficientMaterials
    end
  end
  return self.SubModuleConfig.ECompositeState.CanSynthesized
end

function s_CSM_ICUI_ItemCompose:DetermineFormulaStatusAndCount(Recipe_Data)
  if Recipe_Data.CompositeState ~= self.SubModuleConfig.ECompositeState.CanSynthesized then
    return Recipe_Data.CompositeState, 0
  end
  local MaxComposeCount = 9223372036854775807
  local Max_Count, Now_Count = self:GetLimitCount(Recipe_Data.LimitGroupID)
  if 0 ~= Max_Count then
    if Now_Count < 1 then
      return self.SubModuleConfig.ECompositeState.LimitReached, 0
    end
    MaxComposeCount = math.min(MaxComposeCount, Now_Count)
  end
  if Recipe_Data.MoneyCostCount and 0 ~= Recipe_Data.MoneyCostCount then
    MaxComposeCount = math.min(MaxComposeCount, math.floor(self:GetPlayerMoneyCount() / Recipe_Data.MoneyCostCount))
    if MaxComposeCount < 1 then
      return self.SubModuleConfig.ECompositeState.InsufficientCurrency, 0
    end
  end
  local ConsumptionList = self:GetConsumptionListByRecipeID(Recipe_Data.ID)
  for key, value in pairs(ConsumptionList) do
    if -1 == value.ItemID then
      return self.SubModuleConfig.ECompositeState.NotChosen, 0
    end
    MaxComposeCount = math.min(MaxComposeCount, math.floor((self:GetItemCountByID(value.ItemID) or 0) / value.Count))
  end
  if MaxComposeCount < 1 then
    return self.SubModuleConfig.ECompositeState.InsufficientMaterials, 0
  end
  return self.SubModuleConfig.ECompositeState.CanSynthesized, MaxComposeCount
end

function s_CSM_ICUI_ItemCompose:CompositeStateConvert(InCompositeState)
  if InCompositeState == self.SubModuleConfig.ECompositeState.CanSynthesized then
    return self.SubModuleConfig.ECompositeSimpleState.CanSynthesized
  elseif InCompositeState == self.SubModuleConfig.ECompositeState.UnLocked then
    return self.SubModuleConfig.ECompositeSimpleState.UnLocked
  else
    return self.SubModuleConfig.ECompositeSimpleState.UnSynthesized
  end
end

return s_CSM_ICUI_ItemCompose
