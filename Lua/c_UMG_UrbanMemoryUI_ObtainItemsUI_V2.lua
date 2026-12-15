local c_UMG_UrbanMemoryUI_ObtainItemsUI_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTxt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTxt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_BattleResults_ClaimPrompt_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_ClaimPrompt_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Collection_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  local UrbanMemoryUIMoudle = self:GetOtherSubModule("UrbanMemoryUI")
  if UrbanMemoryUIMoudle then
    self.UrbanMemoryObtainItemsUISystem = UrbanMemoryUIMoudle:GetSubModuleSystem("UrbanMemoryObtainItemsUISystem")
  end
  self.ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable) or {}
  self:SetWidgetLuaBindingLocalizedText("SPTxt_Title_Text", 1010700014)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_BattleResults_ClaimPrompt_SPTxt_TitleItem_Text", 1010700013)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", 1900999014)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1011701020)
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:OnUnInitialize()
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:OnShow()
  self.WidgetBP.List_ObtainItems:BP_ScrollItemIntoTop(0)
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:OnHidden()
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:OnLoadData(RewardList, CurLevel, IsNewInfoBreak)
  self.CurLevel = CurLevel
  self.RewardList = RewardList
  self.IsNewInfoBreak = IsNewInfoBreak
  self:_ProcessItemStack()
  self:_ProcessItemSort()
  self.WidgetBP.List_ObtainItems:BP_SetListItems(_SP.SPUtil.CountTableNum(self.RewardList))
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Collection_Text_Title_Text", 1011701018, nil, CurLevel)
  self:SetWidgetLuaBindingValue("SPTxt_Title_Visibility", self.IsNewInfoBreak and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:BindEvent_List_ObtainItems_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:BindEvent_List_ObtainItems_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:BindEvent_List_ObtainItems_BP_OnEntryInitialized EntryController is nil")
    return
  end
  EntryController:InitView()
  local LuaIndex = Index + 1
  local ItemData = self.RewardList[LuaIndex]
  if not ItemData then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:BindEvent_List_ObtainItems_BP_OnEntryInitialized ItemData is nil")
    return
  end
  local ItemID = ItemData.id
  local ItemNum = ItemData.num
  EntryController:SetItemID(ItemID, ItemNum)
  EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedEvent, LuaIndex)
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:BindEvent_List_ObtainItems_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:BindEvent_List_ObtainItems_BP_OnEntryReleased EntryController is nil")
    return
  end
  EntryController:UnBindClickedEvent_Btn_ClickArea()
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:OnClickedEvent(LuaIndex)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    local ItemIDList = {}
    for _, v in pairs(self.RewardList) do
      table.insert(ItemIDList, v.id)
    end
    local args = {ItemListIds = ItemIDList, CurClickIndex = LuaIndex}
    PopupModule:OnShowPropsTips(args)
  end
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:BindEvent_Button_List_OnClicked()
  if self.UrbanMemoryObtainItemsUISystem then
    self.UrbanMemoryObtainItemsUISystem:TryExitSystem()
  end
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:BindEvent_Btn_Click_OnClicked()
  self:BindEvent_Button_List_OnClicked()
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:_ProcessItemStack()
  local hash = {}
  local merged = {}
  for _, item in pairs(self.RewardList) do
    local id = item.id
    if self:_GetItemStack(item) then
      if hash[id] then
        hash[id].num = hash[id].num + item.num
      else
        hash[id] = {
          id = id,
          num = item.num,
          SortOrder = item.SortOrder or 0,
          CornerTagTable = item.CornerTagTable
        }
        merged[#merged + 1] = hash[id]
      end
    else
      merged[#merged + 1] = {
        id = id,
        num = item.num,
        SortOrder = item.SortOrder or 0,
        CornerTagTable = item.CornerTagTable
      }
    end
  end
  self.RewardList = merged
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:_GetItemStack(item)
  if not item or not item.id then
    return false
  end
  if self.ItemTableReader == nil then
    return false
  end
  if item.CornerTagTable then
    return false
  end
  return self.ItemTableReader:GetItemStackType(item.id)
end

function c_UMG_UrbanMemoryUI_ObtainItemsUI_V2:_ProcessItemSort()
  table.sort(self.RewardList, function(a, b)
    local ItemAInfo = self.ItemUITable[a.id]
    local ItemBInfo = self.ItemUITable[b.id]
    local rareA = ItemAInfo and ItemAInfo.Rare or 0
    local rareB = ItemBInfo and ItemBInfo.Rare or 0
    local sortOrderA = a.SortOrder or 0
    local sortOrderB = b.SortOrder or 0
    local itemIDA = a.id or 0
    local itemIDB = b.id or 0
    if sortOrderA ~= sortOrderB then
      return sortOrderA > sortOrderB
    elseif rareA ~= rareB then
      return rareA > rareB
    else
      return itemIDA < itemIDB
    end
  end)
end

return c_UMG_UrbanMemoryUI_ObtainItemsUI_V2
