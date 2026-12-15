local c_UMG_Bag_Decompose_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local MaxMaterialListNum = 6
local RefinePetalCount = 5
local EDecomposeType = _SP.DataManager.DataEnumTypeConfig.EDecomposeType
local FilterType = _SP.DataManager.DataEnumTypeConfig.FilterType
local SortOrder = _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder

function c_UMG_Bag_Decompose_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EquipTabList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Decompose_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Decompose_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    WidgetSwitcher_BottomState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_CheckBox_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SelectCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_EmptyPlaceItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyPlaceItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Enhancement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyItem_1_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_Button_Reduce_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_Button_Reduce_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_UMG_Common_Button_Circle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChangeItemNum_TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ChangeItemNum_ProgressBar_ChangeCount_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_Slider_ChangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    ChangeItemNum_Slider_ChangeCount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChangeItemNum_Slider_ChangeCount_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_Button_Add_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ChangeItemNum_Button_Add_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    WidgetSwitcher_ListState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_FilterAll_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DecomposeTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_Slider_ChangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    ChangeItemNum_Slider_ChangeCount_StepSize = _SP.CommonDefine.WidgetLuaBindingType.float,
    EmptyPlaceItem_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DecomposeTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Decompose_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyItem_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ItemOrMotive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_ItemOrMotive_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Decompose_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipTabList_UMG_InputPromp_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipTabList_UMG_InputPromp_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPromp_EquipFilter_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_UMG_InputPromp_Reduce_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeItemNum_UMG_InputPromp_Add_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Equipment_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Equipment_Core_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Motive_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_GetMat_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CheckBox_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyItem_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipTabListText_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipTabListText_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.DUISystem = self:GetSubModuleSystem("DecomposeUI")
  self.DecomposeModule = self:GetOtherSubModule("Decompose")
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.BagDataSystem = self.PlayerDetailModule:GetSubModuleSystem("BagData")
  self.Popup = self:GetOtherSubModule("Popup")
  local CommonTopWidget = self.WidgetBP.UMG_Common_Top
  if CommonTopWidget then
    self.CommonTopController = self.ViewModel:GetWidgetLuaObjectByUserWidget(CommonTopWidget)
    self.CommonTitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(CommonTopWidget.WBP_Common_Title)
    self.TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(CommonTopWidget.UMG_Common_TopInfo_Group)
    if self.CommonTopController then
      self.CommonTopController:BindCloseBtnClick(self, self.OnCloseClicked)
    else
      _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main:OnInitialize CommonTopController is nil")
    end
    if not self.CommonTitleController then
      _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main:OnInitialize CommonTitleController is nil")
    end
    if not self.TopInfoController then
      _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main:OnInitialize TopInfoController is nil")
    end
  else
    _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main:OnInitialize UMG_Common_Top is nil")
  end
  self.FilterGroupController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.FilterGroup)
  if not self.FilterGroupController then
    _SP.Logger.LogError("c_UMG_Bag_Decompose_Main:OnInitialize FilterGroupController is nil")
  end
  self.CodeChangeSlider = false
  self.bShowChangeItemNumSlider = false
  self.CurDecomposeType = nil
  self.CurBagFilterID = nil
  self.CurFilterType = nil
  self.CurEquipSubIndex = nil
  self.SelectItemIndex = -1
  self.SelectItemID = -1
  self.BagSortRuleID = -1
  self.BagSortOrder = SortOrder.Ascending
  self.SortOrder = SortOrder.Ascending
  self.SortRuleID = 1
  self.PressCount = 0
  self.bPressAddBtn = false
  self.ItemList = {}
  self.ImgTable = {}
  self.ItemClickBind = {}
  self.ItemReduceClickBind = {}
  self.ItemFocusBind = {}
  self.RegisterItems = {}
  self.MaterialList = {}
  self.MaterialClickBind = {}
  self.bIgnoreAllSelectEvent = false
  self.bShowEnhancedMainEquip = false
  self.bFilterActive = false
  self.filterRuler = {}
  self.ItemID2Index = {}
  self.EquipmentSlotTable = nil
  self.EquipmentFilterDataMap = {}
  self.EquipTabClickBind = {}
  self.ItemInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_ItemList.BP_OnEntryInitialized, self, self.OnItemInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_ItemList.BP_OnEntryReleased, self, self.OnItemReleased)
  self.MaterialInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_MaterialList.BP_OnEntryInitialized, self, self.OnMaterialInitialized)
  self.MaterialReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_MaterialList.BP_OnEntryReleased, self, self.OnMaterialReleased)
  self.EquipTabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.EquipTabListText.List_Tab.BP_OnEntryInitialized, self, self.OnEquipTabInitialized)
  self.EquipTabReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.EquipTabListText.List_Tab.BP_OnEntryReleased, self, self.OnEquipTabReleased)
  self.BindItemLockUpdate = self.DUISystem:RegisterOnSelectItemLockUpdate(self, self.UpdateItemLockState)
  self.BindItemListUpdate = self.DUISystem:RegisterOnItemListUpdate(self, self.UpdateItemList)
  self:InitRightItemDetail()
end

function c_UMG_Bag_Decompose_Main:OnUnInitialize()
  self:ClearEquipTabEntryBind()
  self:UnInitRightItemDetail()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for k, v in pairs(self.ImgTable) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  if nil ~= self.BindItemLockUpdate then
    self.DUISystem:UnRegisterOnSelectItemLockUpdate(self.BindItemLockUpdate)
  end
  if nil ~= self.BindItemListUpdate then
    self.DUISystem:UnRegisterOnItemListUpdate(self.BindItemListUpdate)
  end
  for k, v in pairs(self.ItemClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.ItemClickBind = {}
  for k, v in pairs(self.ItemReduceClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.ItemReduceClickBind = {}
  for k, v in pairs(self.ItemFocusBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.ItemFocusBind = {}
  for k, v in pairs(self.MaterialClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.MaterialClickBind = {}
  if self.ItemInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemInitHandle)
    self.ItemInitHandle = nil
  end
  if self.ItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemReleasedHandle)
    self.ItemReleasedHandle = nil
  end
  if self.MaterialInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MaterialInitHandle)
    self.MaterialInitHandle = nil
  end
  if self.MaterialReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MaterialReleasedHandle)
    self.MaterialReleasedHandle = nil
  end
  if self.EquipTabInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EquipTabInitHandle)
    self.EquipTabInitHandle = nil
  end
  if self.EquipTabReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EquipTabReleasedHandle)
    self.EquipTabReleasedHandle = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.FilterGroupController = nil
  self.CommonTopController = nil
  self.CommonTitleController = nil
  self.TopInfoController = nil
end

function c_UMG_Bag_Decompose_Main:InitRightItemDetail()
  self.UMG_Common_ItemTooltip_Basic = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ItemTooltip_Basic)
  self.UMG_Common_ItemTooltip_Motive = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ItemTooltip_Motive)
  self.UMG_Common_ItemTooltip_Equipment = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ItemTooltip_Equipment)
  self.UMG_Common_ItemTooltip_Equipment_Core = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ItemTooltip_Equipment_Core)
  self.UMG_Common_ItemTooltip_Basic:ItemTooltip_Basic_Init(self.ParentSubModule, "ItemToolTip", "Bag", true)
  self.UMG_Common_ItemTooltip_Motive:ItemTooltip_Motive_Init(self.ParentSubModule, "MotiveCost", "Bag", true)
  self.UMG_Common_ItemTooltip_Equipment:ItemTooltip_Equipment_Init(self.ParentSubModule, "EquipCost", "Bag", true)
  self.UMG_Common_ItemTooltip_Equipment_Core:ItemTooltip_Equipment_Core_Init(self.ParentSubModule, "CoreEquipCost", "Bag", true)
end

function c_UMG_Bag_Decompose_Main:UnInitRightItemDetail()
  if self.UMG_Common_ItemTooltip_Basic then
    self.UMG_Common_ItemTooltip_Basic:ItemTooltip_Basic_UnInit()
    self.UMG_Common_ItemTooltip_Basic = nil
  end
  if self.UMG_Common_ItemTooltip_Motive then
    self.UMG_Common_ItemTooltip_Motive:ItemTooltip_Motive_UnInit()
    self.UMG_Common_ItemTooltip_Motive = nil
  end
  if self.UMG_Common_ItemTooltip_Equipment then
    self.UMG_Common_ItemTooltip_Equipment:ItemTooltip_Equipment_UnInit()
    self.UMG_Common_ItemTooltip_Equipment = nil
  end
  if self.UMG_Common_ItemTooltip_Equipment_Core then
    self.UMG_Common_ItemTooltip_Equipment_Core:ItemTooltip_Equipment_Core_UnInit()
    self.UMG_Common_ItemTooltip_Equipment_Core = nil
  end
end

function c_UMG_Bag_Decompose_Main:OnShow()
  if self.Popup ~= nil then
    self.PopupSystem = self.Popup:GetSubModuleSystem("PopupSystem")
  else
    _SP.Logger.LogWarn("Popup is nil, cannot retrieve PopupSystem")
  end
  self.CurDecomposeType = self.DUISystem:GetCurrDecomposeType()
  self.CurFilterType = self.DUISystem:GetCurrFilterType()
  if self.TopInfoController then
    local FeatureKey
    if self.CurDecomposeType == EDecomposeType.Motive then
      FeatureKey = "MotiveDecompose"
    elseif self.CurDecomposeType == EDecomposeType.Item then
      FeatureKey = "ItemDecompose"
    end
    self.TopInfoController:SetFeatureKey(FeatureKey)
    self.TopInfoController:SetCurrencyInfoList({})
  end
  self.MaxDecomposeCount = self.DecomposeModule:GetMaxDecomposeCount()
  self.SelectItemIndex = -1
  self.SelectItemID = -1
  self.RegisterItems = {}
  self.bShowChangeItemNumSlider = false
  self.PressCount = 0
  local Vis_Equip = self.CurFilterType == FilterType.Equip and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_MainEquip = self.CurFilterType == FilterType.MainEquip and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local SwitchIndex = self.CurDecomposeType == EDecomposeType.Item and 1 or 0
  self:SetTranslation()
  self.WidgetBP.UMG_Common_CheckBox:WBPSetActive(false)
  self.WidgetBinding.ChangeItemNum_TextNum1_Text = 1
  self.WidgetBinding.ChangeItemNum_UMG_Common_Button_Circle_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.ChangeItemNum_Slider_ChangeCount_Visibility = UE.ESlateVisibility.Visible
  self.WidgetBinding.EquipTabList_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.EquipTabListText:SetVisibility(Vis_Equip)
  self.WidgetBinding.HorizontalBox_Enhancement_Visibility = Vis_MainEquip
  self.WidgetBinding.WidgetSwitcher_BottomState_ActiveWidgetIndex = SwitchIndex
  self.bShowEnhancedMainEquip = false
  self:RefreshEquipTabList()
  self.ItemList = self.DUISystem:GetCurrentDecomposeItemsFromBag()
  self:ApplyEquipSubFilter()
  if self.CurDecomposeType == EDecomposeType.Equip then
    local EquipmentFilterData = self.EquipmentFilterDataMap[self.CurFilterType]
    local bHasEquipFilter = nil ~= EquipmentFilterData and not EquipmentFilterData[2] or false
    self:SetFilterActive(bHasEquipFilter)
    if bHasEquipFilter then
      self.ItemList = self.PlayerDetailModule:FilterEquipmentData(EquipmentFilterData[1], self.ItemList)
    end
  elseif self.CurDecomposeType ~= EDecomposeType.Motive then
    self:SetFilterActive(false)
  end
  self:ApplyMainEquipEnhancementDefaultState()
  self:SetMainEquipEnhancementFilterState(self.bShowEnhancedMainEquip)
  self:ApplyMainEquipEnhancementFilter()
  local ItemNum = _SP.CountOfTableValue(self.ItemList)
  self:UpdateListEmptyState(ItemNum)
  self:ResetItemListItems(ItemNum)
  self.WidgetBP.UniFallView_MaterialList:BP_ResetItems(MaxMaterialListNum)
  self:ShowInfoPanel(false)
  self:OnShowSort()
  local NavigationContextID = self.CurFilterType == FilterType.Equip and 2 or 1
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, NavigationContextID, true)
  self:UpdateRegisterCount()
  self:UpdateItemIDList()
  self.RefreshTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.RefreshTimer:Bind(self, self.UpdateTime)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_Bag_Decompose_Main:OnHidden()
  self:ShowInfoPanel(false)
  self:ClearEquipTabEntryBind()
  self.WidgetBP.EquipTabListText.List_Tab:BP_SetListItems(0)
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if nil ~= self.RefreshTimer then
    self.RefreshTimer:UnBind()
    self.RefreshTimer = nil
  end
end

function c_UMG_Bag_Decompose_Main:SetTranslation()
  self:SetWidgetLuaBindingLocalizedText("EquipTabListText_Key_L_WBPText", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("EquipTabListText_Key_R_WBPText", 1000001008)
  if self.CommonTitleController then
    self.CommonTitleController:SetCommonTitle(nil, 1012100005, 1010700050)
  end
  self:SetWidgetLuaBindingLocalizedText("DecomposeTitle_Text", 1012100007)
  self:SetWidgetLuaBindingLocalizedText("Text_FilterAll_Text", 1012100006)
  self:SetWidgetLuaBindingLocalizedText("Button_Decompose_Text_Info_Text", 1010900045)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Title_Text", 1012100016)
  self:SetWidgetLuaBindingLocalizedText("DecomposeTips_Text", 1012100010)
  self:SetWidgetLuaBindingLocalizedText("EmptyPlaceItem_TextBlock_NoItemTips_Text", 1012100011)
  self:SetWidgetLuaBindingLocalizedText("EmptyItem_TextBlock_NoItemTips_Text", 1012100012)
  self:SetWidgetLuaBindingLocalizedText("EmptyItem_1_TextBlock_NoItemTips_Text", 1012100012)
  self:SetWidgetLuaBindingLocalizedText("Button_Decompose_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("EquipTabList_UMG_InputPromp_Left_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("EquipTabList_UMG_InputPromp_Right_Txt_Key_Text", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("UMG_CheckBox_InputPrompt_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("ChangeItemNum_UMG_InputPromp_Reduce_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("ChangeItemNum_UMG_InputPromp_Add_Txt_Key_Text", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("ItemTooltip_Equipment_UMG_InputPrompt_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("ItemTooltip_Motive_UMG_InputPrompt_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("ItemTooltip_Equipment_Core_UMG_InputPrompt_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPromp_EquipFilter_Txt_Key_Text", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_GetMat_Txt_Key_Text", 1000001003)
end

function c_UMG_Bag_Decompose_Main:UpdateListEmptyState(ItemNum)
  local bShowMotiveFilterEmpty = self.CurDecomposeType == EDecomposeType.Motive and self.bFilterActive
  local bShowFilterEmpty = 0 == ItemNum and (self.CurFilterType == FilterType.Equip or self.CurFilterType == FilterType.MainEquip or bShowMotiveFilterEmpty)
  self.WidgetBinding.WidgetSwitcher_ListState_ActiveWidgetIndex = not (0 ~= ItemNum or bShowFilterEmpty) and 1 or 0
  self.WidgetBinding.EmptyItem_1_Visibility = bShowFilterEmpty and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_Bag_Decompose_Main:SetAllSelectState(bSelect)
  self.WidgetBinding.UMG_Common_CheckBox_bSelect = bSelect
  local CheckBoxWidget = self.WidgetBP.UMG_Common_CheckBox
  local PrevAnimName = bSelect and "UnSelect" or "Select"
  CheckBoxWidget:StopAnimation(CheckBoxWidget[PrevAnimName])
  local SelectAnim = bSelect and "Select" or "UnSelect"
  local Args = {
    WidgetBP = CheckBoxWidget,
    AnimationName = SelectAnim,
    bForcePlay = true
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_Bag_Decompose_Main:OnCoreTick(DeltaTime)
  if self.RefreshTimer and self.RefreshTimer:IsStart() then
    self.RefreshTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_Bag_Decompose_Main:UpdateTime()
  if not self.bShowChangeItemNumSlider then
    if self.RefreshTimer ~= nil then
      self.RefreshTimer:Reset()
    end
    self.PressCount = 0
    return
  end
  local pressCount = self.PressCount + 0.1
  self.PressCount = pressCount
  if pressCount <= 0.5 then
    return
  end
  local pressAddBtn = self.bPressAddBtn
  local step = pressCount > 6 and 10 or pressCount > 3 and 5 or 1
  local ResultCount = pressAddBtn and step or -step
  self.CodeChangeSlider = true
  self:SetItemCount(ResultCount)
end

function c_UMG_Bag_Decompose_Main:StartPressTimer(bStart, bAddBtn)
  self.bPressAddBtn = bAddBtn
  if not bStart then
    if self.RefreshTimer ~= nil then
      self.RefreshTimer:Reset()
    end
    self.PressCount = 0
    return
  end
  if not self.bShowChangeItemNumSlider or self.RefreshTimer == nil then
    return
  end
  self.RefreshTimer:Start(true, 0.1)
end

function c_UMG_Bag_Decompose_Main:ClearItemEntryBind(ItemIndex)
  if self.ItemClickBind[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBind[ItemIndex])
    self.ItemClickBind[ItemIndex] = nil
  end
  if self.ItemReduceClickBind[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemReduceClickBind[ItemIndex])
    self.ItemReduceClickBind[ItemIndex] = nil
  end
  if self.ItemFocusBind[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemFocusBind[ItemIndex])
    self.ItemFocusBind[ItemIndex] = nil
  end
end

function c_UMG_Bag_Decompose_Main:RegisterItemEntryBind(ItemIndex, Index, Widget)
  self.ItemClickBind[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_ItemIcon_Mid_2K.Button_OnSele.OnClicked, self, self.OnClickedItem, Index)
  self.ItemReduceClickBind[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Reduce.OnClicked, self, self.OnClickedItem, Index)
  self.ItemFocusBind[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Focus.OnClicked, self, self.OnFocusItem, Index)
end

function c_UMG_Bag_Decompose_Main:OnItemInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local ItemList = self.WidgetBP.UniFallView_ItemList
  local ItemData = self.ItemList[ItemIndex]
  if nil == ItemData then
    return
  end
  self:ClearItemEntryBind(ItemIndex)
  self:RegisterItemEntryBind(ItemIndex, Index, Widget)
  local ItemID = self.CurDecomposeType ~= EDecomposeType.Equip and ItemData.ItemID or ItemData.ItemTID
  local Args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false
  }
  self.ImgTable[#self.ImgTable + 1] = _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget.UMG_ItemIcon_Mid_2K, ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, Args, true)
  local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
  local Vis_Register = nil ~= self.RegisterItems[ItemKey] and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local bIsGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  local Vis_Select = not (self.SelectItemIndex ~= ItemIndex or bIsGamepad) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_Focus = self.SelectItemIndex == ItemIndex and bIsGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local bLocked = false
  if self.CurDecomposeType == EDecomposeType.Motive then
    bLocked = 0 ~= ItemData.LockState
  elseif self.CurDecomposeType == EDecomposeType.Equip then
    bLocked = true == ItemData.LockState or 1 == ItemData.LockState
  end
  local Vis_Lock = bLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_MotiveInfo = (self.CurDecomposeType == EDecomposeType.Motive or bLocked) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_MotiveOnly = self.CurDecomposeType == EDecomposeType.Motive and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_Star = self.CurDecomposeType == EDecomposeType.Equip and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  Widget.SizeBox:SetVisibility(Vis_Register)
  Widget.Image_Register:SetVisibility(Vis_Register)
  Widget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetVisibility(Vis_Select)
  Widget.Overlay_221:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Overlay_Star:SetVisibility(Vis_Star)
  Widget.Image_CharacterHeadIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.TextBlock_134:SetVisibility(Vis_MotiveOnly)
  Widget.Image_CharacterTypeIcon:SetVisibility(Vis_MotiveOnly)
  Widget.Image_Locked:SetVisibility(Vis_Lock)
  Widget.Refine_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
  for i = 1, RefinePetalCount do
    Widget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.CurDecomposeType == EDecomposeType.Motive then
    local MotiveData = ItemData
    local Text_Level = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. MotiveData.Level
    Widget.TextBlock_134:SetText(tostring(MotiveData.Refine))
    local IdentityRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, math.floor(MotiveData.Identity))
    local IdentityIconPath = IdentityRow and IdentityRow.IconPath or nil
    self.IconLoader:LoadIcon(IdentityIconPath, self, self.OnLoadIcon, Index, ItemList, "Image_CharacterTypeIcon")
    Widget.UMG_ItemIcon_Mid_2K.TextBlock_ItemNum:SetText(Text_Level)
  end
  if self.CurDecomposeType == EDecomposeType.Equip then
    local EquipData = ItemData
    local bRefineUnlock = EquipData.IsMainEquipment and self.PlayerDetailModule:IsMainEquipmentEnchantFunctionUnlocked() or not EquipData.IsMainEquipment and self.PlayerDetailModule:IsSubEquipmentRefineFunctionUnlocked()
    local Text_Level = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(EquipData.Level)
    Widget.UMG_ItemIcon_Mid_2K.TextBlock_ItemNum:SetText(EquipData.IsMainEquipment and "1" or Text_Level)
    if bRefineUnlock then
      Widget.Refine_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local EquipSubAttr = EquipData.SubAttributes
      local RefineLv = 0
      if EquipSubAttr and _SP.SPUtil.CountTableNum(EquipSubAttr) > 0 then
        for i, _ in ipairs(EquipSubAttr) do
          RefineLv = RefineLv + EquipData:GetRefineLevel(i)
        end
      end
      if RefineLv > 0 then
        local MaxRefineLevel = EquipData.IsMainEquipment and self.PlayerDetailModule:GetMainEquipmentRefineLevelMax() or self.PlayerDetailModule:GetSubEquipmentRefineLevelMax()
        local RefineMax = MaxRefineLevel and MaxRefineLevel * _SP.SPUtil.CountTableNum(EquipSubAttr)
        RefineLv = RefineLv == RefineMax and RefinePetalCount or 3
      end
      for i = 1, RefinePetalCount do
        local Vis_Refine = i <= RefineLv and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
        Widget["DecoActive_" .. i]:SetVisibility(Vis_Refine)
      end
    end
  end
  if self.CurDecomposeType == EDecomposeType.Item then
    local CommonItemData = ItemData
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, CommonItemData)
    local ShowRegister = nil ~= self.RegisterItems[ItemKey]
    local ItemNumText = ShowRegister and tostring(ItemData.item_num .. "/" .. ItemData.item_count) or tostring(ItemData.item_count)
    Widget.UMG_ItemIcon_Mid_2K.TextBlock_ItemNum:SetText(ItemNumText)
  end
end

function c_UMG_Bag_Decompose_Main:OnLoadIcon(Texture, Index, List, IconName)
  local Widget = List:GetEntryWidgetFromItem(Index)
  if not Texture or not Widget then
    return
  end
  Widget[IconName]:SetBrushFromTexture(Texture)
end

function c_UMG_Bag_Decompose_Main:OnItemReleased(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  self:ClearItemEntryBind(NewIndex)
end

function c_UMG_Bag_Decompose_Main:SetItemSelectedVisual(Widget, bSelected)
  if nil == Widget or nil == Widget.UMG_ItemIcon_Mid_2K then
    return
  end
  local bIsGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  local Vis_Select = not (not bSelected or bIsGamepad) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_Focus = bSelected and bIsGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetVisibility(Vis_Select)
end

function c_UMG_Bag_Decompose_Main:ClearItemListSelectedVisual()
  local ItemList = self.WidgetBP.UniFallView_ItemList
  if nil == ItemList then
    return
  end
  local EntryIndexes = _SP.TypeConversion.toLuaTArray(ItemList:GetEntryIndexArray())
  for _, Index in ipairs(EntryIndexes) do
    local Widget = ItemList:GetEntryWidgetFromItem(Index)
    self:SetItemSelectedVisual(Widget, false)
  end
end

function c_UMG_Bag_Decompose_Main:ResetItemListItems(ItemNum)
  local ItemList = self.WidgetBP.UniFallView_ItemList
  if nil == ItemList then
    return
  end
  ItemList:BP_ClearSelection()
  self:ClearItemListSelectedVisual()
  ItemList:BP_ResetItems(ItemNum)
  if nil == self.SelectItemIndex or self.SelectItemIndex <= 0 or ItemNum < self.SelectItemIndex then
    return
  end
  ItemList:BP_SetSelectedItem(self.SelectItemIndex - 1)
  local SelectWidget = ItemList:GetEntryWidgetFromItem(self.SelectItemIndex - 1)
  self:SetItemSelectedVisual(SelectWidget, true)
end

function c_UMG_Bag_Decompose_Main:OnMaterialInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local MaterialData = self.MaterialList[ItemIndex]
  if self.MaterialClickBind[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MaterialClickBind[ItemIndex])
    self.MaterialClickBind[ItemIndex] = nil
  end
  if nil == MaterialData then
    Widget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
    return
  end
  Widget.WidgetSwitcher_State:SetActiveWidgetIndex(1)
  local Args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false,
    Num = MaterialData.item_num
  }
  self.ImgTable[#self.ImgTable + 1] = _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget.UMG_Common_ItemIcon_Mini_2K, MaterialData.ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, Args, true)
  self.MaterialClickBind[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_ItemIcon_Mini_2K.Button_OnSele.OnClicked, self, self.OnClicked_MaterialListChild, ItemIndex)
end

function c_UMG_Bag_Decompose_Main:OnMaterialReleased(DelegateID, Index, Widget)
  local IndexNum = Index + 1
  if self.MaterialClickBind[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MaterialClickBind[IndexNum])
    self.MaterialClickBind[IndexNum] = nil
  end
end

function c_UMG_Bag_Decompose_Main:OnClicked_MaterialListChild(DelegateID, SelectIndex)
  if self.PopupSystem == nil then
    _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main : PopupSystem is nil")
    return
  end
  local ItemListIds = {}
  for i, v in ipairs(self.MaterialList) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = SelectIndex}
  self.PopupSystem:OnShowPropsTips(args, "DecomposeUI")
end

function c_UMG_Bag_Decompose_Main:OnEquipTabInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local SlotData = self.EquipmentSlotTable and self.EquipmentSlotTable[LuaIndex]
  if not SlotData then
    return
  end
  local TabName = _SP.MultiLanguageManager:GetLanguageTransData(SlotData.SubFilterName or "\230\178\161\233\133\141\231\189\174")
  Widget:WBPSetSelect(self.CurEquipSubIndex == LuaIndex)
  Widget:WBPSetText(TabName)
  Widget.Txt_Title:SetText(TabName)
  if self.EquipTabClickBind[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EquipTabClickBind[LuaIndex])
    self.EquipTabClickBind[LuaIndex] = nil
  end
  self.EquipTabClickBind[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickEquipTabEvent, LuaIndex)
end

function c_UMG_Bag_Decompose_Main:OnEquipTabReleased(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.EquipTabClickBind[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EquipTabClickBind[LuaIndex])
    self.EquipTabClickBind[LuaIndex] = nil
  end
end

function c_UMG_Bag_Decompose_Main:OnShowSort()
  self.CurBagFilterID = self.DUISystem:GetCurrBagFilterID()
  self.BagSortRuleID, self.BagSortOrder = self.BagDataSystem:GetFilterData(self.CurBagFilterID)
  self.BagDataSystem:UpdateFilterSortOrderType(self.CurBagFilterID, self.SortOrder)
  local FilterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable, self.CurBagFilterID)
  local SortRule = FilterData.SortRule
  self.sortData = {}
  local OptionList = {}
  if self.CommonTitleController then
    local FilterName = _SP.MultiLanguageManager:GetLanguageTransData(FilterData.FilterName)
    self.CommonTitleController:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1012100005, nil, FilterName)
  end
  for _, SortID in ipairs(SortRule) do
    local SortData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemSortRuleTable, SortID)
    if SortData then
      self.sortData[SortID] = SortData
      OptionList[#OptionList + 1] = {
        ID = SortID,
        Name = SortData.SortName
      }
    end
  end
  self.SortRuleID = OptionList[1] and OptionList[1].ID or 0
  if not self.FilterGroupController then
    return
  end
  local bShowFilter = self.CurDecomposeType == EDecomposeType.Motive
  self.FilterGroupController:SetShowData({
    OptionList = OptionList,
    SelectedID = self.SortRuleID,
    SortOrder = self.SortOrder,
    bShowFilter = bShowFilter,
    bFilterActive = self.bFilterActive,
    bShowReverse = #OptionList > 0,
    KeyConsoleTextID = 1000001025,
    OnClickFilter = function()
      self:BindEvent_Filter_ButtonClickedEvent()
    end,
    OnFilterRuleChanged = function(Rule)
      self:OnFilterGroupRuleChanged(Rule)
    end
  })
  if #OptionList > 0 then
    self:OnSortOrderChanged()
  end
end

function c_UMG_Bag_Decompose_Main:SetFilterActive(bActive)
  self.bFilterActive = not not bActive
  if self.FilterGroupController then
    self.FilterGroupController:SetFilterActive(self.bFilterActive)
  end
end

function c_UMG_Bag_Decompose_Main:OnFilterGroupRuleChanged(Rule)
  if type(Rule) ~= "table" then
    return
  end
  self.SortRuleID = Rule.SelectedID or self.SortRuleID
  self.SortOrder = Rule.SortOrder or self.SortOrder
  if Rule.SelectedIndex ~= nil then
    self.BagDataSystem:UpdateFilterSortRule(self.CurBagFilterID, self.SortRuleID)
  else
    self.BagDataSystem:UpdateFilterSortOrderType(self.CurBagFilterID, self.SortOrder)
  end
  self:OnSortOrderChanged()
end

function c_UMG_Bag_Decompose_Main:ClearEquipTabEntryBind()
  for _, BindID in pairs(self.EquipTabClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  end
  self.EquipTabClickBind = {}
end

function c_UMG_Bag_Decompose_Main:OnSortOrderChanged()
  self:SortCurList()
  self:ResetItemList()
end

function c_UMG_Bag_Decompose_Main:SetMainEquipEnhancementFilterState(bActive)
  self.bShowEnhancedMainEquip = true == bActive
  if self.WidgetBP.EquipFilter then
    self.WidgetBP.EquipFilter:WBPSetActive(self.bShowEnhancedMainEquip)
  end
end

function c_UMG_Bag_Decompose_Main:IsEnhancedMainEquip(EquipData)
  if not EquipData or not EquipData.IsMainEquipment then
    return false
  end
  return EquipData:HasRefineEquip() or EquipData:HasAnyEnchant() or EquipData:HasCandidateEnchantID()
end

function c_UMG_Bag_Decompose_Main:ApplyMainEquipEnhancementDefaultState()
  if self.CurFilterType ~= FilterType.MainEquip or self.bShowEnhancedMainEquip then
    return
  end
  local bHasEnhancedMainEquip = false
  for _, ItemData in ipairs(self.ItemList) do
    if self:IsEnhancedMainEquip(ItemData) then
      bHasEnhancedMainEquip = true
    else
      return
    end
  end
  if bHasEnhancedMainEquip then
    self.bShowEnhancedMainEquip = true
  end
end

function c_UMG_Bag_Decompose_Main:ApplyMainEquipEnhancementFilter()
  if self.CurFilterType ~= FilterType.MainEquip or self.bShowEnhancedMainEquip then
    return
  end
  local FilteredList = {}
  for _, ItemData in ipairs(self.ItemList) do
    if not self:IsEnhancedMainEquip(ItemData) then
      FilteredList[#FilteredList + 1] = ItemData
    end
  end
  self.ItemList = FilteredList
end

function c_UMG_Bag_Decompose_Main:SortCurList()
  if self.CurDecomposeType == EDecomposeType.Item then
    self.BagDataSystem:SortList(self.ItemList, self.CurBagFilterID)
  elseif self.CurDecomposeType == EDecomposeType.Motive then
    self.PlayerDetailModule:SetBagMotiveSortInfo(self.sortData[self.SortRuleID].ItemFilterSortType, self.SortOrder)
    local MotiveSort = self.PlayerDetailModule:MakeBagMotiveDataSorter()
    table.sort(self.ItemList, MotiveSort)
  elseif self.CurDecomposeType == EDecomposeType.Equip then
    self.BagDataSystem:SortList(self.ItemList, self.CurBagFilterID)
  end
end

function c_UMG_Bag_Decompose_Main:OnSetChooseMotiveList(ChooseList)
  local bHasFilter = false
  for _, v in pairs(ChooseList) do
    if v then
      bHasFilter = true
    end
  end
  if not bHasFilter then
    if self.bFilterActive then
      self.ItemList = self.DUISystem:GetCurrentDecomposeItemsFromBag()
      self:SetFilterActive(false)
      self:OnSortOrderChanged()
    end
    return
  end
  local SelectItems = {}
  _SP.CopyTable(self.DUISystem:GetSelectItems(), SelectItems)
  local MotiveList = self.DUISystem:GetCurrentDecomposeItemsFromBag()
  local FilterList = self:MergeItemsWithRarityFilter(SelectItems, MotiveList, ChooseList)
  self.ItemList = FilterList
  self:SetFilterActive(true)
  self:OnSortOrderChanged()
end

function c_UMG_Bag_Decompose_Main:MergeItemsWithRarityFilter(Selected, Filtered, RarityFilter)
  local Temp = {}
  local Result = {}
  local R_Rare = _SP.DataManager.DataEnumTypeConfig.ItemRare.Blue
  local SR_Rare = _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple
  for _, item in pairs(Selected) do
    if item.UniqueID and not Temp[item.UniqueID] then
      Temp[item.UniqueID] = true
      Result[#Result + 1] = item
    end
  end
  for _, item in pairs(Filtered) do
    if item.UniqueID and not Temp[item.UniqueID] then
      local shouldAdd = false
      if RarityFilter[1] and item.Rare == R_Rare then
        shouldAdd = true
      elseif RarityFilter[2] and item.Rare == SR_Rare then
        shouldAdd = true
      end
      if shouldAdd then
        Temp[item.UniqueID] = true
        Result[#Result + 1] = item
      end
    end
  end
  return Result
end

function c_UMG_Bag_Decompose_Main:RefreshEquipTabList()
  if self.CurFilterType ~= FilterType.Equip then
    self.CurEquipSubIndex = nil
    self.EquipmentSlotTable = nil
    self:ClearEquipTabEntryBind()
    self.WidgetBP.EquipTabListText.List_Tab:BP_SetListItems(0)
    return
  end
  if self.CurEquipSubIndex == nil then
    self.CurEquipSubIndex = 1
  end
  if not self.EquipmentSlotTable then
    self.EquipmentSlotTable = {}
    local FilterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable, self.DUISystem:GetCurrBagFilterID())
    local SubfilterData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubItemFilterTable)
    for Index, SubFilterID in ipairs(FilterData and FilterData.SubFilterID or {}) do
      self.EquipmentSlotTable[Index] = SubfilterData[SubFilterID]
    end
  end
  self.WidgetBP.EquipTabListText.List_Tab:BP_SetListItems(_SP.SPUtil.CountTableNum(self.EquipmentSlotTable))
end

function c_UMG_Bag_Decompose_Main:ApplyEquipSubFilter()
  if self.CurFilterType ~= FilterType.Equip or not self.CurEquipSubIndex then
    return
  end
  local SlotData = self.EquipmentSlotTable and self.EquipmentSlotTable[self.CurEquipSubIndex]
  local Slot = SlotData and SlotData.FilterValue
  if not Slot or Slot <= 0 then
    return
  end
  local FilteredList = {}
  for _, ItemData in ipairs(self.ItemList) do
    if ItemData.Slot == Slot then
      FilteredList[#FilteredList + 1] = ItemData
    end
  end
  self.ItemList = FilteredList
end

function c_UMG_Bag_Decompose_Main:OnClickEquipTabEvent(DelegateID, LuaIndex)
  if not self.CurEquipSubIndex then
    return
  end
  if self.CurEquipSubIndex == LuaIndex then
    return
  end
  local OldWidget = self.WidgetBP.EquipTabListText.List_Tab:GetEntryWidgetFromItem(self.CurEquipSubIndex - 1)
  if OldWidget then
    OldWidget:WBPSetSelect(false)
  end
  self.CurEquipSubIndex = LuaIndex
  local Widget = self.WidgetBP.EquipTabListText.List_Tab:GetEntryWidgetFromItem(self.CurEquipSubIndex - 1)
  if Widget then
    Widget:WBPSetSelect(true)
  end
  self.WidgetBP.EquipTabListText.List_Tab:BP_SetSelectedItem(self.CurEquipSubIndex - 1)
  self.RegisterItems = {}
  self.DUISystem:UnSelectAllItems()
  self.ItemList = self.DUISystem:GetCurrentDecomposeItemsFromBag()
  self:ApplyEquipSubFilter()
  local EquipmentFilterData = self.EquipmentFilterDataMap[self.CurFilterType]
  local bHasEquipFilter = nil ~= EquipmentFilterData and not EquipmentFilterData[2] or false
  if bHasEquipFilter then
    self.ItemList = self.PlayerDetailModule:FilterEquipmentData(EquipmentFilterData[1], self.ItemList)
  end
  self:SortCurList()
  local SelectItems = {}
  _SP.CopyTable(self.DUISystem:GetSelectItems(), SelectItems)
  local Temp = {}
  local Result = {}
  for _, ItemData in pairs(SelectItems) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
    if ItemKey and not Temp[ItemKey] then
      Temp[ItemKey] = true
      Result[#Result + 1] = ItemData
    end
  end
  for _, ItemData in ipairs(self.ItemList) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
    if ItemKey and not Temp[ItemKey] then
      Temp[ItemKey] = true
      Result[#Result + 1] = ItemData
    end
  end
  self.ItemList = Result
  local ItemNum = _SP.CountOfTableValue(self.ItemList)
  self:UpdateListEmptyState(ItemNum)
  self:UpdateItemIDList()
  self.SelectItemIndex = self.ItemID2Index[self.SelectItemID] or -1
  if -1 == self.SelectItemIndex then
    self:ShowInfoPanel(false)
  end
  local bAllCurrentItemRegistered = ItemNum > 0
  for _, ItemData in ipairs(self.ItemList) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
    if self.RegisterItems[ItemKey] == nil then
      bAllCurrentItemRegistered = false
      break
    end
  end
  if bAllCurrentItemRegistered or self.WidgetBinding.UMG_Common_CheckBox_bSelect then
    self.bIgnoreAllSelectEvent = true
    self:SetAllSelectState(bAllCurrentItemRegistered)
    self.bIgnoreAllSelectEvent = false
  end
  self:ShowSlider(false)
  self:UpdateRegisterCount()
  self:ResetItemListItems(ItemNum)
  self.WidgetBP.UniFallView_MaterialList:BP_ResetItems(MaxMaterialListNum)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, true)
end

function c_UMG_Bag_Decompose_Main:UpdateItemList()
  self.ItemList = self.DUISystem:GetCurrentDecomposeItemsFromBag()
  self:ApplyEquipSubFilter()
  if self.CurDecomposeType == EDecomposeType.Equip then
    local EquipmentFilterData = self.EquipmentFilterDataMap[self.CurFilterType]
    local bHasEquipFilter = nil ~= EquipmentFilterData and not EquipmentFilterData[2] or false
    if bHasEquipFilter then
      self.ItemList = self.PlayerDetailModule:FilterEquipmentData(EquipmentFilterData[1], self.ItemList)
    end
  end
  self:ApplyMainEquipEnhancementDefaultState()
  self:SetMainEquipEnhancementFilterState(self.bShowEnhancedMainEquip)
  self:ApplyMainEquipEnhancementFilter()
  self:SortCurList()
  self.SelectItemIndex = -1
  self.RegisterItems = {}
  self.DUISystem:UnSelectAllItems()
  self:UpdateRegisterCount()
  self:SetAllSelectState(false)
  self:ShowInfoPanel(false)
  self:ShowSlider(false)
  local ItemNum = _SP.CountOfTableValue(self.ItemList)
  self:UpdateListEmptyState(ItemNum)
  self:UpdateItemIDList()
  self:ResetItemListItems(ItemNum)
  self.WidgetBP.UniFallView_MaterialList:BP_ResetItems(MaxMaterialListNum)
end

function c_UMG_Bag_Decompose_Main:ResetItemList()
  local ItemNum = _SP.CountOfTableValue(self.ItemList)
  self:UpdateListEmptyState(ItemNum)
  self:UpdateItemIDList()
  self.SelectItemIndex = self.ItemID2Index[self.SelectItemID] or -1
  if -1 == self.SelectItemIndex then
    self:ShowInfoPanel(false)
  end
  self:ResetItemListItems(ItemNum)
end

function c_UMG_Bag_Decompose_Main:UpdateItemLockState(ItemKey, isLocked)
  local bLocked = true == isLocked or 1 == isLocked
  local SelectIndex = self.ItemID2Index[ItemKey]
  if nil == SelectIndex then
    return
  end
  local ItemData = self.ItemList[SelectIndex]
  if ItemData then
    if self.CurDecomposeType == EDecomposeType.Motive then
      ItemData.LockState = bLocked and 1 or 0
    elseif self.CurDecomposeType == EDecomposeType.Equip then
      ItemData.LockState = bLocked
    end
  end
  if self.SelectItemIndex == SelectIndex or nil ~= self.RegisterItems[ItemKey] then
    self:SetItemRegister(SelectIndex, not bLocked)
  end
  self:UpdateRegisterCount()
  local ItemWidget = self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(SelectIndex - 1)
  if nil == ItemWidget then
    return
  end
  local Vis_Lock = bLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  ItemWidget.Image_Locked:SetVisibility(Vis_Lock)
end

function c_UMG_Bag_Decompose_Main:OnClickedItem(DelegateID, ItemIndex)
  local InputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  local PreSelectIndex = self.SelectItemIndex
  local NewItemIndex = ItemIndex + 1
  local ItemWidget = self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(ItemIndex)
  local PreItemWidget = PreSelectIndex > 0 and self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(PreSelectIndex - 1) or nil
  local ItemData = self.ItemList[NewItemIndex]
  if nil == ItemWidget then
    return
  end
  local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
  if nil ~= PreItemWidget then
    PreItemWidget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local bLocked = ItemData.LockState == true or 1 == ItemData.LockState
  local bRegister = not bLocked and nil == self.RegisterItems[ItemKey]
  local bActualRegistered = self:SetItemRegister(NewItemIndex, bRegister)
  if 2 == InputDevice then
    ItemWidget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    ItemWidget.UMG_ItemIcon_Mid_2K.Image_OnSele:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.WidgetBP.UniFallView_ItemList:BP_SetSelectedItem(ItemIndex)
  local bIsNotGamepad = 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice()
  if self.SelectItemIndex ~= NewItemIndex and bIsNotGamepad then
    self.DUISystem.OnSelectItemUpdate:Broadcast(ItemData)
    self:RefreshRightItemDetail(ItemData)
  end
  if PreSelectIndex == NewItemIndex and bLocked and nil ~= self.PopupSystem then
    self.PopupSystem:ShowToastWidgetByID(1012100014)
  end
  self.SelectItemIndex = NewItemIndex
  self.SelectItemID = ItemKey
  if self.CurDecomposeType == EDecomposeType.Item then
    local bShowSlider = bRegister and true == bActualRegistered
    self:ShowSlider(bShowSlider)
  end
  self:UpdateRegisterCount()
end

function c_UMG_Bag_Decompose_Main:OnFocusItem(DelegateID, ItemIndex)
  local PreSelectIndex = self.SelectItemIndex
  local NewItemIndex = ItemIndex + 1
  local ItemData = self.ItemList[NewItemIndex]
  if nil == ItemData then
    return
  end
  local PreItemWidget = PreSelectIndex > 0 and self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(PreSelectIndex - 1) or nil
  local ItemWidget = self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(ItemIndex)
  self:SetItemSelectedVisual(PreItemWidget, false)
  self:SetItemSelectedVisual(ItemWidget, true)
  self.SelectItemIndex = NewItemIndex
  local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
  self.SelectItemID = ItemKey
  self.DUISystem.OnSelectItemUpdate:Broadcast(ItemData)
  self.WidgetBP.UniFallView_ItemList:BP_SetSelectedItem(ItemIndex)
  self:RefreshRightItemDetail(ItemData)
  if self.CurDecomposeType == EDecomposeType.Item then
    self:ShowSlider(nil ~= self.RegisterItems[ItemKey])
  end
end

function c_UMG_Bag_Decompose_Main:UpdateItemIDList()
  self.ItemID2Index = {}
  for Index, ItemDate in ipairs(self.ItemList) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemDate)
    self.ItemID2Index[ItemKey] = Index
  end
end

function c_UMG_Bag_Decompose_Main:OpenEquipFilter()
  if self.CurFilterType ~= FilterType.Equip and self.CurFilterType ~= FilterType.MainEquip then
    return
  end
  local EquipmentFilterData = self.EquipmentFilterDataMap[self.CurFilterType]
  local EquipmentFilterContext = EquipmentFilterData and EquipmentFilterData[1] or nil
  local EquipmentDataList = self.DUISystem:GetCurrentDecomposeItemsFromBag()
  if self.CurFilterType == FilterType.Equip and self.CurEquipSubIndex then
    local SlotData = self.EquipmentSlotTable and self.EquipmentSlotTable[self.CurEquipSubIndex]
    local Slot = SlotData and SlotData.FilterValue
    if Slot and Slot > 0 then
      local FilteredList = {}
      for _, ItemData in ipairs(EquipmentDataList) do
        if ItemData.Slot == Slot then
          FilteredList[#FilteredList + 1] = ItemData
        end
      end
      EquipmentDataList = FilteredList
    end
  end
  local ParamData = {
    EquipmentFilterContext = EquipmentFilterContext,
    EquipmentDataList = EquipmentDataList,
    LuaFunctionName = "EquipmentFilterCallBack",
    LuaObject = self
  }
  local SystemGroupName = self.CurFilterType == FilterType.Equip and "EquipmentFilterUI" or "MainEquipmentFilterUI"
  _SP.SystemFunctionController:SwitchGroupByUserOperation(SystemGroupName, ParamData)
end

function c_UMG_Bag_Decompose_Main:EquipmentFilterCallBack(OutEquipDataList, EquipmentFilterContext, IsSave, IsDefault)
  if IsSave then
    return
  end
  self.EquipmentFilterDataMap[self.CurFilterType] = {EquipmentFilterContext, IsDefault}
  self.ItemList = OutEquipDataList or {}
  self:ApplyMainEquipEnhancementDefaultState()
  self:SetMainEquipEnhancementFilterState(self.bShowEnhancedMainEquip)
  self:ApplyMainEquipEnhancementFilter()
  self:SetFilterActive(not IsDefault)
  self:ShowSlider(false)
  self:SortCurList()
  local SelectItems = {}
  _SP.CopyTable(self.DUISystem:GetSelectItems(), SelectItems)
  local Temp = {}
  local Result = {}
  for _, ItemData in pairs(SelectItems) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
    if ItemKey and not Temp[ItemKey] then
      Temp[ItemKey] = true
      Result[#Result + 1] = ItemData
    end
  end
  for _, ItemData in ipairs(self.ItemList) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
    if ItemKey and not Temp[ItemKey] then
      Temp[ItemKey] = true
      Result[#Result + 1] = ItemData
    end
  end
  self.ItemList = Result
  local ItemNum = _SP.CountOfTableValue(self.ItemList)
  self:UpdateListEmptyState(ItemNum)
  self:UpdateItemIDList()
  self.SelectItemIndex = self.ItemID2Index[self.SelectItemID] or -1
  if -1 == self.SelectItemIndex then
    self:ShowInfoPanel(false)
  end
  local bAllCurrentItemRegistered = ItemNum > 0
  for _, ItemData in ipairs(self.ItemList) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
    if self.RegisterItems[ItemKey] == nil then
      bAllCurrentItemRegistered = false
      break
    end
  end
  self.bIgnoreAllSelectEvent = true
  self.WidgetBinding.UMG_Common_CheckBox_bSelect = bAllCurrentItemRegistered
  self.bIgnoreAllSelectEvent = false
  self:UpdateRegisterCount()
  self:ResetItemListItems(ItemNum)
  self.WidgetBP.UniFallView_MaterialList:BP_ResetItems(MaxMaterialListNum)
end

function c_UMG_Bag_Decompose_Main:UpdateRegisterCount()
  local RegisterCount = _SP.CountOfTableValue(self.RegisterItems)
  local SelectText = _SP.MultiLanguageManager:GetLanguageTransData(1012100008)
  self.WidgetBinding.SelectCount_Text = SelectText .. ": <_S_Highlight36>" .. RegisterCount .. "</>/" .. self.MaxDecomposeCount
  self.MaterialList = self.DUISystem:CalculateSelectedDecomposeResult()
  local MaterialNum = _SP.CountOfTableValue(self.MaterialList)
  local MaterialListNum = math.max(6, MaterialNum)
  self.WidgetBinding.Button_Decompose_bDisable = RegisterCount <= 0
  self.WidgetBinding.Button_Decompose_Btn_ClickArea_bIsEnabled = RegisterCount > 0
  self.WidgetBP.UniFallView_MaterialList:BP_ResetItems(MaterialListNum)
end

function c_UMG_Bag_Decompose_Main:SetItemRegister(SelectIndex, bRegister)
  local RegisterCount = _SP.CountOfTableValue(self.RegisterItems)
  if bRegister and RegisterCount >= self.MaxDecomposeCount then
    self.PopupSystem:ShowToastWidgetByID(1012100013)
    return false
  end
  local ItemData = self.ItemList[SelectIndex]
  local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
  local Success = self.DUISystem:TrySelectDecomposeItem(self.CurDecomposeType, ItemData, bRegister)
  local ShowRegister = bRegister and Success
  local Vis_Register = ShowRegister and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.RegisterItems[ItemKey] = ShowRegister and true or nil
  local ItemWidget = self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(SelectIndex - 1)
  if nil == ItemWidget then
    return
  end
  if self.CurDecomposeType == EDecomposeType.Item then
    local ItemNumText = ShowRegister and tostring(ItemData.item_num .. "/" .. ItemData.item_count) or tostring(ItemData.item_count)
    ItemWidget.UMG_ItemIcon_Mid_2K.TextBlock_ItemNum:SetText(ItemNumText)
    if not ShowRegister then
      ItemData.item_num = 1
    end
  end
  ItemWidget.SizeBox:SetVisibility(Vis_Register)
  ItemWidget.Image_Register:SetVisibility(Vis_Register)
  return true
end

function c_UMG_Bag_Decompose_Main:RefreshRightItemDetail(ItemData)
  if nil == ItemData then
    _SP.Logger.LogWarn("c_UMG_Bag_Decompose_Main:RefreshRightItemDetail: ItemData is nil")
    return
  end
  local SwitchIndex = 0
  local TooltipInfo = self.UMG_Common_ItemTooltip_Basic
  if self.CurDecomposeType == EDecomposeType.Motive then
    SwitchIndex = 3
    TooltipInfo = self.UMG_Common_ItemTooltip_Motive
  elseif self.CurDecomposeType == EDecomposeType.Equip then
    if ItemData.IsMainEquipment then
      SwitchIndex = 2
      TooltipInfo = self.UMG_Common_ItemTooltip_Equipment_Core
    else
      SwitchIndex = 1
      TooltipInfo = self.UMG_Common_ItemTooltip_Equipment
    end
  end
  self.WidgetBinding.WidgetSwitcher_ItemOrMotive_ActiveWidgetIndex = SwitchIndex
  self:ShowInfoPanel(true)
  if nil ~= TooltipInfo then
    TooltipInfo:ShowItemToolTip(ItemData)
    local args = {
      WidgetBP = TooltipInfo.WidgetBP,
      AnimationName = "Common_In",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    }
    self:PlayUserWidgetAnimation(args)
  end
end

function c_UMG_Bag_Decompose_Main:ShowInfoPanel(bShow)
  local Vis_InfoPanel = bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_Empty = bShow and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.WidgetSwitcher_ItemOrMotive_Visibility = Vis_InfoPanel
  self.WidgetBinding.SizeBox_EmptyPlaceItem_Visibility = Vis_Empty
end

function c_UMG_Bag_Decompose_Main:ShowSlider(bShow)
  if self.CurDecomposeType ~= EDecomposeType.Item then
    self.bShowChangeItemNumSlider = false
    return
  end
  self.bShowChangeItemNumSlider = bShow
  local SwitchIndex = bShow and 2 or 1
  self.WidgetBinding.WidgetSwitcher_BottomState_ActiveWidgetIndex = SwitchIndex
  if not bShow then
    if self.RefreshTimer ~= nil then
      self.RefreshTimer:Reset()
    end
    self.PressCount = 0
    return
  end
  self.CodeChangeSlider = false
  local ItemData = self.ItemList[self.SelectItemIndex]
  self:SetItemCount(0)
  self.WidgetBinding.ChangeItemNum_TextBlock_MaxNum_Text = tostring(ItemData.item_count)
  self.WidgetBinding.ChangeItemNum_Slider_ChangeCount_MaxValue = 1
  self.WidgetBinding.ChangeItemNum_Slider_ChangeCount_StepSize = 0.01
end

function c_UMG_Bag_Decompose_Main:SetItemCount(Value, bThumbChange)
  local ItemData = self.ItemList[self.SelectItemIndex]
  if nil == ItemData then
    return
  end
  local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
  ItemData.item_num = math.min(math.max(ItemData.item_num + Value, 1), ItemData.item_count)
  self.DUISystem:TrySelectDecomposeItem(self.CurDecomposeType, ItemData, true)
  local bRegister = nil ~= self.RegisterItems[ItemKey]
  local Widget = self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(self.SelectItemIndex - 1)
  if nil ~= Widget and bRegister then
    Widget.UMG_ItemIcon_Mid_2K.TextBlock_ItemNum:SetText(tostring(ItemData.item_num .. "/" .. ItemData.item_count))
  end
  local bItemNumMin = 1 == ItemData.item_num
  local bItemNumMax = ItemData.item_num == ItemData.item_count
  local Percent = not (not bItemNumMin or bItemNumMax) and 0 or ItemData.item_num / ItemData.item_count
  if not bThumbChange then
    self.WidgetBP.ChangeItemNum.Slider_ChangeCount:SetValue(Percent)
    self.WidgetBinding.ChangeItemNum_ProgressBar_ChangeCount_Percent = Percent
    self.WidgetBinding.ChangeItemNum_Button_Reduce_bDisable = bItemNumMin
    self.WidgetBinding.ChangeItemNum_Button_Reduce_Btn_ClickArea_bIsEnabled = not bItemNumMin
    self.WidgetBinding.ChangeItemNum_Button_Add_bDisable = bItemNumMax
    self.WidgetBinding.ChangeItemNum_Button_Add_Btn_ClickArea_bIsEnabled = not bItemNumMax
  end
  self.WidgetBinding.ChangeItemNum_ProgressBar_ChangeCount_bIsEnabled = not bItemNumMin or not bItemNumMax
  self.WidgetBinding.ChangeItemNum_Slider_ChangeCount_bIsEnabled = not bItemNumMin or not bItemNumMax
  self:UpdateRegisterCount()
end

function c_UMG_Bag_Decompose_Main:OnCloseClicked()
  self.BagDataSystem:UpdateFilterSortOrderType(self.CurBagFilterID, self.BagSortOrder)
  self.BagDataSystem:UpdateFilterSortRule(self.CurBagFilterID, self.BagSortRuleID)
  self.DUISystem:TryExitSystem()
end

function c_UMG_Bag_Decompose_Main:BindEvent_AllSelect_ButtonClickedEvent()
  if self.bIgnoreAllSelectEvent then
    return
  end
  local bRegister = not self.WidgetBinding.UMG_Common_CheckBox_bSelect
  self:SetAllSelectState(bRegister)
  for Index, _ in pairs(self.ItemList) do
    self:SetItemRegister(Index, bRegister)
  end
  self:UpdateRegisterCount()
end

function c_UMG_Bag_Decompose_Main:BindEvent_Filter_ButtonClickedEvent()
  if self.CurDecomposeType == EDecomposeType.Motive then
    self.ViewModel:OpenWidget("UMG_Decompose_QuickSelect")
  elseif self.CurDecomposeType == EDecomposeType.Equip then
    self:OpenEquipFilter()
  end
end

function c_UMG_Bag_Decompose_Main:BindEvent_EquipFilter_ButtonClickedEvent()
  if self.CurFilterType ~= FilterType.MainEquip then
    return
  end
  self.bShowEnhancedMainEquip = not self.bShowEnhancedMainEquip
  self.ItemList = self.DUISystem:GetCurrentDecomposeItemsFromBag()
  local EquipmentFilterData = self.EquipmentFilterDataMap[self.CurFilterType]
  local bHasEquipFilter = nil ~= EquipmentFilterData and not EquipmentFilterData[2] or false
  if bHasEquipFilter then
    self.ItemList = self.PlayerDetailModule:FilterEquipmentData(EquipmentFilterData[1], self.ItemList)
  end
  self:ApplyMainEquipEnhancementDefaultState()
  self:SetMainEquipEnhancementFilterState(self.bShowEnhancedMainEquip)
  self:ApplyMainEquipEnhancementFilter()
  self:SortCurList()
  local SelectItems = {}
  _SP.CopyTable(self.DUISystem:GetSelectItems(), SelectItems)
  local Temp = {}
  local Result = {}
  for _, ItemData in pairs(SelectItems) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
    if ItemKey and not Temp[ItemKey] then
      Temp[ItemKey] = true
      Result[#Result + 1] = ItemData
    end
  end
  for _, ItemData in ipairs(self.ItemList) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
    if ItemKey and not Temp[ItemKey] then
      Temp[ItemKey] = true
      Result[#Result + 1] = ItemData
    end
  end
  self.ItemList = Result
  local ItemNum = _SP.CountOfTableValue(self.ItemList)
  self:UpdateListEmptyState(ItemNum)
  self:UpdateItemIDList()
  self.SelectItemIndex = self.ItemID2Index[self.SelectItemID] or -1
  if -1 == self.SelectItemIndex then
    self:ShowInfoPanel(false)
  end
  local bAllCurrentItemRegistered = ItemNum > 0
  for _, ItemData in ipairs(self.ItemList) do
    local ItemKey = self.DUISystem:GetItemKey(self.CurDecomposeType, ItemData)
    if nil == self.RegisterItems[ItemKey] then
      bAllCurrentItemRegistered = false
      break
    end
  end
  self.bIgnoreAllSelectEvent = true
  self.WidgetBinding.UMG_Common_CheckBox_bSelect = bAllCurrentItemRegistered
  self.bIgnoreAllSelectEvent = false
  self:ShowSlider(false)
  self:UpdateRegisterCount()
  self:ResetItemListItems(ItemNum)
  self.WidgetBP.UniFallView_MaterialList:BP_ResetItems(MaxMaterialListNum)
end

function c_UMG_Bag_Decompose_Main:BindEvent_Button_Decompose_ButtonClickedEvent()
  self.ViewModel:OpenWidget("UMG_Popup_DecomposeConfirm")
end

function c_UMG_Bag_Decompose_Main:BindEvent_ChangeItemNum_Slider_ChangeCount_OnValueChanged(Value)
  if not self.bShowChangeItemNumSlider then
    return
  end
  if self.CodeChangeSlider then
    self.CodeChangeSlider = false
    return
  end
  self.WidgetBinding.ChangeItemNum_ProgressBar_ChangeCount_Percent = Value
  self.WidgetBinding.ChangeItemNum_Button_Reduce_bDisable = Value <= 0
  self.WidgetBinding.ChangeItemNum_Button_Reduce_Btn_ClickArea_bIsEnabled = Value > 0
  self.WidgetBinding.ChangeItemNum_Button_Add_bDisable = Value >= 1
  self.WidgetBinding.ChangeItemNum_Button_Add_Btn_ClickArea_bIsEnabled = Value < 1
  local ItemData = self.ItemList[self.SelectItemIndex]
  if nil == ItemData then
    return
  end
  local ItemCount = math.modf(ItemData.item_count * Value)
  ItemCount = ItemCount - ItemData.item_num
  self:SetItemCount(ItemCount, true)
end

function c_UMG_Bag_Decompose_Main:BindEvent_ChangeItemNum_Button_Reduce_ButtonClickedEvent()
  if not self.bShowChangeItemNumSlider then
    return
  end
  local ItemData = self.ItemList[self.SelectItemIndex]
  if nil == ItemData then
    return
  end
  self.CodeChangeSlider = true
  self:SetItemCount(-1)
end

function c_UMG_Bag_Decompose_Main:BindEvent_ChangeItemNum_Button_Add_ButtonClickedEvent()
  if not self.bShowChangeItemNumSlider then
    return
  end
  local ItemData = self.ItemList[self.SelectItemIndex]
  if nil == ItemData then
    return
  end
  self.CodeChangeSlider = true
  self:SetItemCount(1)
end

function c_UMG_Bag_Decompose_Main:BindEvent_ChangeItemNum_Button_Reduce_ButtonPressedEvent()
  if not self.bShowChangeItemNumSlider then
    return
  end
  self:StartPressTimer(true, false)
end

function c_UMG_Bag_Decompose_Main:BindEvent_ChangeItemNum_Button_Reduce_ButtonReleasedEvent()
  self:StartPressTimer(false, false)
end

function c_UMG_Bag_Decompose_Main:BindEvent_ChangeItemNum_Button_Add_ButtonPressedEvent()
  if not self.bShowChangeItemNumSlider then
    return
  end
  self:StartPressTimer(true, true)
end

function c_UMG_Bag_Decompose_Main:BindEvent_ChangeItemNum_Button_Add_ButtonReleasedEvent()
  self:StartPressTimer(false, true)
end

return c_UMG_Bag_Decompose_Main
