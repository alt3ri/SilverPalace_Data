local c_UMG_CharacterEquipment_Refine = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterEquipment_Refine:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CostMoney_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AutoInsertion_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enhance_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Enhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Enhance_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_MaterialList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LimitedText_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharEquip_IntroTitle_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharEquip_IntroTitle_New_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharEquip_IntroTitle_New_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsert_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enhance_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  self.CEDataSystem = self.ParentSubModule:GetSubModuleSystem("CEData")
  self.EquipData = {}
  self.EquipAttr = {}
  self.OldEquipAttr = {}
  self.BindEquipAttr = nil
  self.MaterialCostList = {}
  self.ItemWidgetDelegateList = {}
  self.bindItemClick = {}
  self.bindItemReduceClick = {}
  self.bindGamepReduceClick = {}
  self.IsAuto = true
  self.HasEnoughMoney = false
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", 1019900110)
  self:SetWidgetLuaBindingLocalizedText("CharShow_AutoInsert_UMG_InputPrompt_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("Btn_Enhance_Key_Console_Txt_Key_Text", 1000001004)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Enhance, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharEquip_IntroTitle_New, 1, false)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_CharacterEquipment_Refine:OnUnInitialize()
  self:OnUnInitializeEntryList()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
end

function c_UMG_CharacterEquipment_Refine:OnShow()
  self.CostList = self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item
  self.bindMaterialCost = self.CEDataSystem:RegisterEquipRefineListChangedDelegate(self, self.OnShowEquipRefineCost)
  self.bindEquipRefine = self.PlayerDetailDataModule:RegisterEquipmentRefineDelegate(self, self.OnEquipRefineOver)
  self:SetWidgetLuaBindingLocalizedText("CharEquip_IntroTitle_New_Text_Description_Text", 1011900019)
  self.WidgetBinding.Enhance_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900007)
  self.WidgetBinding.Btn_Enhance_bDisable = true
  self.WidgetBP.Btn_Enhance:WBPSetDisable(true)
  self.bindEquipLocked = self.PlayerDetailDataModule:RegisterEquipmentLockDelegate(self, self.OnShowLocked)
  self.OpenCostIndex = 1
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_CharacterEquipment_Refine:OnInputDeviceChanged(InputDeviceType)
  self.WidgetBP.CharEquip_IntroTitle_New.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterEquipment_Refine:OnShowLocked(UID, LockState)
  local hasLocked = false
  for k, v in ipairs(self.MaterialCostList) do
    if v.UID == UID and LockState then
      table.remove(self.MaterialCostList, k)
      hasLocked = true
      break
    end
  end
  if not hasLocked or not LockState then
    return
  end
  self.ParentSubModule:SetAutoInsertItemList(self.MaterialCostList)
  self:OnResetState()
  if self.CostList then
    self.CostList:ResetAllItems()
  end
end

function c_UMG_CharacterEquipment_Refine:OnEquipRefineOver(msg)
  self.CEDataSystem:SetAutoInsertItemList({})
  if msg.result == 4312 then
    _SP.Logger.LogError("EquipRefineOver result " .. msg.result)
    self:GetTrainingModule():ShowToastWidgetByID(1011900011)
    self:OnShowEquipRefineLevel()
    return
  end
  self:OnShowEquipRefineInfo()
  local EquipRefinPopup = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipment_Popup_Refine")
  if EquipRefinPopup then
    EquipRefinPopup:OnEquipRefineOver(msg, self.OldEquipAttr)
  end
  self.ViewModel:OpenWidget("UMG_CharacterEquipment_Popup_Refine")
  self:OnShowOldEquipRefineInfo()
end

function c_UMG_CharacterEquipment_Refine:BuildEquipRefineAttr()
  local ResultAttr = {}
  local curEquipUID = self.CEDataSystem:GetSelectEquipmentUid()
  if not curEquipUID then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine:OnShowEquipRefineInfo curEquipUID is nil")
    return ResultAttr
  end
  self.EquipData = self.PlayerDetailDataModule:GetEquipmentData(curEquipUID)
  if not self.EquipData or 0 == _SP.SPUtil.CountTableNum(self.EquipData) then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine:OnShowEquipRefineInfo EquipData is nil")
    return ResultAttr
  end
  local EquipAttr = self.EquipData.SubAttributes or {}
  if 0 == _SP.SPUtil.CountTableNum(EquipAttr) then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_Refine:OnShowEquipRefineMax EquipData.SubAttributes is nil")
    return ResultAttr
  end
  for i, v in ipairs(EquipAttr) do
    ResultAttr[#ResultAttr + 1] = {
      AttrData = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, v),
      RefineLV = self.EquipData:GetRefineLevel(i)
    }
  end
  return ResultAttr
end

function c_UMG_CharacterEquipment_Refine:OnShowEquipRefineInfo()
  self.EquipAttr = self:BuildEquipRefineAttr()
  self:OnShowEquipRefineLevel()
end

function c_UMG_CharacterEquipment_Refine:OnShowOldEquipRefineInfo()
  self.OldEquipAttr = self:BuildEquipRefineAttr()
end

function c_UMG_CharacterEquipment_Refine:OnShowEquipRefineLevel()
  if self.EquipData:IsRefineLevelMax() then
    self:OnShowEquipRefineMax()
  else
    self:OnShowEquipRefine()
  end
end

function c_UMG_CharacterEquipment_Refine:OnShowEquipRefineMax()
  self.WidgetBinding.Limited_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900013)
  self.WidgetBinding.LimitedText_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.LimitedText_ActiveWidgetIndex = 1
  self.WidgetBinding.Overlay_MaterialList_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Enhance_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CharEquip_IntroTitle_New_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Text_Content_Visibility = UE.ESlateVisibility.Collapsed
  self:OnShowEquipRefineAttr()
end

function c_UMG_CharacterEquipment_Refine:OnShowEquipRefine()
  self.WidgetBinding.LimitedText_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Overlay_MaterialList_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Btn_Enhance_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.CharEquip_IntroTitle_New_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Text_Content_Visibility = UE.ESlateVisibility.Collapsed
  self:OnShowEquipRefineCost()
  self:OnShowEquipRefineAttr()
end

function c_UMG_CharacterEquipment_Refine:OnShowEquipRefineCost(MaterialCostList)
  self.MaterialCostList = MaterialCostList or {}
  if not self.CostList then
    self.CostList = self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item
  end
  if not self.CostList then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_Refine:OnShowEquipRefineCost CostList is nil")
    return
  end
  local IsMain = self.EquipData.IsMainEquipment
  local MaxCostNum = IsMain and self.PlayerDetailDataModule:GetMainEquipmentRefineCostCountMax() or self.PlayerDetailDataModule:GetSubEquipmentRefineCostCountMax()
  MaxCostNum = math.floor(MaxCostNum)
  self:OnResetState()
  local EntryLen = self.CostList:GetEntryListNum()
  if EntryLen > 0 then
    self.CostList:ResetAllItems()
  else
    if self.bindCost then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindCost)
      self.bindCost = nil
    end
    self.bindCost = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.CostList.BP_OnEntryInitialized, self, self.OnCostEntryInitialized)
    self.bindCostRelease = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.CostList.BP_OnEntryReleased, self, self.OnCostEntryReleased)
    self.CostList:BP_SetListItems(MaxCostNum)
  end
  self.CostList:ScrollToTop()
end

function c_UMG_CharacterEquipment_Refine:OnResetState()
  local IsMain = self.EquipData.IsMainEquipment
  local MaxCostNum = IsMain and self.PlayerDetailDataModule:GetMainEquipmentRefineCostCountMax() or self.PlayerDetailDataModule:GetSubEquipmentRefineCostCountMax()
  MaxCostNum = math.floor(MaxCostNum)
  local MaterialCostEquips = {}
  local CostItemNum = 0
  for _, v in ipairs(self.MaterialCostList) do
    if v and v.UID then
      table.insert(MaterialCostEquips, v)
    else
      CostItemNum = v.count
    end
  end
  local MaterialCostItemID = IsMain and self.PlayerDetailDataModule:GetMainEquipmentRefineCostItemID() or self.PlayerDetailDataModule:GetSubEquipmentRefineCostItemID()
  local ItemNum = 0
  if MaterialCostItemID then
    ItemNum = self.PlayerDetailDataModule:GetItemCount(MaterialCostItemID)
  end
  self:OnSetMoneyText()
end

function c_UMG_CharacterEquipment_Refine:OnSetMoneyText()
  local CostListNum = self.CEDataSystem:OnGetEquipCostListNum()
  if CostListNum > 0 then
    self.WidgetBinding.Text_Content_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self:SetWidgetLuaBindingLocalizedText("Text_Content_Text", 1011900016, nil, CostListNum)
  else
    self.IsAuto = true
    local AutoText = _SP.MultiLanguageManager:GetLanguageTransData(1011900022)
    self.WidgetBinding.AutoInsertion_Text = AutoText
    self.WidgetBinding.Text_Content_Visibility = UE.ESlateVisibility.Collapsed
  end
  local IsMain = self.EquipData.IsMainEquipment
  local CostMoney = IsMain and self.PlayerDetailDataModule:GetMainEquipmentRefineCostMoneyCount() or self.PlayerDetailDataModule:GetSubEquipmentRefineCostMoneyCount()
  local CostType = IsMain and self.PlayerDetailDataModule:GetMainEquipmentRefineCostMoneyType() or self.PlayerDetailDataModule:GetSubEquipmentRefineCostMoneyType()
  local CostMoneyCount = math.floor(CostMoney * CostListNum)
  local OwnMoney = _SP.NetWork:GetMoneyAmount(CostType) or 0
  local CostMoneyText = CostMoneyCount
  if CostMoneyCount > OwnMoney then
    CostMoneyText = table.concat({
      "<CommonItemMidWarn>",
      tostring(CostMoneyCount),
      "</>"
    })
    self.WidgetBinding.Btn_Enhance_bDisable = true
    self.WidgetBP.Btn_Enhance:WBPSetDisable(true)
    self.HasEnoughMoney = false
  else
    self.HasEnoughMoney = true
    if CostListNum <= 0 then
      self.WidgetBinding.Btn_Enhance_bDisable = true
      self.WidgetBP.Btn_Enhance:WBPSetDisable(true)
    else
      self.WidgetBP.Btn_Enhance:WBPSetDisable(false)
      self.WidgetBinding.Btn_Enhance_bDisable = false
    end
  end
  local TextID = IsMain and 1010900032 or 1010900032
  self:SetWidgetLuaBindingLocalizedText("CostMoney_Text", TextID, nil, CostMoneyText)
end

function c_UMG_CharacterEquipment_Refine:OnCostEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.Log("c_UMG_CharacterEquipment_Refine:OnCostEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  if self.ItemWidgetDelegateList[Index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ItemWidgetDelegateList[Index])
    self.ItemWidgetDelegateList[Index] = nil
  end
  if self.bindItemClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemClick[Index])
    self.bindItemClick[Index] = nil
  end
  self.bindItemClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnClickedItem, Index, Widget)
  Widget.Slot_Reduce:SetActiveByTag("Reduce")
  local ReduceItemWidget = Widget.Slot_Reduce:GetActiveChildWidget()
  if self.bindItemReduceClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemReduceClick[Index])
    self.bindItemReduceClick[Index] = nil
  end
  self.bindItemReduceClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ReduceItemWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, self.OnClickedItemReduce, Index, Widget)
  if self.bindGamepReduceClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindGamepReduceClick[Index])
    self.bindGamepReduceClick[Index] = nil
  end
  self.bindGamepReduceClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Slot_Reduce_Btn_ClickArea.OnClicked, self, self.OnClickedItemReduce, Index, Widget)
  local MaterialCost = self.MaterialCostList[Index]
  if not MaterialCost then
    self.ItemWidgetDelegateList[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, -1)
    _SP.UIManager:SetNavigationContextId(Widget, 6, false)
    Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Frame_Marked.Img_Frame:SetRenderOpacity(0)
  else
    Widget.Frame_Marked.Img_Frame:SetRenderOpacity(1)
    local ItemID = 0
    local UID = MaterialCost.UID
    local ItemCount = MaterialCost.count
    local Text = ""
    if UID then
      ItemID = math.floor(MaterialCost.ItemTID)
      local EquipData = self.PlayerDetailDataModule:GetEquipmentData(UID)
      if EquipData then
        Text = "1"
      end
    else
      ItemID = math.floor(MaterialCost.ItemID)
      local OwnCount = self.PlayerDetailDataModule:GetItemCount(ItemID)
      Text = ItemCount .. "/" .. OwnCount
    end
    self.ItemWidgetDelegateList[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, Text, nil, true)
    Widget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:SetNavigationContextId(Widget, 5, false)
  end
end

function c_UMG_CharacterEquipment_Refine:OnClickedItem(DeleID, Index, Widget)
  local MaterialCost = self.MaterialCostList[Index]
  if MaterialCost and not MaterialCost.UID then
    if self.CEDataSystem:OnCanAddEquipEnhanceMat() then
      self.MaterialCostList[Index].count = self.MaterialCostList[Index].count + 1
      local OwnCount = self.PlayerDetailDataModule:GetItemCount(MaterialCost.ItemID)
      Widget.ItemContent.Txt_Num:SetText(self.MaterialCostList[Index].count .. "/" .. OwnCount)
      self.CEDataSystem:SetAutoInsertItemList(self.MaterialCostList)
    else
      self:GetTrainingModule():ShowToastWidgetByID(1011910040)
    end
  else
    self.CEDataSystem:OnShowEquipRefineCostList(true, true)
    self.OpenCostIndex = Index
  end
end

function c_UMG_CharacterEquipment_Refine:SetNavigationToLastCostWidget()
  local Widget = self.CostList:GetEntryWidgetFromItem(self.OpenCostIndex - 1)
  if Widget then
    _SP.UIManager:SwitchFocus(Widget)
  end
end

function c_UMG_CharacterEquipment_Refine:OnClickedItemReduce(DeleID, Index, Widget)
  self:OnCostDelete(Index, Widget)
end

function c_UMG_CharacterEquipment_Refine:OnCostDelete(Index, Widget)
  local MaterialCost = self.MaterialCostList[Index]
  if MaterialCost then
    if MaterialCost.UID then
      table.remove(self.MaterialCostList, Index)
    else
      local count = MaterialCost.count - 1
      if count > 0 then
        MaterialCost.count = count
      else
        table.remove(self.MaterialCostList, Index)
      end
    end
    self.CEDataSystem:SetAutoInsertItemList(self.MaterialCostList)
    self:OnResetState()
    self.CostList:ResetAllItems()
  end
end

function c_UMG_CharacterEquipment_Refine:OnCostEntryReleased(delegateID, Index, ItemListChild)
  Index = Index + 1
  if self.bindItemReduceClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemReduceClick[Index])
    self.bindItemReduceClick[Index] = nil
  end
  if self.bindGamepReduceClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindGamepReduceClick[Index])
    self.bindGamepReduceClick[Index] = nil
  end
  if self.bindItemClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindItemClick[Index])
    self.bindItemClick[Index] = nil
  end
end

function c_UMG_CharacterEquipment_Refine:OnUnInitializeEntryList()
  local WidgetList = self.WidgetBP.CharShow_ConsumeProp.UniFallView_Item
  if not WidgetList then
    return
  end
  local num = WidgetList:GetListItems()
  for i = 1, num do
    local Widget = WidgetList:GetEntryWidgetFromItem(i - 1)
    if Widget then
      self:OnCostEntryReleased(-1, i - 1, Widget)
      if Widget then
        _SP.Logger.Log("c_UMG_CharacterEquipment_Refine:OnUnInitializeEntryList Widget is nil")
        Widget.Frame_Marked:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget.Frame_Marked.Img_Frame:SetRenderOpacity(0)
      end
    end
  end
end

function c_UMG_CharacterEquipment_Refine:OnShowEquipRefineAttr()
  local AttrLen = #self.EquipAttr
  if 0 == AttrLen then
    return
  end
  if self.BindEquipAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindEquipAttr)
    self.BindEquipAttr = nil
  end
  self.BindEquipAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnEquipAttrEntryInitialized)
  self.WidgetBP.UniFallView_SecondaryAttr:BP_SetListItems(AttrLen)
end

function c_UMG_CharacterEquipment_Refine:OnEquipAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    _SP.Logger.Log("c_UMG_CharacterEquipment_Refine:OnEquipAttrEntryInitialized Widget is nil")
    return
  end
  Index = Index + 1
  local AttrData = self.EquipAttr[Index].AttrData
  local AttrLevel = self.EquipAttr[Index].RefineLV or 0
  if not AttrData then
    _SP.Logger.Log("c_UMG_CharacterEquipment_Refine:OnEquipAttrEntryInitialized AttrData is nil")
    return
  end
  Widget.Text_Attribute:SetText(AttrData.ShowName)
  Widget.Text_AttributeValue:SetText(AttrData.Value)
  Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
  Widget.Switcher_Item:SetActiveWidgetIndex(0)
  local RefineWidget = Widget.Refine_Item
  if RefineWidget then
    for i = 1, 5 do
      if i <= AttrLevel then
        RefineWidget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        RefineWidget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_CharacterEquipment_Refine:OnHidden()
  for _, v in pairs(self.ItemWidgetDelegateList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ItemWidgetDelegateList = {}
  for _, v in pairs(self.bindItemClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindItemClick = {}
  for _, v in pairs(self.bindItemReduceClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindItemReduceClick = {}
  for _, v in pairs(self.bindGamepReduceClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindGamepReduceClick = {}
  if self.bindCost then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindCost)
    self.bindCost = nil
  end
  if self.bindCostRelease then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindCostRelease)
    self.bindCostRelease = nil
  end
  if self.bindMaterialCost then
    self.CEDataSystem:UnRegisterEquipRefineListChangedDelegate(self.bindMaterialCost)
    self.bindMaterialCost = nil
  end
  if self.BindEquipAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindEquipAttr)
    self.BindEquipAttr = nil
  end
  if self.bindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.bindEquipLocked)
    self.bindEquipLocked = nil
  end
  if self.bindEquipRefine then
    self.PlayerDetailDataModule:UnRegisterEquipmentRefineDelegate(self.bindEquipRefine)
    self.bindEquipRefine = nil
  end
  self.CostList:ClearItems()
  self.CEDataSystem:SetAutoInsertItemList({})
end

function c_UMG_CharacterEquipment_Refine:BindEvent_CharShow_AutoInsert_Btn_Click_OnClicked()
  local MaterialCostList = {}
  if self.IsAuto then
    local CostListNum = self.CEDataSystem:OnGetEquipCostListNum()
    local CurEquipRefineNum = self.CEDataSystem:OnGetCurEquipRefineNum()
    local IsMain = self.EquipData.IsMainEquipment
    local MaxCostNum = IsMain and self.PlayerDetailDataModule:GetMainEquipmentRefineCostCountMax() or self.PlayerDetailDataModule:GetSubEquipmentRefineCostCountMax()
    local MaxRefineLv = self.EquipData.IsMainEquipment and self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax() or self.PlayerDetailDataModule:GetSubEquipmentRefineLevelMax()
    MaxRefineLv = math.floor(MaxRefineLv)
    local index = #self.EquipAttr
    local MaxRefineLvs = index * MaxRefineLv
    if MaxRefineLvs <= CurEquipRefineNum + CostListNum then
      self:GetTrainingModule():ShowToastWidgetByID(1011910040)
      self.IsAuto = not self.IsAuto
      local AutoText = self.IsAuto and _SP.MultiLanguageManager:GetLanguageTransData(1011900022) or _SP.MultiLanguageManager:GetLanguageTransData(1011900037)
      self.WidgetBinding.AutoInsertion_Text = AutoText
      return
    elseif CostListNum >= MaxCostNum then
      self:GetTrainingModule():ShowToastWidgetByID(1011900038)
      self.IsAuto = not self.IsAuto
      local AutoText = self.IsAuto and _SP.MultiLanguageManager:GetLanguageTransData(1011900022) or _SP.MultiLanguageManager:GetLanguageTransData(1011900037)
      self.WidgetBinding.AutoInsertion_Text = AutoText
      return
    else
      MaterialCostList = self.PlayerDetailDataModule:GetEquipmentAutoMatchRefineMaterial(self.EquipData.UID, self.MaterialCostList)
      if not MaterialCostList or 0 == #MaterialCostList then
        self:GetTrainingModule():ShowToastWidgetByID(1011900011)
        return
      end
    end
  else
    MaterialCostList = {}
  end
  self.IsAuto = not self.IsAuto
  local AutoText = self.IsAuto and _SP.MultiLanguageManager:GetLanguageTransData(1011900022) or _SP.MultiLanguageManager:GetLanguageTransData(1011900037)
  self.WidgetBinding.AutoInsertion_Text = AutoText
  MaterialCostList = MaterialCostList or {}
  self.CEDataSystem:SetAutoInsertItemList(MaterialCostList)
  self:OnShowEquipRefineCost(MaterialCostList)
end

function c_UMG_CharacterEquipment_Refine:BindEvent_Btn_Enhance_ButtonClickedEvent()
  if self.EquipData == nil then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local event_data
  if type(self.EquipData.TID) == "number" and "number" == type(self.EquipData.UID) then
    event_data = training_module:BorrowReportTable()
    event_data.equipment_id = self.EquipData.TID
    event_data.equipment_uid = self.EquipData.UID
  end
  if not self.HasEnoughMoney then
    if nil ~= event_data then
      event_data.click_result = 2
      training_module:ReportCharacterTraining("Click", "Equipment_System", "Equipment_Refine_Click", event_data)
    end
    self:GetTrainingModule():ShowToastWidgetByID(1011900049)
    return
  end
  local UIDList = {}
  local ItemCount = 0
  local HasRefineEquip = false
  for _, v in ipairs(self.MaterialCostList) do
    if v.UID then
      if v:HasRefineEquip() then
        HasRefineEquip = true
      end
      table.insert(UIDList, v.UID)
    else
      ItemCount = v.count
    end
  end
  if 0 == #UIDList and 0 == ItemCount then
    if nil ~= event_data then
      event_data.click_result = 1
      training_module:ReportCharacterTraining("Click", "Equipment_System", "Equipment_Refine_Click", event_data)
    end
    self:GetTrainingModule():ShowToastWidgetByID(1011900015)
    return
  end
  if HasRefineEquip then
    local args = {}
    args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
    local tips = _SP.MultiLanguageManager:GetLanguageTransData(1011900042)
    args.content = tips
    args.confirmCallBack = self.OnEquipmentRefine
    args.cancelCallBack = self.OnClickCancel
    args.luaObject = self
    self:GetTrainingModule():OnOpenDialog(args)
    return
  end
  if nil ~= event_data then
    event_data.click_result = 3
    training_module:ReportCharacterTraining("Click", "Equipment_System", "Equipment_Refine_Click", event_data)
  end
  self.PlayerDetailDataModule:Request_EquipmentRefine(self.EquipData.UID, UIDList, ItemCount)
end

function c_UMG_CharacterEquipment_Refine:OnEquipmentRefine()
  if self.EquipData == nil then
    return
  end
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local event_data
  if type(self.EquipData.TID) == "number" and "number" == type(self.EquipData.UID) then
    event_data = training_module:BorrowReportTable()
    event_data.equipment_id = self.EquipData.TID
    event_data.equipment_uid = self.EquipData.UID
    event_data.click_result = 3
    training_module:ReportCharacterTraining("Click", "Equipment_System", "Equipment_Refine_Click", event_data)
  end
  local UIDList = {}
  local ItemCount = 0
  for _, v in ipairs(self.MaterialCostList) do
    if v.UID then
      table.insert(UIDList, v.UID)
    else
      ItemCount = v.count
    end
  end
  self.PlayerDetailDataModule:Request_EquipmentRefine(self.EquipData.UID, UIDList, ItemCount)
end

function c_UMG_CharacterEquipment_Refine:OnClickCancel()
end

return c_UMG_CharacterEquipment_Refine
