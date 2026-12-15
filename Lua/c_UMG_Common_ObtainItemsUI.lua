local c_UMG_Common_ObtainItemsUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ObtainItemsUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_ObtainItemsUI_Frame_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ObtainItemsUI_Frame_Txt_Title_AddLight_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  end
  self.ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable) or {}
  self.ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable) or {}
  self.ObtainItemSystem = self.ParentSubModule:GetSubModuleSystem("ObtainItemData")
  self.InitializedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_ObtainItems.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_ObtainItems.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.BindItemBtnIDList = {}
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Common_ObtainItemsUI:OnUnInitialize()
  if self.InitializedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitializedHandle)
    self.InitializedHandle = nil
  end
  if self.ReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleasedHandle)
    self.ReleasedHandle = nil
  end
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  self:OnHidden()
  self.BindItemBtnIDList = nil
end

function c_UMG_Common_ObtainItemsUI:OnShow()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_ClosePrompt, 1, true)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", 1900999014)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1000002006)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text", 1000002003)
  self.WidgetBP.List_ObtainItems:BP_ScrollItemIntoTop(0)
  self.WidgetBP:StopAllAnimations()
  if self.WidgetBP.UMG_Common_ObtainItemsUI_Frame then
    self.WidgetBP.UMG_Common_ObtainItemsUI_Frame:StopAllAnimations()
    self:StopUserWidgetAnimation(self.WidgetBP.UMG_Common_ObtainItemsUI_Frame, "Common_Out")
    self:PlayUserWidgetAnimation({
      WidgetBP = self.WidgetBP.UMG_Common_ObtainItemsUI_Frame,
      AnimationName = "Common_In"
    })
  end
  self:PlayAnimation("Common_In")
end

function c_UMG_Common_ObtainItemsUI:Common_In_OnAnimationEnd()
  self.WidgetBP.UMG_Common_ObtainItemsUI_Frame:PlayAnimation(self.WidgetBP.UMG_Common_ObtainItemsUI_Frame.Common_Loop, 0, 0)
end

function c_UMG_Common_ObtainItemsUI:OnHidden()
  self.ItemListData = nil
  for _, value in pairs(self.BindItemBtnIDList) do
    if value then
      _SP.DelegateEntry:UnRegisterCppDelegate(value.Click)
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(value.ListDelegateID)
    end
  end
  self.BindItemBtnIDList = {}
end

function c_UMG_Common_ObtainItemsUI:InitUniFallView(ItemListData)
  self.ItemListData = ItemListData or {}
  local localTransID = self:IsExistCharacter() and 1010700142 or 1010700013
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ObtainItemsUI_Frame_Txt_Title_Text", localTransID)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ObtainItemsUI_Frame_Txt_Title_AddLight_Text", localTransID)
  self:_ProcessItemsStack()
  self:ProcessItemSort()
  local ItemCornerData = {}
  local ItemData = {}
  for k, v in ipairs(self.ItemListData) do
    if v.CornerTagTable then
      ItemCornerData[#ItemCornerData + 1] = v
    else
      ItemData[#ItemData + 1] = v
    end
  end
  self.ItemListData = {}
  for k, v in ipairs(ItemCornerData) do
    self.ItemListData[#self.ItemListData + 1] = v
  end
  for k, v in ipairs(ItemData) do
    self.ItemListData[#self.ItemListData + 1] = v
  end
  local Num = _SP.SPUtil.CountTableNum(self.ItemListData)
  self.WidgetBP.List_ObtainItems:BP_SetListItems(Num)
end

function c_UMG_Common_ObtainItemsUI:OnEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local ItemID = self.ItemListData[LuaIndex].id
  local IsCharacter = false
  local ItemType = self.ItemTableReader ~= nil and self.ItemTableReader:GetItemTypeByID(ItemID) or 0
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    IsCharacter = true
  end
  self.BindItemBtnIDList[LuaIndex] = {}
  if IsCharacter then
    self:InitCharacterChild(LuaIndex, Widget, ItemID)
  else
    self:InitConsumableChild(LuaIndex, Widget, ItemID)
  end
  Widget.Frame_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Frame_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.BindItemBtnIDList[LuaIndex].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedEvent, LuaIndex)
end

function c_UMG_Common_ObtainItemsUI:OnEntryReleased(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.BindItemBtnIDList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindItemBtnIDList[LuaIndex].Click)
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.BindItemBtnIDList[LuaIndex].ListDelegateID)
    self.BindItemBtnIDList[LuaIndex] = {}
  end
  Widget.Frame_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Frame_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Common_ObtainItemsUI:InitCharacterChild(LuaIndex, Widget, ItemID)
  local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(1)
  self.BindItemBtnIDList[LuaIndex].ListDelegateID = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, LevelText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true, self.ItemListData[LuaIndex].CornerTagTable)
  local ItemInfo = self.ItemTable[ItemID]
  local CharacterInfo_P = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, tonumber(ItemInfo.Param[1]))
  local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, CharacterInfo_P.Element_Type)
  local FinalWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  self.IconLoad:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadIcon, FinalWidget, "Img_Attribute")
end

function c_UMG_Common_ObtainItemsUI:InitConsumableChild(LuaIndex, Widget, ItemID)
  local Count = self.ItemListData[LuaIndex].num
  Count = math.floor(Count)
  self.BindItemBtnIDList[LuaIndex].ListDelegateID = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, tostring(Count), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true, self.ItemListData[LuaIndex].CornerTagTable)
  local FinalWidget = Widget.Slot_CornerGroup:GetActiveChildWidget()
  if FinalWidget then
    FinalWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_ObtainItemsUI:OnLoadIcon(TargetTexture, Widget, WidgetName)
  if TargetTexture and Widget and Widget[WidgetName] then
    Widget[WidgetName]:SetBrushFromTexture(TargetTexture)
  end
end

function c_UMG_Common_ObtainItemsUI:OnClickedEvent(DelegateID, LuaIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    _SP.AudioUtil.PlayAudioAt2DSync(14006)
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Common_ObtainItemsUI : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemIDList = {}
  for _, v in pairs(self.ItemListData) do
    table.insert(ItemIDList, v.id)
  end
  local args = {ItemListIds = ItemIDList, CurClickIndex = LuaIndex}
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_Common_ObtainItemsUI:BindEvent_UMG_Common_ObtainItemsUI_Frame_Btn_Exit_OnClicked()
  self.ObtainItemSystem:CloseObtainItemsUI()
end

function c_UMG_Common_ObtainItemsUI:BindEvent_Button_List_OnClicked()
  self.ObtainItemSystem:CloseObtainItemsUI()
end

function c_UMG_Common_ObtainItemsUI:ProcessItemStack()
  local MaxStackCount = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "ObtainItemsUIAutoStack") or 999)
  local NewItemList = {}
  local ItemGroups = {}
  for _, Item in pairs(self.ItemListData) do
    Item.num = Item.num or 1
    if MaxStackCount <= Item.num or Item.CornerTagTable ~= nil then
      table.insert(NewItemList, {
        id = Item.id,
        num = Item.num,
        SortOrder = Item.SortOrder or 0,
        CornerTagTable = Item.CornerTagTable
      })
    elseif not ItemGroups[Item.id] then
      ItemGroups[Item.id] = {
        num = Item.num,
        SortOrder = Item.SortOrder or 0,
        CornerTagTable = Item.CornerTagTable
      }
    else
      ItemGroups[Item.id].num = ItemGroups[Item.id].num + Item.num
    end
  end
  for ID, Item in pairs(ItemGroups) do
    local Remain = Item.num
    while Remain > 0 do
      local stackNum = math.min(Remain, MaxStackCount)
      table.insert(NewItemList, {
        id = ID,
        num = stackNum,
        SortOrder = Item.SortOrder or 0,
        CornerTagTable = Item.CornerTagTable
      })
      Remain = Remain - stackNum
    end
  end
  self.ItemListData = NewItemList
end

function c_UMG_Common_ObtainItemsUI:_ProcessItemsStack()
  local hash = {}
  local merged = {}
  for _, item in pairs(self.ItemListData) do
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
  self.ItemListData = merged
end

function c_UMG_Common_ObtainItemsUI:_GetItemStack(item)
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

function c_UMG_Common_ObtainItemsUI:ProcessItemSort()
  table.sort(self.ItemListData, function(a, b)
    local ItemAInfo = self.ItemTable[a.id]
    local ItemBInfo = self.ItemTable[b.id]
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

function c_UMG_Common_ObtainItemsUI:IsExistCharacter()
  for _, v in pairs(self.ItemListData) do
    local itemInfo = self.ItemTable[v.id]
    if nil ~= itemInfo then
      local ItemType = nil ~= self.ItemTableReader and self.ItemTableReader:GetItemTypeByID(v.id) or 0
      if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
        return true
      end
    end
  end
  return false
end

return c_UMG_Common_ObtainItemsUI
