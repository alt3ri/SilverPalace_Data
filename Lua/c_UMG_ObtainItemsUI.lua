local c_UMG_ObtainItemsUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ObtainItemsUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    GetItemText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClickCloseText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ListHeight = _SP.CommonDefine.WidgetLuaBindingType.float,
    ListWidth = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.ItemListData = {}
  self.ItemListLen = 0
  self.ItemBind = {}
  self.ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  self.ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  end
  self.ObtainItemSystem = self.ParentSubModule:GetSubModuleSystem("ObtainItemData")
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.InitializedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.CustomFallView_ObtainItems.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.ReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomFallView_ObtainItems.BP_OnEntryReleased, self, self.OnEntryReleased)
end

function c_UMG_ObtainItemsUI:OnUnInitialize()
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
  for k, v in pairs(self.ItemBind) do
    self:ClearMainBind(k)
  end
end

function c_UMG_ObtainItemsUI:InitUniFallView(ItemListData)
  self.ItemListData = {}
  if ItemListData then
    self.ItemListData = ItemListData
  end
  local bAllisCharacter = false
  for k, v in pairs(self.ItemListData) do
    local ItemType = self.ItemTableReader ~= nil and self.ItemTableReader:GetItemTypeByID(v.id) or 0
    if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
      bAllisCharacter = true
      break
    end
  end
  local localTransID = bAllisCharacter and 1010700142 or 1010700013
  self:SetWidgetLuaBindingLocalizedText("GetItemText", localTransID)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Title_1_Text", localTransID)
  if self.ItemListData and _SP.SPUtil.CountTableNum(self.ItemListData) > 0 then
    self.ItemListLen = _SP.SPUtil.CountTableNum(self.ItemListData)
    table.sort(self.ItemListData, function(a, b)
      local ItemAInfo = self.ItemTable[a.id]
      local ItemBInfo = self.ItemTable[b.id]
      local rareA = ItemAInfo.Rare and ItemAInfo.Rare or 0
      local rareB = ItemBInfo.Rare and ItemBInfo.Rare or 0
      local TypeA = self.ItemTableReader ~= nil and self.ItemTableReader:GetItemTypeByID(a.id) or 0
      local TypeB = self.ItemTableReader ~= nil and self.ItemTableReader:GetItemTypeByID(b.id) or 0
      local itemIDA = a.id and a.id or 0
      local itemIDB = b.id and b.id or 0
      local itemNumA = a.num and a.num or 0
      local itemNumB = b.num and b.num or 0
      if rareA == rareB then
        return itemIDA < itemIDB
      else
        return rareA > rareB
      end
    end)
    local WidgetTypeTable = {}
    for k, v in pairs(self.ItemListData) do
      local ItemType = self.ItemTableReader ~= nil and self.ItemTableReader:GetItemTypeByID(v.id) or 0
      if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
        WidgetTypeTable[#WidgetTypeTable + 1] = 0
      else
        WidgetTypeTable[#WidgetTypeTable + 1] = 1
      end
    end
    self.WidgetBP.CustomFallView_ObtainItems:SetEntryList(WidgetTypeTable)
  end
  self:LayoutSet()
end

function c_UMG_ObtainItemsUI:OnEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    local ItemIconPath = ""
    local RareIconPath = ""
    if self.ItemTable then
      local ItemInfo = self.ItemTable[self.ItemListData[Index].id]
      if ItemInfo then
        local RareIconPathId = ItemInfo.Rare or 1
        RareIconPathId = tonumber(RareIconPathId)
        RareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, RareIconPathId)
      end
    end
    if self.ItemUITable then
      local ItemUIInfo = self.ItemUITable[self.ItemListData[Index].id]
      if ItemUIInfo then
        ItemIconPath = ItemUIInfo.Icon or ""
      end
    end
    self.ItemBind[Index] = {}
    if 0 == self.WidgetBP.CustomFallView_ObtainItems:GetEntryClassIndex(Index - 1) then
      self.ItemBind[Index].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnItemClicked, Index, true)
      self.ItemBind[Index].Hover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnHovered, self, self.OnItemHovered, Index, true)
      self.ItemBind[Index].Unhover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnUnhovered, self, self.OnItemUnhovered, Index, true)
      self:InitCharacterListChild(Index, RareIconPath)
      Widget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Text_Level:SetText("1")
      local Item = self.ItemListData[Index]
      local ItemInfo = self.ItemTable[Item.id]
      local CharacterInfo_P = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, tonumber(ItemInfo.Param[1]))
      local Element = CharacterInfo_P.Element_Type
      local ElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, Element)
      self.IconLoad:LoadIcon(ElementInfo.ElementIconColor, self, self.OnLoadIcon, Index, "Image_Icon")
      local CharacterInfo_C = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, tonumber(ItemInfo.Param[1]))
      local CharacterCard = CharacterInfo_C.CardIcon
      local IconPath = CharacterCard
      local ItemIconPath = IconPath
      self.IconLoad:LoadIcon(ItemIconPath, self, self.OnLoadIconMaterial, Index, "Image_Head")
      self.IconLoad:LoadIcon(RareIconPath, self, self.OnLoadIcon, Index, "Image_BG")
    elseif 1 == self.WidgetBP.CustomFallView_ObtainItems:GetEntryClassIndex(Index - 1) then
      self.ItemBind[Index].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_OnSele.OnClicked, self, self.OnItemClicked, Index, true)
      self.ItemBind[Index].Hover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_OnSele.OnHovered, self, self.OnItemHovered, Index, false)
      self.ItemBind[Index].Unhover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_OnSele.OnUnhovered, self, self.OnItemUnhovered, Index, false)
      local Count = self.ItemListData[Index].num
      local CountStr = tostring(Count)
      Widget.TextBlock_ItemNum:SetText(CountStr)
      if "" ~= ItemIconPath then
        self.IconLoad:LoadIcon(ItemIconPath, self, self.OnLoadIcon, Index, "Image_ItemIcon")
      end
      if "" ~= RareIconPath and RareIconPath then
        self.IconLoad:LoadIcon(RareIconPath, self, self.OnLoadIcon, Index, "Image_ItemBg")
      end
    end
  end
end

function c_UMG_ObtainItemsUI:OnEntryReleased(DelegateID, Index, Widget)
  self:ClearMainBind(Index + 1)
end

function c_UMG_ObtainItemsUI:ClearMainBind(Index)
  if self.ItemBind[Index].Click then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemBind[Index].Click)
    self.ItemBind[Index].Click = nil
  end
  if self.ItemBind[Index].Hover then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemBind[Index].Hover)
    self.ItemBind[Index].Hover = nil
  end
  if self.ItemBind[Index].Unhover then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemBind[Index].Unhover)
    self.ItemBind[Index].Unhover = nil
  end
  self.ItemBind[Index] = nil
end

function c_UMG_ObtainItemsUI:OnItemClicked(DelegateID, Index, bIsCharacter)
  local Widget = self.WidgetBP.CustomFallView_ObtainItems:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  if bIsCharacter then
    Widget:PlayAnimation(Widget.Character_Click, 0, 1, 0, 1, true)
  else
    Widget:PlayAnimation(Widget.Mid2K_Click, 0, 1, 0, 1, true)
  end
  self.ItemIndex = Index
  self.bOpenItemDetail = true
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_ObtainItemsUI : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local a = {}
  for _, v in pairs(self.ItemListData) do
    a[#a + 1] = v.id
  end
  local args = {
    ItemListIds = a,
    CurClickIndex = self.ItemIndex
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_ObtainItemsUI:OnItemHovered(delegateID, Index, bIsCharacter)
  local Widget = self.WidgetBP.CustomFallView_ObtainItems:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  self.HoveredItemIndex = Index
  if bIsCharacter then
    Widget.Image_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Image_OnSele:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ObtainItemsUI:OnItemUnhovered(delegateID, Index, bIsCharacter)
  local Widget = self.WidgetBP.CustomFallView_ObtainItems:GetEntryWidgetFromItem(Index - 1)
  if not Widget then
    return
  end
  if bIsCharacter then
    Widget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Image_OnSele:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ObtainItemsUI:OnShow()
  self:SetWidgetLuaBindingLocalizedText("ClickCloseText", 1010700083)
  self.ItemIndex = 0
  self.bOpenItemDetail = false
  self:PlayAnimation("ObtainItem_In")
end

function c_UMG_ObtainItemsUI:OnHidden()
  self.ItemIndex = 0
  self.bOpenItemDetail = false
  self.ItemListLen = 0
end

function c_UMG_ObtainItemsUI:OnKeyHappened_UIManager(bIsPressed, UIInputEvent)
  if not bIsPressed then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Up then
    self:OnClickDUpKey()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    local Widget = self.WidgetBP
    Widget:StopAllAnimations()
    self:OnClickBackKey()
    return true
  end
  return false
end

function c_UMG_ObtainItemsUI:OnClickBackKey()
  self:Exit_Button_OnButtonClicked()
end

function c_UMG_ObtainItemsUI:OnClickDUpKey()
  self:OnItemClicked(-1, self.HoveredItemIndex)
end

function c_UMG_ObtainItemsUI:Exit_Button_OnButtonClicked()
  self.ObtainItemSystem:CloseObtainItemsUI()
end

function c_UMG_ObtainItemsUI:OnLoadIcon(Texture, Index, ChildName)
  if not Texture then
    return
  end
  local Widget = self.WidgetBP.CustomFallView_ObtainItems:GetEntryWidgetFromItem(Index - 1)
  if Widget and Widget[ChildName] then
    Widget[ChildName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_ObtainItemsUI:OnLoadIconMaterial(Texture, Index, ChildName)
  if not Texture then
    return
  end
  local Widget = self.WidgetBP.CustomFallView_ObtainItems:GetEntryWidgetFromItem(Index - 1)
  if Widget then
    local ImageMaterial = Widget[ChildName]:GetDynamicMaterial()
    if ImageMaterial then
      ImageMaterial:SetTextureParameterValue("BaseTexture", Texture)
    end
  end
end

function c_UMG_ObtainItemsUI:LayoutSet()
  local Width = 0
  local Height = 0
  if self.ItemListLen > 0 and self.ItemListLen < 9 then
    Width = self.ItemListLen * 244
    Height = 285
  elseif self.ItemListLen > 8 and self.ItemListLen < 17 then
    Width = 1952
    Height = 570
  else
    _SP.Logger.Log("c_UMG_Popup_ObtainItemsUI LayoutSet() over max num")
    Width = 1952
    Height = 713
  end
  self:SetWidgetLuaBindingValue("ListWidth", Width)
  self:SetWidgetLuaBindingValue("ListHeight", Height)
end

return c_UMG_ObtainItemsUI
