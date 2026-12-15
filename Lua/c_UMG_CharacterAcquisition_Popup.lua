local c_UMG_CharacterAcquisition_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterAcquisition_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Identity = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharacterName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharacterType = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_GamePad_LS = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_GamePad_B = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Vis_GamePad_LS = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Vis_GamePad_B = UE.ESlateVisibility.SelfHitTestInvisible
  self.ItemClickHandle = {}
  self.CharacterData = {}
  self.itemListData = {}
  self.CharacterAcquisitionSystem = self:GetSubModuleSystem("CharacterAcquisitionSys")
  self.ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  self.ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CharacterAcquisition_Popup:OnUnInitialize()
  self:Reset()
  if self.InputDeviceChangedHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CharacterAcquisition_Popup:Reset()
  self:CleanItem()
  self:UnRegisterInitEvt()
end

function c_UMG_CharacterAcquisition_Popup:RegisterInitEvt()
  self.ListItem = self.WidgetBP.List_Item
  self.EntryInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListItem.BP_OnEntryInitialized, self, self.OnItemEntryInitialized)
  self.EntryInitReleasedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.ListItem.BP_OnEntryReleased, self, self.OnItemEntryReleased)
  self.NameBoardList = self.WidgetBP.Character_NameBoard.List_Level
  self.ListStarHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.NameBoardList.BP_OnEntryInitialized, self, self.OnListStarEntryInitialized)
  self.ListStarReleasedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.NameBoardList.BP_OnEntryReleased, self, self.OnListStarEntryReleased)
end

function c_UMG_CharacterAcquisition_Popup:UnRegisterInitEvt()
  if self.EntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryInitHandle)
    self.EntryInitHandle = nil
  end
  if self.ListStarHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListStarHandle)
    self.ListStarHandle = nil
  end
  if self.EntryInitReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryInitReleasedHandle)
    self.EntryInitReleasedHandle = nil
  end
  if self.ListStarReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListStarReleasedHandle)
    self.ListStarReleasedHandle = nil
  end
end

function c_UMG_CharacterAcquisition_Popup:OnShow()
  self:RegisterInitEvt()
  self:OnCharacterAcquisitionUIShow()
end

function c_UMG_CharacterAcquisition_Popup:OnHidden()
  self:Reset()
end

function c_UMG_CharacterAcquisition_Popup:OnCharacterAcquisitionUIShow()
  local data = self.CharacterAcquisitionSystem:GetCharacterData()
  if not data then
    return
  end
  self.CharacterData = data
  self.itemListData = data.ExtraAwardList or {}
  local rareTable = self:GetPCharacterTableData()
  local Star = rareTable and self:GetPCharacterTableData().Rare_Type or 0
  self:ShowCharacterUI()
  local Args = {
    WidgetBP = self.WidgetBP,
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayGetCharacterAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  if Star >= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
    self:ShowSSRUI()
    Args.AnimationName = "Gold_In"
  else
    self:ShowNonSSRUI()
    Args.AnimationName = "Purple_In"
  end
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_CharacterAcquisition_Popup:OnPlayGetCharacterAnimEnd()
  self.WidgetBP.Btn_Continue:SetVisibility(UE.ESlateVisibility.Visible)
  self.bAnimEnd = true
end

function c_UMG_CharacterAcquisition_Popup:ShowSSRUI()
  local motiveIdentityData = self:GetIdentityTableData()
  local itemIcon = motiveIdentityData.NewCharacrerIconPath or ""
  if "" ~= itemIcon then
    self.IconLoader:LoadIcon(itemIcon, self, self.OnLoadTextureIcon, self.WidgetBP.Img_Identity)
  end
  self.WidgetBP.Top_Light_Switch:SetActiveWidgetIndex(0)
  self.WidgetBP.BG_FX_Switch:SetActiveWidgetIndex(0)
end

function c_UMG_CharacterAcquisition_Popup:ShowNonSSRUI()
  self.WidgetBP.Top_Light_Switch:SetActiveWidgetIndex(1)
  self.WidgetBP.BG_FX_Switch:SetActiveWidgetIndex(1)
end

function c_UMG_CharacterAcquisition_Popup:ShowCharacterUI()
  local motiveIdentityData = self:GetIdentityTableData()
  self:SetWidgetLuaBindingLocalizedText("Identity", motiveIdentityData.Name)
  local cData = self:GetCharacterTableData()
  local pData = self:GetPCharacterTableData()
  if cData.Name then
    self:SetWidgetLuaBindingLocalizedText("CharacterName", cData.Name)
  end
  if cData.Title then
    self:SetWidgetLuaBindingLocalizedText("CharacterType", cData.Title)
  end
  local DeviceID = _SP.GameSettingSystem:GetCurrentInputDevice()
  local Text_ContinueID = 2 == DeviceID and 1011500001 or 1900999014
  self.WidgetBP.Txt_Continue:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Text_ContinueID))
  local widget = self.WidgetBP.Character_NameBoard
  if not widget then
    return
  end
  if cData.Name then
    widget.Txt_Name:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    widget.Txt_Name:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if cData.Title then
    widget.Txt_Type:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    widget.Txt_Type:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.CharacterData.IsNew then
    widget.Img_New:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    widget.Img_New:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local imgCharacter = ""
  if self.PlayerDetailDataModule ~= nil then
    imgCharacter = self.PlayerDetailDataModule:GetCharacterImgFromTable(self.CharacterData.CharacterID) or ""
  end
  if "" ~= imgCharacter then
    self.IconLoader:LoadIcon(imgCharacter, self, self.OnLoadIcon, self.WidgetBP.Img_Character_While)
    self.IconLoader:LoadIcon(imgCharacter, self, self.OnLoadTextureIcon, self.WidgetBP.Img_Character_Black)
  end
  local itemIcon = ""
  if motiveIdentityData.IconPath then
    itemIcon = motiveIdentityData.IconPath
  end
  if "" ~= itemIcon then
    self.IconLoader:LoadIcon(itemIcon, self, self.OnLoadIcon, widget.Img_Icon)
  end
  local elementIcon, elementGlowIcon, vfxColor = "", "", ""
  local eleType = tonumber(pData.Element_Type)
  local elementIconInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, eleType)
  if elementIconInfo then
    elementIcon = elementIconInfo.ElementIconColor
    elementGlowIcon = elementIconInfo.ElementIcon
    vfxColor = elementIconInfo.ElementIcon_Glow_Color
  end
  if "" ~= elementIcon then
    self.IconLoader:LoadIcon(elementIcon, self, self.OnLoadIcon, widget.Img_ElementIcon)
  end
  if "" ~= elementGlowIcon then
    self.IconLoader:LoadIcon(elementGlowIcon, self, self.OnLoadTextureIcon, widget.Img_ElementIcon_Glow)
  end
  if nil ~= vfxColor then
    vfxColor = _SP.UIUtil.HexToFLinearColor(vfxColor .. "FF")
    widget.VFX_Glow:SetColorAndOpacity(vfxColor)
  end
  local star = self:GetPCharacterTableData().Rare_Type or 0
  widget.List_Level:BP_SetListItems(star)
  self:RefreshItem(self.itemListData)
  local raretype
  if pData.Rare_Type == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
    raretype = self.WidgetBP.Character_RareType_SSR
  else
    raretype = self.WidgetBP.Character_RareType_SR
  end
  if raretype then
    self.WidgetBP.Image_Effect:SetColorAndOpacity(raretype)
  end
end

function c_UMG_CharacterAcquisition_Popup:RefreshItem(Items)
  self:CleanItem()
  self.ItemList = {}
  local Len = _SP.SPUtil.CountTableNum(Items)
  for k, v in pairs(Items) do
    local itemID = tonumber(v.item_id)
    local itemNum = tonumber(v.count)
    local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, itemID)
    local Rare = 1
    if ItemInfo then
      Rare = ItemInfo.Rare or 1
    else
      _SP.Logger.LogFormat(string.format("c_UMG_CharacterAcquisition_Popup itemID:%s", tostring(itemID)))
    end
    self.ItemList[#self.ItemList + 1] = {
      ItemID = itemID,
      ItemNum = itemNum,
      Rare = Rare
    }
  end
  table.sort(self.ItemList, function(a, b)
    return a.Rare > b.Rare
  end)
  self.WidgetBP.List_Item:BP_SetListItems(Len)
  if Len <= 0 then
    self.WidgetBP.VFX_R:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.VFX_R:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_CharacterAcquisition_Popup:CleanItem()
  for k, v in pairs(self.ItemClickHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.ItemClickHandle = {}
end

function c_UMG_CharacterAcquisition_Popup:OnItemEntryInitialized(DelegateID, ItemIndex, Widget)
  local Index = ItemIndex + 1
  if not Widget then
    return
  end
  if self.ItemClickHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ItemClickHandle[Index])
    self.ItemClickHandle[Index] = nil
  end
  self.ItemClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Item.Button_OnSele.OnClicked, self, function()
    self:OnRewardItemClicked(Index)
  end)
  local ItemIconPath = ""
  local RareIconPath = ""
  local ID = self.ItemList[Index].ItemID
  local Num = self.ItemList[Index].ItemNum
  local Rare = self.ItemList[Index].Rare
  RareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_2K, Rare)
  if self.ItemUITable then
    local ItemUIInfo = self.ItemUITable[ID]
    if ItemUIInfo then
      ItemIconPath = ItemUIInfo.Icon or ""
    end
  end
  local ItemUI = Widget.Item
  if not ItemUI then
    return
  end
  if "" ~= ItemIconPath then
    self.IconLoader:LoadIcon(ItemIconPath, self, self.OnLoadIcon, ItemUI.Image_ItemIcon)
  end
  if "" ~= RareIconPath then
    self.IconLoader:LoadIcon(RareIconPath, self, self.OnLoadIcon, ItemUI.Image_ItemBg)
  end
  ItemUI.TextBlock_ItemNum:SetText(Num)
end

function c_UMG_CharacterAcquisition_Popup:OnRewardItemClicked(DataIndex)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_CharacterAcquisition_Popup : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn("c_UMG_CharacterAcquisition_Popup : PopupSystem is nil")
    return
  end
  local ID = self.ItemList[DataIndex].ItemID
  local Num = self.ItemList[DataIndex].ItemNum
  local ItemListIds = {ID}
  local ItemNumList = {Num}
  local args = {
    ItemListIds = ItemListIds,
    CurClickIndex = 1,
    ItemNumList = ItemNumList
  }
  PopupSystem:OnShowPropsTips(args, "CharacterAcquisitionUI")
end

function c_UMG_CharacterAcquisition_Popup:OnListStarEntryInitialized(DelegateID, ItemIndex, Widget)
  Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterAcquisition_Popup:GetCharacterTableData()
  local CharacterID = self.CharacterData.CharacterID or 0
  local CharacterClientTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
  return CharacterClientTable or nil
end

function c_UMG_CharacterAcquisition_Popup:GetPCharacterTableData()
  local CharacterID = self.CharacterData.CharacterID or 0
  local CharacterClientTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, CharacterID)
  return CharacterClientTable or nil
end

function c_UMG_CharacterAcquisition_Popup:GetIdentityTableData()
  local CharacterClientTable = self:GetPCharacterTableData()
  if CharacterClientTable then
    local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, CharacterClientTable.Identity_Type)
    return motiveIdentityData or nil
  end
  return nil
end

function c_UMG_CharacterAcquisition_Popup:OnLoadIcon(Image, widget)
  if Image and widget then
    widget:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterAcquisition_Popup:OnLoadTextureIcon(Image, widget)
  if Image and widget then
    local ImageMaterial = widget:GetDynamicMaterial()
    if ImageMaterial then
      ImageMaterial:SetTextureParameterValue("BaseTexture", Image)
    end
  end
end

function c_UMG_CharacterAcquisition_Popup:OnItemEntryReleased(DelegateID)
  local num = self.ListItem:GetListItems()
  for i = 1, num do
    local widget = self.ListItem:GetEntryWidgetFromItem(i - 1)
    if not widget and self.ItemClickHandle[i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickHandle[i])
      self.ItemClickHandle[i] = nil
    end
  end
end

function c_UMG_CharacterAcquisition_Popup:OnListStarEntryReleased(DelegateID)
end

function c_UMG_CharacterAcquisition_Popup:Close_Btn_OnButtonClicked()
  self.WidgetBP:StopAllAnimations()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_CharacterAcquisition_Popup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    local Len = _SP.SPUtil.CountTableNum(self.itemListData)
    if (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape) and self.bAnimEnd then
      self:Close_Btn_OnButtonClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS and Len > 0 then
      self:OnRewardItemClicked(1)
      return true
    end
  end
  return false
end

function c_UMG_CharacterAcquisition_Popup:OnInputDeviceChanged(DeviceType)
  local Len = _SP.SPUtil.CountTableNum(self.itemListData)
  local Vis_GamePad_B = 2 == DeviceType and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_GamePad_LS = 2 == DeviceType and Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Text_ContinueID = 2 == DeviceType and 1011500001 or 1900999014
  self:SetWidgetLuaBindingValue("Vis_GamePad_B", Vis_GamePad_B)
  self:SetWidgetLuaBindingValue("Vis_GamePad_LS", Vis_GamePad_LS)
  self.WidgetBP.Txt_Continue:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Text_ContinueID))
end

return c_UMG_CharacterAcquisition_Popup
