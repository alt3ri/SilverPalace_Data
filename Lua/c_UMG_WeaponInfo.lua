local c_UMG_WeaponInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WeaponInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMGItemGet = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveAttr1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveAttr2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveAttr1Num = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveAttr2Num = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveSkillName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarLevel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveSkillDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveSkillInfo = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEquip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShowUseMotive = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MotiveAttr = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SourceVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CollectionVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LockVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IsUnLockedVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IsLockedVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Decompose_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_AttributeIcon_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_AttrTittle_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_AttrNum_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_AttributeIcon_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_AttrTittle_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_AttrNum_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Button_NewStyle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.DecomposeUIModule = self:GetOtherSubModule("DecomposeUI")
  self.BagShowSystem = self.ParentSubModule:GetSubModuleSystem("BagShow")
  self.bindLoad = {}
  self.jumpListFinished = false
  self.bIsDecompose = false
  self.BindClickJump = {}
  self.bindHovered = {}
  self.bindUnHovered = {}
  self.bindPressed = {}
  self.SourceDatas = {}
  self.bindReleased = {}
  self.bindAttrData = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_PropertyItem.BP_OnEntryInitialized, self, self.MotiveAttrDescEntryInitialized)
end

function c_UMG_WeaponInfo:OnUnInitialize()
  self:OnHidden()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.jumpListFinished = false
  if self.bindInitJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitJump)
    self.bindInitJump = nil
  end
  if self.bindReleaseJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindReleaseJump)
    self.bindReleaseJump = nil
  end
  if self.bindAttrData then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindAttrData)
    self.bindAttrData = nil
  end
  if self.bindJumpFinished then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindJumpFinished)
    self.bindJumpFinished = nil
  end
end

function c_UMG_WeaponInfo:SetData(Data)
  self:OnHidden()
  self.bIsDecompose = false
  self:SetWidgetLuaBindingValue("LockVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("CollectionVis", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Button_Decompose_Text_Info_Text", 1010700070)
  self:SetWidgetLuaBindingLocalizedText("UMGItemGet", 1010700071)
  self.Data = Data
  self:PlayAnimation("Common_In")
  if not self.Data then
    _SP.Logger.LogWarn("c_UMG_BagItemInfo:SetData: Data is nil")
    return
  end
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if playerDetailDataModule then
    local motiveID = Data.UniqueID
    local itemName = playerDetailDataModule:GetMotiveName(motiveID)
    local itemRare = Data.Rare
    local itemTypeDescID = playerDetailDataModule:GetMotiveTypeDesc(motiveID)
    local itemTypeDesc = "" ~= itemTypeDescID and _SP.MultiLanguageManager:GetLanguageTransData(itemTypeDescID) or ""
    self:SetWidgetLuaBindingLocalizedText("ItemName", itemName)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("ItemNum", "<BagInfo_ItemNum>1</>")
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("ItemType", itemTypeDesc)
    local itemInfo = playerDetailDataModule:GetMotiveDesc(motiveID)
    if -1 ~= itemInfo then
      self:SetWidgetLuaBindingLocalizedText("MotiveSkillInfo", itemInfo)
    else
      self:SetWidgetLuaBindingValue("MotiveSkillInfo", "")
    end
    local motiveRefine = playerDetailDataModule:GetMotiveRefine(motiveID)
    local itemIconName = playerDetailDataModule:GetMotiveIconPath(motiveID)
    local itemBgName = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, tonumber(itemRare))
    if itemIconName and "" ~= itemIconName then
      self.IconLoader:LoadIcon(itemIconName, self, self.OnLoadIcon, "Image_ItemIcon")
    else
      _SP.Logger.LogWarn("c_UMG_BagItemInfo:SetData: itemIconName  is nil")
    end
    if itemBgName then
      self.IconLoader:LoadIcon(itemBgName, self, self.OnLoadIcon, "Image_Quality")
    else
      _SP.Logger.LogWarn("c_UMG_BagItemInfo:SetData: itemBgName  is nil")
    end
    self:SetWidgetLuaBindingLocalizedText("StarText", 1010700079, nil, motiveRefine)
    self:SetWidgetLuaBindingValue("StarLevel", motiveRefine)
    local motiveLevel = playerDetailDataModule:GetMotiveLevel(motiveID)
    self:SetWidgetLuaBindingValue("MotiveLevel", _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveLevel)
    local motiveData = Data
    local ownCharacterID = motiveData.OwnerInstID
    if 0 == ownCharacterID then
      self:SetWidgetLuaBindingValue("ShowUseMotive", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("ShowUseMotive", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText("MotiveEquip", 1010900010)
      local headIconName = playerDetailDataModule:GetCharacterHeadIcon(ownCharacterID)
      local headIconPath = headIconName
      self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadHeadIcon)
    end
    local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, motiveData.Identity)
    self:SetWidgetLuaBindingLocalizedText("MotiveAttr", 1010900037, _SP.LocalizeUtil.LocalizeMark(0), motiveIdentityData.Name)
    local motiveEffecetName = playerDetailDataModule:GetMotiveEffectName(motiveID)
    local motiveEffecetDesc, DescNums = playerDetailDataModule:GetMotiveEffectDesc(motiveID)
    if -1 ~= motiveEffecetName then
      self:SetWidgetLuaBindingLocalizedText("MotiveSkillName", motiveEffecetName)
    end
    if -1 ~= motiveEffecetDesc then
      self:SetWidgetLuaBindingLocalizedText("MotiveSkillDesc", motiveEffecetDesc, nil, table.unpack(DescNums))
    end
    self.isLocked = motiveData.LockState
    if self.bindMotiveLocked then
      playerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
    end
    self.bindMotiveLocked = playerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnShowLocked)
    if 1 == self.isLocked then
      if self.WidgetBP.UMG_BagItem_Lock_Btn then
        self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_Locked)
      end
      self:SetWidgetLuaBindingValue("IsLockedVis", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("IsUnLockedVis", UE.ESlateVisibility.Collapsed)
    else
      if self.WidgetBP.UMG_BagItem_Lock_Btn then
        self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_NotLocked)
      end
      self:SetWidgetLuaBindingValue("IsLockedVis", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("IsUnLockedVis", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    local motiveAttrData = playerDetailDataModule:GetMotiveLevelUpAttribute(motiveID)
    if motiveAttrData then
      table.sort(motiveAttrData, function(a, b)
        local AmainAttr = a.ID == motiveData.MainAttribute and not a.IsPercentValue
        local BmainAttr = b.ID == motiveData.MainAttribute and not b.IsPercentValue
        if AmainAttr ~= BmainAttr then
          return AmainAttr and not BmainAttr
        elseif a.order ~= b.order then
          return a.order < b.order
        elseif a.IsPercent ~= b.IsPercent then
          return a.IsPercent and not b.IsPercent
        end
        return false
      end)
      local motiveAttr = {}
      for _, attr in pairs(motiveAttrData) do
        motiveAttr[#motiveAttr + 1] = {
          Name = attr.ShowName,
          Value = attr.ValueAfter,
          IconPath = attr.Icon,
          IsMainAttr = motiveAttr.ID == motiveData.MainAttribute
        }
      end
      self.motiveAttr = motiveAttr
      if motiveAttr then
        local AttrNum = _SP.SPUtil.CountTableNum(motiveAttr)
        local itemNum = self.WidgetBP.List_PropertyItem:GetListItems()
        local high = 61 * AttrNum
        self.WidgetBP.SizeBox_PropertyItem:SetHeightOverride(high)
        if AttrNum ~= itemNum then
          self.WidgetBP.List_PropertyItem:BP_SetListItems(AttrNum)
        else
          self.WidgetBP.List_PropertyItem:BP_ResetItems(AttrNum)
        end
      else
        _SP.Logger.LogError("c_UMG_WeaponInfo:SetData:motiveAttr is nil")
      end
    else
      _SP.Logger.Log("c_UMG_WeaponInfo:SetData:motiveAttrData is nil")
      self.WidgetBP.List_PropertyItem:BP_SetListItems(0)
    end
  end
  self.SourceDatas = {}
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local ItemConfig = ItemTableReader and ItemTableReader:GetItemInfoById(Data.ItemID)
  local access_path = self:GetOtherSubModule("AccessPath")
  local paths = access_path and access_path:BuildAccessPathDataList(ItemConfig and ItemConfig.AccessPathIDs) or {}
  if #paths <= 0 then
    self:SetWidgetLuaBindingValue("SourceVis", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("SourceVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self.SourceDatas = paths
  local len = #self.SourceDatas
  local listLen = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryListNum()
  if len <= 0 then
    return
  end
  if listLen > 0 and self.jumpListFinished then
    if len == listLen then
      self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:ResetAllItems()
    else
      self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:BP_ResetItems(len)
    end
  else
    if self.bindInitJump then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitJump)
      self.bindInitJump = nil
    end
    self.bindInitJump = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList.BP_OnEntryInitialized, self, self.JumpEntryInitialized)
    self.jumpListFinished = false
    if self.bindJumpFinished then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindJumpFinished)
      self.bindJumpFinished = nil
    end
    self.bindJumpFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList.BP_OnListInitFinished, self, self.OnListEntryInitFinished)
    self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:BP_SetListItems(#self.SourceDatas)
  end
  self:PlayAnimation("Common_In")
end

function c_UMG_WeaponInfo:OnListEntryInitFinished()
  self.jumpListFinished = true
end

function c_UMG_WeaponInfo:MotiveAttrDescEntryInitialized(delegateID, index, widget)
  local LuaIndex = index + 1
  if 1 == LuaIndex and self.motiveAttr[LuaIndex].IsMainAttr then
    widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(0)
  else
    widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(1)
  end
  widget.SPRichTextBlock_AttrTittle:SetText(self.motiveAttr[LuaIndex].Name)
  widget.SPRichTextBlock_AttrTittle_1:SetText(self.motiveAttr[LuaIndex].Name)
  widget.SPRichTextBlock_AttrNum_1:SetText(self.motiveAttr[LuaIndex].Value)
  widget.SPRichTextBlock_AttrNum:SetText(self.motiveAttr[LuaIndex].Value)
  if self.motiveAttr[LuaIndex].IconPath then
    self.IconLoader:LoadIcon(self.motiveAttr[LuaIndex].IconPath, self, self.OnLoadAttrIcon, index)
  end
end

function c_UMG_WeaponInfo:OnShowJumpList()
  local len = #self.SourceDatas
  local listLen = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryListNum()
  if len <= 0 then
    return
  end
  if len > listLen then
    self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:AddItems(len - listLen)
    local listTArray = _SP.TypeConversion.toLuaTArray(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryIndexArray())
    for i = 1, len do
      local widget = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryWidgetFromItem(listTArray[i])
      self:JumpEntryInitialized(0, listTArray[i], widget)
    end
  elseif len == listLen then
    local listTArray = _SP.TypeConversion.toLuaTArray(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryIndexArray())
    for i = 1, len do
      local widget = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryWidgetFromItem(listTArray[i])
      self:JumpEntryInitialized(0, listTArray[i], widget)
    end
  else
    local listTArray1 = _SP.TypeConversion.toLuaTArray(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryIndexArray())
    for i = len + 1, listLen do
      self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:RemoveItemByIndex(listTArray1[i])
    end
    local listTArray = _SP.TypeConversion.toLuaTArray(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryIndexArray())
    for i = 1, len do
      local widget = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryWidgetFromItem(listTArray[i])
      self:JumpEntryInitialized(0, listTArray[i], widget)
    end
  end
end

function c_UMG_WeaponInfo:JumpEntryInitialized(delegateID, index, widget)
  local dataIndex = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetIndexInList(index) + 1
  index = index + 1
  local sourceData = self.SourceDatas[dataIndex]
  if not sourceData or not widget then
    return
  end
  if type(sourceData) == "number" then
    widget.Button_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    if widget.Image_2 then
      widget.Image_2:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local Desc = _SP.MultiLanguageManager:GetLanguageTransData(sourceData)
    widget.TextBlock_Normal:SetText(Desc)
    widget.TextBlock_Locked:SetText(Desc)
  else
    local Desc = sourceData.Title
    local isUnLocked = sourceData:CanJump()
    if Desc then
      widget.TextBlock_Normal:SetText(Desc)
      widget.TextBlock_Locked:SetText(Desc)
    end
    if isUnLocked then
      widget.WidgetSwitcher:SetActiveWidgetIndex(0)
    else
      widget.WidgetSwitcher:SetActiveWidgetIndex(1)
    end
    widget.Button_Select:SetVisibility(UE.ESlateVisibility.Visible)
    if widget.Image_2 then
      widget.Image_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  if self.BindClickJump[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickJump[index])
  end
  if widget.Image_Hover then
    widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if widget.Overlay_Focus then
    widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.BindClickJump[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnClicked, self, self.OnClickedJump, sourceData)
  if self.bindHovered[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindHovered[index])
  end
  self.bindHovered[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnHovered, self, self.OnHovered, widget, index)
  if self.bindUnHovered[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindUnHovered[index])
  end
  self.bindUnHovered[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnUnHovered, self, self.OnUnHovered, widget)
  if self.bindPressed[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindPressed[index])
  end
  self.bindPressed[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnPressed, self, self.OnPressed, widget)
  if self.bindReleased[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindReleased[index])
  end
  self.bindReleased[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnReleased, self, self.OnReleased, widget)
end

function c_UMG_WeaponInfo:JumpEntryReleased(delegateID, index, widget)
  index = index + 1
  if self.BindClickJump[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindClickJump[index])
    self.BindClickJump[index] = nil
  end
  if self.bindHovered[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindHovered[index])
    self.bindHovered[index] = nil
  end
  if self.bindUnHovered[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindUnHovered[index])
    self.bindUnHovered[index] = nil
  end
  if self.bindPressed[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindPressed[index])
    self.bindPressed[index] = nil
  end
  if self.bindReleased[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindReleased[index])
    self.bindReleased[index] = nil
  end
end

function c_UMG_WeaponInfo:OnClickedJump(DeleID, sourceData)
  local isUnLocked = sourceData:CanJump()
  if not isUnLocked then
    local popup = self:GetOtherSubModule("Popup")
    if popup then
      popup:ShowToastWidgetByID(1010700122)
      return
    end
  end
  sourceData:ExecuteJump()
end

function c_UMG_WeaponInfo:OnHovered(DeleID, Widget, index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if Widget then
      self.WidgetBP.ScrollBox_Content:ScrollWidgetIntoView(Widget, true, 1, 0)
    end
    self.HoverItemIndex = index
  elseif Widget and Widget.Image_Hover then
    Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WeaponInfo:OnUnHovered(DeleID, Widget)
  if Widget and Widget.Image_Hover then
    Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WeaponInfo:OnPressed(DeleID, Widget)
  if Widget then
    Widget:SetRenderOpacity(0.6)
  end
end

function c_UMG_WeaponInfo:OnReleased(DeleID, Widget)
  if Widget then
    Widget:SetRenderOpacity(1)
  end
end

function c_UMG_WeaponInfo:OnLoadAttrIcon(Icon, index)
  local Widget = self.WidgetBP.List_PropertyItem:GetEntryWidgetFromItem(index - 1)
  if Icon and Widget then
    Widget.Image_AttributeIcon_1:SetBrushFromTexture(Icon)
    Widget.Image_AttributeIcon:SetBrushFromTexture(Icon)
  end
end

function c_UMG_WeaponInfo:OnLoadIcon(Icon, name)
  if Icon then
    self.WidgetBP[name]:SetBrushFromTexture(Icon)
  end
end

function c_UMG_WeaponInfo:OnLoadHeadIcon(Icon)
  if Icon then
    local headMaterial = self.WidgetBP.Image_CharacterHeadIcon:GetDynamicMaterial()
    headMaterial:SetTextureParameterValue("BaseTexture", Icon)
  end
end

function c_UMG_WeaponInfo:OnShow()
  self.bindReleaseJump = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList.BP_OnEntryReleased, self, self.JumpEntryReleased)
  if self.DecomposeUIModule ~= nil and self.DecomposeUIModule:GetBIsActive() then
    self.Bind_DecomposeItemUpdate = self.DecomposeUIModule:RegisterOnSelectItemUpdate(self, self.SetDecomposeData)
  end
  self.WidgetBP.Button_Short_Decompose:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_WeaponInfo:OnHidden()
  if _SP.SPUtil.CountTableNum(self.bindLoad) > 0 then
    for k, v in pairs(self.bindLoad) do
      _SP.LoadManager:ReleaseLoadHandle(v)
    end
    self.bindLoad = {}
  end
  if _SP.SPUtil.CountTableNum(self.BindClickJump) > 0 then
    for _, v in pairs(self.BindClickJump) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.BindClickJump = {}
  end
  if _SP.SPUtil.CountTableNum(self.bindHovered) > 0 then
    for _, v in pairs(self.bindHovered) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.bindHovered = {}
  end
  if _SP.SPUtil.CountTableNum(self.bindPressed) > 0 then
    for _, v in pairs(self.bindPressed) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.bindPressed = {}
  end
  if _SP.SPUtil.CountTableNum(self.bindUnHovered) > 0 then
    for _, v in pairs(self.bindUnHovered) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.bindUnHovered = {}
  end
  if _SP.SPUtil.CountTableNum(self.bindReleased) > 0 then
    for _, v in pairs(self.bindReleased) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.bindReleased = {}
  end
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if playerDetailDataModule and self.bindMotiveLocked then
    playerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
    self.bindMotiveLocked = nil
  end
  if nil ~= self.DecomposeUIModule and nil ~= self.Bind_DecomposeItemUpdate then
    self.DecomposeUIModule:UnRegisterOnSelectItemUpdate(self.Bind_DecomposeItemUpdate)
  end
  self.BagListItemIndex = nil
  self.HoverItemIndex = nil
  self.motiveAttr = nil
end

function c_UMG_WeaponInfo:BindEvent_Button_Decompose_ButtonClickedEvent()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
    MotiveUID = self.Data.UniqueID
  }, "Motive")
end

function c_UMG_WeaponInfo:BindEvent_Button_Short_Decompose_ButtonClickedEvent()
  self.ViewModel:GetWidgetLuaObject("UMG_BagMain"):Button_Decompose_OnButtonClicked()
end

function c_UMG_WeaponInfo:Btn_Lock_OnButtonClicked()
  if 0 == self.isLocked then
  else
  end
  local InputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 == InputDevice then
    self:Btn_Lock_OnButtonPressed()
    self:Btn_Lock_OnButtonReleased()
  end
end

function c_UMG_WeaponInfo:Btn_Lock_OnButtonHovered()
  if not self.WidgetBP.UMG_BagItem_Lock_Btn then
    return
  end
  if 1 == self.isLocked then
    self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_Locked_Hover)
  else
    self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_NotLocked_Hover)
  end
end

function c_UMG_WeaponInfo:Btn_Lock_OnButtonPressed()
  if not self.WidgetBP.UMG_BagItem_Lock_Btn or not self.WidgetBP.UMG_BagItem_Lock_Btn:IsValid() then
    return
  end
  if 1 == self.isLocked then
    self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_Locked_Click)
  else
    self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_NotLocked_Click)
  end
end

function c_UMG_WeaponInfo:Btn_Lock_OnButtonReleased()
  if not self.WidgetBP.UMG_BagItem_Lock_Btn or not self.WidgetBP.UMG_BagItem_Lock_Btn:IsValid() then
    return
  end
  local isLocked = 0 == self.isLocked and 1 or 0
  local MotiveUniqueID = self.Data.UniqueID
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if playerDetailDataModule then
    local motiveData = playerDetailDataModule:GetMotiveData(MotiveUniqueID)
    if not motiveData or motiveData.LockState == isLocked then
      return
    end
    playerDetailDataModule:Request_MotiveLock(MotiveUniqueID, isLocked)
    self.isLocked = isLocked
  end
end

function c_UMG_WeaponInfo:OnShowLocked(ID, lock_state)
  self.isLocked = lock_state and 1 or 0
  if 1 == self.isLocked then
    self:SetWidgetLuaBindingValue("IsLockedVis", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("IsUnLockedVis", UE.ESlateVisibility.Collapsed)
    if not self.WidgetBP.UMG_BagItem_Lock_Btn:IsValid() or not self.WidgetBP.UMG_BagItem_Lock_Btn then
      return
    end
    self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_Locked_In)
  else
    self:SetWidgetLuaBindingValue("IsLockedVis", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("IsUnLockedVis", UE.ESlateVisibility.SelfHitTestInvisible)
    if not self.WidgetBP.UMG_BagItem_Lock_Btn:IsValid() or not self.WidgetBP.UMG_BagItem_Lock_Btn then
      return
    end
    self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_NotLocked_In)
  end
end

function c_UMG_WeaponInfo:Btn_Lock_OnButtonUnhovered()
  if not self.WidgetBP.UMG_BagItem_Lock_Btn or not self.WidgetBP.UMG_BagItem_Lock_Btn:IsValid() then
    return
  end
  if 1 == self.isLocked then
    self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_Locked)
  else
    self.WidgetBP.UMG_BagItem_Lock_Btn:PlayAnimation(self.WidgetBP.UMG_BagItem_Lock_Btn.Anim_NotLocked)
  end
end

function c_UMG_WeaponInfo:SetBagListItemIndex(index)
  self.BagListItemIndex = index
end

function c_UMG_WeaponInfo:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    if not self.BagListItemIndex or self.BagListItemIndex < 0 then
      return false
    end
    local UMG_BagList = self.ViewModel:GetWidgetBlueprintObject("UMG_BagList")
    _SP.UIManager:SetNextNavigationTo(UMG_BagList.UniFallView_BagList, self.BagListItemIndex - 1)
    self.BagListItemIndex = nil
    return true
  end
  return false
end

function c_UMG_WeaponInfo:SetDecomposeData(Data)
  self:OnHidden()
  self.bIsDecompose = true
  self.WidgetBinding.HorizontalBox_Button_NewStyle_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CollectionVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.SourceVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.ShowUseMotive = UE.ESlateVisibility.Collapsed
  self.Data = Data
  if not self.Data then
    _SP.Logger.LogWarn("c_UMG_WeaponInfo:SetData: Data is nil")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    return
  end
  local MotiveUniqueID = Data.UniqueID
  local MotiveRefine = Data.Refine
  local MotiveLevel = Data.Level
  self.WidgetBinding.MotiveLevel = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. MotiveLevel
  self:SetWidgetLuaBindingLocalizedText("ItemName", PlayerDetailDataModule:GetMotiveName(MotiveUniqueID))
  self:SetWidgetLuaBindingLocalizedText("StarText", 1010700079, nil, MotiveRefine)
  self:SetWidgetLuaBindingValue("StarLevel", MotiveRefine)
  local ItemIconName = PlayerDetailDataModule:GetMotiveIconPath(MotiveUniqueID)
  local ItemBgName = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, tonumber(Data.Rare))
  if ItemIconName and "" ~= ItemIconName then
    self.IconLoader:LoadIcon(ItemIconName, self, self.OnLoadIcon, "Image_ItemIcon")
  end
  if ItemBgName then
    self.IconLoader:LoadIcon(ItemBgName, self, self.OnLoadIcon, "Image_Quality")
  end
  self.isLocked = Data.LockState
  if self.bindMotiveLocked then
    PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
  end
  self.bindMotiveLocked = PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnShowLocked)
  local LockAnim = 1 == self.isLocked and "Anim_Locked" or "Anim_NotLocked"
  local Vis_Lock = 1 == self.isLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_Unlock = 1 == self.isLocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  local Args = {
    WidgetBP = self.WidgetBP.UMG_BagItem_Lock_Btn,
    AnimationName = LockAnim
  }
  self:PlayUserWidgetAnimation(Args)
  self.WidgetBinding.IsLockedVis = Vis_Lock
  self.WidgetBinding.IsUnLockedVis = Vis_Unlock
  local MotiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, Data.Identity)
  local MotiveEffectName = PlayerDetailDataModule:GetMotiveEffectName(MotiveUniqueID)
  local MotiveEffectDesc, DescNum = PlayerDetailDataModule:GetMotiveEffectDesc(MotiveUniqueID)
  local BackgroundDesc = PlayerDetailDataModule:GetMotiveDesc(MotiveUniqueID)
  self:SetWidgetLuaBindingLocalizedText("MotiveAttr", 1010900037, _SP.LocalizeUtil.LocalizeMark(0), MotiveIdentityData.Name)
  if -1 ~= MotiveEffectName then
    self:SetWidgetLuaBindingLocalizedText("MotiveSkillName", MotiveEffectName)
  end
  if -1 ~= MotiveEffectDesc then
    self:SetWidgetLuaBindingLocalizedText("MotiveSkillDesc", MotiveEffectDesc, nil, table.unpack(DescNum))
  end
  if -1 ~= BackgroundDesc then
    self:SetWidgetLuaBindingLocalizedText("MotiveSkillInfo", BackgroundDesc)
  else
    self:SetWidgetLuaBindingValue("MotiveSkillInfo", "")
  end
  local MotiveData = PlayerDetailDataModule:GetMotiveData(MotiveUniqueID)
  local MotiveAttrData = PlayerDetailDataModule:GetMotiveLevelUpAttribute(MotiveUniqueID)
  if MotiveAttrData then
    table.sort(MotiveAttrData, function(a, b)
      local AmainAttr = a.ID == MotiveData.MainAttribute and not a.IsPercentValue
      local BmainAttr = b.ID == MotiveData.MainAttribute and not b.IsPercentValue
      if AmainAttr ~= BmainAttr then
        return AmainAttr and not BmainAttr
      elseif a.order ~= b.order then
        return a.order < b.order
      elseif a.IsPercent ~= b.IsPercent then
        return a.IsPercent and not b.IsPercent
      end
      return false
    end)
    local motiveAttr = {}
    for _, attr in pairs(MotiveAttrData) do
      motiveAttr[#motiveAttr + 1] = {
        Name = attr.ShowName,
        Value = attr.ValueAfter,
        IconPath = attr.Icon,
        IsMainAttr = motiveAttr.ID == MotiveData.MainAttribute
      }
    end
    self.motiveAttr = motiveAttr
    if nil ~= motiveAttr then
      local AttrNum = _SP.SPUtil.CountTableNum(motiveAttr)
      local itemNum = self.WidgetBP.List_PropertyItem:GetListItems()
      local high = 61 * AttrNum
      self.WidgetBP.SizeBox_PropertyItem:SetHeightOverride(high)
      if AttrNum ~= itemNum then
        self.WidgetBP.List_PropertyItem:BP_SetListItems(AttrNum)
      else
        self.WidgetBP.List_PropertyItem:BP_ResetItems(AttrNum)
      end
    else
      _SP.Logger.LogError("c_UMG_WeaponInfo:SetData:motiveAttr is nil")
    end
  else
    _SP.Logger.Log("c_UMG_WeaponInfo:SetData:motiveAttrData is nil")
    self.WidgetBP.List_PropertyItem:BP_SetListItems(0)
  end
  self:PlayAnimation("Common_In")
end

return c_UMG_WeaponInfo
